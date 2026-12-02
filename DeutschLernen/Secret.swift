import Foundation
import Security

enum Secret {
    static func load(_ key: String) -> String {
        if let saved = read(key) { return saved }

        // Migrate older values only after Keychain confirms the write.
        let old = UserDefaults.standard.string(forKey: key) ?? ""
        if !old.isEmpty, save(old, key) {
            UserDefaults.standard.removeObject(forKey: key)
        }
        return old
    }

    @discardableResult
    static func save(_ value: String, _ key: String) -> Bool {
        let data = Data(value.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecAttrService as String: "DeutschLernen"
        ]

        // Update in place so a failed replacement cannot delete the old secret.
        let attributes: [String: Any] = [kSecValueData as String: data]
        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if updateStatus == errSecSuccess { return true }
        guard updateStatus == errSecItemNotFound else { return false }

        var add = query
        add[kSecValueData as String] = data
        return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
    }

    private static func read(_ key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecAttrService as String: "DeutschLernen",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data,
              let text = String(data: data, encoding: .utf8) else { return nil }
        return text
    }
}
