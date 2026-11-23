//
//  UserRepository.swift
//  MealScout
//
//  Created by CLChou on 2026/11/23.
//

import Foundation
import Firebase
import FirebaseFirestore

protocol UserRepository {
    func fetch(id: String) async throws -> AppUser
    func saveProfile(_ profile: UserProfile, id: String) async throws
    func savePrivateData(_ privateData: PrivateData, id: String) async throws
}

final class FirebaseUserRepository: UserRepository {
    private let collectionRef = Firestore.firestore().collection("users")
    private func privateDataRef(_ uid: String) -> DocumentReference {
        collectionRef.document(uid).collection("private").document("data")
    }
    
    func fetch(id: String) async throws -> AppUser {
        async let profileSnap = collectionRef.document(id).getDocument()
        async let privateSnap = privateDataRef(id).getDocument()
        let (p, d) = try await (profileSnap, privateSnap)

        let profile = try p.exists
            ? p.data(as: UserProfile.self)
            : UserProfile(displayName: "", countryCode: nil)

        let privateData = try d.exists
            ? d.data(as: PrivateData.self)
            : PrivateData(savedLocations: [], restaurantLists: [])

        return AppUser(id: id, privateData: privateData, profile: profile)
    }
    
    func saveProfile(_ profile: UserProfile, id: String) async throws {
        let data = try Firestore.Encoder().encode(profile)
        try await collectionRef
            .document(id)
            .setData(data, merge: true)
    }
    
    func savePrivateData(_ privateData: PrivateData, id: String) async throws {
        let data = try Firestore.Encoder().encode(privateData)
        try await privateDataRef(id).setData(data)
    }
    
    
}
