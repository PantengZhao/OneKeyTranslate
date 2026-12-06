import Foundation

/// Where requests go: Claude's own Messages API, OpenAI, or any other service with an OpenAI-compatible
/// chat completions endpoint (Gemini, DeepSeek, OpenRouter, a local Ollama and so on).
enum Provider: String {
    case anthropic, openai, custom

    var name: String {
        switch self {
        case .anthropic: return "Claude"
        case .openai: return "OpenAI"
        case .custom: return "其他模型"
        }
    }
}

/// The model picked in the menu. Claude Opus 5.5 and the two GPT-6.2 models were tested; Haiku is cheaper but
/// its chat messages sound noticeably less native. Any other model goes through `custom`.
enum Model: String, MenuChoice {
    case opus = "claude-opus-5-5"
    case haiku = "claude-haiku-5-5"
    case astra = "gpt-6.2-astra"
    case sol = "gpt-6.2-sol"
    case custom

    var provider: Provider {
        switch self {
        case .opus, .haiku: return .anthropic
        case .astra, .sol: return .openai
        case .custom: return .custom
        }
    }

    var menuTitle: String {
        switch self {
        case .opus: return "Claude Opus 5.5（推荐）"
        case .haiku: return "Claude Haiku 5.5（便宜，但不够地道，不推荐）"
        case .astra: return "GPT-6.2 Astra（推荐）"
        case .sol: return "GPT-6.2 Sol（推荐，更便宜）"
        case .custom: return "其他模型（OpenAI 兼容接口）"
        }
    }

    var shortTitle: String {
        switch self {
        case .opus: return "Claude Opus 5.5"
        case .haiku: return "Claude Haiku 5.5"
        case .astra: return "GPT-6.2 Astra"
        case .sol: return "GPT-6.2 Sol"
        case .custom: return CustomModel.saved?.model ?? "其他模型（未设置）"
        }
    }
}

/// The model set up under 其他模型: a service's OpenAI-compatible address and a model name. Its key, which may be
/// empty for a local model, is in the keychain like the others.
struct CustomModel {
    static let baseURLKey = "customBaseURL"
    static let modelKey = "customModel"

    var baseURL: String
    var model: String

    static var saved: CustomModel? {
        let defaults = UserDefaults.standard
        let baseURL = defaults.string(forKey: baseURLKey)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let model = defaults.string(forKey: modelKey)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !baseURL.isEmpty, !model.isEmpty else { return nil }
        return CustomModel(baseURL: baseURL, model: model)
    }

    func save() {
        UserDefaults.standard.set(baseURL, forKey: Self.baseURLKey)
        UserDefaults.standard.set(model, forKey: Self.modelKey)
    }
}

/// One model at one service, with the key to call it with.
struct Endpoint {
    let provider: Provider
    let model: String
    let url: URL
    let apiKey: String

    /// Claude or OpenAI, at their own addresses.
    static func builtIn(_ model: Model, apiKey: String) -> Endpoint? {
        switch model.provider {
        case .anthropic:
            return Endpoint(provider: .anthropic, model: model.rawValue,
                            url: URL(string: "https://api.anthropic.com/v1/messages")!, apiKey: apiKey)
        case .openai:
            return Endpoint(provider: .openai, model: model.rawValue,
                            url: URL(string: "https://api.openai.com/v1/chat/completions")!, apiKey: apiKey)
        case .custom:
            return nil
        }
    }

    /// Any OpenAI-compatible service; nil when the address isn't a usable http(s) URL.
    static func custom(_ custom: CustomModel, apiKey: String) -> Endpoint? {
        guard let url = chatCompletionsURL(custom.baseURL) else { return nil }
        return Endpoint(provider: .custom, model: custom.model, url: url, apiKey: apiKey)
    }

    /// Services document their base URL (https://api.deepseek.com, https://openrouter.ai/api/v1,
    /// http://localhost:11434/v1/); requests go to its /chat/completions. A full …/chat/completions URL works too.
    static func chatCompletionsURL(_ base: String) -> URL? {
        var text = base.trimmingCharacters(in: .whitespacesAndNewlines)
        while text.hasSuffix("/") { text.removeLast() }
        if !text.hasSuffix("/chat/completions") { text += "/chat/completions" }
        guard let url = URL(string: text), let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http", url.host?.isEmpty == false
        else { return nil }
        return url
    }
}
