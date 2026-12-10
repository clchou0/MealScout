//
//  SaveLocationUseCase.swift
//  MealScout
//
//  Created by CLChou on 2026/12/4.
//

import Foundation

enum SaveLocationError: LocalizedError {
    case invalidName
    case repeatedName
    case databaseError
    
    var errorDescription: String? {
        switch(self) {
        case .invalidName: return "Please type in a valid name"
        case .repeatedName: return "A location with name already exists, please use a new one"
        case .databaseError: return "Save failed, please try again."
        }
    }
}

class SaveLocationUseCase {
    private let userRepository: UserRepository
    
    init(userRepository: UserRepository = FirebaseUserRepository()) {
        self.userRepository = userRepository
    }
    
    func execute(user: AppUser, location: SavedLocation) async -> Result<Void, SaveLocationError> {
        let data = user.privateData
        
        guard !location.name.isEmpty else { return .failure(.invalidName) }
        guard !data.savedLocations.contains(where: {$0.name == location.name}) else {
            return .failure(.repeatedName)
        }
        
        var updatedUser = user
        updatedUser.privateData.savedLocations.append(location)
        do {
            try await userRepository.savePrivateData(privateData: updatedUser.privateData, id: user.id)
        } catch {
            return .failure(.databaseError)
        }
        
        return .success(())
    }
}
