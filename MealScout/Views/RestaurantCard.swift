//
//  RestaurantCard.swift
//  MealScout
//
//  Created by CLChou on 2026/12/15.
//

import SwiftUI

struct RestaurantCard: View {
    let restaurant: Restaurant
    let onOpen: (_ selectedId: MapIdentifier) -> Void
    var onRemove: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            Text(restaurant.name).font(.caption2)
            
            Spacer()
            Button {
                if let mapID = restaurant.mapIdentifier {
                    onOpen(mapID)
                }
            } label: {
                Image(systemName: "chevron.right")
            }
        }
    }
}
