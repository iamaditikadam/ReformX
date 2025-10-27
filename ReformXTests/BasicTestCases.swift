//
//  BasicTestCases.swift
//  ReformXTests
//
//  Authors: Sumit Sharma, Aditi Kadam
//  Description: Basic test cases for ReformX iOS app
//

import Testing
@testable import ReformX

/// Basic test suite for ReformX app functionality
struct BasicTestCases {
    
    /// Test Case 1: App can start
    @Test("App Initialization")
    func testAppInitialization() async throws {
        let authManager = AuthenticationManager.shared
        #expect(type(of: authManager) == AuthenticationManager.self)
    }
    
    /// Test Case 2: Basic data structure
    @Test("Basic Data Structure")
    func testBasicDataStructure() async throws {
        let request = MealPlanRequest(
            goalCalories: 2000,
            macroSplit: MealPlanRequest.MacroSplit(carbs: 45.0, protein: 25.0, fat: 30.0),
            diet: nil,
            allergens: [],
            dislikes: [],
            mealsPerDay: 3,
            date: "2025-10-17",
            variationSeed: nil
        )
        
        #expect(request.goalCalories == 2000)
        #expect(request.mealsPerDay == 3)
    }
    
    /// Test Case 3: Storage manager
    @Test("Storage Manager")
    func testStorageManager() async throws {
        let storageManager = LocalStorageManager.shared
        #expect(type(of: storageManager) == LocalStorageManager.self)
    }
    
    /// Test Case 4: Workout request
    @Test("Workout Request")
    func testWorkoutRequest() async throws {
        let request = WorkoutRequest(workoutType: "Push")
        #expect(request.workoutType == "Push")
    }
    
    /// Test Case 5: Daily tracking
    @Test("Daily Tracking")
    func testDailyTracking() async throws {
        let tracker = DailyTrackingManager()
        #expect(type(of: tracker) == DailyTrackingManager.self)
    }
}
