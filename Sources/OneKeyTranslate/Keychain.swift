import Foundation
import Security

/// API keys, one per service, in the login keychain under the service name com.panteng.onekeytranslate.
enum Keychain {
    private static let service = "com.panteng.onekeytranslate"

    private static func account(_ provider: Provider) -> String {
        switch provider {
        case .anthropic: return "anthropic-api-key"
        case .openai: return "openai-api-key"
        case .custom: return "custom-api-key"
        }
    }

    static func loadAPIKey(for provider: Provider = .anthropic) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account(provider),
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data,
              let key = String(data: data, encoding: .utf8), !key.isEmpty
        else { return nil }
        return key
    }

    /// Saves the key, replacing an earlier one; an empty key just removes it.
    @discardableResult
    static func saveAPIKey(_ key: String, for provider: Provider = .anthropic) -> Bool {
        let base: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account(provider),
        ]
        SecItemDelete(base as CFDictionary)
        guard !key.isEmpty else { return true }
        var add = base
        add[kSecValueData as String] = Data(key.utf8)
        return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
    }
}
