//
//  Restaurant.swift
//  MealScout
//
//  Created by CLChou on 2026/9/23.
//

import Foundation
import MapKit

typealias MapIdentifier = MKMapItem.Identifier

/// An object that represents a restaurant, which links to a placemark

struct Restaurant: Identifiable, Codable, Equatable {
    /// MapKit identifier stored as its rawValue string so Codable can be synthesized
    let id: String
    var name: String
    var tags: [CuisineTag]
    var latitude: Double
    var longitude: Double
    // Ratings section: displays as a
    var totalRatings: RatingScores = RatingScores(quality: 0, price: 0, portion: 0)
    var numRatings: Int = 0
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    /// Converts the stored id back to MapKit's identifier; nil if the string isn't a valid identifier
    var mapIdentifier: MapIdentifier? {
        MapIdentifier(rawValue: id)
    }
    
    init(
        id: String,
        name: String,
        tags: [CuisineTag],
        latitude: Double,
        longitude: Double
    ) {
        self.id = id
        self.name = name
        self.tags = tags
        self.latitude = latitude
        self.longitude = longitude
    }
    
    mutating func updateRatings(rating: RatingScores) {
        totalRatings.portion += rating.portion
        totalRatings.price += rating.price
        totalRatings.quality += rating.quality
    }
}
