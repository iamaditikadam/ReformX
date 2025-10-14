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
        
        print("🔥 saveUserData: Saving stage 1 data for uid: \(uid)")
        print("🔥 saveUserData: Data to save: \(userData)")
        
        db.collection("users").document(uid).setData(userData, merge: true) { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ saveUserData: Firestore error: \(error.localizedDescription)")
                    completion(false, error.localizedDescription)
                } else {
                    print("✅ saveUserData: Stage 1 data saved successfully, refreshing user data")
                    // Refresh user data
                    self.fetchUserData(uid: uid) { success in
                        print("🔥 saveUserData: fetchUserData completion: success=\(success)")
                        completion(success, success ? nil : "Failed to refresh user data")
                    }
                }
            }
        }
    }
    
    func saveUserData(stage2Data: [String: Any], completion: @escaping (Bool, String?) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("❌ saveUserData: No authenticated user")
            completion(false, "No authenticated user")
            return
        }
        
        var userData = stage2Data
        userData["updatedAt"] = Timestamp(date: Date())
        
        print("🔥 saveUserData: Saving stage 2 data for uid: \(uid)")
        print("🔥 saveUserData: Data to save: \(userData)")
        
        // Check if this update includes data that affects calorie calculation
        let affectsCalorieCalculation = userData["heightCm"] != nil || 
                                       userData["weightKg"] != nil || 
                                       userData["activityLevel"] != nil || 
                                       userData["goal"] != nil
        
        if affectsCalorieCalculation {
            print("🔥 saveUserData: Stage 2 data affects calorie calculation, will recalculate")
        }
        
        db.collection("users").document(uid).setData(userData, merge: true) { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ saveUserData: Firestore error: \(error.localizedDescription)")
                    completion(false, error.localizedDescription)
                } else {
                    print("✅ saveUserData: Stage 2 data saved successfully")
                    
                    // If this affects calorie calculation, recalculate goal calories
                    if affectsCalorieCalculation {
                        print("🔥 saveUserData: Recalculating goal calories after stage 2 update")
                        self.recalculateAndUpdateGoalCalories { success, errorMessage in
                            if success {
                                print("✅ saveUserData: Goal calories recalculated successfully")
                                completion(true, nil)
                            } else {
                                print("❌ saveUserData: Failed to recalculate goal calories: \(errorMessage ?? "Unknown error")")
                                completion(false, errorMessage)
                            }
                        }
                    } else {
                        // Just refresh user data
                        self.fetchUserData(uid: uid) { success in
                            completion(success, success ? nil : "Failed to refresh user data")
                        }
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
        
        // Calculate calorie goal before saving
        if let calculatedGoalCalories = calculateGoalCalories(from: stage2Data) {
            var userData = stage2Data
            userData["goalCalories"] = calculatedGoalCalories
            userData["onboardingCompleted"] = true
            userData["updatedAt"] = Timestamp(date: Date())
            
            print("🔥 AuthenticationManager: Saving onboarding data:")
            print("📊 Goal Calories: \(calculatedGoalCalories)")
            print("📊 Dietary Requirements: \(stage2Data["dietaryRequirements"] ?? "nil")")
            print("📊 Goal: \(stage2Data["goal"] ?? "nil")")
            print("📊 Activity Level: \(stage2Data["activityLevel"] ?? "nil")")
            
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
        } else {
            completion(false, "Failed to calculate calorie goal")
        }
    }
    
    private func calculateGoalCalories(from stage2Data: [String: Any]) -> Int? {
        // Get current user data for stage 1 information
        guard let currentUser = currentUser else {
            print("❌ No current user for calorie calculation")
            return nil
        }
        
        // Extract stage 2 data
        guard let heightCm = stage2Data["heightCm"] as? Double,
              let weightKg = stage2Data["weightKg"] as? Double,
              let activityLevelString = stage2Data["activityLevel"] as? String,
              let goalString = stage2Data["goal"] as? String,
              let gender = currentUser.gender,
              let activityLevel = CalorieCalculator.activityLevel(from: activityLevelString),
              let goal = CalorieCalculator.goal(from: goalString) else {
            print("❌ Missing required data for calorie calculation")
            return nil
        }
        
        // Parse date of birth
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        guard let dateOfBirth = dateFormatter.date(from: currentUser.dob) else {
            print("❌ Invalid date of birth format: \(currentUser.dob)")
            return nil
        }
        
        // Create user data for calculation
        let userData = CalorieCalculator.UserData(
            gender: gender,
            dateOfBirth: dateOfBirth,
            heightCm: heightCm,
            weightKg: weightKg,
            activityLevel: activityLevel,
            goal: goal
        )
        
        // Calculate goal calories
        let result = CalorieCalculator.calculateDailyCalorieTarget(for: userData)
        
        // Print calculation breakdown for debugging
        CalorieCalculator.printCalculationBreakdown(result, userData: userData)
        
        // Validate the result
        guard CalorieCalculator.validateCalorieTarget(result.goalCalories) else {
            print("❌ Calculated calorie target is outside valid range: \(result.goalCalories)")
            return nil
        }
        
        return result.goalCalories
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
    
    /// Manually refresh user data from Firestore
    func refreshUserData() {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("❌ Cannot refresh user data: No authenticated user")
            return
        }
        
        print("🔥 Manually refreshing user data for uid: \(uid)")
        fetchUserData(uid: uid) { success in
            if success {
                print("✅ User data refreshed successfully")
            } else {
                print("❌ Failed to refresh user data")
            }
        }
    }
    
    /// Recalculates and updates goal calories for the current user
    func recalculateAndUpdateGoalCalories(completion: @escaping (Bool, String?) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid,
              let user = currentUser else {
            completion(false, "User not authenticated")
            return
        }
        
        // Check if we have all required data for calculation
        guard let heightCm = user.heightCm,
              let weightKg = user.weightKg,
              let activityLevelString = user.activityLevel,
              let goalString = user.goal,
              let gender = user.gender,
              let activityLevel = CalorieCalculator.activityLevel(from: activityLevelString),
              let goal = CalorieCalculator.goal(from: goalString) else {
            completion(false, "Missing required data for calorie calculation")
            return
        }
        
        // Parse date of birth
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        guard let dateOfBirth = dateFormatter.date(from: user.dob) else {
            completion(false, "Invalid date of birth format")
            return
        }
        
        // Create user data for calculation
        let userData = CalorieCalculator.UserData(
            gender: gender,
            dateOfBirth: dateOfBirth,
            heightCm: heightCm,
            weightKg: weightKg,
            activityLevel: activityLevel,
            goal: goal
        )
        
        // Calculate new goal calories
        let result = CalorieCalculator.calculateDailyCalorieTarget(for: userData)
        
        // Print calculation breakdown for debugging
        CalorieCalculator.printCalculationBreakdown(result, userData: userData)
        
        // Validate the result
        guard CalorieCalculator.validateCalorieTarget(result.goalCalories) else {
            completion(false, "Calculated calorie target is outside valid range: \(result.goalCalories)")
            return
        }
        
        // Update the goal calories in Firestore
        let updateData: [String: Any] = [
            "goalCalories": result.goalCalories,
            "updatedAt": Timestamp(date: Date())
        ]
        
        print("🔥 Updating goal calories from \(user.goalCalories ?? -1) to \(result.goalCalories)")
        
        db.collection("users").document(uid).setData(updateData, merge: true) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, error.localizedDescription)
                } else {
                    // Refresh user data to get the updated goal calories
                    self?.fetchUserData(uid: uid) { success in
                        if success {
                            // Notify any listeners that goal calories have been updated
                            // This could be used by DailyTrackingManager to update today's tracking
                            NotificationCenter.default.post(
                                name: NSNotification.Name("GoalCaloriesUpdated"),
                                object: nil,
                                userInfo: ["newGoalCalories": result.goalCalories]
                            )
                        }
                        completion(success, success ? nil : "Failed to refresh user data")
                    }
                }
            }
        }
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
                    print("🔥 fetchUserData: Retrieved user with goalCalories: \(user?.goalCalories ?? -1)")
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
            dietaryRequirements: {
                let requirements = data["dietaryRequirements"]
                print("🔍 AuthenticationManager: Raw dietaryRequirements from Firestore: \(requirements ?? "nil")")
                if let array = requirements as? [String] {
                    print("🔍 AuthenticationManager: Parsed as array: \(array)")
                    return array
                } else if let string = requirements as? String {
                    print("🔍 AuthenticationManager: Parsed as string, converting to array: \([string])")
                    return [string]
                } else {
                    print("🔍 AuthenticationManager: Could not parse dietaryRequirements")
                    return nil
                }
            }(),
            goalCalories: data["goalCalories"] as? Int,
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
    let goalCalories: Int? // calculated daily calorie target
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

