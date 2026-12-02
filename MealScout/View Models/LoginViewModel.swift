//
//  AccountViewModel.swift
//  MealScout
//
//  Created by CLChou on 2026/11/23.
//

import Foundation

@Observable
class LoginViewModel {
    var email = ""
    var password = ""
    var repeatPassword = ""
    var showSignout = false
    var createAccount = false
    var isBusy = false
    
    var alertItem: AlertItem? = nil
    let useCase = LoginUseCase()
    
    func submit(session: AccountSession) async {
        isBusy = true
        defer { isBusy = false }
        
        let result = if createAccount {
            await useCase.signUp(session: session, email: email, password: password, repeatPassword: repeatPassword)
        } else {
            await useCase.login(session: session, email: email, password: password)
        }
        
        switch(result) {
        case .success: print("Hello")
        case .failure(let error): alertItem = AlertItem(title: "Error", message: error.localizedDescription)
        }
    }
    
    func resetArgs() {
        password = ""
        repeatPassword = ""
    }
    
    func resetPassword(session: AccountSession) async {
        isBusy = true
        defer { isBusy = false }
        let result = await useCase.resetPassword(session: session, email: email)
        switch(result) {
        case .success: alertItem = AlertItem(title: "Success", message: "Follow the instruction sent to your email")
        case .failure(let error): alertItem = AlertItem(title: "Error", message: error.localizedDescription)
        
        }
    }
}
