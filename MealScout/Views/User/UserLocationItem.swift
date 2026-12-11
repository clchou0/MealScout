//
//  UserLocationItem.swift
//  MealScout
//
//  Created by CLChou on 2026/12/10.
//
import SwiftUI
import Foundation

struct UserLocationItem: View {
    @State var editing: Bool = false
    @State var isBusy: Bool = false
    
    @Binding var location: SavedLocation
    let onNavigate: (SavedLocation) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        HStack {
            if editing {  }
            else { Text(location.name) }
            Spacer()
            
            Button {
                
            } label: {
                
            }
        }.padding(10)
    }
}
