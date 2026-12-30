//
//  MapView.swift
//  MealScout
//
//  Created by CLChou on 2026/9/28.
//

import SwiftUI
import MapKit
import UIKit

struct MapView: View {
    @State private var showAccount = false
    @State var viewModel: MapViewModel = MapViewModel()
    @State var mapItems: [String: MKMapItem] = [:]
    
    @Environment(AccountSession.self) private var session
    @Environment(\.scenePhase) private var scenePhase
    @State var locationManager: MapLocationViewModel = MapLocationViewModel()
    @State var visibleMeters: Double = 0
    
    @AppStorage("isDarkMode") private var isDarkMode = false
    @Environment(\.colorScheme) private var colorScheme
    @State private var appearanceSnapshot: UIView?
    @State private var saveLocationView: SaveLocationView? = nil
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        mapComponent
            .overlay(alignment: .bottom) {
                operationsButtonsSection.offset(y: -80)
            }
            .overlay(alignment: .topLeading) {
                accountsToolBar
                    .padding(.leading, 16)
            }
            .overlay(alignment: .topTrailing) {
                VStack(alignment: .trailing) {
                    mapButtonsSection
                    if let _ = session.appUser, viewModel.selectionModeEnabled {
                        saveLocationButton
                    }
                }
                .padding(.top, 80)
                .padding(.trailing, 16)
            }
            .overlay {
                if let popup = saveLocationView {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()
                        popup
                    }
                }
            }
            .overlay(alignment: .topTrailing) {
                Button { changeAppearance() } label: {
                    Image(systemName: isDarkMode ? "sun.max.fill" : "moon.fill")
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .background(.regularMaterial, in: Circle())
                        .contentTransition(UIAccessibility.isReduceMotionEnabled ? .identity : .symbolEffect(.replace))
                }
                .buttonStyle(.plain)
                .padding(.trailing, 80)
            }
            .onChange(of: colorScheme) { _, _ in
                if let snapshot = appearanceSnapshot {
                    DispatchQueue.main.async {
                        UIView.animate(withDuration: 0.35) {
                            snapshot.alpha = 0
                        } completion: { _ in
                            snapshot.removeFromSuperview()
                            appearanceSnapshot = nil
                        }
                    }
                }
            }
            
            .environment(session)
            .sheet(isPresented: $showAccount) {
                AccountView(
                    onNavigate: { location in
                        viewModel.targetLocationCoordinate = location
                        viewModel.zoomToLocation(location)
                    },
                    onOpen: { id in
                        showAccount = false
                        viewModel.goToRestaurant(id: id)
                    }
                )
            }
            .sheet(isPresented: $viewModel.presentRestaurantSheet, onDismiss: {
                viewModel.selectedFeature = nil
                viewModel.mapItem = nil
                Task {
                    await viewModel.reloadFilteredRestaurants()
                }
            }) {
                if let item = viewModel.mapItem {
                    RestaurantSheet(mapItem: item, targetLocation: viewModel.targetLocationCoordinate)
                        .environment(session)
                        .cornerRadius(0)
                        .presentationDetents([.large])
                }
            }
            .onAppear() {
                Task {
                    await viewModel.checkForSharedPlace()
                    await viewModel.loadFirebaseData()
                    await viewModel.reloadFilteredRestaurants()
                }
                locationManager.requestPermissionAccess(
                    onAuthorize: {
                        viewModel.cameraPosition = .userLocation(fallback: .automatic)
                        
                        if let coord = locationManager.currentCoordinate {
                            viewModel.targetLocationCoordinate = coord
                        }
                    },
                    onUnauthorized: { _ in}
                )
            }
            .onChange(of: scenePhase) { _, phase in
                Task {
                    if phase == .active { await viewModel.checkForSharedPlace() }
                }
            }
            .onChange(of: viewModel.targetLocationCoordinate) { _, _ in
                Task {
                    await viewModel.reloadFilteredRestaurants()
                }
            }
            .sheet(isPresented: $viewModel.presentFilterSheet, onDismiss: {
                Task { await viewModel.reloadFilteredRestaurants() }
            }) {
                FiltersSheet(filter: $viewModel.filter)
            }
            .sheet(isPresented: $viewModel.presentResultsSheet, onDismiss: {
                Task { await viewModel.reloadFilteredRestaurants() }
            }) {
                FilterResultsSheet(
                    onOpen: { id in
                        viewModel.goToRestaurant(id: id)
                    },
                    filteredRestaurants: viewModel.filteredRestaurants
                )
            }
            .resultAlert(alertItem: $viewModel.alertItem)
    }
    
    @MainActor
    private func changeAppearance() {
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)

        if !UIAccessibility.isReduceMotionEnabled,
           let window,
           let snapshot = window.snapshotView(afterScreenUpdates: false) {
            snapshot.frame = window.bounds
            window.addSubview(snapshot)
            appearanceSnapshot = snapshot
        }

        isDarkMode.toggle()
    }
    
    var mapComponent: some View {
        MapReader { proxy in
            Map(position: $viewModel.cameraPosition, selection: $viewModel.selectedFeature) {
                UserAnnotation()
                
                ForEach(viewModel.filteredRestaurants) { restaurant in
                    if let item = mapItems[restaurant.id] {
                        Annotation(restaurant.name, coordinate: item.location.coordinate, anchor: .bottom) {
                            RestaurantPin()
                                .onTapGesture {
                                    viewModel.mapItem = item
                                }
                        }
                    }
                }
                if let location = viewModel.targetLocationCoordinate {
                    Annotation("", coordinate: location) {
                        TargetPin()
                    }
                }
            }
            .mapStyle(.standard(pointsOfInterest: .including([.restaurant])))
            .mapControls {
                HStack {
                    MapCompass()
                }
            }
            .onChange(of: viewModel.selectedFeature) { _, newValue in
                guard !viewModel.selectionModeEnabled else {
                    viewModel.selectedFeature = nil
                    return
                }
                guard let feature = newValue else { return }
                
                guard let category = feature.pointOfInterestCategory else { return }
                guard FetchMapItem.foodCategories.contains(category) else { return }
                viewModel.handleChangeFeature(feature: feature)
            }
            .onChange(of: viewModel.mapItem) { _, newValue in
                if let newItem = newValue {
                    viewModel.handleChangeMapItem(mapItem: newItem)
                }
            }
            .task(id: viewModel.filteredRestaurants) {
                for restaurant in viewModel.filteredRestaurants {
                    let idString = restaurant.id
                    if let mapItem = await FetchMapItem.getByString(from: idString) {
                        mapItems[idString] = mapItem
                    }
                }
            }
            .onMapCameraChange(frequency: .onEnd) { context in
                self.visibleMeters = context.region.span.latitudeDelta * 111_000
            }
            .onTapGesture { screenPoint in
                let coordinate = proxy.convert(screenPoint, from: .local)
                Task {
                    await viewModel.handleMapTap(coordinate: coordinate, distance: visibleMeters)
                }
            }
        }
    }
    
    var accountsToolBar: some View {
        Button {
            showAccount = true
        } label: {
            Label(
                session.user == nil ? "Log in / Sign up" : "My account",
                systemImage: session.user == nil
                ? "person" : "person.crop.circle.fill"
            )
            .font(.subheadline.weight(.semibold))
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: Capsule())
        }
    }
    
    var mapButtonsSection: some View {
        HStack(spacing: 0) {
            selectModeButton.frame(width: 60)
            Divider().frame(height: 24)
            currentLocationButton.frame(width: 60)
            Divider().frame(height: 24)
            zoomToTargetButton.frame(width: 60)
        }
        .background(RoundedRectangle(cornerRadius: 12).fill(.thinMaterial))
    }
    
    var selectModeButton: some View {
        Button {
            withAnimation(reduceMotion ? nil: .easeInOut(duration: 0.2)) {
                viewModel.selectionModeEnabled.toggle()
            }
        } label: {
            Image(systemName: "mappin.circle")
                .symbolVariant(viewModel.selectionModeEnabled ? .fill : .none)
            //                .padding(10)
                .foregroundStyle(.red)
                .frame(width: 60, height: 44)
                .background {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(viewModel.selectionModeEnabled ? Color.red.opacity(0.15) : Color.clear)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select map location")
        .accessibilityValue(
            viewModel.selectionModeEnabled ? "On" : "Off"
        )
        .sensoryFeedback(
            .selection,
            trigger: viewModel.selectionModeEnabled
        )
    }
    
    var currentLocationButton: some View {
        Button {
            locationManager.requestPermissionAccess(onAuthorize: {
                if let coordinate = locationManager.currentCoordinate {
                    viewModel.zoomToLocation(coordinate)
                }
            }, onUnauthorized: { alertItem in
                viewModel.alertItem = alertItem
            })
        } label: {
            Image(systemName: "location")
        }
    }
    
    var zoomToTargetButton: some View {
        Button {
            if let coordinate = viewModel.targetLocationCoordinate {
                viewModel.zoomToLocation(coordinate)
            } else {
                viewModel.alertItem = AlertItem(title: "", message: "Please select a target location by tapping on the map with selection mode activated")
            }
        } label: {
            Image(systemName: "location").foregroundStyle(.red)
        }
    }
    
    var saveLocationButton: some View {
        Button {
            if let coordinate = viewModel.targetLocationCoordinate {
                saveLocationView = SaveLocationView(coordinate: coordinate, onCollapse: {
                    self.saveLocationView = nil
                })
            }
            else {
                viewModel.alertItem = AlertItem(title: "Error", message: "Please select a location by tapping on the screen before saving")
            }
        } label:  {
            Image(systemName: "bookmark")
                .foregroundStyle(.red)
                .background(RoundedRectangle(cornerRadius: 12).fill(.thinMaterial))
                .frame(width: 60, height: 44)
        }
    }
    
    var operationsButtonsSection: some View {
        HStack(spacing: 0) {
            Button {
                viewModel.presentFilterSheet = true
            } label: {
                Label("Filter", systemImage: "line.3.horizontal.decrease")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            Divider()
                .frame(height: 24)
            
            Button {
                viewModel.presentResultsSheet = true
            } label: {
                Label("Results", systemImage: "list.bullet")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            //            .contentShape(Rectangle())
            //            .frame(width: 150)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.primary)
        .background(.regularMaterial)
        .cornerRadius(22)
        //        .clipShape(Capsule())
//        .padding(5)
        .frame(maxWidth: 340)
        .overlay(
            Capsule().strokeBorder(.black.opacity(0.4), lineWidth: 1.5)
        )
        //        .fixedSize(horizontal: false, vertical: true)
    }
}

struct RestaurantPin: View {
    var color: Color = .purple
    var icon: String = "star.fill"
    
    var body: some View {
        VStack(spacing: -1) {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 20, height: 20)
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
            }
            
            Image(systemName: "triangle.fill")
                .resizable()
                .frame(width: 8, height: 6)
                .rotationEffect(.degrees(180))
                .foregroundStyle(color)
            
            Ellipse()
                .fill(.black.opacity(0.2))
                .frame(width: 14, height: 4)
                .offset(y: 1)
        }
    }
}

struct TargetPin: View {
    var body: some View {
        ZStack {
            // Outer White Ring / Shadow Base
            Circle()
                .fill(.white)
                .frame(width: 20, height: 20)
                .shadow(color: .black.opacity(0.15), radius: 3, y: 1)
            
            // Inner Red Center Dot
            Circle()
                .fill(Color.red)
                .frame(width: 15, height: 15)
        }
    }
}

//struct popupNote: View {
//    var present: Bool
//    var message: String
//
//    var body: some View {
//        Text(message)
//            .padding(10)
//            .background(RoundedRectangle(cornerRadius: 5).fill(.black.opacity(0.6)))
//            .foregroundStyle(.white)
//    }
//}

#Preview {
    MapView()
}
