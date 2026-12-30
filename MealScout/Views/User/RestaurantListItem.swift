//
//  RestaurantListItem.swift
//  MealScout
//
//  Created by CLChou on 2026/12/28.
//

import SwiftUI

struct RestaurantListItem: View {
    var list: RestaurantList
    @State var isEditing: Bool = false
    let onChangeName: (UUID, String) async -> Bool
    @State var newName: String = ""
    
    var body: some View {
        HStack {
            if (isEditing) {
                TextField("", text: $newName)
                
                Button {
                    Task {
                        let result = await onChangeName(list.id, newName)
                        if (result) {
                            isEditing = false
                            newName = ""
                        }
                    }
                } label: {
                    Image(systemName: "checkmark")
                }.buttonStyle(.icon(.green))
                
            }
            else {
                Text(list.name)
                Spacer()
                Text("\(list.restaurants.count)").dimText()
            }
            // Edit or cancel button
            Button {
                isEditing = !isEditing
                newName = ""
            } label: {
                Image(systemName: isEditing ? "xmark" : "pencil")
            }.buttonStyle(.icon(isEditing ? .red : .blue))
        }
    }
}

#Preview {
    
}
