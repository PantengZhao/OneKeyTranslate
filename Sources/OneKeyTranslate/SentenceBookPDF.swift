import AppKit

/// Lays out one language's sentence book as an A4 PDF: newest day first, each sentence with the Chinese small
/// and grey above the translation. A sentence is never split across pages, so a printed sheet works for
/// covering the translation and saying it from the Chinese.
enum SentenceBookPDF {
    private struct Block {
        let text: NSAttributedString
        let gap: CGFloat          // space above it, dropped at the top of a page
        let keepWithNext: Bool    // a day heading stays on the page of its first sentence
    }

    private static let page = CGRect(x: 0, y: 0, width: 595.28, height: 841.89) // A4
    private static let margin: CGFloat = 52
    private static let footerSpace: CGFloat = 28

    // Fixed colours: the dynamic system ones would come out white when the Mac is in dark mode.
    private static let ink = NSColor(white: 0.08, alpha: 1)
    private static let grey = NSColor(white: 0.42, alpha: 1)

    /// `entries` newest first.
    static func write(_ entries: [SentenceBook.Entry], languageName: String, to url: URL) throws {
        let blocks = layout(entries, languageName: languageName)
        let width = page.width - margin * 2
        let top = margin, bottom = page.height - margin - footerSpace

        var mediaBox = page
        let info = [kCGPDFContextTitle: "译 · \(languageName)句子本", kCGPDFContextCreator: "一键译"] as CFDictionary
        guard let context = CGContext(url as CFURL, mediaBox: &mediaBox, info) else {
            throw TranslatorError(message: "没能创建 PDF 文件")
        }
        let previous = NSGraphicsContext.current
        defer { NSGraphicsContext.current = previous }

        var pageNumber = 0
        var y = top
        func startPage() {
            if pageNumber > 0 { finishPage() }
            pageNumber += 1
            context.beginPDFPage(nil)
            context.saveGState()
            // Flip to top-left origin so text is laid out downwards like on paper.
            context.translateBy(x: 0, y: page.height)
            context.scaleBy(x: 1, y: -1)
            NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: true)
            y = top
        }
        func finishPage() {
            let number = NSAttributedString(string: "\(pageNumber)", attributes: [
                .font: NSFont.systemFont(ofSize: 9), .foregroundColor: grey, .paragraphStyle: centered,
            ])
            number.draw(in: CGRect(x: margin, y: page.height - margin - 12, width: width, height: 14))
            context.restoreGState()
            context.endPDFPage()
        }

        startPage()
        for (index, block) in blocks.enumerated() {
            let height = measure(block.text, width: width)
            var needed = block.gap + height
            if block.keepWithNext, index + 1 < blocks.count {
                needed += blocks[index + 1].gap + measure(blocks[index + 1].text, width: width)
            }
            if y > top, y + needed > bottom { startPage() }
            if y > top { y += block.gap }
            block.text.draw(with: CGRect(x: margin, y: y, width: width, height: height),
                            options: [.usesLineFragmentOrigin, .usesFontLeading])
            y += height
        }
        finishPage()
        context.closePDF()
    }

    private static func layout(_ entries: [SentenceBook.Entry], languageName: String) -> [Block] {
        let updated = DateFormatter()
        updated.locale = Locale(identifier: "zh_CN")
        updated.dateFormat = "yyyy年M月d日 HH:mm"
        let dayFormat = DateFormatter()
        dayFormat.locale = Locale(identifier: "zh_CN")
        dayFormat.dateFormat = "M月d日 EEE"

        let header = NSMutableAttributedString()
        header.append(text("译 · \(languageName)句子本\n", size: 21, weight: .semibold, color: ink, after: 4))
        header.append(text("共 \(entries.count) 句 · 更新于 \(updated.string(from: Date()))\n", size: 9.5, color: grey, after: 2))
        header.append(text("中文在上，\(languageName)在下。遮住\(languageName)，看着中文先自己说一遍。", size: 9.5, color: grey))
        var blocks = [Block(text: header, gap: 0, keepWithNext: false)]

        let calendar = Calendar.current
        var currentDay: Date?
        for entry in entries {
            let day = calendar.startOfDay(for: entry.time)
            if day != currentDay {
                currentDay = day
                blocks.append(Block(text: text("—— \(dayFormat.string(from: day)) ——", size: 11, weight: .semibold, color: grey),
                                    gap: 24, keepWithNext: true))
            }
            let sentence = NSMutableAttributedString()
            sentence.append(text(entry.source + "\n", size: 11, color: grey, after: 3))
            sentence.append(text(entry.result, size: 15, color: ink))
            blocks.append(Block(text: sentence, gap: 14, keepWithNext: false))
        }
        return blocks
    }

    private static func text(_ string: String, size: CGFloat, weight: NSFont.Weight = .regular,
                             color: NSColor, after spacing: CGFloat = 0) -> NSAttributedString {
        let style = NSMutableParagraphStyle()
        style.paragraphSpacing = spacing
        style.lineSpacing = size >= 15 ? 2 : 1
        return NSAttributedString(string: string, attributes: [
            .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color, .paragraphStyle: style,
        ])
    }

    private static var centered: NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        return style
    }

    private static func measure(_ text: NSAttributedString, width: CGFloat) -> CGFloat {
        ceil(text.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                               options: [.usesLineFragmentOrigin, .usesFontLeading]).height)
    }
}
