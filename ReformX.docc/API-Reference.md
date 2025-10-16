# ReformX API Reference

Complete reference documentation for all public APIs, data models, and services in the ReformX app.

## Core Managers

### AuthenticationManager

The central authentication and user management system.

#### Properties
- `isAuthenticated: Bool` - Indicates whether the user is currently authenticated
- `currentUser: User?` - The currently authenticated user's profile data

#### Methods
- `signInWithPassword(email:password:completion:)` - Signs in a user with email and password
- `createUserWithPassword(email:password:completion:)` - Creates a new user account
- `signOut()` - Signs out the current user
- `saveUserDataStage1(_:completion:)` - Saves initial user profile data
- `saveUserDataStage2(_:completion:)` - Saves physical metrics and goals
- `completeOnboarding(completion:)` - Marks onboarding as complete
- `calculateGoalCalories(_:completion:)` - Calculates daily calorie goals

### ConfigManager

Secure configuration management for API keys and environment variables.

#### Properties
- `shared: ConfigManager` - Singleton instance for accessing configuration

#### Configuration Structures
- `USDAConfig` - USDA Food Data Central API configuration
- `FirebaseConfig` - Firebase project configuration
- `AWSConfig` - AWS API Gateway configuration

#### Methods
- `getValue(for:defaultValue:)` - Retrieves an environment variable value
- `validateConfiguration()` - Validates that all required variables are present

### LocalStorageManager

Local data persistence using UserDefaults.

#### Methods
- `saveMealPlan(_:)` - Saves a meal plan to local storage
- `getCurrentMealPlan()` - Retrieves the current active meal plan
- `getSavedMealPlans()` - Retrieves all saved meal plans
- `clearCurrentMealPlan()` - Clears the current meal plan
- `saveWorkoutPlan(_:exercises:)` - Saves a workout plan with exercises
- `getCurrentWorkoutPlan()` - Retrieves the current active workout plan
- `getSavedWorkoutPlans()` - Retrieves all saved workout plans
- `clearCurrentWorkoutPlan()` - Clears the current workout plan

### DailyTrackingManager

Real-time calorie tracking and progress monitoring.

#### Properties
- `currentDay: DailyTracking?` - Current day's tracking data

#### Methods
- `addLoggedFood(_:calories:)` - Adds a food item to the daily log
- `removeLoggedFood(_:)` - Removes a food item from the daily log
- `getTotalCaloriesEaten()` - Gets total calories consumed today
- `getRemainingCalories()` - Gets remaining calories for the day

## Data Models

### User

Complete user profile with personal information and health metrics.

#### Properties
- `id: String` - Unique identifier (Firebase UID)
- `email: String` - User's email address
- `displayName: String` - User's display name
- `dob: String` - Date of birth (YYYY-MM-DD format)
- `gender: String?` - Gender identity
- `heightCm: Double?` - Height in centimeters
- `weightKg: Double?` - Weight in kilograms
- `activityLevel: String?` - Activity level for TDEE calculation
- `goal: String?` - Primary health goal
- `dietaryRequirements: [String]?` - Dietary preferences and restrictions
- `goalCalories: Int?` - Calculated daily calorie target
- `onboardingCompleted: Bool?` - Whether onboarding is complete
- `createdAt: Date` - Account creation timestamp
- `updatedAt: Date` - Last update timestamp

### MealPlanRequest

Request payload for meal plan generation.

#### Properties
- `goalCalories: Int` - Daily calorie target
- `macroSplit: MacroSplit` - Macronutrient distribution
- `diet: String?` - Specific diet type
- `allergens: [String]?` - Food allergens to avoid
- `dislikes: [String]?` - Foods the user dislikes
- `mealsPerDay: Int` - Number of meals to generate
- `date: String` - Target date (ISO 8601 format)

#### MacroSplit
- `carbs: Double` - Percentage of calories from carbohydrates
- `protein: Double` - Percentage of calories from protein
- `fat: Double` - Percentage of calories from fat

### MealPlanResponse

Response from meal plan generation API.

#### Properties
- `dailyTotals: DailyTotals` - Summary of daily nutritional totals
- `meals: [MealPlanMeal]` - Array of generated meals
- `planId: String?` - Unique identifier for the meal plan
- `generatedAt: String` - Generation timestamp

### WorkoutRequest

Request payload for workout generation.

#### Properties
- `workoutType: String` - Type of workout ("Push", "Pull", "Legs")

### WorkoutResponse

Response from workout generation API.

#### Properties
- `workoutId: String` - Unique identifier for the workout
- `workoutType: String` - Type of workout generated
- `exercises: [WorkoutExercise]` - Array of exercises in the workout
- `createdAt: String` - Creation timestamp

### WorkoutExercise

Individual exercise within a workout routine.

#### Properties
- `id: String` - Unique identifier for the exercise
- `name: String` - Display name of the exercise
- `sets: Int` - Number of sets to perform
- `reps: Int` - Number of repetitions per set
- `isCompleted: Bool` - Whether the exercise has been completed

## Services

### USDAFoodService

Integration with USDA Food Data Central API.

#### Properties
- `searchState: FoodSearchState` - Current state of food search
- `isLoading: Bool` - Whether a search is in progress

#### Methods
- `searchFoods(query:)` - Searches for food items in the USDA database
- `resetSearch()` - Resets the search state

### MealPlanService

AI-powered meal plan generation.

#### Methods
- `generateMealPlan(_:completion:)` - Generates a personalized meal plan
- `loadExistingMealPlan()` - Loads the most recent meal plan from storage

### WorkoutService

Exercise plan generation and management.

#### Methods
- `generateWorkout(_:)` - Generates a workout plan based on type

### WorkoutCloudSync

Firebase synchronization for workout data.

#### Methods
- `saveWorkout(_:exercises:completion:)` - Saves workout to Firebase
- `loadWorkout(_:completion:)` - Loads a specific workout from Firebase
- `loadLatestWorkout(completion:)` - Loads the most recent workout

## Enums

### FoodSearchState

States of food search operations.

- `idle` - No search in progress
- `searching` - Search is currently running
- `loaded([USDAFood])` - Search completed with results
- `empty` - Search completed with no results
- `error(String)` - Search failed with error message

### MealType

Types of meals in a meal plan.

- `breakfast` - Morning meal
- `lunch` - Midday meal
- `dinner` - Evening meal
- `snack` - Between-meal snack

## Error Handling

### WorkoutError

Errors that can occur during workout operations.

- `invalidURL` - Invalid API endpoint URL
- `networkError(Error)` - Network communication error
- `decodingError(Error)` - JSON decoding error
- `unknownError` - Unspecified error

## Usage Examples

### Creating a User Account
```swift
let authManager = AuthenticationManager.shared

authManager.createUserWithPassword(email: "user@example.com", password: "password123") { success, error in
    if success {
        // User account created successfully
    } else {
        // Handle error
        print("Error: \(error ?? "Unknown error")")
    }
}
```

### Generating a Meal Plan
```swift
let mealPlanService = MealPlanService()

let request = MealPlanRequest(
    goalCalories: 2000,
    macroSplit: MealPlanRequest.MacroSplit(carbs: 45.0, protein: 25.0, fat: 30.0),
    diet: "vegetarian",
    allergens: ["nuts"],
    dislikes: ["mushrooms"],
    mealsPerDay: 3,
    date: "2025-01-15"
)

mealPlanService.generateMealPlan(request) { result in
    switch result {
    case .success(let mealPlan):
        // Use the generated meal plan
        print("Generated meal plan with \(mealPlan.meals.count) meals")
    case .failure(let error):
        // Handle error
        print("Failed to generate meal plan: \(error)")
    }
}
```

### Tracking Workout Progress
```swift
let storageManager = LocalStorageManager.shared

// Mark an exercise as completed
var exercises = workout.exercises
if let index = exercises.firstIndex(where: { $0.id == exerciseId }) {
    exercises[index].isCompleted = true
    storageManager.saveWorkoutPlan(workout, exercises: exercises)
}
```

## Best Practices

1. **Always check authentication status** before performing user-specific operations
2. **Handle errors gracefully** with appropriate user feedback
3. **Use completion handlers** for asynchronous operations
4. **Validate user input** before sending requests to APIs
5. **Save data locally** to provide offline functionality
6. **Sync with cloud** when internet connectivity is available

## Threading Considerations

- All UI updates should be performed on the main queue
- Network operations can be performed on background queues
- Completion handlers are typically called on the main queue
- Use `DispatchQueue.main.async` for UI updates from background threads
