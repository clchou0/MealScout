//
//  SaveLocationView.swift
//  MealScout
//
//  Created by CLChou on 2026/12/4.
//

import SwiftUI
import MapKit

struct SaveLocationView: View {
    @Environment(AccountSession.self) private var session
    @State var name: String = ""
    let coordinate: CLLocationCoordinate2D
    let onUnspawn: ()->Void
    @State var errorText: String = ""
    @State var isSaving = false
    
    init(coordinate: CLLocationCoordinate2D, onUnspawn: @escaping () -> Void) {
        self.coordinate = coordinate
        self.onUnspawn = onUnspawn
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Would you like to save this location?")
                .font(.headline)
                .multilineTextAlignment(.center)

            TextField("Name (e.g. Work)", text: $name)
                .textFieldStyle(.roundedBorder)

            Text(errorText).font(.footnote).foregroundStyle(.red)

            HStack {
                Button("Cancel") { onUnspawn() }
                    .frame(maxWidth: .infinity)
                Divider()
                Button {
                    Task {
                        isSaving = true
                        defer { isSaving = false }
                        await save()
                    }
                } label: {
                    if isSaving { ProgressView() } else { Text("Save") }
                }
                .disabled(isSaving)
                .frame(maxWidth: .infinity)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(width: 280)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
    
    private func save() async {
        guard var data = session.appUser?.privateData else { return }
        let name = self.name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !name.isEmpty else {
            self.errorText = "Please enter a valid name."
            return
        }
        guard !data.savedLocations.contains(where: { $0.name == name }) else {
            self.errorText = "A location with \(name) already exists. Please choose a different name."
            return
        }
        
        data.savedLocations.append(SavedLocation(name: name, latitude: coordinate.latitude, longitude: coordinate.longitude))
        do {
            try await session.updateUserData(data)
            onUnspawn()
        } catch {
            self.errorText = error.localizedDescription
        }
    }
}

