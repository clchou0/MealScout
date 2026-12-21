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
    let onCollapse: ()->Void
    @State var errorText: String = ""
    @State var isSaving = false
    @State var alertItem: AlertItem? = nil
    @FocusState var nameFocused: Bool
    
    init(coordinate: CLLocationCoordinate2D, onCollapse: @escaping () -> Void) {
        self.coordinate = coordinate
        self.onCollapse = onCollapse
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Would you like to save this location?")
                .font(.headline)
                .multilineTextAlignment(.center)

            TextField("Name (e.g. Work)", text: $name)
                .focused($nameFocused)
                .onSubmit { Task { await save() } }
                .textFieldStyle(.roundedBorder)

            Text(errorText).font(.footnote).foregroundStyle(.red)

            HStack {
                Button("Cancel") { onCollapse() }
                    .frame(maxWidth: .infinity)
                Divider()
                Button {
                    Task {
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
        nameFocused = false
        isSaving = true
        defer { isSaving = false }
        
        guard var data = session.appUser?.privateData else { return }
        let name = self.name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !name.isEmpty else {
            self.errorText = "Please enter a valid name."
            return
        }
        guard !data.savedLocations.contains(where: { $0.name == name }) else {
            self.alertItem = AlertItem(
                title: "Confirm",
                message: "Do you want to replace the location \(name)?",
                delegate: { Task { await replaceLocation() } },
                cancelDelegate: {}
            )
            return
        }
        
        data.savedLocations.append(SavedLocation(name: name, latitude: coordinate.latitude, longitude: coordinate.longitude))
        do {
            try await session.updateUserData(data)
            onCollapse()
        } catch {
            self.errorText = error.localizedDescription
        }
    }
    private func replaceLocation() async {
        guard var data = session.appUser?.privateData else { return }
        guard let index = data.savedLocations.firstIndex(where: { $0.name == name }) else { return }
        data.savedLocations[index].latitude = coordinate.latitude
        data.savedLocations[index].longitude = coordinate.longitude
        data.savedLocations.append(SavedLocation(name: name, latitude: coordinate.latitude, longitude: coordinate.longitude))
        do {
            try await session.updateUserData(data)
            onCollapse()
        } catch {
            self.errorText = error.localizedDescription
        }
    }
}

