import AppKit

/// A small floating window next to the mouse that shows a drafted reply. It never activates the app,
/// so the chat app stays in front and the user can click its input box and paste right away.
@MainActor
final class ReplyPanel: NSObject {
    static let shared = ReplyPanel()

    private var panel: NSPanel?
    private var reply = ""
    private var hideTimer: Timer?
    private let width: CGFloat = 380

    func show(_ draft: ReplyDraft) {
        close()
        reply = draft.reply

        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 4
        stack.edgeInsets = NSEdgeInsets(top: 10, left: 14, bottom: 12, right: 14)
        stack.translatesAutoresizingMaskIntoConstraints = false

        let closeButton = NSButton(title: "✕", target: self, action: #selector(close))
        closeButton.isBordered = false
        closeButton.font = .systemFont(ofSize: 12)
        let header = NSStackView(views: [label("回复已复制 · 点输入框按 ⌘V 粘贴", size: 11, color: .secondaryLabelColor), NSView(), closeButton])
        header.orientation = .horizontal
        stack.addArrangedSubview(header)
        header.widthAnchor.constraint(equalToConstant: width - 28).isActive = true

        stack.setCustomSpacing(8, after: header)
        if !draft.messageChinese.isEmpty {
            stack.addArrangedSubview(label("对方说", size: 11, color: .tertiaryLabelColor))
            stack.addArrangedSubview(label(draft.messageChinese, size: 13, color: .secondaryLabelColor))
            stack.setCustomSpacing(10, after: stack.arrangedSubviews.last!)
        }
        stack.addArrangedSubview(label("回复", size: 11, color: .tertiaryLabelColor))
        stack.addArrangedSubview(label(draft.reply, size: 15, color: .labelColor, weight: .medium))
        if !draft.replyChinese.isEmpty {
            stack.addArrangedSubview(label(draft.replyChinese, size: 13, color: .secondaryLabelColor))
        }
        let copyButton = NSButton(title: "再复制一次", target: self, action: #selector(copyAgain))
        copyButton.bezelStyle = .rounded
        copyButton.controlSize = .small
        stack.setCustomSpacing(10, after: stack.arrangedSubviews.last!)
        stack.addArrangedSubview(copyButton)

        let background = NSVisualEffectView()
        background.material = .popover
        background.state = .active
        background.blendingMode = .behindWindow
        background.wantsLayer = true
        background.layer?.cornerRadius = 12
        background.layer?.masksToBounds = true
        background.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: background.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: background.trailingAnchor),
            stack.topAnchor.constraint(equalTo: background.topAnchor),
            stack.bottomAnchor.constraint(equalTo: background.bottomAnchor),
            stack.widthAnchor.constraint(equalToConstant: width),
        ])

        let panel = FloatingPanel(
            contentRect: NSRect(x: 0, y: 0, width: width, height: 100),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = true
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.contentView = background
        background.layoutSubtreeIfNeeded()
        let size = NSSize(width: width, height: stack.fittingSize.height)
        panel.setFrame(NSRect(origin: origin(for: size), size: size), display: true)
        panel.orderFrontRegardless()
        self.panel = panel

        hideTimer = Timer.scheduledTimer(withTimeInterval: 90, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.close() }
        }
    }

    @objc func close() {
        hideTimer?.invalidate()
        hideTimer = nil
        panel?.orderOut(nil)
        panel = nil
    }

    /// Saves a picture of the window's contents; `--panel-demo` uses it to check the layout.
    func saveSnapshot(to url: URL) {
        guard let view = panel?.contentView, let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: url)
    }

    @objc private func copyAgain() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(reply, forType: .string)
    }

    /// Below and to the right of the mouse, kept inside the screen the mouse is on.
    private func origin(for size: NSSize) -> NSPoint {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main
        let bounds = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        var x = mouse.x + 16
        var y = mouse.y - 16 - size.height
        if x + size.width > bounds.maxX { x = mouse.x - 16 - size.width }
        if y < bounds.minY { y = mouse.y + 16 }
        x = min(max(x, bounds.minX + 8), bounds.maxX - size.width - 8)
        y = min(max(y, bounds.minY + 8), bounds.maxY - size.height - 8)
        return NSPoint(x: x, y: y)
    }

    private func label(_ text: String, size: CGFloat, color: NSColor, weight: NSFont.Weight = .regular) -> NSTextField {
        let field = NSTextField(wrappingLabelWithString: text)
        field.font = .systemFont(ofSize: size, weight: weight)
        field.textColor = color
        field.isSelectable = true
        field.preferredMaxLayoutWidth = width - 28
        return field
    }
}

/// Borderless panels can't become key by default, which would block selecting text in it.
private final class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}
