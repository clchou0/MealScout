import SwiftUI
import FirebaseAuth
import MapKit

struct AccountView: View {
    @Environment(AccountSession.self) private var session
    @Environment(\.dismiss) private var dismiss
    
    let onNavigate: (CLLocationCoordinate2D) -> Void
    @State private var viewModel = LoginViewModel()
    
    var body: some View {
        NavigationStack {
            if !session.isReady {
                VStack {
                    ProgressView("Loading account…")
                }
            }
            // Logged in
            else if let _ = session.user, let _ = session.appUser {
                ProfileView(onNavigate: onNavigate)
            }
            else {
                LoginView()
            }
        }
        .navigationTitle(session.user == nil ? "Welcome" : "My account")
        
    }
}
