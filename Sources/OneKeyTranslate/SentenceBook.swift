import Foundation

/// The user's own sentences next to how they came out in another language, so they can review what they
/// actually wanted to say. Off until turned on in the menu. The record stays on this Mac, one JSON object per line
/// in ~/Library/Application Support/OneKeyTranslate/sentence-book.jsonl; after each new sentence a PDF per language
/// is rewritten into the iCloud Drive folder 译句子本, so it can be read on the phone or printed.
enum SentenceBook {
    struct Entry: Codable {
        let time: Date
        let language: String // TargetLanguage code, such as "de" or "fr"
        let tone: String     // e.g. "chat/youth", "natural"
        let source: String
        let result: String
    }

    /// Code and name of every language a sentence can be kept for (translating into Chinese is never kept): the
    /// built-in ones, then each typed-in language that has sentences in `folder`.
    static func languages(in folder: URL = defaultFolder) -> [(String, String)] {
        var languages = TargetLanguage.allCases.filter { !$0.isChinese }
        for entry in entries(in: folder) {
            if let language = TargetLanguage(rawValue: entry.language), !language.isChinese, !languages.contains(language) {
                languages.append(language)
            }
        }
        return languages.map { ($0.rawValue, $0.name) }
    }

    private static let enabledKey = "sentenceBookEnabled"
    private static let fileName = "sentence-book.jsonl"

    static var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: enabledKey) }
        set { UserDefaults.standard.set(newValue, forKey: enabledKey) }
    }

    static var defaultFolder: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/OneKeyTranslate", isDirectory: true)
    }

    /// iCloud Drive's 译句子本 folder, or the local folder when iCloud Drive isn't set up on this Mac.
    static var defaultPDFFolder: URL {
        let iCloud = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs", isDirectory: true)
        guard FileManager.default.fileExists(atPath: iCloud.path) else { return defaultFolder }
        return iCloud.appendingPathComponent("译句子本", isDirectory: true)
    }

    static func file(in folder: URL = defaultFolder) -> URL {
        folder.appendingPathComponent(fileName)
    }

    static func pdf(_ language: String, in folder: URL = defaultPDFFolder) -> URL {
        let name = TargetLanguage(rawValue: language)?.name ?? language
        // A typed-in name ends up in the file name, so keep path separators out of it.
        let safe = name.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: "-")
        return folder.appendingPathComponent("译句子本-\(safe).pdf")
    }

    static func code(_ language: TargetLanguage) -> String {
        language.rawValue
    }

    /// Keeps a translation that started from Chinese. Running it again on text that is already translated
    /// (pressing the hotkey twice) would only add noise, so that is skipped, and so is translating into Chinese.
    /// Returns whether it was kept.
    @discardableResult
    static func record(source: String, result: String, language: TargetLanguage, tone: String,
                       time: Date = Date(), in folder: URL = defaultFolder) throws -> Bool {
        let source = source.trimmingCharacters(in: .whitespacesAndNewlines)
        let result = result.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !language.isChinese, containsChinese(source), !result.isEmpty, result != source else { return false }

        let entry = Entry(time: time, language: code(language), tone: tone, source: source, result: result)
        var line = try encoder.encode(entry)
        line.append(UInt8(ascii: "\n"))

        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = file(in: folder)
        if let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            try handle.seekToEnd()
            try handle.write(contentsOf: line)
        } else {
            try line.write(to: url, options: .atomic)
        }
        return true
    }

    static func entries(in folder: URL = defaultFolder) -> [Entry] {
        guard let data = try? Data(contentsOf: file(in: folder)) else { return [] }
        return data.split(separator: UInt8(ascii: "\n")).compactMap { try? decoder.decode(Entry.self, from: Data($0)) }
    }

    /// One language's sentences, newest first. A sentence translated more than once keeps only its latest version.
    static func latest(_ language: String, in folder: URL = defaultFolder) -> [Entry] {
        var seen = Set<String>()
        return entries(in: folder).enumerated()
            .sorted { ($0.element.time, $0.offset) > ($1.element.time, $1.offset) }
            .map(\.element)
            .filter { $0.language == language && seen.insert($0.source).inserted }
    }

    /// Rewrites the PDF of each given language that has sentences and returns the files written.
    @discardableResult
    static func refreshPDFs(_ codes: [String]? = nil, from folder: URL = defaultFolder,
                            to pdfFolder: URL = defaultPDFFolder) throws -> [URL] {
        var written: [URL] = []
        for (code, name) in languages(in: folder) where codes?.contains(code) ?? true {
            let entries = latest(code, in: folder)
            guard !entries.isEmpty else { continue }
            try FileManager.default.createDirectory(at: pdfFolder, withIntermediateDirectories: true)
            // Write it elsewhere on the same disk and swap it in, so iCloud never uploads a half-written file.
            let target = pdf(code, in: pdfFolder)
            let scratch = try FileManager.default.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                                      appropriateFor: target, create: true)
            defer { try? FileManager.default.removeItem(at: scratch) }
            let temporary = scratch.appendingPathComponent(target.lastPathComponent)
            try SentenceBookPDF.write(entries, languageName: name, to: temporary)
            if FileManager.default.fileExists(atPath: target.path) {
                _ = try FileManager.default.replaceItemAt(target, withItemAt: temporary)
            } else {
                try FileManager.default.moveItem(at: temporary, to: target)
            }
            written.append(target)
        }
        return written
    }

    /// Deletes the record and the PDFs made from it.
    static func clear(in folder: URL = defaultFolder, pdfFolder: URL = defaultPDFFolder) throws {
        let urls = [file(in: folder)] + languages(in: folder).map { pdf($0.0, in: pdfFolder) }
        for url in urls where FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
    }

    // MARK: - Helpers

    private static func containsChinese(_ text: String) -> Bool {
        text.unicodeScalars.contains { $0.properties.isIdeographic }
    }

    private static var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    private static var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
