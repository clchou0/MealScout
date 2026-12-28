//
//  Restaurant.swift
//  MealScout
//
//  Created by CLChou on 2026/9/23.
//

import Foundation
import MapKit

/// An object that represents a restaurant, which links to a placemark

struct Restaurant: Identifiable, Codable, Equatable {
    /// Raw string value of the MapKit identifier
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
    
    var avgRatings: RatingScores {
        let n = Double(numRatings)
        guard n > 0 else { return RatingScores(quality: 0, price: 0, portion: 0) }
        return RatingScores(
            quality: totalRatings.quality / n,
            price:   totalRatings.price / n,
            portion: totalRatings.portion / n
        )
    }
}
