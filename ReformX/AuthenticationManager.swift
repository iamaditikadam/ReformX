//
//  AuthenticationManager.swift
//  ReformX
//
//  This class manages user authentication state throughout the app.
//  It handles login, logout, and maintains the current user session.
//

import SwiftUI
import Combine

class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    static let shared = AuthenticationManager()
    
    private init() {
        // Check if user is already logged in (e.g., from UserDefaults)
        checkAuthenticationStatus()
    }
    
    // MARK: - Authentication Methods
    
    func login(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        // Simulate network request
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            // For demo purposes, accept any valid email/password combination
            if self.isValidEmail(email) && password.count >= 6 {
                let user = User(
                    id: UUID().uuidString,
                    email: email,
                    fullName: "Demo User",
                    profileImageURL: nil
                )
                
                self.currentUser = user
                self.isAuthenticated = true
                
                // Save authentication state
                UserDefaults.standard.set(true, forKey: "isAuthenticated")
                UserDefaults.standard.set(email, forKey: "userEmail")
                
                completion(true, nil)
            } else {
                completion(false, "Invalid email or password")
            }
        }
    }
    
    func register(email: String, password: String, fullName: String, completion: @escaping (Bool, String?) -> Void) {
        // Simulate network request
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            // For demo purposes, accept any valid registration
            if self.isValidEmail(email) && password.count >= 6 && !fullName.isEmpty {
                let user = User(
                    id: UUID().uuidString,
                    email: email,
                    fullName: fullName,
                    profileImageURL: nil
                )
                
                self.currentUser = user
                self.isAuthenticated = true
                
                // Save authentication state
                UserDefaults.standard.set(true, forKey: "isAuthenticated")
                UserDefaults.standard.set(email, forKey: "userEmail")
                UserDefaults.standard.set(fullName, forKey: "userFullName")
                
                completion(true, nil)
            } else {
                completion(false, "Invalid registration details")
            }
        }
    }
    
    func logout() {
        currentUser = nil
        isAuthenticated = false
        
        // Clear saved authentication state
        UserDefaults.standard.removeObject(forKey: "isAuthenticated")
        UserDefaults.standard.removeObject(forKey: "userEmail")
        UserDefaults.standard.removeObject(forKey: "userFullName")
    }
    
    // MARK: - Private Methods
    
    private func checkAuthenticationStatus() {
        let isAuth = UserDefaults.standard.bool(forKey: "isAuthenticated")
        let email = UserDefaults.standard.string(forKey: "userEmail")
        let fullName = UserDefaults.standard.string(forKey: "userFullName")
        
        if isAuth, let email = email {
            // Restore user session
            let user = User(
                id: UUID().uuidString,
                email: email,
                fullName: fullName ?? "Demo User",
                profileImageURL: nil
            )
            
            currentUser = user
            isAuthenticated = true
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}

// MARK: - User Model
struct User {
    let id: String
    let email: String
    let fullName: String
    let profileImageURL: String?
}

