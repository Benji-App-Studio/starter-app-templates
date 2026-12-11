import Foundation
import Security

/// The four-digit code for private journals, kept in the Keychain on this device only.
enum PasscodeStore {
    private static let service = "\(Bundle.main.bundleIdentifier ?? "quire").private-journals"
    private static let account = "passcode"

    static var isSet: Bool { read() != nil }

    static func matches(_ code: String) -> Bool {
        read() == code
    }

    /// False when the Keychain refused the code, so the caller can say so instead of locking
    /// journals behind a code that was never stored.
    @discardableResult
    static func save(_ code: String) -> Bool {
        clear()
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            kSecValueData as String: Data(code.utf8),
        ]
        return SecItemAdd(query as CFDictionary, nil) == errSecSuccess
    }

    static func clear() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        SecItemDelete(query as CFDictionary)
    }

    private static func read() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess, let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
