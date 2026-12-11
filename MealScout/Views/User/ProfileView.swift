//
//  ProfileView.swift
//  MealScout
//
//  Created by CLChou on 2026/12/2.
//

import SwiftUI

struct ProfileView: View {
    @Environment(AccountSession.self) private var session
    @State private var viewModel = ProfileViewModel()
    private static let countryCodes = Locale.Region.isoRegions
        .map(\.identifier)
        .filter { $0.count == 2 }
        .sorted {
            (Locale.current.localizedString(forRegionCode: $0) ?? $0)
                .localizedStandardCompare(Locale.current.localizedString(forRegionCode: $1) ?? $1)
                == .orderedAscending
        }
    
    init() {}
    
    var sectionPicker: some View {
        Section {
            Picker("", selection: $viewModel.pageStatus) {
                ForEach(ProfilePageStatus.allCases, id: \.self) { tab in
                    let fillStr = tab == viewModel.pageStatus ? ".fill" : ""
                    Image(systemName: tab.icon + fillStr).tag(tab)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    var profileForm: some View {
        Section("My details") {
            LabeledContent("Display name") {
                TextField("Your name", text: $viewModel.pendingName)
                    .multilineTextAlignment(.trailing)
            }

            Picker("Nationality", selection: $viewModel.pendingCountry) {
                Text("Not provided").tag(String?.none)
                ForEach(Self.countryCodes, id: \.self) {
                    Text(Locale.current.localizedString(forRegionCode: $0) ?? $0).tag(Optional($0))
                }
            }
            .pickerStyle(.navigationLink)

            HStack {
                Spacer()
                Button("Save profile") {
                    if let id = session.appUser?.id {
                        Task {
                            await viewModel.saveProfile(
                                id: id,
                                onSuccess: { session.updateProfile(name: viewModel.pendingName, countryCode: viewModel.pendingCountry) }
                            )
                        }
                    }
                }
                Spacer()
            }
        }
        .onAppear {
            if let profile = session.appUser?.profile {
                viewModel.pendingName = profile.displayName
                viewModel.pendingCountry = profile.countryCode
            }
        }
    }
    
    
    var body: some View {
        Form {
            switch viewModel.pageStatus {
            case .profile:     profileForm
            case .reviews:     Text("Reviews")
            case .locations:   Text("Places")
            case .restaurants: Text("Lists")
            }
        }
        .safeAreaInset(edge: .top) {
            Picker("", selection: $viewModel.pageStatus) {
                ForEach(ProfilePageStatus.allCases, id: \.self) { tab in
                    Image(systemName: tab.icon).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.bar)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Log out", role: .destructive) { viewModel.showSignout = true }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.bar)
        }
        .confirmationDialog("Log out of MealScout?", isPresented: $viewModel.showSignout, titleVisibility: .visible) {
            Button("Log out", role: .destructive) {
                do {
                    try session.signOut()
                }
                catch { viewModel.alertItem = AlertItem(title: "Error", message: error.localizedDescription) }
            }
        }
        .resultAlert(alertItem: $viewModel.alertItem)
    }
    
}

