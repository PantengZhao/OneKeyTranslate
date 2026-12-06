import AppKit
import ApplicationServices

/// Reads the text in the focused field of whatever app is in front, and replaces it.
/// Reading asks the Accessibility API first and falls back to Cmd+C; writing always goes through
/// Cmd+V, so the host app sees a normal paste (its own change events fire and Cmd+Z undoes it).
@MainActor
enum TextBridge {
    struct Captured {
        let text: String
        let appPID: pid_t?
    }

    enum Target {
        /// Text in the focused input field: translate it in place.
        case field(Captured)
        /// Text selected outside any input field, such as a message someone sent: draft a reply to it.
        case selection(Captured)
    }

    private struct Focus {
        let role: String
        let isTextField: Bool
        let selectedText: String? // nil when the element doesn't expose its selection
        let value: String?        // nil when the element doesn't expose its contents
    }

    private enum Key {
        static let a: CGKeyCode = 0
        static let c: CGKeyCode = 8
        static let v: CGKeyCode = 9
    }

    private typealias Snapshot = [[NSPasteboard.PasteboardType: Data]]

    static var hasAccessibility: Bool { AXIsProcessTrusted() }

    static func requestAccessibility() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    /// Works out whether the user means the text in their input field or a selection elsewhere, and reads it.
    static func capture() async throws -> Target {
        await waitForModifierRelease()
        let app = NSWorkspace.shared.frontmostApplication
        let focus = focusedElement()
        do {
            let target = try await resolve(focus, pid: app?.processIdentifier)
            if case .field = target {
                log(app: app?.bundleIdentifier, focus: focus, outcome: "translate")
            } else {
                log(app: app?.bundleIdentifier, focus: focus, outcome: "reply")
            }
            return target
        } catch {
            log(app: app?.bundleIdentifier, focus: focus, outcome: "error")
            throw error
        }
    }

    /// Pastes over the current selection. If the user switched apps meanwhile, leaves the text on the pasteboard instead.
    static func replace(with text: String, expectedPID: pid_t?) async throws {
        let pasteboard = NSPasteboard.general
        if let expectedPID, NSWorkspace.shared.frontmostApplication?.processIdentifier != expectedPID {
            copyToPasteboard(text)
            throw TranslatorError(message: "翻译时你切换了应用，译文已放进剪贴板，请手动粘贴")
        }
        let saved = snapshot(pasteboard)
        copyToPasteboard(text)
        await waitForModifierRelease()
        press(Key.v)
        try await sleep(ms: 500) // let the host app read the pasteboard before we put the old contents back
        restore(saved, to: pasteboard)
    }

    static func copyToPasteboard(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    // MARK: - Deciding what the user means

    private static func resolve(_ focus: Focus?, pid: pid_t?) async throws -> Target {
        // Accessibility can't tell what has focus: treat it as an input field, as this tool always did.
        guard let focus else { return .field(try await captureField(selected: nil, value: nil, pid: pid)) }

        if focus.isTextField {
            if let selected = focus.selectedText, !isBlank(selected) {
                return .field(Captured(text: selected, appPID: pid))
            }
            if let value = focus.value, isBlank(value) {
                // The field is empty, so a selection can only be somewhere else, such as a message in the chat
                // (WeChat keeps the input box focused while a message is selected).
                if let text = try await copySelection(), !isBlank(text) {
                    return .selection(Captured(text: text, appPID: pid))
                }
                throw TranslatorError(message: "输入框是空的，也没有选中文字")
            }
            return .field(try await captureField(selected: focus.selectedText, value: focus.value, pid: pid))
        }

        // Focus is on something that isn't a text field (a message list, a web page): only a selection makes sense,
        // and Cmd+A here would grab the whole conversation.
        if let selected = focus.selectedText, !isBlank(selected) {
            return .selection(Captured(text: selected, appPID: pid))
        }
        if let text = try await copySelection(), !isBlank(text) {
            return .selection(Captured(text: text, appPID: pid))
        }
        throw TranslatorError(message: "没有选中文字，光标也不在输入框里")
    }

    /// Returns the selected text, or the whole field when nothing is selected (leaving it all selected).
    private static func captureField(selected: String?, value: String?, pid: pid_t?) async throws -> Captured {
        // Trust "nothing selected" only when the field also exposes its contents; web and Electron
        // views sometimes answer with an empty selection while exposing nothing at all.
        let nothingSelected = selected != nil && value.map { !isBlank($0) } == true
        if !nothingSelected, let text = try await copySelection(), !isBlank(text) {
            // A plain copy probe: if something lands on the pasteboard, there was a selection.
            return Captured(text: text, appPID: pid)
        }
        press(Key.a)
        try await sleep(ms: 80)
        guard let text = try await copySelection(), !isBlank(text) else {
            throw TranslatorError(message: "没有读到文字：输入框是空的，或当前应用不允许复制")
        }
        return Captured(text: text, appPID: pid)
    }

    // MARK: - Accessibility

    private static func focusedElement() -> Focus? {
        guard let element = element(AXUIElementCreateSystemWide(), kAXFocusedUIElementAttribute) else { return nil }
        let role = string(element, kAXRoleAttribute) ?? ""
        let value = string(element, kAXValueAttribute)
        var settable: DarwinBoolean = false
        AXUIElementIsAttributeSettable(element, kAXValueAttribute as CFString, &settable)
        let textRoles: Set<String> = [kAXTextFieldRole, kAXTextAreaRole, kAXComboBoxRole, "AXSearchField"]
        return Focus(
            role: role,
            isTextField: textRoles.contains(role) || (settable.boolValue && value != nil),
            selectedText: string(element, kAXSelectedTextAttribute),
            value: value
        )
    }

    private static func element(_ parent: AXUIElement, _ attribute: String) -> AXUIElement? {
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(parent, attribute as CFString, &ref) == .success,
              let ref, CFGetTypeID(ref) == AXUIElementGetTypeID()
        else { return nil }
        return (ref as! AXUIElement)
    }

    private static func string(_ element: AXUIElement, _ attribute: String) -> String? {
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &ref) == .success else { return nil }
        return ref as? String
    }

    // MARK: - Pasteboard

    /// Sends Cmd+C and returns what it put on the pasteboard, restoring the previous contents afterwards.
    private static func copySelection() async throws -> String? {
        let pasteboard = NSPasteboard.general
        let saved = snapshot(pasteboard)
        pasteboard.clearContents()
        let before = pasteboard.changeCount
        press(Key.c)
        var copied: String?
        for _ in 0..<25 { // up to ~500 ms
            try await sleep(ms: 20)
            if pasteboard.changeCount != before {
                copied = pasteboard.string(forType: .string)
                break
            }
        }
        restore(saved, to: pasteboard)
        return copied
    }

    private static func snapshot(_ pasteboard: NSPasteboard) -> Snapshot {
        (pasteboard.pasteboardItems ?? []).map { item in
            var entry: [NSPasteboard.PasteboardType: Data] = [:]
            for type in item.types {
                if let data = item.data(forType: type) { entry[type] = data }
            }
            return entry
        }
    }

    private static func restore(_ saved: Snapshot, to pasteboard: NSPasteboard) {
        pasteboard.clearContents()
        let items = saved.filter { !$0.isEmpty }.map { entry -> NSPasteboardItem in
            let item = NSPasteboardItem()
            for (type, data) in entry { item.setData(data, forType: type) }
            return item
        }
        if !items.isEmpty { pasteboard.writeObjects(items) }
    }

    // MARK: - Keyboard

    private static func press(_ key: CGKeyCode) {
        // A private source keeps the hotkey's own modifiers, if still held, out of the synthesized stroke.
        let source = CGEventSource(stateID: .privateState)
        for keyDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: keyDown)
            event?.flags = .maskCommand
            event?.post(tap: .cghidEventTap)
        }
    }

    private static func waitForModifierRelease() async {
        let held: CGEventFlags = [.maskControl, .maskAlternate, .maskShift, .maskCommand]
        for _ in 0..<75 { // up to ~1.5 s
            if CGEventSource.flagsState(.combinedSessionState).intersection(held).isEmpty { return }
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
    }

    private static func sleep(ms: UInt64) async throws {
        try await Task.sleep(nanoseconds: ms * 1_000_000)
    }

    private static func isBlank(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Log

    /// One line per hotkey press in ~/Library/Logs/OneKeyTranslate.log, describing what had focus and which
    /// mode was picked, so a wrong guess in some app can be diagnosed. Never records the text itself.
    private static func log(app: String?, focus: Focus?, outcome: String) {
        func describe(_ text: String?) -> String { text == nil ? "hidden" : (isBlank(text!) ? "empty" : "text") }
        let line: String
        if let focus {
            line = "\(ISO8601DateFormatter().string(from: Date())) app=\(app ?? "?") role=\(focus.role) textField=\(focus.isTextField) value=\(describe(focus.value)) selection=\(describe(focus.selectedText)) -> \(outcome)\n"
        } else {
            line = "\(ISO8601DateFormatter().string(from: Date())) app=\(app ?? "?") focus=unknown -> \(outcome)\n"
        }
        let url = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/OneKeyTranslate.log")
        if let handle = try? FileHandle(forWritingTo: url) {
            handle.seekToEndOfFile()
            handle.write(Data(line.utf8))
            try? handle.close()
        } else {
            try? Data(line.utf8).write(to: url)
        }
    }
}
