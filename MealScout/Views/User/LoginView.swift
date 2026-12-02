//
//  AccountView.swift
//  MealScout
//
//  Created by CLChou on 2026/11/27.
//

import SwiftUI

struct LoginView: View {
    @Environment(AccountSession.self) private var session
    @Environment(\.dismiss) private var dismiss
    
    @State private var viewModel = LoginViewModel()
    
    var accountOptionsBar: some View {
        Section {
            Text("Welcome to MealScout")
                .font(.title2.bold())
            Text("Browse restaurants as a guest, or sign in to write reviews.")
                .foregroundStyle(.secondary)
            Picker("Account action", selection: $viewModel.createAccount) {
                Text("Log in").tag(false)
                Text("Sign up").tag(true)
            }
            .pickerStyle(.segmented)
        }
    }
    
    var accountDetailsSection: some View {
        Section("Account details") {
            TextField("Email", text: $viewModel.email)
                .textContentType(.username)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityIdentifier("account.email")
            SecureField("Password", text: $viewModel.password)
                .textContentType(viewModel.createAccount ? .newPassword : .password)
                .accessibilityIdentifier("account.password")
            if viewModel.createAccount {
                SecureField("Confirm password", text: $viewModel.repeatPassword)
                    .textContentType(.newPassword)
                Text("Use at least 6 characters.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
    }
    
    var accountOperationsSection: some View {
        Section {
            Button(viewModel.createAccount ? "Create account" : "Log in") {
                Task { await viewModel.submit(session: session) }
            }
            .accessibilityIdentifier("account.submit")
            if !viewModel.createAccount {
                Button("Forgot password?") { Task { await viewModel.resetPassword(session: session) } }
            }
            if viewModel.isBusy {
                HStack{
                    Spacer()
                    ProgressView("Please wait…")
                    Spacer()
                }
            }
        }
    }
    
    var body: some View {
        Form {
            accountOptionsBar
            accountDetailsSection
            accountOperationsSection
        }
        .disabled(viewModel.isBusy)
        .resultAlert(alertItem: $viewModel.alertItem)
        .onAppear {
            viewModel.resetArgs()
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }.disabled(viewModel.isBusy)
            }
        }
        .interactiveDismissDisabled(viewModel.isBusy)
        .onChange(of: viewModel.createAccount) { _, _ in
            viewModel.resetArgs()
        }
    }
}

#Preview {
    AccountView()
}
