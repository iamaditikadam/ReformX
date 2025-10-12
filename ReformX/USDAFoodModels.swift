//
//  USDAFoodModels.swift
//  ReformX
//
//  Created by Assistant on 9/10/2025.
//

import Foundation

// MARK: - USDA Food Database Models

/// Represents a single food item returned from the USDA Food Database search.
struct USDAFood: Identifiable, Codable {
    let fdcId: Int // FDC ID
    let description: String // Food name
    let brandOwner: String?
    let dataType: String?
    let gtinUpc: String?
    let publishedDate: String?
    let ingredients: String?
    let marketCountry: String?
    let foodCategory: String?
    let modifiedDate: String?
    let dataSource: String?
    let servingSize: Double?
    let servingSizeUnit: String?
    let householdServingFullText: String?
    let tradeChannels: [String]?
    let allHighlightFields: String?
    let score: Double?
    let microbes: [String]?
    let foodNutrients: [FoodNutrient]
    
    // Custom initializer for mock data compatibility
    init(fdcId: Int, description: String, brandOwner: String? = nil, dataType: String? = nil, gtinUpc: String? = nil, publishedDate: String? = nil, ingredients: String? = nil, marketCountry: String? = nil, foodCategory: String? = nil, modifiedDate: String? = nil, dataSource: String? = nil, servingSize: Double? = nil, servingSizeUnit: String? = nil, householdServingFullText: String? = nil, tradeChannels: [String]? = nil, allHighlightFields: String? = nil, score: Double? = nil, microbes: [String]? = nil, foodNutrients: [FoodNutrient]) {
        self.fdcId = fdcId
        self.description = description
        self.brandOwner = brandOwner
        self.dataType = dataType
        self.gtinUpc = gtinUpc
        self.publishedDate = publishedDate
        self.ingredients = ingredients
        self.marketCountry = marketCountry
        self.foodCategory = foodCategory
        self.modifiedDate = modifiedDate
        self.dataSource = dataSource
        self.servingSize = servingSize
        self.servingSizeUnit = servingSizeUnit
        self.householdServingFullText = householdServingFullText
        self.tradeChannels = tradeChannels
        self.allHighlightFields = allHighlightFields
        self.score = score
        self.microbes = microbes
        self.foodNutrients = foodNutrients
    }
    
    // Convenience initializer for mock data
    init(id: String, description: String, brandOwner: String? = nil, nutrients: [Nutrient], servingSize: Double? = nil, servingSizeUnit: String? = nil) {
        self.fdcId = Int(id) ?? 0
        self.description = description
        self.brandOwner = brandOwner
        self.dataType = "Foundation"
        self.gtinUpc = nil
        self.publishedDate = nil
        self.ingredients = nil
        self.marketCountry = nil
        self.foodCategory = "Food"
        self.modifiedDate = nil
        self.dataSource = nil
        self.servingSize = servingSize
        self.servingSizeUnit = servingSizeUnit
        self.householdServingFullText = nil
        self.tradeChannels = nil
        self.allHighlightFields = nil
        self.score = nil
        self.microbes = nil
        self.foodNutrients = nutrients.map { nutrient in
            FoodNutrient(
                nutrientId: 0,
                nutrientName: nutrient.name,
                nutrientNumber: nil,
                unitName: nutrient.unitName,
                derivationCode: nil,
                derivationDescription: nil,
                derivationId: nil,
                value: nutrient.amount
            )
        }
    }
    
    // Computed property to maintain compatibility
    var id: String {
        return String(fdcId)
    }
    
    var nutrients: [Nutrient] {
        return foodNutrients.compactMap { foodNutrient in
            guard let nutrient = foodNutrient.nutrient else { return nil }
            return Nutrient(
                name: nutrient.name,
                unitName: nutrient.unitName,
                amount: foodNutrient.amount
            )
        }
    }

    // Computed properties for easier access to macro nutrients
    var calories: Double {
        // Try different possible names for calories - USDA API uses various naming conventions
        let calorieNutrient = nutrients.first(where: { nutrient in
            let name = nutrient.name.lowercased()
            let unit = nutrient.unitName.uppercased()
            
            // Check for energy/calorie related names
            let isEnergy = name.contains("energy") || name.contains("calories") || name.contains("cal")
            // Check for calorie units
            let isCalorieUnit = unit == "KCAL" || unit == "KILOCALORIE" || unit == "CAL"
            
            return isEnergy && isCalorieUnit
        })
        
        let calories = calorieNutrient?.amount ?? 0
        print("🔍 USDAFood.calories: Found \(calories) calories for \(description)")
        return calories
    }

    var protein: Double {
        let proteinNutrient = nutrients.first(where: { 
            $0.name.lowercased().contains("protein") && $0.unitName.uppercased() == "G"
        })
        let protein = proteinNutrient?.amount ?? 0
        print("🔍 USDAFood.protein: Found \(protein)g protein for \(description)")
        return protein
    }

    var carbs: Double {
        let carbNutrient = nutrients.first(where: { 
            ($0.name.lowercased().contains("carbohydrate") || $0.name.lowercased().contains("carbs")) && 
            $0.unitName.uppercased() == "G"
        })
        let carbs = carbNutrient?.amount ?? 0
        print("🔍 USDAFood.carbs: Found \(carbs)g carbs for \(description)")
        return carbs
    }

    var fats: Double {
        let fatNutrient = nutrients.first(where: { 
            ($0.name.lowercased().contains("total lipid") || $0.name.lowercased().contains("fat")) && 
            $0.unitName.uppercased() == "G"
        })
        let fats = fatNutrient?.amount ?? 0
        print("🔍 USDAFood.fats: Found \(fats)g fats for \(description)")
        return fats
    }
    
    var fiber: Double {
        return nutrients.first(where: { 
            $0.name.contains("Fiber") && $0.unitName == "G"
        })?.amount ?? 0
    }
    
    var sugar: Double {
        return nutrients.first(where: { 
            $0.name.contains("Sugars") && $0.unitName == "G"
        })?.amount ?? 0
    }
    
    var sodium: Double {
        return nutrients.first(where: { 
            $0.name.contains("Sodium") && $0.unitName == "MG"
        })?.amount ?? 0
    }
    
    var defaultServingSize: Double {
        return servingSize ?? 100.0 // Default to 100g if not specified
    }

    /// Converts USDAFood to a generic FoodItem for UI display.
    func toFoodItem() -> FoodItem {
        return FoodItem(
            id: UUID(uuidString: id) ?? UUID(), // Convert FDC ID to UUID or generate new one
            name: description,
            caloriesPer100g: Int(calories),
            icon: "fork.knife", // Default icon
            protein: protein,
            carbs: carbs,
            fats: fats
        )
    }
}

/// Represents a nutrient in a food item.
struct Nutrient: Codable {
    let name: String
    let unitName: String
    let amount: Double
}

/// Represents a food nutrient from USDA API
struct FoodNutrient: Codable {
    let nutrientId: Int
    let nutrientName: String
    let nutrientNumber: String?
    let unitName: String
    let derivationCode: String?
    let derivationDescription: String?
    let derivationId: Int?
    let value: Double?
    
    // Computed property for compatibility
    var amount: Double {
        return value ?? 0.0
    }
    
    var nutrient: NutrientInfo? {
        return NutrientInfo(
            id: nutrientId,
            name: nutrientName,
            unitName: unitName
        )
    }
}

/// Represents nutrient information from USDA API
struct NutrientInfo: Codable {
    let id: Int
    let name: String
    let unitName: String
}

/// Top-level structure for USDA food search API response.
struct FoodSearchResponse: Codable {
    let totalHits: Int
    let currentPage: Int
    let totalPages: Int
    let pageList: [Int]?
    let foodSearchCriteria: FoodSearchCriteria?
    let foods: [USDAFood]
}

/// Search criteria used in the request
struct FoodSearchCriteria: Codable {
    let query: String?
    let generalSearchInput: String?
    let pageNumber: Int?
    let numberOfResultsPerPage: Int?
    let pageSize: Int?
    let requireAllWords: Bool?
}

/// Top-level structure for USDA food details API response (if needed for more detail).
struct FoodDetailsResponse: Codable {
    let fdcId: Int
    let description: String
    let foodNutrients: [Nutrient]
    // Add other relevant fields as needed
}

// MARK: - App-Specific Meal Logging Models

/// Represents a food item that has been logged by the user with portion size.
struct LoggedFood: Identifiable, Codable {
    let id: UUID
    let usdaFood: USDAFood
    let servingSize: Double // in grams
    let loggedAt: Date
    let mealType: MealType
    
    init(usdaFood: USDAFood, servingSize: Double, loggedAt: Date, mealType: MealType) {
        self.id = UUID()
        self.usdaFood = usdaFood
        self.servingSize = servingSize
        self.loggedAt = loggedAt
        self.mealType = mealType
    }
    
    init(id: UUID, usdaFood: USDAFood, servingSize: Double, loggedAt: Date, mealType: MealType) {
        self.id = id
        self.usdaFood = usdaFood
        self.servingSize = servingSize
        self.loggedAt = loggedAt
        self.mealType = mealType
    }

    /// Calculate macros for the logged portion size
    var calories: Int {
        return Int((usdaFood.calories * servingSize) / usdaFood.defaultServingSize)
    }
    
    var protein: Double {
        return (usdaFood.protein * servingSize) / usdaFood.defaultServingSize
    }
    
    var carbs: Double {
        return (usdaFood.carbs * servingSize) / usdaFood.defaultServingSize
    }
    
    var fats: Double {
        return (usdaFood.fats * servingSize) / usdaFood.defaultServingSize
    }
    
    var fiber: Double {
        return (usdaFood.fiber * servingSize) / usdaFood.defaultServingSize
    }
    
    var sugar: Double {
        return (usdaFood.sugar * servingSize) / usdaFood.defaultServingSize
    }
    
    var sodium: Double {
        return (usdaFood.sodium * servingSize) / usdaFood.defaultServingSize
    }
}

/// Defines categories for meals.
enum MealType: String, CaseIterable, Codable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"

    var displayName: String {
        return self.rawValue
    }

    var icon: String {
        switch self {
        case .breakfast: return "sun.max.fill"
        case .lunch: return "takeoutbag.and.cup.and.straw.fill"
        case .dinner: return "moon.fill"
        case .snack: return "carrot.fill"
        }
    }
}

// MARK: - Enhanced Food Item for UI

/// Enhanced FoodItem that includes all macro nutrients for proportional calculation
struct EnhancedFoodItem: Identifiable {
    let id = UUID()
    let usdaFood: USDAFood
    let portionSize: Double // Current portion size in grams
    
    var name: String {
        return usdaFood.description
    }
    
    var calories: Int {
        return Int((usdaFood.calories * portionSize) / usdaFood.defaultServingSize)
    }
    
    var protein: Double {
        return (usdaFood.protein * portionSize) / usdaFood.defaultServingSize
    }
    
    var carbs: Double {
        return (usdaFood.carbs * portionSize) / usdaFood.defaultServingSize
    }
    
    var fats: Double {
        return (usdaFood.fats * portionSize) / usdaFood.defaultServingSize
    }
    
    var fiber: Double {
        return (usdaFood.fiber * portionSize) / usdaFood.defaultServingSize
    }
    
    var sugar: Double {
        return (usdaFood.sugar * portionSize) / usdaFood.defaultServingSize
    }
    
    var sodium: Double {
        return (usdaFood.sodium * portionSize) / usdaFood.defaultServingSize
    }
    
    /// Creates a new EnhancedFoodItem with updated portion size
    func withPortionSize(_ newPortionSize: Double) -> EnhancedFoodItem {
        return EnhancedFoodItem(usdaFood: usdaFood, portionSize: newPortionSize)
    }
}


