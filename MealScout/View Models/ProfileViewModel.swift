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
        case .restaurants: "bookmark"
        case .locations: "mappin"
        case .reviews: "star.bubble"
        }
    }
}

struct ProfileViewModel {
    var pageStatus: ProfilePageStatus = .profile
    
    var user: AppUser
    var showSignout = false
    var alertItem: AlertItem? = nil
    
}
