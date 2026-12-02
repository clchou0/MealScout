import SwiftUI
import FirebaseAuth

struct AccountView: View {
    @Environment(AccountSession.self) private var session
    @Environment(\.dismiss) private var dismiss
    
    @State private var viewModel = LoginViewModel()
    
    var body: some View {
        NavigationStack {
            if !session.isReady {
                VStack {
                    ProgressView("Loading account…")
                }
            }
            // Logged in
            else if let user = session.user {
                Section("Your account") {
                    Label(user.email ?? "Signed in", systemImage: "person.crop.circle.fill")
                    Text("Your new reviews are linked to this account.")
                        .foregroundStyle(.secondary)
                }
                Section {
                    Button("Log out", role: .destructive) { viewModel.showSignout = true }
                }
            }
            else {
                LoginView()
            }
        }
        .navigationTitle(session.user == nil ? "Welcome" : "My account")
        .confirmationDialog("Log out of MealScout?", isPresented: $viewModel.showSignout, titleVisibility: .visible) {
            Button("Log out", role: .destructive) {
                do {
                    try session.signOut()
                    viewModel.resetArgs()
                }
                catch { viewModel.alertItem = AlertItem(title: "Error", message: error.localizedDescription) }
            }
        }
    }
}
