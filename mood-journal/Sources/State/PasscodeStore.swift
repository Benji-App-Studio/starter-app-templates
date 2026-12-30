import Foundation
import Observation
import Security

/// The optional four-digit app passcode, kept in the Keychain. When set, the app asks for it on
/// launch and whenever it returns from the background. The Keychain outlives the app, so a flag in
/// UserDefaults marks that this install set the code: a code left by a deleted install is dropped.
@Observable
final class PasscodeStore {
    static let length = 4

    private(set) var isEnabled: Bool
    /// True while the lock screen should cover the app.
    var isLocked: Bool

    private static let service = "daymood.passcode"
    private static let setKey = "passcode.isSet"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if !defaults.bool(forKey: Self.setKey) { Self.delete() }
        let enabled = Self.read() != nil
        isEnabled = enabled
        isLocked = enabled
    }

    func set(_ code: String) {
        Self.delete()
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.service,
            kSecValueData as String: Data(code.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
        ]
        isEnabled = SecItemAdd(query as CFDictionary, nil) == errSecSuccess
        defaults.set(isEnabled, forKey: Self.setKey)
    }

    func verify(_ code: String) -> Bool {
        Self.read() == code
    }

    func remove() {
        Self.delete()
        defaults.removeObject(forKey: Self.setKey)
        isEnabled = false
        isLocked = false
    }

    func lockIfNeeded() {
        if isEnabled { isLocked = true }
    }

    private static func read() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private static func delete() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
        ]
        SecItemDelete(query as CFDictionary)
    }
}
