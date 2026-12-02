//
//  MealScoutApp.swift
//  MealScout
//
//  Created by CLChou on 2026/9/22.
//

import SwiftUI
import UIKit
import FirebaseCore

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        return true
    }
}

@main
struct MealScoutApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @AppStorage("isDarkMode") private var isDarkMode = false
    @State private var session: AccountSession

    init() {
        FirebaseApp.configure()
        _session = State(initialValue: AccountSession())
    }

    var body: some Scene {
        WindowGroup {
            MapView()
                .preferredColorScheme(isDarkMode ? .dark : .light)
                .environment(session)
        }
    }
}

