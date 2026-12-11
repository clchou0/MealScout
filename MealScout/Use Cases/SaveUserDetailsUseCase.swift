//
//  SaveUserDetailsUseCase.swift
//  MealScout
//
//  Created by CLChou on 2026/12/3.
//

import Foundation

class SaveUserDetailsUseCase {
    private let userRepository: UserRepository
    
    init(userRepository: UserRepository = FirebaseUserRepository()) {
        self.userRepository = userRepository
    }
    
    func saveProfile(pendingName: String, pendingCountry: String?, id: String) async -> Result<Void, Error> {
        do {
            try await userRepository.saveProfile(profile: UserProfile(displayName: pendingName, countryCode: pendingCountry), id: id)
        } catch {
            return .failure(error)
        }
        return .success(())
    }
}
