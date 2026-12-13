//
//  UserLocationItem.swift
//  MealScout
//
//  Created by CLChou on 2026/12/10.
//
import SwiftUI
import Foundation
import MapKit

struct UserLocationItem: View {
    @State var editing: Bool = false
    @State var isBusy: Bool = false
    
    @State var newName: String = ""
    var location: SavedLocation
    
    let onEdit: (UUID, String) async -> Bool
    let onNavigate: (CLLocationCoordinate2D) -> Void
    
    func rename() async {
        self.isBusy = true
        defer { self.isBusy = false }
        if (await onEdit(location.id, newName)) { editing = false }
    }
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        HStack {
            if editing {
                TextField("Enter a new name for location \(location.name)...", text: $newName)
                    .textFieldStyle(.roundedBorder)
                Spacer()
                // Confirm Button
                Button { Task { await rename() } } label: { if isBusy { ProgressView() } else { Image(systemName: "checkmark") } }
                    .buttonStyle(.icon(.green))
            }
            else {
                Text(location.name)
                Spacer()
            }
            
            // Edit mode
            Button { self.editing = !self.editing } label: { Image(systemName: editing ? "xmark" : "pencil") }
                .buttonStyle(.icon(editing ? .red : .gray))
            
            // Zoom to
            Button {
                onNavigate(CLLocationCoordinate2D(latitude: location.latitude, longitude: location.longitude))
            } label: { Image(systemName: "location") }.buttonStyle(.icon(.blue))
        }
        .padding(10)
        .onAppear {
            newName = location.name
        }
        .onChange(of: self.editing) {
            newName = location.name
        }
    }
}
