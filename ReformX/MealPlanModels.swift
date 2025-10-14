//
//  MealPlanModels.swift
//  ReformX
//
//  Created by Assistant on 9/10/2025.
//  Models for AWS Lambda meal planning integration
//

import Foundation

// MARK: - Meal Plan Request
struct MealPlanRequest: Codable {
    let goalCalories: Int
    let macroSplit: MacroSplit
    let diet: String?
    let allergens: [String]?
    let dislikes: [String]?
    let mealsPerDay: Int
    let date: String // ISO 8601 format
    
    struct MacroSplit: Codable {
        let carbs: Double // percentage
        let protein: Double // percentage
        let fat: Double // percentage
    }
}

// MARK: - Meal Plan Response
struct MealPlanResponse: Codable {
    let dailyTotals: DailyTotals
    let meals: [MealPlanMeal]
    let planId: String?
    let generatedAt: String
}

struct DailyTotals: Codable {
    let totalCalories: Int
    let totalCarbs: Double
    let totalProtein: Double
    let totalFat: Double
    let caloriesRemaining: Int
}

struct MealPlanMeal: Codable, Identifiable {
    let id = UUID()
    let mealType: MealType
    let mealName: String
    let items: [MealItem]
    let totals: MealTotals
    
    enum CodingKeys: String, CodingKey {
        case mealType, mealName, items, totals
    }
    
    enum MealType: String, Codable, CaseIterable {
        case breakfast = "breakfast"
        case lunch = "lunch"
        case dinner = "dinner"
        case snack = "snack"
        
        var displayName: String {
            return rawValue.capitalized
        }
        
        var icon: String {
            switch self {
            case .breakfast: return "sunrise"
            case .lunch: return "sun.max"
            case .dinner: return "sunset"
            case .snack: return "heart"
            }
        }
        
        var color: String {
            switch self {
            case .breakfast: return "#FFA500" // Orange
            case .lunch: return "#32CD32" // Green
            case .dinner: return "#4169E1" // Blue
            case .snack: return "#FF69B4" // Pink
            }
        }
    }
}

struct MealItem: Codable, Identifiable {
    let id = UUID()
    let name: String
    let amount: Double // in grams
    let calories: Int
    let carbs: Double
    let protein: Double
    let fat: Double
    let usdaFoodId: Int?
    
    enum CodingKeys: String, CodingKey {
        case name, amount, calories, carbs, protein, fat, usdaFoodId
    }
}

struct MealTotals: Codable {
    let totalCalories: Int
    let totalCarbs: Double
    let totalProtein: Double
    let totalFat: Double
}

// MARK: - Meal Plan State
enum MealPlanState {
    case idle
    case loading
    case loaded(MealPlanResponse)
    case error(String)
}

// MARK: - User Preferences for Meal Planning
struct MealPlanPreferences: Codable {
    let goalCalories: Int
    let macroSplit: MealPlanRequest.MacroSplit
    let diet: String?
    let allergens: [String]?
    let dislikes: [String]?
    let mealsPerDay: Int
    
    static let defaultPreferences = MealPlanPreferences(
        goalCalories: 2000,
        macroSplit: MealPlanRequest.MacroSplit(
            carbs: 45.0,
            protein: 25.0,
            fat: 30.0
        ),
        diet: nil,
        allergens: [],
        dislikes: [],
        mealsPerDay: 3
    )
}
