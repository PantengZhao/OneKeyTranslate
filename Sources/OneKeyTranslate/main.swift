import AppKit
import Carbon.HIToolbox

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    // Lazy so that --menu-dump can build the menu without putting a second icon in the menu bar.
    private lazy var statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private var busy = false
    private var lastError: String?
    private var failedHotKeys: [String] = []
    private var lastReplySource: String?
    private var lastReply: String?

    private var model: Model { setting("model", default: .opus) }
    private var germanStyle: GermanChatStyle { setting("germanChatStyle", default: .everyday) }
    private var englishStyle: EnglishChatStyle { setting("englishChatStyle", default: .american) }

    private func setting<T: MenuChoice>(_ key: String, default fallback: T) -> T {
        T(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? fallback
    }

    /// Each language keeps its own tone. Before they were split, one "tone" setting applied to both,
    /// so a language that hasn't been set yet keeps whatever that was.
    private func tone(for language: TargetLanguage) -> Tone {
        let shared: Tone = setting("tone", default: .natural)
        return setting(toneKey(language), default: shared)
    }

    private func toneKey(_ language: TargetLanguage) -> String {
        switch language {
        case .german: return "germanTone"
        case .english: return "englishTone"
        default: return "\(language.rawValue)Tone"
        }
    }

    /// The two shortcuts. Each translates into the language picked for it in the menu: German and English
    /// unless changed.
    private struct Shortcut {
        let id: UInt32
        let keyCode: Int
        let label: String
        let settingKey: String
        let fallback: TargetLanguage
    }

    private let shortcuts = [
        Shortcut(id: 1, keyCode: kVK_ANSI_D, label: "⌃⌥D", settingKey: "shortcutDLanguage", fallback: .german),
        Shortcut(id: 2, keyCode: kVK_ANSI_E, label: "⌃⌥E", settingKey: "shortcutELanguage", fallback: .english),
    ]

    private func language(for shortcut: Shortcut) -> TargetLanguage {
        setting(shortcut.settingKey, default: shortcut.fallback)
    }

    /// The flavour name kept with a sentence in the sentence book, such as "chat/youth".
    private func chatFlavour(_ language: TargetLanguage) -> String {
        switch language {
        case .german: return germanStyle.rawValue
        case .english: return englishStyle.rawValue
        default: return "casual"
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        installEditMenu()
        statusItem.button?.title = "译"
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        let modifiers = controlKey | optionKey
        for shortcut in shortcuts {
            // The language is looked up on each press, so a change in the menu applies right away.
            let registered = HotKeyCenter.shared.register(id: shortcut.id, keyCode: shortcut.keyCode, modifiers: modifiers) { [weak self] in
                guard let self else { return }
                self.run(self.language(for: shortcut))
            }
            if !registered { failedHotKeys.append(shortcut.label) }
        }

        if !TextBridge.hasAccessibility { TextBridge.requestAccessibility() }
        do {
            try LoginItem.enableOnFirstLaunch()
        } catch {
            lastError = "没能设成开机自动打开：\(error.localizedDescription)"
        }
        // Sentences kept by an older version, or the PDF deleted on the phone: put it back.
        do {
            try SentenceBook.refreshPDFs()
        } catch {
            lastError = "句子本 PDF 没能更新：\(error.localizedDescription)"
        }
    }

    // MARK: - Translating

    private func run(_ language: TargetLanguage) {
        guard !busy else { return }
        guard TextBridge.hasAccessibility else {
            fail("还没有辅助功能权限，无法读写其他应用的输入框")
            TextBridge.requestAccessibility()
            return
        }
        guard let endpoint = readyEndpoint() else { return }
        busy = true
        lastError = nil
        statusItem.button?.title = "译…"
        let tone = self.tone(for: language), germanStyle = self.germanStyle, englishStyle = self.englishStyle
        ReplyPanel.shared.close()
        Task {
            var bookError: String?
            do {
                switch try await TextBridge.capture() {
                case .field(let captured):
                    let translated = try await Translator.translate(
                        captured.text, to: language, tone: tone,
                        germanStyle: germanStyle, englishStyle: englishStyle,
                        endpoint: endpoint
                    )
                    if SentenceBook.isEnabled {
                        // Before pasting, so a sentence still counts when the paste falls back to the pasteboard.
                        let style = tone == .chat ? "chat/" + chatFlavour(language) : tone.rawValue
                        do {
                            if try SentenceBook.record(source: captured.text, result: translated, language: language, tone: style) {
                                try SentenceBook.refreshPDFs([SentenceBook.code(language)])
                            }
                        } catch {
                            bookError = "译文已贴上，但句子本没能更新：\(error.localizedDescription)"
                        }
                    }
                    try await TextBridge.replace(with: translated, expectedPID: captured.appPID)
                case .selection(let captured):
                    // Asking again about the same message means the last draft didn't fit: ask for a different one.
                    let previous = captured.text == lastReplySource ? lastReply : nil
                    let draft = try await Translator.draftReply(
                        to: captured.text, in: language, tone: tone,
                        germanStyle: germanStyle, englishStyle: englishStyle,
                        endpoint: endpoint, previous: previous
                    )
                    lastReplySource = captured.text
                    lastReply = draft.reply
                    TextBridge.copyToPasteboard(draft.reply)
                    ReplyPanel.shared.show(draft)
                }
                statusItem.button?.title = "译"
                if let bookError { fail(bookError) }
            } catch {
                fail(error.localizedDescription)
            }
            busy = false
        }
    }

    /// The model picked in the menu with what it needs, or nil after asking for what's missing.
    private func readyEndpoint() -> Endpoint? {
        let model = self.model
        switch model.provider {
        case .anthropic, .openai:
            guard let key = Keychain.loadAPIKey(for: model.provider) else {
                fail("还没有设置 \(model.provider.name) API Key")
                promptForAPIKey(for: model.provider)
                return nil
            }
            return Endpoint.builtIn(model, apiKey: key)
        case .custom:
            guard let saved = CustomModel.saved,
                  let endpoint = Endpoint.custom(saved, apiKey: Keychain.loadAPIKey(for: .custom) ?? "")
            else {
                fail("还没有设置其他模型的接口地址和模型名")
                promptForCustomModel()
                return nil
            }
            return endpoint
        }
    }

    private func fail(_ message: String) {
        lastError = message
        statusItem.button?.title = "译⚠︎"
        NSSound.beep()
    }

    // MARK: - Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        if let lastError {
            menu.addItem(disabled("上次失败：\(lastError)"))
            menu.addItem(.separator())
        }

        menu.addItem(disabled(shortcuts.map { "\(language(for: $0).menuTitle) \($0.label)" }.joined(separator: "    ")))
        menu.addItem(disabled("    光标在输入框里：翻译输入框（有选中就只翻选中部分，⌘Z 撤回）"))
        menu.addItem(disabled("    选中对方的消息（输入框空着）：起草回复，弹窗显示并已复制"))
        menu.addItem(disabled("    对同一条消息再按一次：换一条回复"))
        if !failedHotKeys.isEmpty {
            menu.addItem(disabled("⚠︎ 快捷键被其他应用占用：\(failedHotKeys.joined(separator: "、"))"))
        }
        menu.addItem(.separator())

        for shortcut in shortcuts {
            menu.addItem(submenuItem("\(shortcut.label) 翻成：\(language(for: shortcut).menuTitle)", languageMenu(for: shortcut)))
        }
        // One tone setting per language in use (once, if both shortcuts use the same one).
        var shown = Set<TargetLanguage>()
        for shortcut in shortcuts where shown.insert(language(for: shortcut)).inserted {
            menu.addItem(toneItem(for: language(for: shortcut)))
        }
        menu.addItem(modelItem())
        menu.addItem(sentenceBookItem())
        menu.addItem(.separator())

        let provider = model.provider
        if provider == .custom {
            menu.addItem(action("设置其他模型（接口地址、模型名、Key）…", #selector(promptForCustomModel)))
        } else {
            let hasKey = Keychain.loadAPIKey(for: provider) != nil
            menu.addItem(action(hasKey ? "更换 \(provider.name) API Key…" : "设置 \(provider.name) API Key…（未设置）",
                                #selector(promptForCurrentAPIKey)))
        }
        if TextBridge.hasAccessibility {
            menu.addItem(disabled("辅助功能权限：已开启"))
        } else {
            menu.addItem(action("⚠︎ 开启辅助功能权限…", #selector(openAccessibilitySettings)))
        }
        if LoginItem.needsApproval {
            menu.addItem(action("⚠︎ 开机自动打开：要在系统设置里允许…", #selector(openLoginItemSettings)))
        } else {
            let login = action("开机时自动打开", #selector(toggleLoginItem))
            login.state = LoginItem.isEnabled ? .on : .off
            menu.addItem(login)
        }
        menu.addItem(.separator())
        menu.addItem(action(LoginItem.isEnabled ? "退出（下次开机会自动打开）" : "退出", #selector(quit)))
    }

    @objc private func toggleLoginItem() {
        do {
            try LoginItem.set(!LoginItem.isEnabled)
        } catch {
            fail("开机自动打开没能切换：\(error.localizedDescription)")
        }
    }

    @objc private func openLoginItemSettings() { LoginItem.openSystemSettings() }

    /// "德语语气：朋友聊天·Jugend" with the four tones, then, for German and English, their chat flavours.
    private func toneItem(for language: TargetLanguage) -> NSMenuItem {
        let tone = self.tone(for: language)
        let menu = choiceMenu(toneKey(language), current: tone)
        var title = "\(language.name)语气：\(tone.shortTitle)"
        switch language {
        case .german:
            menu.addItem(.separator())
            menu.addItem(submenuItem("朋友聊天的口味", choiceMenu("germanChatStyle", current: germanStyle)))
            if tone == .chat { title += "·\(germanStyle.shortTitle)" }
        case .english:
            menu.addItem(.separator())
            menu.addItem(submenuItem("朋友聊天的口味", choiceMenu("englishChatStyle", current: englishStyle)))
            if tone == .chat { title += "·\(englishStyle.shortTitle)" }
        default:
            break
        }
        return submenuItem(title, menu)
    }

    /// The built-in languages, the ones typed in lately, and 其他语言… to type another.
    private func languageMenu(for shortcut: Shortcut) -> NSMenu {
        let current = language(for: shortcut)
        let menu = choiceMenu(shortcut.settingKey, current: current)
        var typed = recentTypedLanguages
        if current.isTyped, !typed.contains(current) { typed.insert(current, at: 0) }
        menu.addItem(.separator())
        for language in typed {
            let item = action(language.menuTitle, #selector(pickChoice(_:)))
            item.representedObject = [shortcut.settingKey, language.rawValue]
            item.state = language == current ? .on : .off
            menu.addItem(item)
        }
        let other = action("其他语言…", #selector(promptForTypedLanguage(_:)))
        other.representedObject = shortcut.settingKey
        menu.addItem(other)
        return menu
    }

    private static let recentTypedKey = "recentTypedLanguages"

    /// Languages typed in under 其他语言…, newest first, so switching back to one doesn't mean typing it again.
    private var recentTypedLanguages: [TargetLanguage] {
        (UserDefaults.standard.stringArray(forKey: Self.recentTypedKey) ?? []).compactMap(TargetLanguage.init(rawValue:))
    }

    @objc private func promptForTypedLanguage(_ sender: NSMenuItem) {
        guard let key = sender.representedObject as? String else { return }
        let alert = NSAlert()
        alert.messageText = "翻成哪种语言？"
        alert.informativeText = "写语言的名字就行，中文或英文都可以，比如：泰语、越南语、印尼语、阿拉伯语、土耳其语、波兰语、粤语。"
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 320, height: 24))
        field.placeholderString = "泰语"
        alert.accessoryView = field
        alert.addButton(withTitle: "确定")
        alert.addButton(withTitle: "取消")
        alert.window.initialFirstResponder = field
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        guard !field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard let language = TargetLanguage(typed: field.stringValue) else {
            fail("语言名太长，或者有换行")
            return
        }
        UserDefaults.standard.set(language.rawValue, forKey: key)
        if language.isTyped {
            let recent = [language] + recentTypedLanguages.filter { $0 != language }
            UserDefaults.standard.set(recent.prefix(5).map(\.rawValue), forKey: Self.recentTypedKey)
        }
    }

    /// "模型：Claude Opus 5.5" with the tested models first and then any other model.
    private func modelItem() -> NSMenuItem {
        let current = model
        let menu = NSMenu()
        for option in Model.allCases {
            if option == .astra || option == .custom { menu.addItem(.separator()) }
            var title = option.menuTitle
            if option == .custom, let saved = CustomModel.saved { title = "其他模型：\(saved.model)" }
            let item = action(title, #selector(pickModel(_:)))
            item.representedObject = option.rawValue
            item.state = option == current ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(action("设置其他模型（接口地址、模型名、Key）…", #selector(promptForCustomModel)))
        return submenuItem("模型：\(current.shortTitle)", menu)
    }

    /// Switches the model, then asks right away for whatever it still needs.
    @objc private func pickModel(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, let picked = Model(rawValue: raw) else { return }
        if picked == .custom, CustomModel.saved == nil {
            promptForCustomModel()
            return
        }
        UserDefaults.standard.set(picked.rawValue, forKey: "model")
        if picked.provider != .custom, Keychain.loadAPIKey(for: picked.provider) == nil {
            promptForAPIKey(for: picked.provider)
        }
    }

    private func disabled(_ title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        return item
    }

    private func action(_ title: String, _ selector: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: selector, keyEquivalent: "")
        item.target = self
        return item
    }

    private func submenuItem(_ title: String, _ submenu: NSMenu) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.submenu = submenu
        return item
    }

    /// One checkable item per option; picking one stores its raw value under `key`.
    private func choiceMenu<T: MenuChoice>(_ key: String, current: T) -> NSMenu {
        let menu = NSMenu()
        for option in T.allCases {
            let item = action(option.menuTitle, #selector(pickChoice(_:)))
            item.representedObject = [key, option.rawValue]
            item.state = option == current ? .on : .off
            menu.addItem(item)
        }
        return menu
    }

    @objc private func pickChoice(_ sender: NSMenuItem) {
        guard let pair = sender.representedObject as? [String], pair.count == 2 else { return }
        UserDefaults.standard.set(pair[1], forKey: pair[0])
    }

    // MARK: - Sentence book

    private func sentenceBookItem() -> NSMenuItem {
        let count = SentenceBook.entries().count
        let menu = NSMenu()
        let toggle = action("记录我翻译的句子", #selector(toggleSentenceBook))
        toggle.state = SentenceBook.isEnabled ? .on : .off
        menu.addItem(toggle)
        menu.addItem(disabled("    只记从中文翻过去的句子（输入框翻译），起草的回复不记"))
        menu.addItem(disabled("    每记一句就更新 iCloud 云盘「译句子本」里的 PDF"))
        menu.addItem(disabled("    手机：文件 App → iCloud 云盘 → 译句子本"))
        menu.addItem(.separator())
        for (code, name) in SentenceBook.languages() {
            let sentences = SentenceBook.latest(code).count
            guard sentences > 0 else { continue }
            let open = action("打开\(name) PDF（\(sentences) 句）", #selector(openSentenceBookPDF(_:)))
            open.representedObject = code
            menu.addItem(open)
        }
        menu.addItem(action("在 Finder 中显示 PDF 文件夹", #selector(revealSentenceBook)))
        let clear = action("清空句子本…", #selector(clearSentenceBook))
        clear.isEnabled = count > 0
        menu.addItem(clear)

        let state = SentenceBook.isEnabled ? "记录中 · \(count) 句" : (count > 0 ? "已暂停 · \(count) 句" : "关")
        return submenuItem("句子本：\(state)", menu)
    }

    @objc private func toggleSentenceBook() {
        SentenceBook.isEnabled.toggle()
    }

    /// Rewrites the PDF first, so it is current even if the copy in iCloud was deleted, then opens it.
    @objc private func openSentenceBookPDF(_ sender: NSMenuItem) {
        guard let code = sender.representedObject as? String else { return }
        do {
            if let url = try SentenceBook.refreshPDFs([code]).first { NSWorkspace.shared.open(url) }
        } catch {
            fail("句子本 PDF 没能生成：\(error.localizedDescription)")
        }
    }

    @objc private func revealSentenceBook() {
        let folder = SentenceBook.defaultPDFFolder
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        NSWorkspace.shared.open(folder)
    }

    @objc private func clearSentenceBook() {
        let count = SentenceBook.entries().count
        let alert = NSAlert()
        alert.messageText = "清空句子本？"
        alert.informativeText = "会删除已记的 \(count) 句和 iCloud 云盘里的句子本 PDF，不能恢复。"
        alert.alertStyle = .warning
        alert.addButton(withTitle: "清空")
        alert.addButton(withTitle: "取消")
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        do {
            try SentenceBook.clear()
        } catch {
            fail("句子本没能清空：\(error.localizedDescription)")
        }
    }

    @objc private func promptForCurrentAPIKey() {
        promptForAPIKey(for: model.provider)
    }

    private func promptForAPIKey(for provider: Provider) {
        let alert = NSAlert()
        alert.messageText = "\(provider.name) API Key"
        let field = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 320, height: 24))
        switch provider {
        case .openai:
            alert.informativeText = "在 platform.openai.com → API keys 创建后粘贴到这里。只保存在本机钥匙串里。"
            field.placeholderString = "sk-…"
        default:
            alert.informativeText = "在 platform.claude.com → API Keys 创建后粘贴到这里。只保存在本机钥匙串里。"
            field.placeholderString = "sk-ant-…"
        }
        alert.accessoryView = field
        alert.addButton(withTitle: "保存")
        alert.addButton(withTitle: "取消")
        alert.window.initialFirstResponder = field
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let key = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { return }
        if Keychain.saveAPIKey(key, for: provider) {
            lastError = nil
            statusItem.button?.title = "译"
        } else {
            fail("API Key 没能写入钥匙串")
        }
    }

    /// Address, model name and key of any OpenAI-compatible service. Saving it also switches to it.
    @objc private func promptForCustomModel() {
        let alert = NSAlert()
        alert.messageText = "其他模型（OpenAI 兼容接口）"
        alert.informativeText = """
            Gemini、DeepSeek、通义千问、Kimi、OpenRouter 和本机的 Ollama 等都提供这种接口，地址见各家文档。\
            建议选和 Claude Opus 5.5、GPT-6.2 同一档的模型，小模型翻出来不够地道。Key 只保存在本机钥匙串里。
            """
        let saved = CustomModel.saved
        let hasKey = Keychain.loadAPIKey(for: .custom) != nil
        let view = NSView(frame: NSRect(x: 0, y: 0, width: 400, height: 92))
        func row(_ label: String, _ field: NSTextField, y: CGFloat, placeholder: String, value: String) {
            let text = NSTextField(labelWithString: label)
            text.frame = NSRect(x: 0, y: y + 3, width: 70, height: 18)
            text.alignment = .right
            field.frame = NSRect(x: 76, y: y, width: 324, height: 24)
            field.placeholderString = placeholder
            field.stringValue = value
            view.addSubview(text)
            view.addSubview(field)
        }
        let urlField = NSTextField(), modelField = NSTextField(), keyField = NSSecureTextField()
        row("接口地址", urlField, y: 68, placeholder: "https://api.deepseek.com", value: saved?.baseURL ?? "")
        row("模型名", modelField, y: 34, placeholder: "deepseek-chat", value: saved?.model ?? "")
        row("API Key", keyField, y: 0, placeholder: hasKey ? "已保存，留空不改" : "本机模型可以留空", value: "")
        urlField.nextKeyView = modelField
        modelField.nextKeyView = keyField
        keyField.nextKeyView = urlField
        alert.accessoryView = view
        alert.addButton(withTitle: "保存并使用")
        alert.addButton(withTitle: "取消")
        alert.window.initialFirstResponder = urlField
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        let custom = CustomModel(baseURL: urlField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines),
                                 model: modelField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines))
        guard Endpoint.chatCompletionsURL(custom.baseURL) != nil else {
            fail("接口地址要以 https:// 或 http:// 开头")
            return
        }
        guard !custom.model.isEmpty else {
            fail("没有填模型名")
            return
        }
        let key = keyField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if !key.isEmpty, !Keychain.saveAPIKey(key, for: .custom) {
            fail("API Key 没能写入钥匙串")
            return
        }
        custom.save()
        UserDefaults.standard.set(Model.custom.rawValue, forKey: "model")
        lastError = nil
        statusItem.button?.title = "译"
    }

    @objc private func openAccessibilitySettings() {
        TextBridge.requestAccessibility()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func quit() { NSApp.terminate(nil) }

    /// A menu-bar-only app still needs an Edit menu, or ⌘V does nothing in the API key field.
    private func installEditMenu() {
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        let editItem = NSMenuItem(title: "Edit", action: nil, keyEquivalent: "")
        editItem.submenu = edit
        let main = NSMenu()
        main.addItem(NSMenuItem()) // application menu slot
        main.addItem(editItem)
        NSApp.mainMenu = main
    }
}

// `--translate <language> [tone] [chat style] <text>` runs one translation and prints it, and
// `--reply <language> [tone] [chat style] <message>` drafts a reply to a message; both print the model and the time taken
// on stderr and are used to check the API path. The language is a code (de, fr, …) or other:<name> for any other one.
// They use the model picked in the menu and its saved key. Settings put before the command apply to this run only and
// are not saved, e.g. `-model gpt-6.2-sol --translate fr chat 文本`; ONEKEYTRANSLATE_API_KEY, when set, is used instead
// of the saved key. Example: --reply de chat franconian 周六一起烧烤吗？
let arguments = CommandLine.arguments
if let command = arguments.firstIndex(where: { $0 == "--translate" || $0 == "--reply" }), arguments.count >= command + 3 {
    let replying = arguments[command] == "--reply"
    guard let language = TargetLanguage(rawValue: arguments[command + 1]) else {
        let codes = TargetLanguage.allCases.map(\.rawValue).joined(separator: " ")
        FileHandle.standardError.write(Data(
            "unknown language \(arguments[command + 1]); use one of: \(codes), or other:<name> for any other language\n".utf8))
        exit(2)
    }
    let model = Model(rawValue: UserDefaults.standard.string(forKey: "model") ?? "") ?? .opus
    let key = ProcessInfo.processInfo.environment["ONEKEYTRANSLATE_API_KEY"] ?? Keychain.loadAPIKey(for: model.provider)
    let endpoint: Endpoint?
    switch model.provider {
    case .anthropic, .openai:
        endpoint = key.flatMap { Endpoint.builtIn(model, apiKey: $0) }
    case .custom:
        endpoint = CustomModel.saved.flatMap { Endpoint.custom($0, apiKey: key ?? "") }
    }
    guard let endpoint else {
        let missing = model.provider == .custom
            ? "the other model isn't set up yet (customBaseURL and customModel)"
            : "no \(model.provider.name) API key saved yet"
        FileHandle.standardError.write(Data("\(missing)\n".utf8))
        exit(2)
    }
    var rest = Array(arguments[(command + 2)...])
    var tone = Tone.natural
    var germanStyle = GermanChatStyle.everyday
    var englishStyle = EnglishChatStyle.american
    if rest.count > 1, let picked = Tone(rawValue: rest[0]) { tone = picked; rest.removeFirst() }
    if rest.count > 1, let picked = GermanChatStyle(rawValue: rest[0]) { germanStyle = picked; rest.removeFirst() }
    else if rest.count > 1, let picked = EnglishChatStyle(rawValue: rest[0]) { englishStyle = picked; rest.removeFirst() }
    let text = rest.joined(separator: " ")
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        let started = Date()
        do {
            if replying {
                let draft = try await Translator.draftReply(
                    to: text, in: language, tone: tone,
                    germanStyle: germanStyle, englishStyle: englishStyle,
                    endpoint: endpoint
                )
                print("对方说：\(draft.messageChinese)\n回复：\(draft.reply)\n意思：\(draft.replyChinese)")
            } else {
                print(try await Translator.translate(
                    text, to: language, tone: tone,
                    germanStyle: germanStyle, englishStyle: englishStyle,
                    endpoint: endpoint
                ))
            }
            fflush(stdout)
            FileHandle.standardError.write(Data(String(format: "(%@, %.1fs)\n", endpoint.model, Date().timeIntervalSince(started)).utf8))
        } catch {
            FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
        }
        done.signal()
    }
    done.wait()
    exit(0)
}

// `--book-selftest <folder>` records sample sentences over three days into a sentence book in that folder (not
// the real one), writes its PDFs into the same folder and prints what happened; used to check recording and layout.
if arguments.count >= 3, arguments[1] == "--book-selftest" {
    let folder = URL(fileURLWithPath: arguments[2], isDirectory: true)
    let day: TimeInterval = 86_400
    var samples: [(String, String, TargetLanguage, TimeInterval)] = [
        ("今天累死了，先睡了[捂脸]", "Bin heute echt fertig, hau mich jetzt hin 😅", .german, -2 * day),
        ("Bin heute echt fertig", "Bin heute total fertig", .german, -2 * day),   // already German: skipped
        ("周六一起烧烤吗？\n带上\"你女朋友\"", "Grillen am Samstag?\nBring deine Freundin mit <3", .german, -day),
        ("今天累死了，先睡了[捂脸]", "Bin heute so durch, ich geh pennen 😴", .german, 0), // same again: only this one shows
        ("没事，慢慢来", "no worries, take your time", .english, 0),
        // Everyday ones for the top of the sample page (the screenshot in the README).
        ("下班后要不要去喝一杯？我知道一家很不错的酒吧", "Bock auf n Feierabendbier? Kenn ne richtig gute Bar 🍺", .german, -300),
        ("不好意思我晚到十分钟，火车又晚点了", "Sorry, bin zehn Minuten später da, die Bahn hat mal wieder Verspätung 🙄", .german, -600),
        ("我刚跟一个朋友喝了杯咖啡，她问了我一个问题，我得想想", "War grad mit ner Freundin auf nen Kaffee, sie hat mir ne Frage gestellt – muss da erst mal drüber nachdenken", .german, -900),
        ("周末天气好的话我们去湖边烧烤吧", "Wenn das Wetter am Wochenende passt, lass am See grillen 🔥", .german, -1200),
    ]
    for n in 1...28 { // enough to fill a few pages and check that no sentence is cut at a page break
        let long = n % 4 == 0
        samples.append((
            long ? "第\(n)句：这周末我们去爬山，早上九点在火车站集合，晚上回来顺便去超市买点东西，你要一起来吗？" : "第\(n)句：明天见！",
            long ? "Satz \(n): Am Wochenende gehen wir wandern, Treffpunkt 9 Uhr am Bahnhof, und auf dem Rückweg noch kurz einkaufen – kommst du mit?" : "Satz \(n): Bis morgen!",
            .german, -day + Double(n) * 60
        ))
    }
    do {
        var kept = 0, skipped = 0
        for (source, result, language, offset) in samples {
            let added = try SentenceBook.record(source: source, result: result, language: language, tone: "chat/test",
                                                time: Date(timeIntervalSinceNow: offset), in: folder)
            if added { kept += 1 } else { skipped += 1 }
        }
        print("kept \(kept), skipped \(skipped), stored \(SentenceBook.entries(in: folder).count)")
        for (code, _) in SentenceBook.languages(in: folder) { print("\(code): \(SentenceBook.latest(code, in: folder).count) after merging repeats") }
        for url in try SentenceBook.refreshPDFs(from: folder, to: folder) { print("wrote", url.path) }
    } catch {
        FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
        exit(1)
    }
    exit(0)
}

// `--menu-dump` prints the menu as indented text (✓ marks the picked options) and quits; settings can be tried out
// without saving them by adding them as arguments, e.g. --menu-dump -shortcutELanguage fr -frTone chat -model gpt-6.2-sol.
if arguments.count >= 2, arguments[1] == "--menu-dump" {
    MainActor.assumeIsolated {
        let menu = NSMenu()
        AppDelegate().menuNeedsUpdate(menu)
        func dump(_ menu: NSMenu, depth: Int) {
            let indent = String(repeating: "    ", count: depth)
            for item in menu.items {
                if item.isSeparatorItem { print(indent + "——"); continue }
                print(indent + (item.state == .on ? "✓ " : "") + item.title)
                if let submenu = item.submenu { dump(submenu, depth: depth + 1) }
            }
        }
        dump(menu, depth: 0)
    }
    exit(0)
}

// `--login-item` prints whether macOS opens the app at login (enabled, requiresApproval, notRegistered).
if arguments.count >= 2, arguments[1] == "--login-item" {
    print(LoginItem.statusName)
    exit(0)
}

// `--panel-demo <png path>` builds the reply window with sample text, saves a picture of it and quits;
// used to check the layout without waiting for the API.
if arguments.count >= 3, arguments[1] == "--panel-demo" {
    MainActor.assumeIsolated {
        NSApplication.shared.setActivationPolicy(.accessory)
        ReplyPanel.shared.show(ReplyDraft(
            messageChinese: "兄弟，周六晚上来我家烧烤吗？带上你女朋友（digga = 兄弟/哥们）",
            reply: "Digga safe, bin dabei! Soll ich was mitbringen? 🔥",
            replyChinese: "兄弟稳了，我去！要我带点什么吗？"
        ))
        ReplyPanel.shared.saveSnapshot(to: URL(fileURLWithPath: arguments[2]))
        ReplyPanel.shared.close()
    }
    exit(0)
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    app.run()
}
