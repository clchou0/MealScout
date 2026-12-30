//
//  ProfileView.swift
//  MealScout
//
//  Created by CLChou on 2026/12/2.
//

import SwiftUI
import MapKit

struct ProfileView: View {
    @Environment(AccountSession.self) private var session
    @Environment(\.dismiss) var dismiss
    @State private var viewModel = ProfileViewModel()
    private let onNavigate: (CLLocationCoordinate2D)->Void
    private let onOpen: (_ selectedId: String) -> Void
    
    private static let countryCodes = Locale.Region.isoRegions
        .map(\.identifier)
        .filter { $0.count == 2 }
        .sorted {
            (Locale.current.localizedString(forRegionCode: $0) ?? $0)
                .localizedStandardCompare(Locale.current.localizedString(forRegionCode: $1) ?? $1)
                == .orderedAscending
        }
    
    init(onNavigate: @escaping(CLLocationCoordinate2D)->Void, onOpen: @escaping(_ selectedId: String)->Void) {
        self.onNavigate = onNavigate
        self.onOpen = onOpen
    }
    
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
    
    var savedLocations: [SavedLocation] {
        return session.appUser?.privateData.savedLocations ?? []
    }
    
    var locationsList: some View {
        Section ("My saved locations:") {
            if self.savedLocations.isEmpty {
                ContentUnavailableView {
                    Label("No saved places", systemImage: "mappin.slash")
                } description: {
                    Text("""
                    1. Go back to the map
                    2. Turn on selection mode
                    3. Tap Save to save a location
                    """)
                    .multilineTextAlignment(.leading)
                }
            } else {
                ForEach(self.savedLocations) { location in
                    UserLocationItem(
                        location: location,
                        onEdit: self.rename,
                        onNavigate: { coord in
                            viewModel.alertItem = AlertItem(
                                title: "Proceed",
                                message: "Would you like to use \(location.name) as the target location?",
                                delegate: {
                                    dismiss()
                                    self.onNavigate(CLLocationCoordinate2D(latitude: location.latitude, longitude: location.longitude))
                                },
                                cancelDelegate: {}
                            )
                        },
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            viewModel.removeLocation(id: location.id, session: self.session, name: location.name)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
    
    var greeting: String {
        let name = session.appUser?.profile.displayName ?? ""
        return "Hello, \(name)"
    }

    var body: some View {
        NavigationStack {
            profileContent
                .navigationTitle(greeting)
                .navigationBarTitleDisplayMode(.inline)
        }
    }

    var profileContent: some View {
        Form {
            switch viewModel.pageStatus {
            case .profile:     profileForm
            case .reviews:     Text("Reviews")
            case .locations:   locationsList
            case .restaurants: restaurantLists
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

    func rename(id: UUID, name: String) async -> Bool {
        return await viewModel.renameLocation(id: id, newName: name, session: session)
    }
    
    var restaurantLists: some View {
        Section {
            if let lists = session.appUser?.privateData.restaurantLists {
                ForEach(lists) { list in
                    NavigationLink {
                        RestaurantListView(list: list, onOpen: onOpen)
                    } label: {
                        RestaurantListItem(
                            list: list,
                            onChangeName: { id, newName in
                                await viewModel.renameList(id: id, newName: newName, session: session)
                            }
                        )
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            viewModel.removeList(id: list.id, session: session, name: list.name)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            
            if !viewModel.addingList {
                Button {
                    viewModel.addingList = true
                    viewModel.listName = ""
                } label: {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add List")
                    }
                }
                .buttonStyle(.borderedProminent)
                .frame(alignment: .center)
            } else {
                HStack {
                    TextField("Enter a name for your new list...", text: $viewModel.listName)
                    
                    // Submit button
                    Button {
                        Task {
                            await viewModel.addList(session: session)
                        }
                    } label: {
                        Image(systemName: "checkmark")
                    }.buttonStyle(.icon(.green))
                    
                    // Cancel Button
                    Button {
                        viewModel.addingList = false
                    } label: {
                        Image(systemName: "xmark")
                    }.buttonStyle(.icon(.red))
                }
            }
        }
    }
}

