//
//  RestaurantCard.swift
//  MealScout
//
//  Created by CLChou on 2026/12/15.
//

import SwiftUI

struct RestaurantCard: View {
    let restaurant: Restaurant
    let onOpen: (_ selectedId: String) -> Void
    var onRemove: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            VStack {
                Text(restaurant.name).font(.system(size: 18, design: .serif))
                    .padding(10)
                
                Spacer()
                
                Grid(horizontalSpacing: 16, verticalSpacing: 12) {
                    GridRow {
                        ratingItem(title: "Quality", val: restaurant.avgRatings.quality).gridColumnAlignment(.leading)
                        ratingItem(title: "Price", val: restaurant.avgRatings.price).gridColumnAlignment(.leading)
                    }
                    
                    GridRow {
                        ratingItem(title: "Portion", val: restaurant.avgRatings.portion)
                        Text("\(restaurant.numRatings) reviews").font(.system(size: 15))
                    }
                }
            }
            
            Spacer()
            Button {
                onOpen(restaurant.id)
            } label: {
                Image(systemName: "chevron.right")
            }
        }
    }
    
    func ratingItem(title: String, val: Double) -> some View {
        let starStr = String(format: "%.1f ★", val)
        return HStack {
            Text("\(title): ").font(.system(size: 15)).dimText()
            Text(starStr).font(.system(size: 15))
        }
    }
}
