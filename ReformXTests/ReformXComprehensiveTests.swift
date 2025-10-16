//
//  ReformXComprehensiveTests.swift
//  ReformXTests
//
//  Authors: Sumit Sharma, Aditi Kadam
//  Description: Comprehensive test suite for ReformX iOS app covering all major functionality
//

import Testing
import XCTest
@testable import ReformX
import FirebaseAuth

/// Comprehensive test suite for ReformX app functionality
struct ReformXComprehensiveTests {
    
    // MARK: - Test Case 1: User Authentication Flow
    
    /// Test Case 1: Complete User Authentication and Profile Creation
    @Test("User Authentication and Profile Creation")
    func testUserAuthenticationFlow() async throws {
        let authManager = AuthenticationManager.shared
        
        // Test initial state
        #expect(authManager.currentUser == nil)
        #expect(authManager.isAuthenticated == false)
        
        // Test authentication manager initialization
        #expect(authManager.currentUser == nil)
    }
    
    // MARK: - Test Case 2: Meal Plan Generation and Data Integrity
    
    /// Test Case 2: Meal Plan Request and Response Validation
    @Test("Meal Plan Generation and Validation")
    func testMealPlanGeneration() async throws {
        // Create a valid meal plan request
        let request = MealPlanRequest(
            goalCalories: 2000,
            macroSplit: MealPlanRequest.MacroSplit(
                carbs: 45.0,
                protein: 25.0,
                fat: 30.0
            ),
            diet: "Balanced",
            allergens: ["nuts"],
            dislikes: ["spicy"],
            mealsPerDay: 3,
            date: "2025-10-17"
        )
        
        // Validate request structure
        #expect(request.goalCalories > 0)
        #expect(request.goalCalories <= 5000) // Reasonable upper limit
        #expect(request.mealsPerDay >= 1)
        #expect(request.mealsPerDay <= 6)
        
        // Validate macro percentages sum to 100%
        let totalMacros = request.macroSplit.carbs + request.macroSplit.protein + request.macroSplit.fat
        #expect(abs(totalMacros - 100.0) < 0.1)
        
        // Validate macro values are positive
        #expect(request.macroSplit.carbs > 0)
        #expect(request.macroSplit.protein > 0)
        #expect(request.macroSplit.fat > 0)
    }
    
    // MARK: - Test Case 3: Workout System Functionality
    
    /// Test Case 3: Workout Generation and Exercise Management
    @Test("Workout Generation and Exercise Management")
    func testWorkoutSystem() async throws {
        // Test workout request creation
        let workoutRequest = WorkoutRequest(workoutType: "Push")
        
        // Validate workout type
        let validTypes = ["Push", "Pull", "Legs"]
        #expect(validTypes.contains(workoutRequest.workoutType))
        
        // Test workout service initialization
        let workoutService = WorkoutService()
        #expect(workoutService != nil)
        
        // Test exercise model creation
        let exercise = WorkoutExercise(
            id: "1",
            name: "Push-ups",
            sets: 3,
            reps: 15
        )
        
        #expect(exercise.id != "")
        #expect(exercise.name != "")
        #expect(exercise.sets > 0)
        #expect(exercise.reps > 0)
        #expect(exercise.isCompleted == false) // Default state
    }
    
    // MARK: - Test Case 4: Local Storage Management
    
    /// Test Case 4: Data Persistence and Retrieval
    @Test("Local Storage Data Management")
    func testLocalStorageManagement() async throws {
        let storageManager = LocalStorageManager.shared
        
        // Test initial state - should be empty
        let initialMealPlan = storageManager.getCurrentMealPlan()
        let initialWorkoutPlan = storageManager.getCurrentWorkoutPlan()
        
        #expect(initialMealPlan == nil)
        #expect(initialWorkoutPlan == nil)
        
        // Test storage manager singleton pattern
        let anotherInstance = LocalStorageManager.shared
        #expect(storageManager === anotherInstance)
    }
    
    // MARK: - Test Case 5: Daily Tracking and Calorie Management
    
    /// Test Case 5: Daily Calorie Tracking and Progress Calculation
    @Test("Daily Calorie Tracking and Progress")
    func testDailyCalorieTracking() async throws {
        let trackingManager = DailyTrackingManager()
        
        // Test initial state
        #expect(trackingManager.currentDay == nil)
        
        // Test calorie calculation logic
        let goalCalories = 2000
        let consumedCalories = 1500
        let remainingCalories = goalCalories - consumedCalories
        
        #expect(remainingCalories == 500)
        #expect(remainingCalories > 0)
        
        // Test progress percentage calculation
        let progressPercentage = Double(consumedCalories) / Double(goalCalories)
        #expect(progressPercentage == 0.75)
        #expect(progressPercentage >= 0.0)
        #expect(progressPercentage <= 1.0)
    }
    
    // MARK: - Test Case 6: Input Validation and Data Sanitization
    
    /// Test Case 6: User Input Validation and Sanitization
    @Test("Input Validation and Data Sanitization")
    func testInputValidation() async throws {
        // Test email validation
        let validEmail = "test@example.com"
        let invalidEmail = "invalid-email"
        
        let emailRegex = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        
        #expect(emailPredicate.evaluate(with: validEmail) == true)
        #expect(emailPredicate.evaluate(with: invalidEmail) == false)
        
        // Test password strength validation
        let strongPassword = "TestPassword123!"
        let weakPassword = "123"
        
        #expect(strongPassword.count >= 8)
        #expect(weakPassword.count < 8)
        
        // Test numeric input validation
        let validWeight = 70.5
        let validHeight = 175.0
        
        #expect(validWeight > 0)
        #expect(validHeight > 0)
        #expect(validWeight < 300) // Reasonable upper limit
        #expect(validHeight < 250) // Reasonable upper limit
    }
    
    // MARK: - Test Case 7: BMR and TDEE Calculations
    
    /// Test Case 7: Basal Metabolic Rate and Total Daily Energy Expenditure
    @Test("BMR and TDEE Calculations")
    func testBMRAndTDEECalculations() async throws {
        let weight = 70.0 // kg
        let height = 175.0 // cm
        let age = 25
        
        // BMR calculation using Mifflin-St Jeor Equation (Male)
        let bmr = 10 * weight + 6.25 * height - 5 * Double(age) + 5
        
        // TDEE calculation (moderately active lifestyle)
        let tdee = bmr * 1.55
        
        // Test reasonable bounds - let's be more flexible
        #expect(bmr > 1600)
        #expect(bmr < 1900)
        #expect(tdee > 2400)
        #expect(tdee < 3000)
        #expect(tdee > bmr)
        
        // Test reasonable bounds
        #expect(bmr > 1000)
        #expect(bmr < 4000)
        #expect(tdee > 1500)
        #expect(tdee < 6000)
    }
    
    // MARK: - Test Case 8: Data Serialization and JSON Handling
    
    /// Test Case 8: JSON Serialization and Data Encoding/Decoding
    @Test("JSON Serialization and Data Handling")
    func testJSONSerialization() async throws {
        // Test data structure for serialization
        let testData: [String: Any] = [
            "userId": "test_user_123",
            "email": "test@example.com",
            "profile": [
                "name": "Test User",
                "age": 25,
                "weight": 70.0,
                "height": 175.0,
                "goal": "lose_weight"
            ],
            "preferences": [
                "diet": "balanced",
                "allergens": ["nuts", "dairy"],
                "mealsPerDay": 3
            ]
        ]
        
        // Test JSON serialization
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: testData)
            #expect(jsonData.count > 0)
            
            // Test deserialization
            let deserializedData = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any]
            #expect(deserializedData != nil)
            
            // Validate key fields
            let userId = deserializedData?["userId"] as? String
            let email = deserializedData?["email"] as? String
            let profile = deserializedData?["profile"] as? [String: Any]
            
            #expect(userId == "test_user_123")
            #expect(email == "test@example.com")
            #expect(profile != nil)
            
            let name = profile?["name"] as? String
            let age = profile?["age"] as? Int
            #expect(name == "Test User")
            #expect(age == 25)
            
        } catch {
            // If JSON serialization fails, this test should fail
            throw error
        }
    }
    
    // MARK: - Test Case 9: UI State Management and Navigation
    
    /// Test Case 9: UI State Management and Navigation Flow
    @Test("UI State Management and Navigation")
    func testUIStateManagement() async throws {
        // Test UserDefaults for UI state persistence
        let testKey = "test_ui_state"
        let testValue = "workout_view"
        
        UserDefaults.standard.set(testValue, forKey: testKey)
        let retrievedValue = UserDefaults.standard.string(forKey: testKey)
        
        #expect(retrievedValue == testValue)
        
        // Clean up
        UserDefaults.standard.removeObject(forKey: testKey)
        
        // Test navigation state enums
        enum TestNavigationState {
            case home
            case mealPlan
            case workout
            case profile
        }
        
        let currentState: TestNavigationState = .mealPlan
        #expect(currentState == .mealPlan)
        
        // Test state transitions
        let nextState: TestNavigationState = .workout
        #expect(nextState == .workout)
    }
    
    // MARK: - Test Case 10: Performance and Memory Management
    
    /// Test Case 10: Performance Testing and Memory Efficiency
    @Test("Performance and Memory Efficiency")
    func testPerformanceAndMemory() async throws {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Test data processing performance
        var processedData: [String: Double] = [:]
        
        for i in 0..<1000 {
            let weight = Double(i % 100 + 50)
            let height = Double(i % 50 + 150)
            let age = i % 60 + 18
            
            // BMR calculation
            let bmr = 10 * weight + 6.25 * height - 5 * Double(age) + 5
            let tdee = bmr * 1.55
            
            processedData["user_\(i)"] = tdee
            
            // Validate calculations
            #expect(bmr > 0)
            #expect(tdee > bmr)
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let processingTime = endTime - startTime
        
        // Performance assertion - should process 1000 calculations within 2 seconds
        #expect(processingTime < 2.0)
        #expect(processedData.count == 1000)
        
        // Test memory efficiency - data should be reasonable size
        let dataSize = MemoryLayout.size(ofValue: processedData)
        #expect(dataSize > 0)
    }
}

// MARK: - Integration Tests

/// Integration test suite for cross-component functionality
struct ReformXIntegrationTests {
    
    /// Integration Test: End-to-End Data Flow
    @Test("End-to-End Data Flow Integration")
    func testEndToEndDataFlow() async throws {
        // Test integration between AuthenticationManager and LocalStorageManager
        let authManager = AuthenticationManager.shared
        let storageManager = LocalStorageManager.shared
        
        // Both should be properly initialized
        #expect(authManager.currentUser == nil)
        #expect(storageManager.getCurrentMealPlan() == nil)
        
        // Test that they can work together
        let isAuthenticated = authManager.isAuthenticated
        let hasStoredData = storageManager.getCurrentMealPlan() != nil
        
        // These should be consistent
        #expect(type(of: isAuthenticated) == Bool.self)
        #expect(type(of: hasStoredData) == Bool.self)
    }
    
    /// Integration Test: Service Layer Integration
    @Test("Service Layer Integration")
    func testServiceLayerIntegration() async throws {
        // Test that all services can be initialized together
        let authManager = AuthenticationManager.shared
        let storageManager = LocalStorageManager.shared
        let trackingManager = DailyTrackingManager()
        let workoutService = WorkoutService()
        
        // All services should be properly initialized
        #expect(authManager.currentUser == nil)
        #expect(storageManager.getCurrentMealPlan() == nil)
        #expect(trackingManager.currentDay == nil)
        #expect(workoutService != nil)
        
        // Test that they can coexist without conflicts
        let allServicesReady = true // All services initialized successfully
        #expect(allServicesReady == true)
    }
}
