import Foundation
import Security

struct LocalAccount: Codable, Equatable {
    let displayName: String
    let email: String
}

final class LocalAuthService {
    static let shared = LocalAuthService()

    private let defaults = UserDefaults.standard
    private let credentialStore = KeychainCredentialStore()

    private enum Key {
        static let accounts = "localDemoAccounts"
        static let signedInEmail = "signedInLocalAccountEmail"
    }

    var currentAccount: LocalAccount? {
        guard let email = defaults.string(forKey: Key.signedInEmail) else { return nil }
        return accounts.first { $0.email == email }
    }

    var isSignedIn: Bool { currentAccount != nil }
    var hasRegisteredAccounts: Bool { !accounts.isEmpty }

    @discardableResult
    func register(displayName: String, email: String, password: String) throws -> LocalAccount {
        let cleanName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = AccountValidator.normalizedEmail(email)

        guard !cleanName.isEmpty else { throw AuthError.missingName }
        guard AccountValidator.isValidEmail(cleanEmail) else { throw AuthError.invalidEmail }
        guard AccountValidator.isValidPassword(password) else { throw AuthError.weakPassword }
        guard !accounts.contains(where: { $0.email == cleanEmail }) else { throw AuthError.accountExists }

        try credentialStore.save(password: password, for: cleanEmail)
        let account = LocalAccount(displayName: cleanName, email: cleanEmail)
        var savedAccounts = accounts
        savedAccounts.append(account)
        save(accounts: savedAccounts)
        defaults.set(cleanEmail, forKey: Key.signedInEmail)
        return account
    }

    @discardableResult
    func signIn(email: String, password: String) throws -> LocalAccount {
        let cleanEmail = AccountValidator.normalizedEmail(email)
        guard let account = accounts.first(where: { $0.email == cleanEmail }) else {
            throw AuthError.invalidCredentials
        }
        guard credentialStore.password(for: cleanEmail) == password else {
            throw AuthError.invalidCredentials
        }
        defaults.set(cleanEmail, forKey: Key.signedInEmail)
        return account
    }

    func signOut() {
        defaults.removeObject(forKey: Key.signedInEmail)
    }

    private var accounts: [LocalAccount] {
        guard let data = defaults.data(forKey: Key.accounts),
              let decoded = try? JSONDecoder().decode([LocalAccount].self, from: data) else { return [] }
        return decoded
    }

    private func save(accounts: [LocalAccount]) {
        guard let data = try? JSONEncoder().encode(accounts) else { return }
        defaults.set(data, forKey: Key.accounts)
    }
}

enum AuthError: LocalizedError {
    case missingName
    case invalidEmail
    case weakPassword
    case accountExists
    case invalidCredentials
    case keychainFailure

    var errorDescription: String? {
        switch self {
        case .missingName: "Enter the physician display name."
        case .invalidEmail: "Enter a valid email address."
        case .weakPassword: "Use a password with at least 6 characters."
        case .accountExists: "A local account already uses this email. Try logging in instead."
        case .invalidCredentials: "The email or password does not match a local account."
        case .keychainFailure: "The credential could not be saved securely on this device."
        }
    }
}

private final class KeychainCredentialStore {
    private let service = Bundle.main.bundleIdentifier ?? "com.grp6.Mediscribe"

    func save(password: String, for email: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: email
        ]
        SecItemDelete(query as CFDictionary)

        var item = query
        item[kSecValueData as String] = Data(password.utf8)
        let status = SecItemAdd(item as CFDictionary, nil)
        guard status == errSecSuccess else { throw AuthError.keychainFailure }
    }

    func password(for email: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: email,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
