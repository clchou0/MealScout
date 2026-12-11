import Foundation
import FirebaseAuth

enum UserError: LocalizedError {
    case authenticationRequired
    case databaseError

    var localizedDescription: String? {
        switch self {
        case .authenticationRequired: return "Please sign in first."
        case .databaseError: return "Database error, please try again."
        }
    }
}

/// Firebase owns credential storage and restores the session between launches.
@Observable
final class AccountSession {
    private(set) var user: User?
    private(set) var isReady = false
    private(set) var appUser: AppUser?
    
    private let userRepository: UserRepository
    
    @ObservationIgnored nonisolated(unsafe) private var listener: AuthStateDidChangeListenerHandle?

    init(userRepository: UserRepository = FirebaseUserRepository()) {
        self.userRepository = userRepository
        listener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.user = user
                self?.isReady = true
                await self?.loadAppUser()
            }
        }
    }

    deinit {
        if let listener { Auth.auth().removeStateDidChangeListener(listener) }
    }
    
    func loadAppUser() async {
        guard let uid = user?.uid else {
            appUser = nil
            return
        }
        appUser = try? await userRepository.fetch(id: uid)
        if (appUser == nil) {
            appUser = AppUser(id: uid)
        }
    }

    func signIn(email: String, password: String) async throws {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        user = result.user
        await loadAppUser()
    }

    func signUp(email: String, password: String) async throws {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let uid = result.user.uid

        let empty = AppUser(id: uid)                       // defaults from your model
        try await userRepository.saveProfile(profile: empty.profile, id: uid)
        try await userRepository.savePrivateData(privateData: empty.privateData, id: uid)

        user = result.user
        appUser = empty                                    // no need to fetch what you just wrote
    }

    func resetPassword(email: String) async throws {
        try await Auth.auth().sendPasswordReset(withEmail: email)
    }

    func signOut() throws {
        try Auth.auth().signOut()
        user = nil
        appUser = nil
    }
    
    func addSavedLocation(location: SavedLocation) {
        appUser?.privateData.savedLocations.append(location)
    }
    
    func updateProfile(name: String, countryCode: String?) {
        appUser?.profile.displayName = name
        appUser?.profile.countryCode = countryCode
    }
    
    func updateUserData(_ data: PrivateData) async throws {
        guard var user = self.appUser else { return }
        do {
            try await userRepository.savePrivateData(privateData: data, id: user.id)
        }
        user.privateData = data
        self.appUser = user
    }
}
