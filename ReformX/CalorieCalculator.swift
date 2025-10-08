//
//  CalorieCalculator.swift
//  ReformX
//
//  Calorie Target Calculation Algorithm
//  Implements BMR (Basal Metabolic Rate) using Mifflin-St Jeor equation and TDEE calculations
//  with goal-based adjustments for personalized daily calorie targets.
//
//  Created by: Sumit Sharma, Aditi Kadam
//  Course: RMIT iOS Development
//  Date: 2024
//

import Foundation

/**
 * CalorieCalculator - Core algorithm for calculating personalized daily calorie goals
 * 
 * This struct implements the scientific approach to calorie calculation using:
 * 1. BMR (Basal Metabolic Rate) calculation via Mifflin-St Jeor equation
 * 2. TDEE (Total Daily Energy Expenditure) with activity multipliers
 * 3. Goal-based adjustments for weight management objectives
 * 
 * The algorithm ensures accurate, personalized calorie targets based on individual
 * physical characteristics, activity levels, and fitness goals.
 */
struct CalorieCalculator {
    
    // MARK: - Activity Level Multipliers
    
    /**
     * ActivityLevel - Defines physical activity levels with corresponding TDEE multipliers
     * 
     * These multipliers are based on scientific research and represent the factor by which
     * BMR is multiplied to account for daily physical activity and exercise.
     * 
     * Source: Based on Harris-Benedict equation adaptations and modern activity factor research
     */
    enum ActivityLevel: String, CaseIterable {
        case sedentary = "sedentary"
        case light = "light"
        case moderate = "moderate"
        case active = "active"
        case athlete = "athlete"
        
        /// TDEE multiplier based on activity level
        /// Used to calculate Total Daily Energy Expenditure from BMR
        var multiplier: Double {
            switch self {
            case .sedentary: return 1.2      // Little to no exercise
            case .light: return 1.375        // Light exercise 1-3 days/week
            case .moderate: return 1.55      // Moderate exercise 3-5 days/week
            case .active: return 1.725       // Hard exercise 6-7 days/week
            case .athlete: return 1.9        // Very hard exercise, physical job
            }
        }
        
        /// Human-readable description for UI display
        var displayName: String {
            switch self {
            case .sedentary: return "Sedentary (little to no exercise)"
            case .light: return "Lightly active (light exercise 1-3 days/week)"
            case .moderate: return "Moderately active (moderate exercise 3-5 days/week)"
            case .active: return "Very active (hard exercise 6-7 days/week)"
            case .athlete: return "Extremely active (very hard exercise, physical job)"
            }
        }
    }
    
    // MARK: - Goal Types
    
    /**
     * Goal - Defines fitness objectives with corresponding calorie adjustment multipliers
     * 
     * These multipliers adjust the TDEE to create appropriate calorie deficits or surpluses
     * based on the user's specific fitness goals. The values are based on nutritional science
     * recommendations for sustainable weight management.
     */
    enum Goal: String, CaseIterable {
        case loseWeight = "lose_weight"
        case maintainWeight = "maintain_weight"
        case gainWeight = "gain_weight"
        case buildMuscle = "build_muscle"
        case improveFitness = "improve_fitness"
        
        /// Calorie adjustment multiplier based on fitness goal
        /// Applied to TDEE to create appropriate calorie targets
        var calorieMultiplier: Double {
            switch self {
            case .loseWeight: return 0.8        // 20% deficit for sustainable weight loss
            case .maintainWeight: return 1.0    // Maintenance calories
            case .gainWeight: return 1.15       // 15% surplus for weight gain
            case .buildMuscle: return 1.15      // 15% surplus for muscle building
            case .improveFitness: return 1.0    // Maintenance calories for fitness improvement
            }
        }
        
        /// Human-readable description for UI display
        var displayName: String {
            switch self {
            case .loseWeight: return "Lose weight"
            case .maintainWeight: return "Maintain current weight"
            case .gainWeight: return "Gain weight"
            case .buildMuscle: return "Build muscle"
            case .improveFitness: return "Improve fitness"
            }
        }
    }
    
    // MARK: - User Data Structure
    
    /**
     * UserData - Input parameters for calorie calculation
     * 
     * Contains all necessary user information required to calculate personalized
     * daily calorie goals using the BMR/TDEE algorithm.
     */
    struct UserData {
        let gender: String           // "male" or "female" for BMR calculation
        let dateOfBirth: Date        // Used to calculate current age
        let heightCm: Double         // Height in centimeters
        let weightKg: Double         // Weight in kilograms
        let activityLevel: ActivityLevel  // Physical activity level
        let goal: Goal               // Fitness objective
    }
    
    // MARK: - Calculation Results
    
    /**
     * CalculationResult - Output of calorie calculation algorithm
     * 
     * Contains all intermediate and final values from the BMR/TDEE calculation
     * for transparency and debugging purposes.
     */
    struct CalculationResult {
        let age: Int                 // Calculated age from date of birth
        let bmr: Double              // Basal Metabolic Rate in calories/day
        let tdee: Double             // Total Daily Energy Expenditure in calories/day
        let goalCalories: Int        // Final daily calorie target (rounded)
        let activityMultiplier: Double   // Activity level multiplier used
        let goalMultiplier: Double   // Goal adjustment multiplier used
    }
    
    // MARK: - Main Calculation Method
    
    /**
     * Calculates the daily calorie target based on user data
     * 
     * This is the main entry point for calorie calculation. It follows the scientific
     * approach of calculating BMR, applying activity multipliers for TDEE, and then
     * adjusting for specific fitness goals.
     * 
     * Algorithm Steps:
     * 1. Calculate age from date of birth
     * 2. Calculate BMR using Mifflin-St Jeor equation
     * 3. Calculate TDEE by applying activity multiplier
     * 4. Adjust TDEE based on fitness goal
     * 5. Round to nearest 50 calories for practicality
     * 
     * - Parameter userData: User's physical and lifestyle data
     * - Returns: CalculationResult with all intermediate and final values
     */
    static func calculateDailyCalorieTarget(for userData: UserData) -> CalculationResult {
        
        // Step 1: Calculate age from date of birth
        let age = calculateAge(from: userData.dateOfBirth)
        
        // Step 2: Calculate BMR using Mifflin-St Jeor equation
        let bmr = calculateBMR(
            weight: userData.weightKg,
            height: userData.heightCm,
            age: age,
            isMale: userData.gender.lowercased() == "male"
        )
        
        // Step 3: Calculate TDEE by applying activity multiplier
        let tdee = bmr * userData.activityLevel.multiplier
        
        // Step 4: Adjust TDEE based on fitness goal
        let adjustedCalories = tdee * userData.goal.calorieMultiplier
        
        // Step 5: Round to nearest 50 calories for practical tracking
        let goalCalories = Int(round(adjustedCalories / 50) * 50)
        
        return CalculationResult(
            age: age,
            bmr: bmr,
            tdee: tdee,
            goalCalories: goalCalories,
            activityMultiplier: userData.activityLevel.multiplier,
            goalMultiplier: userData.goal.calorieMultiplier
        )
    }
    
    // MARK: - Helper Methods
    
    /**
     * Calculates age from date of birth
     * 
     * Uses Calendar.current to determine the exact age in years based on
     * the difference between the birth date and current date.
     * 
     * - Parameter dateOfBirth: The user's birth date
     * - Returns: Age in years as an integer
     */
    private static func calculateAge(from dateOfBirth: Date) -> Int {
        let calendar = Calendar.current
        let now = Date()
        let ageComponents = calendar.dateComponents([.year], from: dateOfBirth, to: now)
        return ageComponents.year ?? 0
    }
    
    /**
     * Calculates BMR using the Mifflin-St Jeor equation
     * 
     * The Mifflin-St Jeor equation is considered one of the most accurate
     * methods for calculating Basal Metabolic Rate. It accounts for gender,
     * age, height, and weight to determine the number of calories needed
     * for basic physiological functions at rest.
     * 
     * Formula:
     * - Male:   BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) + 5
     * - Female: BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) - 161
     * 
     * - Parameters:
     *   - weight: Weight in kilograms
     *   - height: Height in centimeters
     *   - age: Age in years
     *   - isMale: True if male, false if female
     * - Returns: BMR in calories per day
     */
    private static func calculateBMR(weight: Double, height: Double, age: Int, isMale: Bool) -> Double {
        let baseBMR = 10 * weight + 6.25 * height - 5 * Double(age)
        
        if isMale {
            return baseBMR + 5      // Male constant
        } else {
            return baseBMR - 161    // Female constant
        }
    }
    
    // MARK: - Utility Methods
    
    /**
     * Converts activity level string to ActivityLevel enum
     * 
     * Handles various string formats that might come from user input or
     * stored data, ensuring robust parsing of activity level information.
     * 
     * - Parameter string: Activity level as string (case-insensitive)
     * - Returns: ActivityLevel enum if valid, nil otherwise
     */
    static func activityLevel(from string: String) -> ActivityLevel? {
        let normalizedString = string.lowercased()
        
        // Handle various string formats from UI and stored data
        switch normalizedString {
        case "sedentary", "sedentary (little to no exercise)":
            return .sedentary
        case "light", "lightly active", "lightly active (light exercise 1-3 days/week)":
            return .light
        case "moderate", "moderately active", "moderately active (moderate exercise 3-5 days/week)":
            return .moderate
        case "active", "very active", "very active (hard exercise 6-7 days/week)":
            return .active
        case "athlete", "extremely active", "extremely active (very hard exercise, physical job)":
            return .athlete
        default:
            return nil
        }
    }
    
    /**
     * Converts goal string to Goal enum
     * 
     * Handles various string formats for fitness goals, supporting both
     * display names and internal identifiers.
     * 
     * - Parameter string: Goal as string (case-insensitive)
     * - Returns: Goal enum if valid, nil otherwise
     */
    static func goal(from string: String) -> Goal? {
        let normalizedString = string.lowercased().replacingOccurrences(of: " ", with: "_")
        
        switch normalizedString {
        case "lose_weight", "lose weight", "lose":
            return .loseWeight
        case "maintain_weight", "maintain weight", "maintain":
            return .maintainWeight
        case "gain_weight", "gain weight", "gain":
            return .gainWeight
        case "build_muscle", "build muscle", "muscle":
            return .buildMuscle
        case "improve_fitness", "improve fitness", "fitness":
            return .improveFitness
        default:
            return nil
        }
    }
    
    /**
     * Validates if the calculated calorie target is within reasonable bounds
     * 
     * Ensures calculated calorie goals are within safe and practical ranges
     * to prevent unrealistic or potentially harmful targets.
     * 
     * Safety Thresholds:
     * - Minimum: 1000 calories (prevents dangerous deficits)
     * - Maximum: 4000 calories (prevents excessive surpluses)
     * 
     * - Parameter calories: The calculated calorie target to validate
     * - Returns: True if within valid range, false otherwise
     */
    static func validateCalorieTarget(_ calories: Int) -> Bool {
        // Minimum: 1000 calories (safety threshold for basic health)
        // Maximum: 4000 calories (reasonable upper limit for most users)
        return calories >= 1000 && calories <= 4000
    }
}

// MARK: - Extensions for User Model Integration

extension CalorieCalculator {
    
    /**
     * Creates UserData from User model for calorie calculation
     * 
     * Converts the stored User model into the UserData format required
     * for calorie calculation, handling date parsing and validation.
     * 
     * - Parameters:
     *   - user: The User model from the database
     *   - heightCm: Height in centimeters
     *   - weightKg: Weight in kilograms
     *   - activityLevel: Physical activity level
     *   - goal: Fitness objective
     * - Returns: UserData if all required fields are valid, nil otherwise
     */
    static func userData(from user: User, heightCm: Double, weightKg: Double, activityLevel: ActivityLevel, goal: Goal) -> UserData? {
        guard let gender = user.gender,
              let dobString = user.dob as String?,
              let dateOfBirth = DateFormatter.iso8601.date(from: dobString) else {
            return nil
        }
        
        return UserData(
            gender: gender,
            dateOfBirth: dateOfBirth,
            heightCm: heightCm,
            weightKg: weightKg,
            activityLevel: activityLevel,
            goal: goal
        )
    }
}

// MARK: - Date Formatter Extension

extension DateFormatter {
    /// ISO 8601 date formatter for consistent date parsing
    /// Format: "yyyy-MM-dd" (e.g., "1999-10-01")
    static let iso8601: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

// MARK: - Debug and Testing

extension CalorieCalculator {
    
    /**
     * Prints detailed calculation breakdown for debugging and verification
     * 
     * Provides comprehensive logging of all calculation steps and intermediate
     * values for debugging purposes and user transparency.
     * 
     * - Parameters:
     *   - result: The CalculationResult containing all calculation data
     *   - userData: The input UserData used for calculation
     */
    static func printCalculationBreakdown(_ result: CalculationResult, userData: UserData) {
        print("🔥 CALORIE CALCULATION BREAKDOWN")
        print("🔥 User: \(userData.gender), \(result.age) years old")
        print("🔥 Physical: \(userData.heightCm)cm, \(userData.weightKg)kg")
        print("🔥 Activity: \(userData.activityLevel.displayName) (×\(userData.activityLevel.multiplier))")
        print("🔥 Goal: \(userData.goal.displayName) (×\(userData.goal.calorieMultiplier))")
        print("🔥 BMR: \(Int(result.bmr)) calories/day")
        print("🔥 TDEE: \(Int(result.tdee)) calories/day")
        print("🔥 Goal Calories: \(result.goalCalories) calories/day")
        print("🔥 Validation: \(validateCalorieTarget(result.goalCalories) ? "✅ Valid" : "❌ Invalid")")
    }
}
