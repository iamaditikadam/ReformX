# ReformX App - Comprehensive Test Cases Documentation

## Authors
- **Sumit Sharma**
- **Aditi Kadam**

## Overview
This document outlines 10 comprehensive test cases for the ReformX iOS fitness and nutrition tracking app. The test suite covers unit tests, integration tests, UI tests, and performance tests to ensure the app's reliability, functionality, and user experience.

## Test Coverage Areas

### 1. Authentication & User Management
### 2. Onboarding & Data Collection
### 3. Calorie Calculation & Nutrition Tracking
### 4. Meal Planning & Generation
### 5. Workout Generation & Management
### 6. Local Storage & Data Persistence
### 7. Firebase Integration & Cloud Sync
### 8. UI/UX & Navigation
### 9. Error Handling & Edge Cases
### 10. Performance & Optimization

---

## Test Case 1: User Authentication Flow

### **Objective**
Test the complete user registration and login process with Firebase authentication.

### **Test Steps**
1. **Registration Process**
   - Create new user account with valid email/password
   - Verify Firebase user creation
   - Test display name assignment
   - Validate user session establishment

2. **Login Process**
   - Sign out from created account
   - Sign in with same credentials
   - Verify session restoration
   - Test authentication state persistence

3. **Error Scenarios**
   - Test invalid email formats
   - Test weak passwords
   - Test existing email registration
   - Test incorrect login credentials

### **Expected Results**
- ✅ User registration creates Firebase user successfully
- ✅ Login restores user session correctly
- ✅ Authentication state persists across app launches
- ✅ Appropriate error messages for invalid inputs

### **Test Data**
```swift
Email: "testuser@example.com"
Password: "TestPassword123!"
Display Name: "Test User"
```

---

## Test Case 2: Onboarding Stage 1 - Personal Information Validation

### **Objective**
Validate personal information collection during user onboarding.

### **Test Steps**
1. **Name Validation**
   - Test valid names (2+ characters, letters/spaces only)
   - Test invalid names (empty, too short, special characters)
   - Test name formatting and trimming

2. **Date of Birth Validation**
   - Test valid date selection (16-100 years old)
   - Test invalid dates (too young, too old)
   - Test age calculation accuracy

3. **Gender Selection**
   - Test all gender options (Male, Female, Other)
   - Test selection persistence
   - Test UI state management

### **Expected Results**
- ✅ Valid inputs are accepted and stored
- ✅ Invalid inputs show appropriate error messages
- ✅ Age calculation is accurate
- ✅ Form validation prevents progression with invalid data

### **Test Data**
```swift
Valid Name: "John Doe"
Valid DOB: 25 years ago
Valid Gender: "Male"
```

---

## Test Case 3: Onboarding Stage 2 - Physical Data and Goals

### **Objective**
Test physical data collection and goal setting functionality.

### **Test Steps**
1. **Height/Weight Validation**
   - Test valid ranges (Height: 100-250cm, Weight: 30-300kg)
   - Test invalid ranges (too high/low values)
   - Test decimal input handling

2. **Activity Level Selection**
   - Test all activity levels (Sedentary to Very Active)
   - Test multiplier values (1.2 to 1.9)
   - Test selection persistence

3. **Goal Setting**
   - Test all goal options (Lose/Maintain/Gain Weight)
   - Test goal impact on calorie calculations
   - Test UI state management

4. **BMR/TDEE Calculation**
   - Test Mifflin-St Jeor equation implementation
   - Test male/female BMR differences
   - Test activity multiplier application

### **Expected Results**
- ✅ Valid physical data is accepted
- ✅ BMR calculation follows Mifflin-St Jeor equation
- ✅ TDEE calculation applies correct activity multipliers
- ✅ Goal setting affects final calorie targets

### **Test Data**
```swift
Height: 175.0 cm
Weight: 70.0 kg
Activity Level: "Moderate" (1.55 multiplier)
Goal: "Lose Weight" (-500 calories)
```

---

## Test Case 4: Calorie Calculator Algorithm

### **Objective**
Validate the accuracy of BMR and TDEE calculation algorithms.

### **Test Steps**
1. **BMR Calculation Testing**
   - Test male BMR formula: `10 × weight + 6.25 × height - 5 × age + 5`
   - Test female BMR formula: `10 × weight + 6.25 × height - 5 × age - 161`
   - Test edge cases (minimum/maximum values)

2. **Activity Multiplier Testing**
   - Test all activity levels and their multipliers
   - Test TDEE calculation: `BMR × Activity Multiplier`
   - Test multiplier accuracy

3. **Goal Adjustment Testing**
   - Test weight loss goal (-500 calories)
   - Test weight gain goal (+300 calories)
   - Test maintenance goal (no adjustment)

### **Expected Results**
- ✅ BMR calculations match scientific formulas
- ✅ Activity multipliers are correctly applied
- ✅ Goal adjustments are accurate
- ✅ All calculations handle edge cases properly

### **Test Scenarios**
```swift
Male, 25 years, 175cm, 70kg, Moderate activity:
- BMR: 1716.25 calories
- TDEE: 2660.19 calories
- Weight Loss Goal: 2160.19 calories
```

---

## Test Case 5: Daily Tracking Functionality

### **Objective**
Test daily calorie tracking and progress monitoring features.

### **Test Steps**
1. **Food Logging**
   - Test adding food items to daily log
   - Test serving size adjustments
   - Test calorie accumulation
   - Test multiple food logging

2. **Progress Calculation**
   - Test progress percentage calculation
   - Test goal vs. actual calorie tracking
   - Test macro breakdown (carbs, protein, fat)
   - Test daily reset functionality

3. **Data Persistence**
   - Test logging persistence across app sessions
   - Test data retrieval and display
   - Test offline logging capability

### **Expected Results**
- ✅ Food items are logged correctly
- ✅ Calories accumulate accurately
- ✅ Progress is calculated and displayed correctly
- ✅ Data persists across app sessions

### **Test Data**
```swift
Test Food: 100g Chicken Breast (165 calories, 31g protein)
Serving Size: 150g
Expected: 247.5 calories, 46.5g protein
```

---

## Test Case 6: Meal Plan Generation

### **Objective**
Test meal plan API integration and data parsing functionality.

### **Test Steps**
1. **API Request Formation**
   - Test meal plan request structure
   - Test preference validation
   - Test macro percentage validation (sums to 100%)

2. **Response Parsing**
   - Test meal plan response structure
   - Test meal item parsing
   - Test nutrition data extraction

3. **Meal Display**
   - Test meal plan UI rendering
   - Test nutrition breakdown display
   - Test meal categorization (Breakfast, Lunch, Dinner)

### **Expected Results**
- ✅ API requests are properly formatted
- ✅ Responses are parsed correctly
- ✅ Meal plans are displayed with accurate nutrition data
- ✅ Macro percentages are validated

### **Test Data**
```swift
Request: 2000 calories, 3 meals, 25% protein, 45% carbs, 30% fat
Expected Response: Structured meal plan with nutrition breakdown
```

---

## Test Case 7: Workout Generation and Management

### **Objective**
Test workout generation API and exercise management features.

### **Test Steps**
1. **Workout Type Selection**
   - Test all workout types (Push, Pull, Legs)
   - Test workout type validation
   - Test UI state management

2. **Exercise Generation**
   - Test API integration for exercise generation
   - Test exercise data structure validation
   - Test exercise display and formatting

3. **Progress Tracking**
   - Test exercise completion tracking
   - Test swipe-to-complete functionality
   - Test progress persistence

### **Expected Results**
- ✅ Workout types are selected correctly
- ✅ Exercises are generated and displayed properly
- ✅ Progress tracking works accurately
- ✅ Data persists across sessions

### **Test Data**
```swift
Workout Type: "Push"
Expected Exercises: Push-ups, Bench Press, Shoulder Press, etc.
Sets/Reps: 3-4 sets, 8-12 reps
```

---

## Test Case 8: Local Storage Management

### **Objective**
Test local data persistence and retrieval functionality.

### **Test Steps**
1. **Meal Plan Storage**
   - Test saving meal plans to UserDefaults
   - Test retrieving saved meal plans
   - Test data encoding/decoding

2. **Workout Storage**
   - Test saving workout plans with exercise state
   - Test retrieving workout progress
   - Test state persistence

3. **Storage Cleanup**
   - Test clearing saved data
   - Test storage management
   - Test memory optimization

### **Expected Results**
- ✅ Data is saved and retrieved correctly
- ✅ Encoding/decoding works properly
- ✅ Storage cleanup functions correctly
- ✅ No memory leaks in storage operations

### **Test Data**
```swift
Meal Plan: Complete meal plan with nutrition data
Workout Plan: Workout with exercise completion states
```

---

## Test Case 9: Firebase Integration and Cloud Sync

### **Objective**
Test Firebase Firestore integration and cloud synchronization.

### **Test Steps**
1. **Connection Testing**
   - Test Firestore connection establishment
   - Test document reference creation
   - Test collection access

2. **Data Synchronization**
   - Test saving data to Firestore
   - Test retrieving data from Firestore
   - Test real-time updates

3. **Offline Support**
   - Test offline data storage
   - Test sync when connection restored
   - Test conflict resolution

### **Expected Results**
- ✅ Firestore connection is established successfully
- ✅ Data syncs correctly between local and cloud
- ✅ Offline functionality works properly
- ✅ Real-time updates function correctly

### **Test Data**
```swift
User Profile: Complete user profile with preferences
Workout Data: Exercise completion states and progress
Meal Logs: Daily food logging data
```

---

## Test Case 10: UI State Management and Navigation

### **Objective**
Test UI state management and navigation flow throughout the app.

### **Test Steps**
1. **Navigation Flow Testing**
   - Test valid navigation transitions
   - Test navigation state persistence
   - Test back navigation functionality

2. **Sheet Presentation**
   - Test sheet modal presentations
   - Test sheet dismissal
   - Test sheet state management

3. **UI State Persistence**
   - Test UI state across navigation
   - Test data binding to UI elements
   - Test state restoration

### **Expected Results**
- ✅ Navigation flows work correctly
- ✅ Sheet presentations function properly
- ✅ UI state is maintained across navigation
- ✅ Data binding updates UI correctly

### **Navigation Flow**
```
Landing → Login → Onboarding1 → Onboarding2 → Home
                                           ↓
                    [Log Calories, Meals, Workouts, Profile]
```

---

## Performance Test Cases

### **App Launch Performance**
- **Target**: App launches within 2 seconds
- **Measurement**: Time from app launch to first screen display
- **Tools**: XCTApplicationLaunchMetric

### **Data Processing Performance**
- **Target**: 1000 BMR calculations within 1 second
- **Measurement**: Algorithm execution time
- **Tools**: CFAbsoluteTimeGetCurrent

### **Navigation Performance**
- **Target**: Smooth navigation between screens
- **Measurement**: Navigation transition time
- **Tools**: XCTest performance measurement

---

## UI Test Cases

### **Test Case 1: App Launch and Landing Screen**
- Verify app launches successfully
- Check for main app elements (logo, branding)
- Test navigation buttons functionality

### **Test Case 2: User Registration Flow**
- Test complete registration process
- Validate form inputs and error handling
- Test Firebase authentication integration

### **Test Case 3: Onboarding Personal Information**
- Test form input validation
- Test date picker functionality
- Test navigation between onboarding stages

### **Test Case 4: Onboarding Physical Data**
- Test height/weight input validation
- Test activity level and goal selection
- Test BMR calculation and display

### **Test Case 5: Home Dashboard Navigation**
- Test dashboard display and elements
- Test navigation between main sections
- Test progress indicators and data display

### **Test Case 6: Calorie Logging**
- Test food search functionality
- Test USDA database integration
- Test food logging process

### **Test Case 7: Meal Plan Generation**
- Test meal plan API integration
- Test meal display and refresh
- Test nutrition breakdown display

### **Test Case 8: Workout Generation**
- Test workout type selection
- Test exercise generation and display
- Test progress tracking functionality

### **Test Case 9: Profile Management**
- Test profile display and updates
- Test weight/goal modification
- Test logout functionality

### **Test Case 10: Error Handling**
- Test invalid input handling
- Test network error scenarios
- Test offline functionality

---

## Test Environment Setup

### **Prerequisites**
1. Xcode 15.0+
2. iOS Simulator (iPhone 15 Pro)
3. Firebase project with test configuration
4. Network connectivity for API testing
5. Test user accounts for authentication testing

### **Test Data Setup**
1. Create test Firebase project
2. Set up test user accounts
3. Configure test API endpoints
4. Prepare mock data for offline testing

### **Running Tests**
```bash
# Run all unit tests
xcodebuild test -scheme ReformX -destination 'platform=iOS Simulator,name=iPhone 15 Pro'

# Run specific test suite
xcodebuild test -scheme ReformX -only-testing:ReformXTests/ReformXTestCases

# Run UI tests
xcodebuild test -scheme ReformX -destination 'platform=iOS Simulator,name=iPhone 15 Pro' -only-testing:ReformXUITests
```

---

## Test Results and Reporting

### **Success Criteria**
- All unit tests pass with 100% success rate
- All UI tests pass with 100% success rate
- Performance tests meet specified targets
- Code coverage above 80%

### **Test Reporting**
- Generate test reports using Xcode Test Navigator
- Document any failing tests and their resolutions
- Track test execution time and performance metrics
- Maintain test case documentation updates

---

## Maintenance and Updates

### **Regular Updates**
- Update test cases when new features are added
- Review and update test data as needed
- Maintain test environment configurations
- Update documentation for test case changes

### **Continuous Integration**
- Integrate tests with CI/CD pipeline
- Automate test execution on code changes
- Generate test reports for each build
- Monitor test performance and reliability

This comprehensive test suite ensures the ReformX app maintains high quality, reliability, and user satisfaction across all features and functionalities.
