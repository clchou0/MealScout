//
//  LoginUseCase.swift
//  MealScout
//
//  Created by CLChou on 2026/11/23.
//

import Foundation
import FirebaseAuth

enum AuthError: LocalizedError {
    case passwordMismatch
    case accountError
    var errorDescription: String? {
        switch self {
        case .passwordMismatch:
            return "The passwords do not match."
        case .accountError:
            return "Account has been registered. Please head to login screen."
        }
    }
}


struct AuthUseCase {
    let userRepository = FirebaseUserRepository()
    func login(session: AccountSession, email: String, password: String) async -> Result<Void, Error> {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            try await session.signIn(email: cleanEmail, password: password)
        }
        catch { return .failure(error) }
        return .success(())
    }
    
    func signUp(session: AccountSession, email: String, password: String, repeatPassword: String) async -> Result<Void, Error> {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard password == repeatPassword else {
            return .failure(AuthError.passwordMismatch)
        }
        do {
            try await session.signUp(email: cleanEmail, password: password)
        }
        
        catch { return .failure(error) }
        return .success(())
    }
    
    func resetPassword(session: AccountSession, email: String) async -> Result<Void, Error> {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            try await session.resetPassword(email: cleanEmail)
        } catch { return .failure(error) }
        return .success(())
    }
}
