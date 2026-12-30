//
//  ProfileViewModel.swift
//  MealScout
//
//  Created by CLChou on 2026/12/2.
//

import SwiftUI

enum ProfilePageStatus: CaseIterable {
    case profile, locations, restaurants, reviews
    var icon: String {
        switch self {
        case .profile: "person.crop.circle"
        case .restaurants: "fork.knife.circle"
        case .locations: "bookmark"
        case .reviews: "star.bubble"
        }
    }
}

@Observable
class ProfileViewModel {
    var pageStatus: ProfilePageStatus = .profile
    
    var showSignout = false
    var alertItem: AlertItem? = nil
    let useCase = SaveUserDetailsUseCase()
    
    var pendingName: String = ""
    var pendingCountry: String? = nil
    
    var addingList = false
    var listName = ""
 
    init() {
        
    }
    
    func saveProfile(id: String, onSuccess: ()->Void) async {
        let result = await useCase.saveProfile(pendingName: pendingName, pendingCountry: pendingCountry, id: id)
        switch (result) {
        case .success:
            onSuccess()
            alertItem = AlertItem(title: "Success", message: "Your changes have been saved!")
            return
        case .failure(let error):
            alertItem = AlertItem(title: "Error", message: error.localizedDescription)
        }
    }
    
    func removeLocation(id: UUID, session: AccountSession, name: String)  {
        alertItem = AlertItem(
            title: "Delete",
            message: "You will delete the location named \(name)",
            delegate: {
                Task {
                    guard var data = session.appUser?.privateData else { return }
                    data.savedLocations.removeAll { $0.id == id }
                    do {
                        try await session.updateUserData(data)
                    } catch {
                        self.alertItem = AlertItem(title: "Error", message: error.localizedDescription)
                    }
                }
            },
            cancelDelegate: {}
        )
    }
    
    func renameLocation(id: UUID, newName: String, session: AccountSession) async -> Bool {
        guard var data = session.appUser?.privateData else { return false }
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            alertItem = AlertItem(title: "Error", message: "Please enter a valid name")
            return false
        }
        guard !data.savedLocations.contains(where: { $0.name == name && $0.id != id }) else {
            alertItem = AlertItem(title: "Error", message: "You have already saved a place called \(name)")
            return false
        }
        
        guard let i = data.savedLocations.firstIndex(where: { $0.id == id }) else { return false }
        data.savedLocations[i].name = name
        do {
            try await session.updateUserData(data)
        } catch {
            alertItem = AlertItem(title: "Error", message: error.localizedDescription)
            return false
        }
        return true
    }
    
    func renameList(id: UUID, newName: String, session: AccountSession) async -> Bool {
        guard var data = session.appUser?.privateData else { return false }
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            alertItem = AlertItem(title: "Error", message: "Please enter a valid name")
            return false
        }
        guard !data.restaurantLists.contains(where: { $0.name == name && $0.id != id }) else {
            alertItem = AlertItem(title: "Error", message: "You already have a list called \(name)")
            return false
        }
        
        guard let i = data.restaurantLists.firstIndex(where: { $0.id == id }) else { return false }
        data.restaurantLists[i].name = name
        do {
            try await session.updateUserData(data)
        } catch {
            alertItem = AlertItem(title: "Error", message: error.localizedDescription)
            return false
        }
        return true
    }
    
    func removeList(id: UUID, session: AccountSession, name: String) {
        alertItem = AlertItem(
            title: "Delete",
            message: "You will delete the list named \(name)",
            delegate: {
                Task {
                    guard var data = session.appUser?.privateData else { return }
                    data.restaurantLists.removeAll(where: { $0.id == id })
                    do {
                        try await session.updateUserData(data)
                    } catch {
                        self.alertItem = AlertItem(title: "Error", message: error.localizedDescription)
                    }
                }
            }
        )
    }
    func addList(session: AccountSession) async -> Bool {
        guard var data = session.appUser?.privateData else { return false }
        let name = listName.trimmingCharacters(in: .whitespacesAndNewlines)
        print("List Name: \(name)")
        guard !name.isEmpty else {
            alertItem = AlertItem(title: "Error", message: "Please enter a valid name")
            return false
        }
        guard !data.restaurantLists.contains(where: { $0.name == name }) else {
            alertItem = AlertItem(title: "Error", message: "You already have a list called \(name)")
            return false
        }
        data.restaurantLists.append(RestaurantList(id: UUID(), name: name))
        
        do {
            try await session.updateUserData(data)
        } catch {
            alertItem = AlertItem(title: "Error", message: error.localizedDescription)
        }
        
        addingList = false
        listName = ""
        return true
    }
}
