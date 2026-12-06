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
    
    var user: AppUser
    var showSignout = false
    var alertItem: AlertItem? = nil
    let useCase = SaveUserDetailsUseCase()
 
    init(user: AppUser) {
        self.user = user
    }
    
    func saveProfile() async {
        let result = await useCase.saveProfile(appUser: user)
        switch (result) {
        case .success: alertItem = AlertItem(title: "Success", message: "Your changes have been saved!")
        case .failure(let error): alertItem = AlertItem(title: "Error", message: error.localizedDescription)
        }
    }
}
