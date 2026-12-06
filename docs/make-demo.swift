// Draws docs/demo.gif, the animated walkthrough at the top of the README:
//   swift docs/make-demo.swift docs/demo.gif [folder for PNG stills]
// It is an illustration drawn frame by frame, not a screen recording. Every translation, reply and gloss in it
// is the real output of the app (OneKeyTranslate 1.1.0 with Claude Opus 5.5, 6 Dec 2026), copied in unchanged.
import AppKit
import ImageIO
import UniformTypeIdentifiers

// MARK: - What happens in the animation

let friendGreeting = "Na, wie war dein Tag? 😄"
let chineseInvite = "下班后要不要去喝一杯？我知道一家很不错的酒吧"
let germanInvite = "Bock, nach Feierabend noch was trinken zu gehen? Kenn ne richtig gute Bar 🍻"   // de, 朋友聊天·日常

let friendQuestion = "Hast du Samstag Zeit? Wir grillen bei mir 🔥"
let replyDraft = Panel(                                                                          // reply, de, 朋友聊天·日常
    message: "你周六有空吗？我们在我家烧烤🔥",
    reply: "Klingt mega! Muss kurz checken, ob ich Samstag kann, sag dir gleich Bescheid 🔥 Soll ich was mitbringen?",
    meaning: "听起来超棒！我先看看周六有没有空，马上告诉你🔥 要我带点什么吗？"
)

let chineseLate = "明天的会我可能晚到十分钟，不好意思"
let otherLanguages = [
    Row(label: "法语", text: "je vais sûrement arriver avec 10 min de retard à la réunion demain, dsl 🙏"),  // fr, 朋友聊天
    Row(label: "日语", text: "明日の会議、10分ほど遅れるかもしれません。すみません。"),                        // ja, 自然
    Row(label: "西班牙语", text: "Es posible que llegue unos diez minutos tarde a la reunión de mañana, lo siento."), // es, 自然
    Row(label: "韩语", text: "내일 회의 나 10분 정도 늦을 수도 있어 미안 ㅠㅠ"),                                 // ko, 朋友聊天
]
let menuLanguages = ["英语", "德语", "法语", "西班牙语", "日语", "韩语", "简体中文", "……"]

// MARK: - State of one frame

struct Bubble { var text: String; var mine: Bool; var selected = false }
struct Panel { let message: String; let reply: String; let meaning: String }
struct Row { let label: String; let text: String }
struct LanguageMenu { var checked: String; var highlighted: String? }

struct Frame {
    var bubbles: [Bubble] = []
    var input = ""
    var caret = false
    var flash = false               // the input field just got the translation
    var busy = false                // the menu bar shows 译… while waiting for Claude
    var keys: [String]? = nil
    var pressed = false
    var panel: Panel? = nil
    var panelScale: CGFloat = 1
    var menu: LanguageMenu? = nil
    var rows: [Row]? = nil
    var caption = ""
    var subcaption = ""
}

// MARK: - Drawing

let W: CGFloat = 900, H: CGFloat = 560
let scale: CGFloat = 2 // drawn at 2x so the text stays sharp on Retina screens
let window = CGRect(x: 70, y: 46, width: 760, height: 408)
let accent = NSColor(srgbRed: 0.20, green: 0.47, blue: 0.96, alpha: 1)
let ink = NSColor(white: 0.11, alpha: 1)
let grey = NSColor(white: 0.43, alpha: 1)

func text(_ string: String, _ size: CGFloat, _ weight: NSFont.Weight = .regular, _ color: NSColor = ink,
          align: NSTextAlignment = .left) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    style.alignment = align
    style.lineSpacing = 2
    return NSAttributedString(string: string, attributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color, .paragraphStyle: style,
    ])
}

func size(_ string: NSAttributedString, width: CGFloat) -> CGSize {
    let rect = string.boundingRect(with: CGSize(width: width, height: 10_000), options: [.usesLineFragmentOrigin, .usesFontLeading])
    return CGSize(width: ceil(rect.width), height: ceil(rect.height))
}

func draw(_ string: NSAttributedString, at point: CGPoint, width: CGFloat) {
    string.draw(with: CGRect(origin: point, size: CGSize(width: width, height: 10_000)), options: [.usesLineFragmentOrigin, .usesFontLeading])
}

func box(_ rect: CGRect, radius: CGFloat, fill: NSColor, stroke: NSColor? = nil, shadow: CGFloat = 0) {
    let path = NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
    if shadow > 0 {
        NSGraphicsContext.saveGraphicsState()
        let s = NSShadow()
        // Shadows are measured in pixels, not in the scaled drawing units.
        s.shadowBlurRadius = shadow * scale
        s.shadowOffset = NSSize(width: 0, height: -shadow * scale / 3)
        s.shadowColor = NSColor(white: 0, alpha: 0.22)
        s.set()
        fill.setFill()
        path.fill()
        NSGraphicsContext.restoreGraphicsState()
    }
    fill.setFill()
    path.fill()
    if let stroke {
        stroke.setStroke()
        path.lineWidth = 1
        path.stroke()
    }
}

func render(_ f: Frame) -> CGImage {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W * scale), pixelsHigh: Int(H * scale), bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    let base = NSGraphicsContext(bitmapImageRep: rep)!
    let cg = base.cgContext
    cg.translateBy(x: 0, y: H * scale)
    cg.scaleBy(x: scale, y: -scale)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: true)
    defer { NSGraphicsContext.restoreGraphicsState() }

    // Backdrop and menu bar.
    NSGradient(starting: NSColor(srgbRed: 0.99, green: 0.95, blue: 0.94, alpha: 1),
               ending: NSColor(srgbRed: 0.94, green: 0.89, blue: 0.88, alpha: 1))!.draw(in: CGRect(x: 0, y: 0, width: W, height: H), angle: 90)
    NSColor(white: 1, alpha: 0.78).setFill()
    CGRect(x: 0, y: 0, width: W, height: 26).fill()
    let statusX = W - 150
    if f.menu != nil { box(CGRect(x: statusX - 7, y: 3, width: 34, height: 20), radius: 5, fill: NSColor(white: 0, alpha: 0.12)) }
    draw(text(f.busy ? "译…" : "译", 14, .medium), at: CGPoint(x: statusX, y: 4), width: 40)
    draw(text("周六 18:30", 13, .medium), at: CGPoint(x: W - 92, y: 5), width: 90)

    // Chat window.
    box(window, radius: 12, fill: .white, shadow: 24)
    NSColor(white: 0.965, alpha: 1).setFill()
    NSBezierPath(roundedRect: CGRect(x: window.minX, y: window.minY, width: window.width, height: 38), xRadius: 12, yRadius: 12).fill()
    CGRect(x: window.minX, y: window.minY + 26, width: window.width, height: 12).fill()
    NSColor(white: 0.88, alpha: 1).setFill()
    CGRect(x: window.minX, y: window.minY + 38, width: window.width, height: 1).fill()
    for (i, hex) in [(0, (1.0, 0.37, 0.34)), (1, (1.0, 0.74, 0.18)), (2, (0.16, 0.78, 0.25))] {
        NSColor(srgbRed: hex.0, green: hex.1, blue: hex.2, alpha: 1).setFill()
        NSBezierPath(ovalIn: CGRect(x: window.minX + 16 + CGFloat(i) * 20, y: window.minY + 13, width: 12, height: 12)).fill()
    }
    draw(text("Lena", 13, .semibold, align: .center), at: CGPoint(x: window.minX, y: window.minY + 11), width: window.width)

    // Messages.
    var y = window.minY + 56
    for bubble in f.bubbles {
        let label = text(bubble.text, 15, .regular, bubble.mine && !bubble.selected ? .white : ink)
        let s = size(label, width: 420)
        let rect = CGRect(x: bubble.mine ? window.maxX - 22 - s.width - 28 : window.minX + 22, y: y, width: s.width + 28, height: s.height + 18)
        box(rect, radius: 16, fill: bubble.mine ? accent : NSColor(white: 0.925, alpha: 1))
        if bubble.selected {
            NSColor(srgbRed: 0.70, green: 0.84, blue: 1, alpha: 1).setFill()
            CGRect(x: rect.minX + 12, y: rect.minY + 7, width: s.width + 4, height: s.height + 4).fill()
        }
        draw(label, at: CGPoint(x: rect.minX + 14, y: rect.minY + 9), width: 420)
        y = rect.maxY + 12
    }

    // Input field, growing upwards for a second line.
    var shown = text(f.input, 15)
    if f.caret {
        let withCaret = NSMutableAttributedString(attributedString: shown)
        withCaret.append(text("|", 15, .light, accent))
        shown = withCaret
    }
    if f.input.isEmpty && !f.caret { shown = text("输入消息…", 15, .regular, NSColor(white: 0.65, alpha: 1)) }
    let inputSize = size(shown, width: window.width - 68)
    let inputHeight = max(42, inputSize.height + 20)
    let input = CGRect(x: window.minX + 20, y: window.maxY - 18 - inputHeight, width: window.width - 40, height: inputHeight)
    box(input, radius: 10, fill: f.flash ? NSColor(srgbRed: 1, green: 0.96, blue: 0.82, alpha: 1) : .white,
        stroke: f.flash ? NSColor(srgbRed: 0.95, green: 0.78, blue: 0.3, alpha: 1) : NSColor(white: 0.82, alpha: 1))
    draw(shown, at: CGPoint(x: input.minX + 14, y: input.minY + 10), width: input.width - 28)

    // Shortcut being pressed.
    if let keys = f.keys {
        let key: CGFloat = f.pressed ? 44 : 48, gap: CGFloat = 10
        let total = CGFloat(keys.count) * 48 + CGFloat(keys.count - 1) * gap
        let pill = CGRect(x: W / 2 - total / 2 - 18, y: 300, width: total + 36, height: 76)
        box(pill, radius: 18, fill: NSColor(white: 0.08, alpha: 0.78))
        for (i, label) in keys.enumerated() {
            let x = pill.minX + 18 + CGFloat(i) * (48 + gap) + (48 - key) / 2
            let rect = CGRect(x: x, y: pill.minY + 14 + (48 - key) / 2 + (f.pressed ? 2 : 0), width: key, height: key)
            box(rect, radius: 9, fill: f.pressed ? NSColor(white: 0.86, alpha: 1) : .white)
            let glyph = text(label, 22, .semibold, ink, align: .center)
            draw(glyph, at: CGPoint(x: rect.minX, y: rect.midY - size(glyph, width: key).height / 2), width: key)
        }
    }

    // Reply window, laid out like the app's own.
    if let panel = f.panel {
        let width: CGFloat = 400 * f.panelScale, inner = width - 36
        let parts: [(NSAttributedString, CGFloat)] = [
            (text("回复已复制 · 点输入框按 ⌘V 粘贴", 12, .medium, NSColor(white: 0.62, alpha: 1)), 12),
            (text("对方说", 12, .semibold, NSColor(white: 0.55, alpha: 1)), 3),
            (text(panel.message, 14, .regular, NSColor(white: 0.74, alpha: 1)), 12),
            (text("回复", 12, .semibold, NSColor(white: 0.55, alpha: 1)), 3),
            (text(panel.reply, 17, .semibold, .white), 5),
            (text(panel.meaning, 14, .regular, NSColor(white: 0.74, alpha: 1)), 12),
        ]
        let height = parts.reduce(18) { $0 + size($1.0, width: inner).height + $1.1 } + 28 + 16
        let rect = CGRect(x: window.maxX - 18 - width, y: window.minY + 50, width: width, height: height)
        box(rect, radius: 14, fill: NSColor(white: 0.19, alpha: 0.97), shadow: 20)
        var py = rect.minY + 16
        for (part, after) in parts {
            draw(part, at: CGPoint(x: rect.minX + 18, y: py), width: inner)
            py += size(part, width: inner).height + after
        }
        draw(text("✕", 13, .medium, NSColor(white: 0.62, alpha: 1)), at: CGPoint(x: rect.maxX - 30, y: rect.minY + 14), width: 20)
        let button = CGRect(x: rect.minX + 18, y: py, width: 92, height: 26)
        box(button, radius: 6, fill: NSColor(white: 0.36, alpha: 1))
        draw(text("再复制一次", 13, .medium, .white, align: .center), at: CGPoint(x: button.minX, y: button.minY + 4), width: button.width)
    }

    // The shortcut's language menu, hanging from 译.
    if let menu = f.menu {
        let rect = CGRect(x: statusX - 60, y: 28, width: 190, height: 34 + CGFloat(menuLanguages.count) * 24 + 8)
        box(rect, radius: 9, fill: NSColor(white: 0.98, alpha: 1), stroke: NSColor(white: 0.85, alpha: 1), shadow: 16)
        draw(text("⌃⌥E 翻成：", 12, .semibold, grey), at: CGPoint(x: rect.minX + 14, y: rect.minY + 10), width: 160)
        for (i, name) in menuLanguages.enumerated() {
            let row = CGRect(x: rect.minX + 6, y: rect.minY + 34 + CGFloat(i) * 24, width: rect.width - 12, height: 22)
            let highlighted = name == menu.highlighted
            if highlighted { box(row, radius: 5, fill: accent) }
            let color: NSColor = highlighted ? .white : ink
            if name == menu.checked { draw(text("✓", 13, .semibold, color), at: CGPoint(x: row.minX + 8, y: row.minY + 2), width: 20) }
            draw(text(name, 14, .regular, color), at: CGPoint(x: row.minX + 28, y: row.minY + 2), width: 150)
        }
    }

    // The same sentence in other languages.
    if let rows = f.rows {
        let width: CGFloat = 620, textWidth = width - 36 - 84
        let heights = rows.map { size(text($0.text, 15), width: textWidth).height }
        let height = 52 + heights.reduce(0) { $0 + $1 + 14 } + 6
        let rect = CGRect(x: W / 2 - width / 2, y: window.minY + 60, width: width, height: height)
        box(rect, radius: 14, fill: .white, stroke: NSColor(white: 0.88, alpha: 1), shadow: 22)
        draw(text("同一句中文，换成别的语言：", 13, .semibold, grey), at: CGPoint(x: rect.minX + 18, y: rect.minY + 16), width: width)
        var ry = rect.minY + 48
        for (row, h) in zip(rows, heights) {
            draw(text(row.label, 13, .semibold, accent), at: CGPoint(x: rect.minX + 18, y: ry + 1), width: 80)
            draw(text(row.text, 15), at: CGPoint(x: rect.minX + 18 + 84, y: ry), width: textWidth)
            ry += h + 14
        }
    }

    // Caption.
    draw(text(f.caption, 21, .semibold, ink, align: .center), at: CGPoint(x: 0, y: 474), width: W)
    draw(text(f.subcaption, 15, .regular, grey, align: .center), at: CGPoint(x: 0, y: 508), width: W)
    draw(text("一键译 · OneKeyTranslate", 11, .medium, NSColor(white: 0.55, alpha: 1)), at: CGPoint(x: 16, y: H - 22), width: 300)

    return rep.cgImage!
}

// MARK: - Timeline

var frames: [(Frame, Double)] = []
func add(_ f: Frame, _ seconds: Double) { frames.append((f, seconds)) }

func type(_ string: String, into f: inout Frame) {
    let characters = Array(string)
    var count = 0
    while count < characters.count {
        count = min(count + 2, characters.count)
        f.input = String(characters.prefix(count))
        add(f, 0.07)
    }
}

func press(_ keys: [String], _ f: inout Frame) {
    f.caret = false
    f.keys = keys
    add(f, 0.25)
    f.pressed = true
    f.busy = true
    add(f, 0.3)
    f.pressed = false
    f.keys = nil
    add(f, 0.75)          // waiting for Claude
    f.busy = false
}

// 1. Translate in place.
var f = Frame(bubbles: [Bubble(text: friendGreeting, mine: false)])
f.caption = "① 在输入框里打中文，按 ⌃⌥D"
f.subcaption = "原地变成德国人真会发的那句话，不用切窗口、不用复制粘贴"
add(f, 1.0)
f.caret = true
type(chineseInvite, into: &f)
add(f, 0.6)
press(["⌃", "⌥", "D"], &f)
f.input = germanInvite
f.flash = true
add(f, 0.35)
f.flash = false
add(f, 1.8)
f.bubbles.append(Bubble(text: germanInvite, mine: true))
f.input = ""
add(f, 1.2)

// 2. Draft a reply to a selected message.
f.bubbles.append(Bubble(text: friendQuestion, mine: false))
f.caption = "② 选中对方的消息，再按快捷键"
f.subcaption = "先用中文告诉你对方说了什么，再给一条地道的回复，已经复制好"
add(f, 1.2)
f.bubbles[f.bubbles.count - 1].selected = true
add(f, 0.8)
press(["⌃", "⌥", "D"], &f)
f.panel = replyDraft
f.panelScale = 0.96
add(f, 0.08)
f.panelScale = 1
add(f, 4.2)
f.panel = nil
f.bubbles[f.bubbles.count - 1].selected = false
add(f, 0.5)

// 3. Other languages.
f.bubbles = [Bubble(text: friendQuestion, mine: false)]
f.caption = "③ 快捷键可以换成法语、日语、西班牙语……共 12 种语言"
f.subcaption = "在菜单里给 ⌃⌥D、⌃⌥E 各选一种；原文用什么语言写都可以"
f.menu = LanguageMenu(checked: "英语", highlighted: nil)
add(f, 1.0)
f.menu?.highlighted = "德语"
add(f, 0.25)
f.menu?.highlighted = "法语"
add(f, 0.6)
f.menu?.checked = "法语"
add(f, 0.5)
f.menu = nil
add(f, 0.4)
f.caret = true
type(chineseLate, into: &f)
add(f, 0.5)
press(["⌃", "⌥", "E"], &f)
f.input = otherLanguages[0].text
f.flash = true
add(f, 0.35)
f.flash = false
add(f, 1.4)
for count in 1...otherLanguages.count {
    f.rows = Array(otherLanguages.prefix(count))
    add(f, count == otherLanguages.count ? 4.0 : 0.55)
}

// MARK: - Output

let arguments = CommandLine.arguments
guard arguments.count >= 2 else {
    FileHandle.standardError.write("usage: swift docs/make-demo.swift <out.gif> [stills folder]\n".data(using: .utf8)!)
    exit(2)
}
let output = URL(fileURLWithPath: arguments[1])
guard let gif = CGImageDestinationCreateWithURL(output as CFURL, UTType.gif.identifier as CFString, frames.count, nil) else {
    fatalError("cannot write \(output.path)")
}
CGImageDestinationSetProperties(gif, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
let stills = arguments.count >= 3 ? URL(fileURLWithPath: arguments[2], isDirectory: true) : nil
if let stills { try FileManager.default.createDirectory(at: stills, withIntermediateDirectories: true) }
for (index, (frame, seconds)) in frames.enumerated() {
    let image = render(frame)
    CGImageDestinationAddImage(gif, image, [kCGImagePropertyGIFDictionary: [
        kCGImagePropertyGIFDelayTime: seconds, kCGImagePropertyGIFUnclampedDelayTime: seconds,
    ]] as CFDictionary)
    if let stills, seconds >= 1 {
        let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!
        try png.write(to: stills.appendingPathComponent(String(format: "frame-%03d.png", index)))
    }
}
guard CGImageDestinationFinalize(gif) else { fatalError("writing the GIF failed") }
let total = frames.reduce(0) { $0 + $1.1 }
print("wrote \(output.path): \(frames.count) frames, \(String(format: "%.1f", total)) s")
