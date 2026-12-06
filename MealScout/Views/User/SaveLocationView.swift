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
    let delegate: ()->Void
    let useCase = SaveLocationUseCase()
    @State var errorText: String = ""
    
    init(coordinate: CLLocationCoordinate2D, delegate: @escaping () -> Void) {
        self.coordinate = coordinate
        self.delegate = delegate
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Would you like to save this location?")
                .font(.headline)
                .multilineTextAlignment(.center)

            TextField("Name (e.g. Work)", text: $name)
                .textFieldStyle(.roundedBorder)

            if !errorText.isEmpty {
                Text(errorText).font(.footnote).foregroundStyle(.red)
            }

            HStack {
                Button("Cancel") { delegate() }
                    .frame(maxWidth: .infinity)
                Divider()
                Button("Save") { save() }
                    .frame(maxWidth: .infinity)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(width: 280)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
    
    private func save() {
        guard let user = session.appUser else { return }
        let location = SavedLocation(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
        Task {
            switch await useCase.execute(user: user, location: location) {
            case .success:
                session.addSavedLocation(location: location)
                delegate()                                 // only close after success
            case .failure(let error):
                errorText = error.errorDescription ?? "Couldn't save."
            }
        }
    }
}

