//
//  LocalStorageManager.swift
//  ReformX
//
//  Authors: Sumit Sharma, Aditi Kadam
//  Description: Local persistence (UserDefaults) for meal and workout plans.
//

import Foundation
import SwiftUI
import WidgetKit

// MARK: - Local Storage Manager

/// Manages local persistence for meal and workout plans using UserDefaults.
///
/// `LocalStorageManager` provides a centralized way to persist and retrieve meal plans and
/// workout data locally on the device. It uses `UserDefaults` for simple key-value storage
/// and implements the singleton pattern for consistent access throughout the app.
///
/// ## Key Features
/// - **Meal Plan Storage**: Save and retrieve generated meal plans
/// - **Workout Plan Storage**: Store workout routines with completion state
/// - **Data Persistence**: Automatic saving and loading of user data
/// - **Offline Support**: Works without internet connection
/// - **Data Validation**: Ensures data integrity during storage operations
///
/// ## Usage
/// ```swift
/// let storageManager = LocalStorageManager.shared
///
/// // Save a meal plan
/// storageManager.saveMealPlan(mealPlan)
///
/// // Retrieve current meal plan
/// if let currentPlan = storageManager.getCurrentMealPlan() {
///     // Use the meal plan
/// }
///
/// // Save workout with completion state
/// storageManager.saveWorkoutPlan(workout, exercises: exercises)
/// ```
///
/// ## Storage Keys
/// - `currentMealPlan`: Stores the current active meal plan
/// - `savedMealPlans`: Stores historical meal plans
/// - `currentWorkoutPlan`: Stores the current active workout plan
/// - `savedWorkoutPlans`: Stores historical workout plans
///
/// - Important: All operations are synchronous and should be called on the main queue.
/// - Note: Data is automatically encoded/decoded using the `Codable` protocol.
class LocalStorageManager: ObservableObject {
    static let shared = LocalStorageManager()
    
    private let userDefaults = UserDefaults.standard
    private let sharedDefaults = UserDefaults(suiteName: "group.com.test.ReformX")
    
    // MARK: - Storage Keys
    private enum StorageKeys {
        static let mealPlans = "saved_meal_plans"
        static let workoutPlans = "saved_workout_plans"
        static let currentMealPlan = "current_meal_plan"
        static let currentWorkoutPlan = "current_workout_plan"
    }
    
    private init() {}
    
    // MARK: - Meal Plan Storage
    
    func saveMealPlan(_ mealPlan: MealPlanResponse) {
        print("💾 LocalStorageManager: Attempting to save meal plan...")
        print("💾 Meal plan ID: \(mealPlan.planId ?? "unknown")")
        print("💾 Number of meals: \(mealPlan.meals.count)")
        
        do {
            let data = try JSONEncoder().encode(mealPlan)
            userDefaults.set(data, forKey: StorageKeys.currentMealPlan)
            print("💾 Successfully saved current meal plan to UserDefaults")
            
            // Also add to saved meal plans list
            var savedPlans = getSavedMealPlans()
            savedPlans.append(mealPlan)
            saveMealPlans(savedPlans)
            print("💾 Successfully added to saved meal plans list")
            
            print("✅ LocalStorageManager: Meal plan saved successfully!")
        } catch {
            print("❌ Failed to save meal plan: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
        }
    }
    
    func getCurrentMealPlan() -> MealPlanResponse? {
        print("💾 LocalStorageManager: Attempting to load current meal plan...")
        
        guard let data = userDefaults.data(forKey: StorageKeys.currentMealPlan) else {
            print("💾 No current meal plan found in storage")
            return nil
        }
        
        do {
            let mealPlan = try JSONDecoder().decode(MealPlanResponse.self, from: data)
            print("💾 Successfully loaded current meal plan with ID: \(mealPlan.planId ?? "unknown")")
            print("💾 Meal plan has \(mealPlan.meals.count) meals")
            return mealPlan
        } catch {
            print("❌ Failed to load current meal plan: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
            return nil
        }
    }
    
    func getSavedMealPlans() -> [MealPlanResponse] {
        guard let data = userDefaults.data(forKey: StorageKeys.mealPlans) else {
            return []
        }
        
        do {
            let plans = try JSONDecoder().decode([MealPlanResponse].self, from: data)
            print("💾 Loaded \(plans.count) saved meal plans")
            return plans
        } catch {
            print("❌ Failed to load saved meal plans: \(error)")
            return []
        }
    }
    
    private func saveMealPlans(_ plans: [MealPlanResponse]) {
        do {
            let data = try JSONEncoder().encode(plans)
            userDefaults.set(data, forKey: StorageKeys.mealPlans)
        } catch {
            print("❌ Failed to save meal plans list: \(error)")
        }
    }
    
    func clearCurrentMealPlan() {
        userDefaults.removeObject(forKey: StorageKeys.currentMealPlan)
        print("💾 Cleared current meal plan")
    }
    
    // MARK: - Workout Plan Storage
    
    func saveWorkoutPlan(_ workout: WorkoutResponse, exercises: [WorkoutExercise]) {
        print("💾 LocalStorageManager: Attempting to save workout plan...")
        print("💾 Workout ID: \(workout.workoutId)")
        print("💾 Workout type: \(workout.workoutType)")
        print("💾 Number of exercises: \(exercises.count)")
        
        do {
            // Create a wrapper that includes the exercises with completion state
            let workoutWithState = WorkoutWithState(
                workout: workout,
                exercises: exercises
            )
            
            let data = try JSONEncoder().encode(workoutWithState)
            userDefaults.set(data, forKey: StorageKeys.currentWorkoutPlan)
            print("💾 Successfully saved current workout plan to UserDefaults")
            
            // Also add to saved workout plans list
            var savedPlans = getSavedWorkoutPlans()
            savedPlans.append(workoutWithState)
            saveWorkoutPlans(savedPlans)
            print("💾 Successfully added to saved workout plans list")
            
            print("✅ LocalStorageManager: Workout plan saved successfully!")
        } catch {
            print("❌ Failed to save workout plan: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
        }
    }
    
    func getCurrentWorkoutPlan() -> WorkoutWithState? {
        print("💾 LocalStorageManager: Attempting to load current workout plan...")
        
        guard let data = userDefaults.data(forKey: StorageKeys.currentWorkoutPlan) else {
            print("💾 No current workout plan found in storage")
            return nil
        }
        
        do {
            let workoutWithState = try JSONDecoder().decode(WorkoutWithState.self, from: data)
            print("💾 Successfully loaded current workout plan with ID: \(workoutWithState.workout.workoutId)")
            print("💾 Workout type: \(workoutWithState.workout.workoutType)")
            print("💾 Number of exercises: \(workoutWithState.exercises.count)")
            return workoutWithState
        } catch {
            print("❌ Failed to load current workout plan: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
            return nil
        }
    }
    
    func getSavedWorkoutPlans() -> [WorkoutWithState] {
        guard let data = userDefaults.data(forKey: StorageKeys.workoutPlans) else {
            return []
        }
        
        do {
            let plans = try JSONDecoder().decode([WorkoutWithState].self, from: data)
            print("💾 Loaded \(plans.count) saved workout plans")
            return plans
        } catch {
            print("❌ Failed to load saved workout plans: \(error)")
            return []
        }
    }
    
    private func saveWorkoutPlans(_ plans: [WorkoutWithState]) {
        do {
            let data = try JSONEncoder().encode(plans)
            userDefaults.set(data, forKey: StorageKeys.workoutPlans)
        } catch {
            print("❌ Failed to save workout plans list: \(error)")
        }
    }
    
    func clearCurrentWorkoutPlan() {
        userDefaults.removeObject(forKey: StorageKeys.currentWorkoutPlan)
        print("💾 Cleared current workout plan")
    }
    
    // MARK: - General Storage Management
    
    func clearAllData() {
        userDefaults.removeObject(forKey: StorageKeys.mealPlans)
        userDefaults.removeObject(forKey: StorageKeys.workoutPlans)
        userDefaults.removeObject(forKey: StorageKeys.currentMealPlan)
        userDefaults.removeObject(forKey: StorageKeys.currentWorkoutPlan)
        print("💾 Cleared all stored data")
    }
    
    // MARK: - Widget Data Updates
    
    /// Updates shared data for the widget extension
    /// - Parameters:
    ///   - caloriesConsumed: Current calories consumed today
    ///   - caloriesGoal: Daily calorie goal
    ///   - carbsCalories: Calories from carbohydrates
    ///   - proteinCalories: Calories from protein
    ///   - fatsCalories: Calories from fats
    func updateWidgetData(caloriesConsumed: Int, caloriesGoal: Int, carbsCalories: Int, proteinCalories: Int, fatsCalories: Int) {
        sharedDefaults?.set(caloriesConsumed, forKey: "dailyCaloriesConsumed")
        sharedDefaults?.set(caloriesGoal, forKey: "calorieGoal")
        sharedDefaults?.set(carbsCalories, forKey: "dailyCarbsCalories")
        sharedDefaults?.set(proteinCalories, forKey: "dailyProteinCalories")
        sharedDefaults?.set(fatsCalories, forKey: "dailyFatsCalories")
        
        // Update widget timeline
        WidgetCenter.shared.reloadTimelines(ofKind: "ReformXWidget")
    }
}

// MARK: - Workout With State

struct WorkoutWithState: Codable, Identifiable {
    let id: UUID
    let workout: WorkoutResponse
    let exercises: [WorkoutExercise]
    let savedAt: String
    
    init(workout: WorkoutResponse, exercises: [WorkoutExercise]) {
        self.id = UUID()
        self.workout = workout
        self.exercises = exercises
        self.savedAt = ISO8601DateFormatter().string(from: Date())
    }
    
    enum CodingKeys: String, CodingKey {
        case id, workout, exercises, savedAt
    }
}

// MARK: - Storage Extensions

extension MealPlanResponse {
    var isRecent: Bool {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: generatedAt) else { return false }
        return Calendar.current.isDateInToday(date) || Calendar.current.isDate(date, equalTo: Date(), toGranularity: .day)
    }
}

extension WorkoutWithState {
    var isRecent: Bool {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: savedAt) else { return false }
        return Calendar.current.isDateInToday(date) || Calendar.current.isDate(date, equalTo: Date(), toGranularity: .day)
    }
}
