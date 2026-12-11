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
}
