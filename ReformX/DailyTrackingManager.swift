//
//  DailyTrackingManager.swift
//  ReformX
//
//  Manages daily calorie tracking with goal calories and remaining calories
//

import SwiftUI
import Combine
import FirebaseFirestore

class DailyTrackingManager: ObservableObject {
    @Published var currentDay: DailyTracking?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    private let authManager = AuthenticationManager.shared
    
    // MARK: - Daily Tracking Data Structure
    
    struct DailyTracking: Codable, Identifiable {
        let id: String // YYYY-MM-DD format
        let date: Date
        let goalCalories: Int
        let totalCaloriesEaten: Int
        let createdAt: Date
        let updatedAt: Date
        
        // Computed property for remaining calories
        var remainingCalories: Int {
            return goalCalories - totalCaloriesEaten
        }
        
        // Computed property for percentage of goal reached
        var goalProgress: Double {
            guard goalCalories > 0 else { return 0 }
            return min(Double(totalCaloriesEaten) / Double(goalCalories), 1.0)
        }
        
        // Computed property for progress color
        var progressColor: String {
            if goalProgress >= 1.0 {
                return "red" // Over goal
            } else if goalProgress >= 0.8 {
                return "orange" // Close to goal
            } else if goalProgress >= 0.6 {
                return "yellow" // Good progress
            } else {
                return "green" // Under goal
            }
        }
    }
    
    
    // MARK: - Initialization
    
    init() {
        loadCurrentDay()
        
        // Listen for goal calories updates
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("GoalCaloriesUpdated"),
            object: nil,
            queue: .main
        ) { [weak self] notification in
            if let newGoalCalories = notification.userInfo?["newGoalCalories"] as? Int {
                self?.updateGoalCalories(newGoalCalories: newGoalCalories) { success, error in
                    if success {
                        print("✅ DailyTrackingManager: Updated today's goal calories to \(newGoalCalories)")
                    } else {
                        print("❌ DailyTrackingManager: Failed to update goal calories: \(error ?? "Unknown error")")
                    }
                }
            }
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Public Methods
    
    /// Loads the current day's tracking data
    func loadCurrentDay() {
        guard let uid = authManager.currentUser?.id,
              let user = authManager.currentUser else {
            print("❌ DailyTrackingManager: User not authenticated")
            errorMessage = "User not authenticated"
            return
        }
        
        print("🔥 DailyTrackingManager: Loading current day for user: \(uid)")
        print("🔥 DailyTrackingManager: User goal calories: \(user.goalCalories ?? -1)")
        
        guard let goalCalories = user.goalCalories else {
            print("❌ DailyTrackingManager: No calorie goal set for user")
            errorMessage = "No calorie goal set. Please complete onboarding."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let today = getTodayString()
        
        db.collection("users").document(uid).collection("days").document(today).getDocument { [weak self] document, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                
                if let document = document, document.exists,
                   let data = document.data() {
                    // Load existing day data
                    do {
                        let dayTracking = try self?.createDailyTrackingFromFirestoreData(data, dateString: today, goalCalories: goalCalories)
                        self?.currentDay = dayTracking
                        print("🔥 DailyTrackingManager: Loaded existing day with \(dayTracking?.totalCaloriesEaten ?? 0) calories consumed")
                    } catch {
                        self?.errorMessage = "Failed to parse daily tracking data: \(error.localizedDescription)"
                    }
                } else {
                    // Create new day with goal calories from user profile
                    self?.createNewDay(goalCalories: goalCalories)
                }
            }
        }
    }
    
    /// Adds calories to today's total
    func addCalories(_ calories: Int, completion: @escaping (Bool, String?) -> Void) {
        guard let uid = authManager.currentUser?.id,
              let currentDay = currentDay else {
            completion(false, "User not authenticated or no current day loaded")
            return
        }
        
        let newTotalCalories = currentDay.totalCaloriesEaten + calories
        
        let updatedDay = DailyTracking(
            id: currentDay.id,
            date: currentDay.date,
            goalCalories: currentDay.goalCalories,
            totalCaloriesEaten: newTotalCalories,
            createdAt: currentDay.createdAt,
            updatedAt: Date()
        )
        
        // Update Firestore
        saveDailyTracking(updatedDay) { [weak self] success, errorMessage in
            if success {
                self?.currentDay = updatedDay
                print("🔥 DailyTrackingManager: Added \(calories) calories. New total: \(newTotalCalories)")
            }
            completion(success, errorMessage)
        }
    }
    
    /// Removes calories from today's total
    func removeCalories(_ calories: Int, completion: @escaping (Bool, String?) -> Void) {
        guard let uid = authManager.currentUser?.id,
              let currentDay = currentDay else {
            completion(false, "User not authenticated or no current day loaded")
            return
        }
        
        let newTotalCalories = max(0, currentDay.totalCaloriesEaten - calories)
        
        let updatedDay = DailyTracking(
            id: currentDay.id,
            date: currentDay.date,
            goalCalories: currentDay.goalCalories,
            totalCaloriesEaten: newTotalCalories,
            createdAt: currentDay.createdAt,
            updatedAt: Date()
        )
        
        // Update Firestore
        saveDailyTracking(updatedDay) { [weak self] success, errorMessage in
            if success {
                self?.currentDay = updatedDay
                print("🔥 DailyTrackingManager: Removed \(calories) calories. New total: \(newTotalCalories)")
            }
            completion(success, errorMessage)
        }
    }
    
    /// Sets the total calories for today
    func setTodayCalories(_ calories: Int, completion: @escaping (Bool, String?) -> Void) {
        guard let uid = authManager.currentUser?.id,
              let currentDay = currentDay else {
            completion(false, "User not authenticated or no current day loaded")
            return
        }
        
        let updatedDay = DailyTracking(
            id: currentDay.id,
            date: currentDay.date,
            goalCalories: currentDay.goalCalories,
            totalCaloriesEaten: max(0, calories),
            createdAt: currentDay.createdAt,
            updatedAt: Date()
        )
        
        // Update Firestore
        saveDailyTracking(updatedDay) { [weak self] success, errorMessage in
            if success {
                self?.currentDay = updatedDay
                print("🔥 DailyTrackingManager: Set today's calories to \(calories)")
            }
            completion(success, errorMessage)
        }
    }
    
    /// Updates the goal calories for today's tracking (called when user's goal calories change)
    func updateGoalCalories(newGoalCalories: Int, completion: @escaping (Bool, String?) -> Void) {
        guard let uid = authManager.currentUser?.id,
              let currentDay = currentDay else {
            completion(false, "User not authenticated or no current day loaded")
            return
        }
        
        let updatedDay = DailyTracking(
            id: currentDay.id,
            date: currentDay.date,
            goalCalories: newGoalCalories,
            totalCaloriesEaten: currentDay.totalCaloriesEaten,
            createdAt: currentDay.createdAt,
            updatedAt: Date()
        )
        
        // Update Firestore
        saveDailyTracking(updatedDay) { [weak self] success, errorMessage in
            if success {
                self?.currentDay = updatedDay
                print("🔥 DailyTrackingManager: Updated goal calories from \(currentDay.goalCalories) to \(newGoalCalories)")
            }
            completion(success, errorMessage)
        }
    }
    
    /// Gets tracking data for a specific date
    func getTrackingForDate(_ date: Date, completion: @escaping (DailyTracking?, String?) -> Void) {
        guard let uid = authManager.currentUser?.id,
              let user = authManager.currentUser,
              let goalCalories = user.goalCalories else {
            completion(nil, "User not authenticated or no calorie goal set")
            return
        }
        
        let dateString = getDateString(from: date)
        
        db.collection("users").document(uid).collection("days").document(dateString).getDocument { document, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(nil, error.localizedDescription)
                    return
                }
                
                if let document = document, document.exists,
                   let data = document.data() {
                    do {
                        let dayTracking = try self.createDailyTrackingFromFirestoreData(data, dateString: dateString, goalCalories: goalCalories)
                        completion(dayTracking, nil)
                    } catch {
                        completion(nil, "Failed to parse daily tracking data: \(error.localizedDescription)")
                    }
                } else {
                    // Return nil if no data exists for this date
                    completion(nil, nil)
                }
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func createNewDay(goalCalories: Int) {
        let today = Date()
        let dateString = getTodayString()
        
        let newDay = DailyTracking(
            id: dateString,
            date: today,
            goalCalories: goalCalories,
            totalCaloriesEaten: 0,
            createdAt: today,
            updatedAt: today
        )
        
        print("🔥 DailyTrackingManager: Creating new day with goal calories: \(goalCalories)")
        
        saveDailyTracking(newDay) { [weak self] success, errorMessage in
            if success {
                self?.currentDay = newDay
                print("🔥 DailyTrackingManager: New day created successfully")
            } else {
                self?.errorMessage = errorMessage
            }
        }
    }
    
    private func saveDailyTracking(_ dayTracking: DailyTracking, completion: @escaping (Bool, String?) -> Void) {
        guard let uid = authManager.currentUser?.id else {
            completion(false, "User not authenticated")
            return
        }
        
        do {
            let data = try createFirestoreData(from: dayTracking)
            
            db.collection("users").document(uid).collection("days").document(dayTracking.id).setData(data) { error in
                DispatchQueue.main.async {
                    if let error = error {
                        completion(false, error.localizedDescription)
                    } else {
                        completion(true, nil)
                    }
                }
            }
        } catch {
            completion(false, "Failed to serialize daily tracking data: \(error.localizedDescription)")
        }
    }
    
    private func createDailyTrackingFromFirestoreData(_ data: [String: Any], dateString: String, goalCalories: Int) throws -> DailyTracking {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        guard let date = dateFormatter.date(from: dateString),
              let totalCaloriesEaten = data["totalCaloriesEaten"] as? Int,
              let createdAt = (data["createdAt"] as? Timestamp)?.dateValue(),
              let updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() else {
            throw NSError(domain: "DailyTrackingParsingError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing required daily tracking data"])
        }
        
        return DailyTracking(
            id: dateString,
            date: date,
            goalCalories: goalCalories,
            totalCaloriesEaten: totalCaloriesEaten,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
    
    
    private func createFirestoreData(from dayTracking: DailyTracking) throws -> [String: Any] {
        return [
            "goalCalories": dayTracking.goalCalories,
            "totalCaloriesEaten": dayTracking.totalCaloriesEaten,
            "createdAt": Timestamp(date: dayTracking.createdAt),
            "updatedAt": Timestamp(date: dayTracking.updatedAt)
        ]
    }
    
    private func getTodayString() -> String {
        return getDateString(from: Date())
    }
    
    private func getDateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

// MARK: - Extensions

extension DailyTrackingManager {
    
    /// Gets total calories consumed today
    func getTotalCaloriesToday() -> Int {
        return currentDay?.totalCaloriesEaten ?? 0
    }
    
    /// Gets remaining calories for today
    func getRemainingCaloriesToday() -> Int {
        return currentDay?.remainingCalories ?? 0
    }
    
    /// Gets goal calories for today
    func getGoalCaloriesToday() -> Int {
        // First try to get from current day tracking
        if let currentDay = currentDay {
            print("🔥 DailyTrackingManager: Getting goal calories from current day: \(currentDay.goalCalories)")
            return currentDay.goalCalories
        }
        
        // Fallback to user profile goal calories
        let userGoalCalories = authManager.currentUser?.goalCalories ?? 0
        print("🔥 DailyTrackingManager: Getting goal calories from user profile: \(userGoalCalories)")
        return userGoalCalories
    }
    
    /// Checks if user has exceeded their daily goal
    func hasExceededGoal() -> Bool {
        return getRemainingCaloriesToday() < 0
    }
    
    /// Gets progress percentage (0.0 to 1.0)
    func getProgressPercentage() -> Double {
        return currentDay?.goalProgress ?? 0.0
    }
}
