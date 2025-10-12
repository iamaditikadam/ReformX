//
//  LoggedFoodManager.swift
//  ReformX
//
//  Manages individual logged food items with Firestore storage
//

import Foundation
import Combine
import FirebaseFirestore

class LoggedFoodManager: ObservableObject {
    @Published var loggedFoods: [LoggedFood] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    private let authManager = AuthenticationManager.shared
    
    init() {
        loadLoggedFoods()
    }
    
    /// Loads logged foods for today
    func loadLoggedFoods() {
        guard let uid = authManager.currentUser?.id else {
            print("❌ LoggedFoodManager: User not authenticated")
            errorMessage = "User not authenticated"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let today = getTodayString()
        
        db.collection("users").document(uid).collection("loggedFoods").document(today).getDocument { [weak self] document, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                
                if let document = document, document.exists,
                   let data = document.data(),
                   let foodsData = data["foods"] as? [[String: Any]] {
                    
                    do {
                        let foods = try foodsData.compactMap { foodData -> LoggedFood? in
                            return try self?.createLoggedFoodFromFirestoreData(foodData)
                        }
                        self?.loggedFoods = foods.sorted { $0.loggedAt > $1.loggedAt } // Most recent first
                        print("🔥 LoggedFoodManager: Loaded \(foods.count) logged foods")
                    } catch {
                        self?.errorMessage = "Failed to parse logged foods: \(error.localizedDescription)"
                    }
                } else {
                    // No logged foods for today
                    self?.loggedFoods = []
                    print("🔥 LoggedFoodManager: No logged foods found for today")
                }
            }
        }
    }
    
    /// Adds a new logged food item
    func addLoggedFood(_ loggedFood: LoggedFood, completion: @escaping (Bool, String?) -> Void) {
        guard let uid = authManager.currentUser?.id else {
            completion(false, "User not authenticated")
            return
        }
        
        // Add to local array
        loggedFoods.insert(loggedFood, at: 0) // Insert at beginning (most recent first)
        
        // Save to Firestore
        saveLoggedFoodsToFirestore { [weak self] success, errorMessage in
            if !success {
                // Remove from local array if save failed
                if let index = self?.loggedFoods.firstIndex(where: { $0.id == loggedFood.id }) {
                    self?.loggedFoods.remove(at: index)
                }
            }
            completion(success, errorMessage)
        }
    }
    
    /// Removes a logged food item
    func removeLoggedFood(_ loggedFood: LoggedFood, completion: @escaping (Bool, String?) -> Void) {
        guard let uid = authManager.currentUser?.id else {
            completion(false, "User not authenticated")
            return
        }
        
        // Remove from local array
        if let index = loggedFoods.firstIndex(where: { $0.id == loggedFood.id }) {
            loggedFoods.remove(at: index)
        }
        
        // Save to Firestore
        saveLoggedFoodsToFirestore { [weak self] success, errorMessage in
            if !success {
                // Add back to local array if save failed
                self?.loggedFoods.insert(loggedFood, at: 0)
            }
            completion(success, errorMessage)
        }
    }
    
    /// Gets logged foods for a specific date
    func getLoggedFoodsForDate(_ date: Date, completion: @escaping ([LoggedFood], String?) -> Void) {
        guard let uid = authManager.currentUser?.id else {
            completion([], "User not authenticated")
            return
        }
        
        let dateString = getDateString(from: date)
        
        db.collection("users").document(uid).collection("loggedFoods").document(dateString).getDocument { document, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion([], error.localizedDescription)
                    return
                }
                
                if let document = document, document.exists,
                   let data = document.data(),
                   let foodsData = data["foods"] as? [[String: Any]] {
                    
                    do {
                        let foods = try foodsData.compactMap { foodData -> LoggedFood? in
                            return try self.createLoggedFoodFromFirestoreData(foodData)
                        }
                        completion(foods.sorted { $0.loggedAt > $1.loggedAt }, nil)
                    } catch {
                        completion([], "Failed to parse logged foods: \(error.localizedDescription)")
                    }
                } else {
                    completion([], nil)
                }
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func saveLoggedFoodsToFirestore(completion: @escaping (Bool, String?) -> Void) {
        guard let uid = authManager.currentUser?.id else {
            completion(false, "User not authenticated")
            return
        }
        
        let today = getTodayString()
        
        do {
            let foodsData = try loggedFoods.map { loggedFood in
                return try createFirestoreData(from: loggedFood)
            }
            
            let data: [String: Any] = [
                "foods": foodsData,
                "updatedAt": Timestamp(date: Date())
            ]
            
            db.collection("users").document(uid).collection("loggedFoods").document(today).setData(data) { error in
                DispatchQueue.main.async {
                    if let error = error {
                        completion(false, error.localizedDescription)
                    } else {
                        completion(true, nil)
                    }
                }
            }
        } catch {
            completion(false, "Failed to serialize logged foods: \(error.localizedDescription)")
        }
    }
    
    private func createLoggedFoodFromFirestoreData(_ data: [String: Any]) throws -> LoggedFood {
        guard let idString = data["id"] as? String,
              let id = UUID(uuidString: idString),
              let servingSize = data["servingSize"] as? Double,
              let loggedAtTimestamp = data["loggedAt"] as? Timestamp,
              let mealTypeString = data["mealType"] as? String,
              let mealType = MealType(rawValue: mealTypeString),
              let usdaFoodData = data["usdaFood"] as? [String: Any] else {
            throw NSError(domain: "LoggedFoodParsingError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing required logged food data"])
        }
        
        let usdaFood = try createUSDAFoodFromFirestoreData(usdaFoodData)
        
        return LoggedFood(
            id: id,
            usdaFood: usdaFood,
            servingSize: servingSize,
            loggedAt: loggedAtTimestamp.dateValue(),
            mealType: mealType
        )
    }
    
    private func createUSDAFoodFromFirestoreData(_ data: [String: Any]) throws -> USDAFood {
        guard let fdcId = data["fdcId"] as? Int,
              let description = data["description"] as? String,
              let foodNutrientsData = data["foodNutrients"] as? [[String: Any]] else {
            throw NSError(domain: "USDAFoodParsingError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing required USDA food data"])
        }
        
        let foodNutrients = try foodNutrientsData.map { nutrientData in
            return try createFoodNutrientFromFirestoreData(nutrientData)
        }
        
        return USDAFood(
            fdcId: fdcId,
            description: description,
            brandOwner: data["brandOwner"] as? String,
            dataType: data["dataType"] as? String,
            gtinUpc: data["gtinUpc"] as? String,
            publishedDate: data["publishedDate"] as? String,
            ingredients: data["ingredients"] as? String,
            marketCountry: data["marketCountry"] as? String,
            foodCategory: data["foodCategory"] as? String,
            modifiedDate: data["modifiedDate"] as? String,
            dataSource: data["dataSource"] as? String,
            servingSize: data["servingSize"] as? Double,
            servingSizeUnit: data["servingSizeUnit"] as? String,
            householdServingFullText: data["householdServingFullText"] as? String,
            tradeChannels: data["tradeChannels"] as? [String],
            allHighlightFields: data["allHighlightFields"] as? String,
            score: data["score"] as? Double,
            microbes: data["microbes"] as? [String],
            foodNutrients: foodNutrients
        )
    }
    
    private func createFoodNutrientFromFirestoreData(_ data: [String: Any]) throws -> FoodNutrient {
        guard let nutrientId = data["nutrientId"] as? Int,
              let nutrientName = data["nutrientName"] as? String,
              let unitName = data["unitName"] as? String else {
            throw NSError(domain: "FoodNutrientParsingError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing required food nutrient data"])
        }
        
        return FoodNutrient(
            nutrientId: nutrientId,
            nutrientName: nutrientName,
            nutrientNumber: data["nutrientNumber"] as? String,
            unitName: unitName,
            derivationCode: data["derivationCode"] as? String,
            derivationDescription: data["derivationDescription"] as? String,
            derivationId: data["derivationId"] as? Int,
            value: data["value"] as? Double
        )
    }
    
    private func createFirestoreData(from loggedFood: LoggedFood) throws -> [String: Any] {
        return [
            "id": loggedFood.id.uuidString,
            "servingSize": loggedFood.servingSize,
            "loggedAt": Timestamp(date: loggedFood.loggedAt),
            "mealType": loggedFood.mealType.rawValue,
            "usdaFood": try createFirestoreData(from: loggedFood.usdaFood)
        ]
    }
    
    private func createFirestoreData(from usdaFood: USDAFood) throws -> [String: Any] {
        return [
            "fdcId": usdaFood.fdcId,
            "description": usdaFood.description,
            "brandOwner": usdaFood.brandOwner as Any,
            "dataType": usdaFood.dataType as Any,
            "gtinUpc": usdaFood.gtinUpc as Any,
            "publishedDate": usdaFood.publishedDate as Any,
            "ingredients": usdaFood.ingredients as Any,
            "marketCountry": usdaFood.marketCountry as Any,
            "foodCategory": usdaFood.foodCategory as Any,
            "modifiedDate": usdaFood.modifiedDate as Any,
            "dataSource": usdaFood.dataSource as Any,
            "servingSize": usdaFood.servingSize as Any,
            "servingSizeUnit": usdaFood.servingSizeUnit as Any,
            "householdServingFullText": usdaFood.householdServingFullText as Any,
            "tradeChannels": usdaFood.tradeChannels as Any,
            "allHighlightFields": usdaFood.allHighlightFields as Any,
            "score": usdaFood.score as Any,
            "microbes": usdaFood.microbes as Any,
            "foodNutrients": try usdaFood.foodNutrients.map { createFirestoreData(from: $0) }
        ]
    }
    
    private func createFirestoreData(from foodNutrient: FoodNutrient) -> [String: Any] {
        return [
            "nutrientId": foodNutrient.nutrientId,
            "nutrientName": foodNutrient.nutrientName,
            "nutrientNumber": foodNutrient.nutrientNumber as Any,
            "unitName": foodNutrient.unitName,
            "derivationCode": foodNutrient.derivationCode as Any,
            "derivationDescription": foodNutrient.derivationDescription as Any,
            "derivationId": foodNutrient.derivationId as Any,
            "value": foodNutrient.value as Any
        ]
    }
    
    private func getTodayString() -> String {
        return getDateString(from: Date())
    }
    
    private func getDateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

// MARK: - Extensions

extension LoggedFoodManager {
    /// Gets total calories from all logged foods today
    func getTotalCaloriesToday() -> Int {
        return loggedFoods.reduce(0) { $0 + $1.calories }
    }
    
    /// Gets total protein from all logged foods today
    func getTotalProteinToday() -> Double {
        return loggedFoods.reduce(0) { $0 + $1.protein }
    }
    
    /// Gets total carbs from all logged foods today
    func getTotalCarbsToday() -> Double {
        return loggedFoods.reduce(0) { $0 + $1.carbs }
    }
    
    /// Gets total fats from all logged foods today
    func getTotalFatsToday() -> Double {
        return loggedFoods.reduce(0) { $0 + $1.fats }
    }
}
