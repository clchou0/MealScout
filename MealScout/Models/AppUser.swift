//
//  Use.swift
//  MealScout
//
//  Created by CLChou on 2026/11/20.
//

import Foundation
import CoreLocation

struct SavedLocation: Codable {
    var name: String          // "Work"
    var latitude: Double      // raw lat/lon, same as Restaurant
    var longitude: Double
}

struct RestaurantList: Codable {
    var name: String
    var restaurants: [MapIdentifier]
}

struct AppUser: Identifiable {
    let id: String
    let privateData: PrivateData
    let profile: UserProfile
}

struct UserProfile: Codable {
    var displayName: String
    var countryCode: String?
}

struct PrivateData: Codable {
    var savedLocations: [SavedLocation]
    var restaurantLists: [RestaurantList]
}
