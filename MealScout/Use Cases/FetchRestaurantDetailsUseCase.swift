//
//  FetchRestaurantDetailsUseCase.swift
//  MealScout
//
//  Created by CLChou on 2026/9/29.
//

import Foundation
import MapKit
import CoreLocation

/// Fetches necessary details for a restaurant

class FetchRestaurantDetailsUseCase {
    private let reviewRepository: ReviewRepository
    private let restaurantRepository: RestaurantRepository
    
    init(reviewRepository: ReviewRepository = FirebaseReviewRepository(),
         restaurantRepository: RestaurantRepository = FirebaseRestaurantRepository()) {
        self.reviewRepository = reviewRepository
        self.restaurantRepository = restaurantRepository
    }
    
    func fetchReviewsFromRestaurant(restaurantID: String) async -> [Review] {
        do {
            return try await reviewRepository.getReviewsForRestaurant(restaurantID: restaurantID)
        } catch {
            print("\(error.localizedDescription)")
        }
        return []
    }
    
    func fetchTagsFromRestaurant(restaurantID: String) async -> [CuisineTag] {
        do {
            return try await restaurantRepository.getTagsForRestaurant(id: restaurantID)
        }
        catch { print("\(error.localizedDescription)") }
        return []
    }
    
    func fetchRestaurant(id: String) async -> Restaurant? {
        if let r = try? await restaurantRepository.find(by: id) {
            return r
        }
        guard let item = await FetchMapItem.getByString(from: id) else { return nil }
        let coordinate = item.location.coordinate
        
        return Restaurant(
            id: id,
            name: item.name ?? "Unknown",
            tags: [],
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
    }
}
