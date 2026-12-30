//
//  Use.swift
//  MealScout
//
//  Created by CLChou on 2026/11/20.
//

import Foundation
import CoreLocation

struct SavedLocation: Codable, Identifiable {
    var id: UUID = UUID()
    var name: String          // "Work"
    var latitude: Double      // raw lat/lon, same as Restaurant
    var longitude: Double
}

struct RestaurantList: Identifiable, Codable {
    let id: UUID
    var name: String
    var restaurants: [String] = []
}

struct AppUser: Identifiable {
    let id: String
    var privateData: PrivateData = PrivateData()
    var profile: UserProfile = UserProfile()
}

struct UserProfile: Codable {
    var displayName: String = ""
    var countryCode: String? = nil
}

struct PrivateData: Codable {
    var savedLocations: [SavedLocation] = []
    var restaurantLists: [RestaurantList] = []
}
