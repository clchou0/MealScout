//
//  RestaurantListView.swift
//  MealScout
//
//  Created by CLChou on 2026/12/29.
//

import SwiftUI
import MapKit

struct RestaurantListView: View {
    var list: RestaurantList
    let useCase = FetchRestaurantDetailsUseCase()
    @Environment(AccountSession.self) var session
    @State var restaurants: [Restaurant] = []
    let onOpen: (_ selectedId: String) -> Void

    init(list: RestaurantList, onOpen: @escaping (_ selectedId: String) -> Void) {
        self.list = list
        self.onOpen = onOpen
    }

    var body: some View {
        Form {
            ForEach(restaurants) { restaurant in
                RestaurantCard(restaurant: restaurant, onOpen: onOpen)
            }
        }
        .navigationTitle(list.name)
        .onAppear { Task { await loadRestaurants() } }
    }
    
    func loadRestaurants() async {
        for id in list.restaurants {
            if let restaurant = await useCase.fetchRestaurant(id: id) {
                restaurants.append(restaurant)
            } else if let item = await FetchMapItem.getByString(from: id) {
                let coordinate = item.location.coordinate
                restaurants.append(Restaurant(id: id, name: item.name ?? "Unknown Restaurant", latitude: coordinate.latitude, longitude: coordinate.longitude))
            }
        }
    }
}


