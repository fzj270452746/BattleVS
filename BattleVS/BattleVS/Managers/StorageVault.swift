import Foundation

// MARK: - Persistent Storage Wrapper
class ProvisionVault {

    static let shared = ProvisionVault()

    private let repository = UserDefaults.standard

    private init() {}

    // MARK: - Integer

    func storeInteger(_ value: Int, forKey key: String) {
        repository.set(value, forKey: key)
    }

    func retrieveInteger(forKey key: String) -> Int {
        return repository.integer(forKey: key)
    }

    // MARK: - String Array

    func storeStringArray(_ value: [String], forKey key: String) {
        repository.set(value, forKey: key)
    }

    func retrieveStringArray(forKey key: String) -> [String]? {
        return repository.stringArray(forKey: key)
    }

    // MARK: - Boolean

    func storeBoolean(_ value: Bool, forKey key: String) {
        repository.set(value, forKey: key)
    }

    func retrieveBoolean(forKey key: String) -> Bool {
        return repository.bool(forKey: key)
    }

    // MARK: - Purge

    func purgeAll() {
        let domain = Bundle.main.bundleIdentifier ?? ""
        repository.removePersistentDomain(forName: domain)
    }
}
