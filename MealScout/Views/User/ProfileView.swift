//
//  ProfileView.swift
//  MealScout
//
//  Created by CLChou on 2026/12/2.
//

import SwiftUI

struct ProfileView: View {
    @Environment(AccountSession.self) private var session
    @State private var viewModel: ProfileViewModel
    init(appUser: AppUser) {
        viewModel = ProfileViewModel(user: appUser)
    }
    
    var sectionPicker: some View {
        Section {
            Picker("", selection: $viewModel.pageStatus) {
                ForEach(ProfilePageStatus.allCases, id: \.self) { tab in
                    Image(systemName: tab.icon).tag(tab)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    var body: some View {
        Form {
            sectionPicker
            
            // Page
            ScrollView {
                switch(viewModel.pageStatus) {
                case .profile: Text("")
                case .reviews: Text("")
                case .locations: Text("")
                case .restaurants: Text("")
                    
                }
            }
            
            Section {
                Button("Log out", role: .destructive) { viewModel.showSignout = true }
            }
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

