//
//  AuthenticationManager.swift
//  ReformX
//
//  This class manages user authentication state throughout the app.
//  It handles login, logout, and maintains the current user session.
//

import SwiftUI
import Combine
import FirebaseAuth
import FirebaseFirestore

class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    static let shared = AuthenticationManager()
    private let db = Firestore.firestore()
    
    private init() {
        // Listen for Firebase Auth state changes
        _ = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                if let user = user {
                    self?.fetchUserData(uid: user.uid)
                } else {
                    self?.currentUser = nil
                    self?.isAuthenticated = false
                }
            }
        }
    }
    
    // MARK: - Authentication Methods
    
    
    func signInWithPassword(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    let errorCode = AuthErrorCode(_bridgedNSError: error as NSError)
                    var errorMessage = error.localizedDescription
                    
                    // Handle specific error cases
                    if let code = errorCode?.code {
                        switch code {
                        case .userNotFound:
                            errorMessage = "No account found with this email. Please sign up first."
                        case .wrongPassword:
                            errorMessage = "Incorrect password. Please try again."
                        case .invalidEmail:
                            errorMessage = "Please enter a valid email address."
                        case .networkError:
                            errorMessage = "Network error. Please check your connection and try again."
                        default:
                            errorMessage = error.localizedDescription
                        }
                    }
                    
                    completion(false, errorMessage)
                } else if let user = result?.user {
                    // Check if this is a new user or existing user
                    if user.metadata.creationDate == user.metadata.lastSignInDate {
                        // New user - create initial profile
                        self?.createInitialUserProfile(email: email) { success, errorMessage in
                            completion(success, success ? "new_user" : errorMessage)
                        }
                    } else {
                        // Existing user - fetch their data
                        self?.fetchUserData(uid: user.uid) { success in
                            completion(success, success ? "existing_user" : "Failed to fetch user data")
                        }
                    }
                } else {
                    completion(false, "Sign in failed")
                }
            }
        }
    }
    
    func createUserWithPassword(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        print("🔥 createUserWithPassword called with email: \(email)")
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    let errorCode = AuthErrorCode(_bridgedNSError: error as NSError)
                    var errorMessage = error.localizedDescription
                    
                    // Handle specific error cases
                    if let code = errorCode?.code {
                        switch code {
                        case .emailAlreadyInUse:
                            errorMessage = "An account with this email already exists. Please sign in instead."
                        case .weakPassword:
                            errorMessage = "Password is too weak. Please choose a stronger password."
                        case .invalidEmail:
                            errorMessage = "Please enter a valid email address."
                        case .networkError:
                            errorMessage = "Network error. Please check your connection and try again."
                        default:
                            errorMessage = error.localizedDescription
                        }
                    }
                    
                    completion(false, errorMessage)
                } else if let user = result?.user {
                    // Create initial profile for new user
                    self?.createInitialUserProfile(email: email) { success, errorMessage in
                        completion(success, success ? "new_user" : errorMessage)
                    }
                } else {
                    completion(false, "Account creation failed")
                }
            }
        }
    }
    
    func createInitialUserProfile(email: String, completion: @escaping (Bool, String?) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            completion(false, "No authenticated user")
            return
        }
        
        print("🔥 Creating initial user profile for: \(email)")
        
        let userData: [String: Any] = [
            "email": email,
            "displayName": "",
            "dob": "",
            "gender": NSNull(),
            "heightCm": NSNull(),
            "weightKg": NSNull(),
            "activityLevel": NSNull(),
            "goal": NSNull(),
            "dietaryRequirements": NSNull(),
            "onboardingCompleted": false,
            "createdAt": Timestamp(date: Date()),
            "updatedAt": Timestamp(date: Date())
        ]
        
        print("🔥 Creating Firestore document for user: \(uid)")
        print("🔥 User data: \(userData)")
        
        db.collection("users").document(uid).setData(userData) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ Firestore error: \(error.localizedDescription)")
                    print("❌ Error code: \(error._code)")
                    print("❌ Error domain: \(error._domain)")
                    print("❌ Full error: \(error)")
                    completion(false, "Failed to create user profile: \(error.localizedDescription)")
                } else {
                    print("✅ Firestore document created successfully")
                    // Fetch the created user data
                    self?.fetchUserData(uid: uid) { success in
                        completion(success, success ? nil : "Failed to fetch user data")
                    }
                }
            }
        }
    }
    
    func saveUserData(stage1Data: [String: Any], completion: @escaping (Bool, String?) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("❌ saveUserData: No authenticated user")
            completion(false, "No authenticated user")
            return
        }
        
        var userData = stage1Data
        userData["updatedAt"] = Timestamp(date: Date())
        
        print("🔥 saveUserData: Saving data for uid: \(uid)")
        print("🔥 saveUserData: Data to save: \(userData)")
        
        db.collection("users").document(uid).setData(userData, merge: true) { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ saveUserData: Firestore error: \(error.localizedDescription)")
                    completion(false, error.localizedDescription)
                } else {
                    print("✅ saveUserData: Data saved successfully, refreshing user data")
                    // Refresh user data
                    self.fetchUserData(uid: uid) { success in
                        print("🔥 saveUserData: fetchUserData completion: success=\(success)")
                        completion(success, success ? nil : "Failed to refresh user data")
                    }
                }
            }
        }
    }
    
    func completeOnboarding(stage2Data: [String: Any], completion: @escaping (Bool, String?) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            completion(false, "No authenticated user")
            return
        }
        
        var userData = stage2Data
        userData["onboardingCompleted"] = true
        userData["updatedAt"] = Timestamp(date: Date())
        
        db.collection("users").document(uid).setData(userData, merge: true) { error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, error.localizedDescription)
                } else {
                    // Refresh user data
                    self.fetchUserData(uid: uid) { success in
                        completion(success, success ? nil : "Failed to refresh user data")
                    }
                }
            }
        }
    }
    
    func logout() {
        do {
            try Auth.auth().signOut()
            currentUser = nil
            isAuthenticated = false
        } catch {
            print("Error signing out: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Debug Methods
    
    func testFirestoreConnection(completion: @escaping (Bool, String?) -> Void) {
        print("🧪 Testing Firestore connection...")
        print("🧪 Firestore database instance: \(db)")
        
        // Test with a simple write operation
        let testData: [String: Any] = [
            "test": true,
            "timestamp": Timestamp(date: Date())
        ]
        
        db.collection("test").document("connection").setData(testData) { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ Firestore test failed: \(error.localizedDescription)")
                    completion(false, "Firestore test failed: \(error.localizedDescription)")
                } else {
                    print("✅ Firestore connection test successful")
                    completion(true, nil)
                }
            }
        }
    }
    
    func checkFirebaseAuth() {
        print("🔍 Checking Firebase Auth status...")
        print("🔍 Current user: \(Auth.auth().currentUser?.uid ?? "nil")")
        print("🔍 Is authenticated: \(isAuthenticated)")
        print("🔍 Auth state: \(Auth.auth().currentUser != nil ? "Authenticated" : "Not authenticated")")
    }
    
    // MARK: - Private Methods
    
    private func fetchUserData(uid: String, completion: ((Bool) -> Void)? = nil) {
        db.collection("users").document(uid).getDocument { [weak self] document, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error fetching user data: \(error.localizedDescription)")
                    completion?(false)
                    return
                }
                
                guard let document = document, document.exists,
                      let data = document.data() else {
                    print("User document not found")
                    completion?(false)
                    return
                }
                
                do {
                    // Convert Firestore data to User object
                    let user = try self?.createUserFromFirestoreData(data: data, id: uid)
                    self?.currentUser = user
                    self?.isAuthenticated = true
                    completion?(true)
                } catch {
                    print("Error parsing user data: \(error.localizedDescription)")
                    completion?(false)
                }
            }
        }
    }
    
    private func createUserFromFirestoreData(data: [String: Any], id: String) throws -> User {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        guard let email = data["email"] as? String,
              let displayName = data["displayName"] as? String,
              let dob = data["dob"] as? String,
              let createdAt = data["createdAt"] as? Timestamp,
              let updatedAt = data["updatedAt"] as? Timestamp else {
            throw NSError(domain: "UserParsingError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing required user data"])
        }
        
        return User(
            id: id,
            email: email,
            displayName: displayName,
            dob: dob,
            gender: data["gender"] as? String,
            heightCm: data["heightCm"] as? Double,
            weightKg: data["weightKg"] as? Double,
            activityLevel: data["activityLevel"] as? String,
            goal: data["goal"] as? String,
            dietaryRequirements: data["dietaryRequirements"] as? [String],
            onboardingCompleted: data["onboardingCompleted"] as? Bool,
            createdAt: createdAt.dateValue(),
            updatedAt: updatedAt.dateValue()
        )
    }
}

// MARK: - User Model
struct User: Codable, Identifiable {
    let id: String
    let email: String
    let displayName: String
    let dob: String // "YYYY-MM-DD" format
    let gender: String? // "male" | "female" | "other" | "prefer_not_to_say"
    let heightCm: Double? // height in centimeters
    let weightKg: Double? // weight in kilograms
    let activityLevel: String? // "sedentary" | "light" | "moderate" | "active" | "athlete"
    let goal: String? // "lose_weight" | "build_muscle" | "improve_fitness" | "maintain_weight" | "gain_weight"
    let dietaryRequirements: [String]? // ["vegetarian", "vegan", "gluten_free", "dairy_free", "keto", "paleo", "none"]
    let onboardingCompleted: Bool?
    let createdAt: Date
    let updatedAt: Date
    
    // Computed property for backward compatibility
    var fullName: String {
        return displayName
    }
    
    var profileImageURL: String? {
        return nil // We'll add this later if needed
    }
    
    // Check if user has completed onboarding
    var hasCompletedOnboarding: Bool {
        return onboardingCompleted ?? false
    }
}

