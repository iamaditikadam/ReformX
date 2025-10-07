//
//  CalorieCalculator.swift
//  ReformX
//
//  Calorie Target Calculation Algorithm
//  Implements BMR (Mifflin–St Jeor) and TDEE calculations with goal adjustments
//

import Foundation

struct CalorieCalculator {
    
    // MARK: - Activity Level Multipliers
    enum ActivityLevel: String, CaseIterable {
        case sedentary = "sedentary"
        case light = "light"
        case moderate = "moderate"
        case active = "active"
        case athlete = "athlete"
        
        var multiplier: Double {
            switch self {
            case .sedentary: return 1.2
            case .light: return 1.375
            case .moderate: return 1.55
            case .active: return 1.725
            case .athlete: return 1.9
            }
        }
        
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
    enum Goal: String, CaseIterable {
        case loseWeight = "lose_weight"
        case maintainWeight = "maintain_weight"
        case gainWeight = "gain_weight"
        case buildMuscle = "build_muscle"
        case improveFitness = "improve_fitness"
        
        var calorieMultiplier: Double {
            switch self {
            case .loseWeight: return 0.8
            case .maintainWeight: return 1.0
            case .gainWeight: return 1.15
            case .buildMuscle: return 1.15
            case .improveFitness: return 1.0
            }
        }
        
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
    struct UserData {
        let gender: String
        let dateOfBirth: Date
        let heightCm: Double
        let weightKg: Double
        let activityLevel: ActivityLevel
        let goal: Goal
    }
    
    // MARK: - Calculation Results
    struct CalculationResult {
        let age: Int
        let bmr: Double
        let tdee: Double
        let goalCalories: Int
        let activityMultiplier: Double
        let goalMultiplier: Double
    }
    
    // MARK: - Main Calculation Method
    
    /// Calculates the daily calorie target based on user data
    /// - Parameter userData: User's physical and lifestyle data
    /// - Returns: CalculationResult with all intermediate and final values
    static func calculateDailyCalorieTarget(for userData: UserData) -> CalculationResult {
        
        // Step 2: Calculate age
        let age = calculateAge(from: userData.dateOfBirth)
        
        // Step 3: Calculate BMR using Mifflin-St Jeor equation
        let bmr = calculateBMR(
            weight: userData.weightKg,
            height: userData.heightCm,
            age: age,
            isMale: userData.gender.lowercased() == "male"
        )
        
        // Step 4: Calculate TDEE by applying activity multiplier
        let tdee = bmr * userData.activityLevel.multiplier
        
        // Step 5: Adjust for goal
        let adjustedCalories = tdee * userData.goal.calorieMultiplier
        
        // Step 6: Round to nearest 50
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
    
    /// Calculates age from date of birth
    private static func calculateAge(from dateOfBirth: Date) -> Int {
        let calendar = Calendar.current
        let now = Date()
        let ageComponents = calendar.dateComponents([.year], from: dateOfBirth, to: now)
        return ageComponents.year ?? 0
    }
    
    /// Calculates BMR using Mifflin-St Jeor equation
    /// - Parameters:
    ///   - weight: Weight in kilograms
    ///   - height: Height in centimeters
    ///   - age: Age in years
    ///   - isMale: True if male, false if female
    /// - Returns: BMR in calories per day
    private static func calculateBMR(weight: Double, height: Double, age: Int, isMale: Bool) -> Double {
        let baseBMR = 10 * weight + 6.25 * height - 5 * Double(age)
        
        if isMale {
            return baseBMR + 5
        } else {
            return baseBMR - 161
        }
    }
    
    // MARK: - Utility Methods
    
    /// Converts activity level string to enum
    static func activityLevel(from string: String) -> ActivityLevel? {
        let normalizedString = string.lowercased()
        
        // Handle various string formats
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
    
    /// Converts goal string to enum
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
    
    /// Validates if the calculated calorie target is within reasonable bounds
    static func validateCalorieTarget(_ calories: Int) -> Bool {
        // Minimum: 1000 calories (safety threshold)
        // Maximum: 4000 calories (reasonable upper limit)
        return calories >= 1000 && calories <= 4000
    }
}

// MARK: - Extensions for User Model Integration

extension CalorieCalculator {
    
    /// Creates UserData from User model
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
    static let iso8601: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

// MARK: - Debug and Testing

extension CalorieCalculator {
    
    /// Prints detailed calculation breakdown for debugging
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
