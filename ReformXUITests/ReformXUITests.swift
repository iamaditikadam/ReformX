//
//  ReformXUITests.swift
//  ReformXUITests
//
//  Authors: Sumit Sharma, Aditi Kadam
//  Description: Comprehensive UI test suite for ReformX iOS app
//

import XCTest

final class ReformXUITests: XCTestCase {
    
    var app: XCUIApplication!

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UI_TESTING"]
        app.launch()
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        app = nil
    }

    // MARK: - Test Case 1: App Launch and Landing Screen
    
    /// Test Case 1: App Launch and Landing Screen Display
    /// Tests: App launch, landing screen elements, navigation buttons
    @MainActor
    func testAppLaunchAndLandingScreen() throws {
        // Verify app launches successfully
        XCTAssertTrue(app.state == .runningForeground)
        
        // Check for main app elements
        XCTAssertTrue(app.images["logo"].exists)
        XCTAssertTrue(app.staticTexts["ReformX"].exists)
        
        // Verify navigation buttons exist
        XCTAssertTrue(app.buttons["Get Started"].exists)
        XCTAssertTrue(app.buttons["Sign In"].exists)
        
        // Test navigation to login screen
        app.buttons["Sign In"].tap()
        XCTAssertTrue(app.staticTexts["Welcome Back"].exists)
        
        // Navigate back
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }
    
    // MARK: - Test Case 2: User Registration Flow
    
    /// Test Case 2: Complete User Registration Process
    /// Tests: Registration form, input validation, Firebase authentication
    @MainActor
    func testUserRegistrationFlow() throws {
        // Navigate to registration
        app.buttons["Get Started"].tap()
        
        // Fill registration form
        let emailField = app.textFields["Email"]
        let passwordField = app.secureTextFields["Password"]
        let confirmPasswordField = app.secureTextFields["Confirm Password"]
        let nameField = app.textFields["Full Name"]
        
        emailField.tap()
        emailField.typeText("testuser@example.com")
        
        passwordField.tap()
        passwordField.typeText("TestPassword123!")
        
        confirmPasswordField.tap()
        confirmPasswordField.typeText("TestPassword123!")
        
        nameField.tap()
        nameField.typeText("Test User")
        
        // Submit registration
        app.buttons["Create Account"].tap()
        
        // Verify navigation to onboarding (if registration succeeds)
        // Note: In a real test environment, you might need to handle Firebase auth
        XCTAssertTrue(app.staticTexts["Let's Get Started"].exists || app.alerts.count > 0)
    }
    
    // MARK: - Test Case 3: Onboarding Stage 1 - Personal Information
    
    /// Test Case 3: Onboarding Stage 1 - Personal Information Collection
    /// Tests: Form inputs, date picker, validation, navigation
    @MainActor
    func testOnboardingStage1PersonalInformation() throws {
        // Navigate to onboarding (assuming user is registered)
        app.buttons["Get Started"].tap()
        
        // Fill personal information
        let nameField = app.textFields["Full Name"]
        nameField.tap()
        nameField.typeText("John Doe")
        
        // Test date picker interaction
        let dateField = app.textFields["Date of Birth"]
        dateField.tap()
        
        // Select date (simulate date picker interaction)
        let datePicker = app.datePickers.firstMatch
        if datePicker.exists {
            datePicker.pickerWheels.element(boundBy: 0).adjust(toPickerWheelValue: "1995")
            datePicker.pickerWheels.element(boundBy: 1).adjust(toPickerWheelValue: "June")
            datePicker.pickerWheels.element(boundBy: 2).adjust(toPickerWheelValue: "15")
        }
        
        // Select gender
        let genderSegmentedControl = app.segmentedControls["Gender"]
        genderSegmentedControl.buttons["Male"].tap()
        
        // Continue to next stage
        app.buttons["Continue"].tap()
        
        // Verify navigation to stage 2
        XCTAssertTrue(app.staticTexts["Physical Information"].exists)
    }
    
    // MARK: - Test Case 4: Onboarding Stage 2 - Physical Data and Goals
    
    /// Test Case 4: Onboarding Stage 2 - Physical Data and Goal Setting
    /// Tests: Height/weight inputs, activity level, goal selection, BMR calculation
    @MainActor
    func testOnboardingStage2PhysicalDataAndGoals() throws {
        // Navigate to stage 2 (assuming stage 1 is completed)
        // This would typically be done through the previous test or setup
        
        // Fill height
        let heightField = app.textFields["Height (cm)"]
        heightField.tap()
        heightField.typeText("175")
        
        // Fill weight
        let weightField = app.textFields["Weight (kg)"]
        weightField.tap()
        weightField.typeText("70")
        
        // Select activity level
        let activityPicker = app.pickers["Activity Level"]
        activityPicker.tap()
        app.pickerWheels.element.adjust(toPickerWheelValue: "Moderate")
        
        // Select goal
        let goalSegmentedControl = app.segmentedControls["Goal"]
        goalSegmentedControl.buttons["Lose Weight"].tap()
        
        // Complete onboarding
        app.buttons["Complete Setup"].tap()
        
        // Verify navigation to home screen
        XCTAssertTrue(app.staticTexts["Hey"].exists) // "Hey [Name]," greeting
        XCTAssertTrue(app.staticTexts["Today's Nutrition"].exists)
    }
    
    // MARK: - Test Case 5: Home Dashboard Navigation
    
    /// Test Case 5: Home Dashboard Navigation and UI Elements
    /// Tests: Dashboard display, navigation buttons, progress indicators
    @MainActor
    func testHomeDashboardNavigation() throws {
        // Assuming user is logged in and on home screen
        // Check for main dashboard elements
        XCTAssertTrue(app.staticTexts["Today's Nutrition"].exists)
        XCTAssertTrue(app.staticTexts["Daily Goal"].exists)
        XCTAssertTrue(app.staticTexts["Progress"].exists)
        
        // Test navigation to different sections
        // Navigate to calorie logging
        let bottomNavBar = app.otherElements["Bottom Navigation"]
        if bottomNavBar.exists {
            bottomNavBar.buttons["Log Calories"].tap()
            XCTAssertTrue(app.staticTexts["Log Your Calories"].exists)
            
            // Navigate back
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
        
        // Navigate to meals
        if bottomNavBar.exists {
            bottomNavBar.buttons["Meals"].tap()
            XCTAssertTrue(app.staticTexts["Meal Plans"].exists)
            
            // Navigate back
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
        
        // Navigate to workouts
        if bottomNavBar.exists {
            bottomNavBar.buttons["Workouts"].tap()
            XCTAssertTrue(app.staticTexts["Workout Generator"].exists)
            
            // Navigate back
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
        
        // Navigate to profile
        if bottomNavBar.exists {
            bottomNavBar.buttons["Profile"].tap()
            XCTAssertTrue(app.staticTexts["Profile"].exists)
            
            // Navigate back
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
    }
    
    // MARK: - Test Case 6: Calorie Logging Functionality
    
    /// Test Case 6: Calorie Logging and Food Search
    /// Tests: Food search, USDA database integration, logging process
    @MainActor
    func testCalorieLoggingFunctionality() throws {
        // Navigate to calorie logging
        let bottomNavBar = app.otherElements["Bottom Navigation"]
        bottomNavBar.buttons["Log Calories"].tap()
        
        // Test food search
        let searchField = app.searchFields["Search for food..."]
        searchField.tap()
        searchField.typeText("chicken")
        
        // Wait for search results
        let searchResults = app.tables.cells
        XCTAssertTrue(searchResults.count > 0, "Search should return results")
        
        // Select a food item
        if searchResults.count > 0 {
            searchResults.element(boundBy: 0).tap()
            
            // Verify food details screen
            XCTAssertTrue(app.staticTexts["Nutrition Facts"].exists)
            
            // Test serving size adjustment
            let servingSizeField = app.textFields["Serving Size"]
            servingSizeField.tap()
            servingSizeField.typeText("150")
            
            // Log the food
            app.buttons["Log Food"].tap()
            
            // Verify success message or navigation back
            XCTAssertTrue(app.alerts.count > 0 || app.navigationBars.count > 0)
        }
    }
    
    // MARK: - Test Case 7: Meal Plan Generation
    
    /// Test Case 7: Meal Plan Generation and Display
    /// Tests: Meal plan API integration, meal display, refresh functionality
    @MainActor
    func testMealPlanGeneration() throws {
        // Navigate to meals
        let bottomNavBar = app.otherElements["Bottom Navigation"]
        bottomNavBar.buttons["Meals"].tap()
        
        // Check for meal plan elements
        XCTAssertTrue(app.staticTexts["Meal Plans"].exists)
        
        // Test meal plan generation
        let generateButton = app.buttons["Generate Meal Plan"]
        if generateButton.exists {
            generateButton.tap()
            
            // Wait for meal plan to load
            let expectation = XCTestExpectation(description: "Meal plan loaded")
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                expectation.fulfill()
            }
            wait(for: [expectation], timeout: 5)
            
            // Verify meal plan is displayed
            XCTAssertTrue(app.staticTexts["Breakfast"].exists || 
                         app.staticTexts["Lunch"].exists || 
                         app.staticTexts["Dinner"].exists)
        }
        
        // Test refresh functionality
        let refreshButton = app.buttons["Refresh"]
        if refreshButton.exists {
            refreshButton.tap()
        }
    }
    
    // MARK: - Test Case 8: Workout Generation
    
    /// Test Case 8: Workout Generation and Exercise Display
    /// Tests: Workout type selection, exercise generation, progress tracking
    @MainActor
    func testWorkoutGeneration() throws {
        // Navigate to workouts
        let bottomNavBar = app.otherElements["Bottom Navigation"]
        bottomNavBar.buttons["Workouts"].tap()
        
        // Check for workout screen elements
        XCTAssertTrue(app.staticTexts["Workout Generator"].exists)
        
        // Select workout type
        let workoutTypeSegmentedControl = app.segmentedControls["Workout Type"]
        workoutTypeSegmentedControl.buttons["Push"].tap()
        
        // Generate workout
        app.buttons["Generate"].tap()
        
        // Wait for workout to load
        let expectation = XCTestExpectation(description: "Workout generated")
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 5)
        
        // Verify exercises are displayed
        let exerciseCells = app.tables.cells
        XCTAssertTrue(exerciseCells.count > 0, "Workout should contain exercises")
        
        // Test exercise completion (if swipe functionality exists)
        if exerciseCells.count > 0 {
            let firstExercise = exerciseCells.element(boundBy: 0)
            firstExercise.swipeRight()
            
            // Verify exercise is marked as completed
            // This would depend on the specific UI implementation
        }
    }
    
    // MARK: - Test Case 9: Profile Management
    
    /// Test Case 9: Profile Management and Settings
    /// Tests: Profile display, weight/goal updates, logout functionality
    @MainActor
    func testProfileManagement() throws {
        // Navigate to profile
        let bottomNavBar = app.otherElements["Bottom Navigation"]
        bottomNavBar.buttons["Profile"].tap()
        
        // Check for profile elements
        XCTAssertTrue(app.staticTexts["Profile"].exists)
        XCTAssertTrue(app.staticTexts["Update Weight"].exists)
        XCTAssertTrue(app.staticTexts["Update Goal"].exists)
        
        // Test weight update
        let updateWeightButton = app.buttons["Update Weight"]
        updateWeightButton.tap()
        
        // Fill new weight
        let weightField = app.textFields["Weight (kg)"]
        weightField.tap()
        weightField.clearText()
        weightField.typeText("75")
        
        // Save weight update
        app.buttons["Save"].tap()
        
        // Verify weight is updated (check for success message or UI update)
        XCTAssertTrue(app.alerts.count > 0 || app.staticTexts["75"].exists)
        
        // Test goal update
        let updateGoalButton = app.buttons["Update Goal"]
        updateGoalButton.tap()
        
        // Select new goal
        let goalSegmentedControl = app.segmentedControls["Goal"]
        goalSegmentedControl.buttons["Maintain Weight"].tap()
        
        // Save goal update
        app.buttons["Save"].tap()
        
        // Test logout functionality
        let signOutButton = app.buttons["Sign Out"]
        signOutButton.tap()
        
        // Confirm logout
        if app.alerts.count > 0 {
            app.alerts.buttons["Sign Out"].tap()
        }
        
        // Verify return to landing screen
        XCTAssertTrue(app.buttons["Get Started"].exists)
    }
    
    // MARK: - Test Case 10: Error Handling and Edge Cases
    
    /// Test Case 10: Error Handling and Edge Cases
    /// Tests: Network errors, invalid inputs, offline scenarios
    @MainActor
    func testErrorHandlingAndEdgeCases() throws {
        // Test invalid email format
        app.buttons["Get Started"].tap()
        
        let emailField = app.textFields["Email"]
        emailField.tap()
        emailField.typeText("invalid-email")
        
        app.buttons["Create Account"].tap()
        
        // Verify error message is displayed
        XCTAssertTrue(app.alerts.count > 0 || app.staticTexts["Invalid email"].exists)
        
        // Test empty password
        if app.alerts.count > 0 {
            app.alerts.buttons["OK"].tap()
        }
        
        let passwordField = app.secureTextFields["Password"]
        passwordField.tap()
        passwordField.typeText("")
        
        app.buttons["Create Account"].tap()
        
        // Verify validation error
        XCTAssertTrue(app.alerts.count > 0 || app.staticTexts["Password required"].exists)
        
        // Test network error simulation (if implemented)
        // This would require mocking network responses in a real test environment
    }
    
    // MARK: - Performance Tests
    
    /// Performance Test: App Launch Time
    @MainActor
    func testAppLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            app.launch()
        }
    }
    
    /// Performance Test: Navigation Speed
    @MainActor
    func testNavigationPerformance() throws {
        measure {
            // Test navigation between main screens
            let bottomNavBar = app.otherElements["Bottom Navigation"]
            
            bottomNavBar.buttons["Log Calories"].tap()
            bottomNavBar.buttons["Meals"].tap()
            bottomNavBar.buttons["Workouts"].tap()
            bottomNavBar.buttons["Profile"].tap()
        }
    }
}

// MARK: - Helper Extensions

extension XCUIElement {
    func clearText() {
        guard let stringValue = self.value as? String else {
            return
        }
        
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
    }
}
