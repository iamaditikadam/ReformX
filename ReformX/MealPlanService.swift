//
//  MealPlanService.swift
//  ReformX
//
//  Created by Assistant on 9/10/2025.
//  Service for AWS Lambda meal planning integration
//

import Foundation
import FirebaseAuth

@MainActor
class MealPlanService: ObservableObject {
    @Published var mealPlanState: MealPlanState = .idle
    @Published var isLoading = false
    
    // AWS API Gateway URL - Will be updated after Terraform deployment
    private let apiBaseURL = "https://yjxgm36w5f.execute-api.us-east-1.amazonaws.com/prod"
    private let generateMealPlanEndpoint = "/meal-plan/generate"
    
    // MARK: - Generate Meal Plan
    
    func generateMealPlan(preferences: MealPlanPreferences) async {
        isLoading = true
        mealPlanState = .loading
        
        // DEBUG: Log the preferences being used
        print("🍽️ MealPlanService: User preferences:")
        print("📊 Goal Calories: \(preferences.goalCalories)")
        print("📊 Diet: \(preferences.diet ?? "none")")
        print("📊 Macro Split: \(preferences.macroSplit.protein)%P, \(preferences.macroSplit.carbs)%C, \(preferences.macroSplit.fat)%F")
        print("📊 Allergens: \(preferences.allergens ?? [])")
        print("📊 Dislikes: \(preferences.dislikes ?? [])")
        print("📊 Meals Per Day: \(preferences.mealsPerDay)")
        
        do {
            // Get Firebase ID token for authorization
            guard let user = Auth.auth().currentUser else {
                mealPlanState = .error("User not authenticated")
                isLoading = false
                return
            }
            
            let idToken = try await user.getIDToken()
            
            // Create request payload
            let request = MealPlanRequest(
                goalCalories: preferences.goalCalories,
                macroSplit: preferences.macroSplit,
                diet: preferences.diet,
                allergens: preferences.allergens,
                dislikes: preferences.dislikes,
                mealsPerDay: preferences.mealsPerDay,
                date: ISO8601DateFormatter().string(from: Date())
            )
            
            // DEBUG: Log the request being sent
            print("🚀 MealPlanService: Sending request to API:")
            print("📤 URL: \(apiBaseURL + generateMealPlanEndpoint)")
            print("📤 Request Body: \(String(data: try JSONEncoder().encode(request), encoding: .utf8) ?? "Failed to encode")")
            
            // Generate meal plan using AWS API
            let mealPlan = try await performMealPlanRequest(request: request, idToken: idToken)
            
            mealPlanState = .loaded(mealPlan)
            isLoading = false
            
            print("✅ MealPlanService: Successfully generated meal plan with \(mealPlan.meals.count) meals")
            
        } catch {
            print("❌ MealPlanService: Failed to generate meal plan: \(error)")
            mealPlanState = .error(error.localizedDescription)
            isLoading = false
        }
    }
    
    // MARK: - Private Methods
    
    private func performMealPlanRequest(request: MealPlanRequest, idToken: String) async throws -> MealPlanResponse {
        guard let url = URL(string: apiBaseURL + generateMealPlanEndpoint) else {
            throw MealPlanError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw MealPlanError.encodingError(error)
        }
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw MealPlanError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw MealPlanError.apiError(httpResponse.statusCode, errorMessage)
        }
        
        do {
            let mealPlanResponse = try JSONDecoder().decode(MealPlanResponse.self, from: data)
            return mealPlanResponse
        } catch {
            throw MealPlanError.decodingError(error)
        }
    }
    
    // MARK: - Reset
    
    func reset() {
        mealPlanState = .idle
        isLoading = false
    }
}

// MARK: - Error Types

enum MealPlanError: LocalizedError {
    case invalidURL
    case encodingError(Error)
    case decodingError(Error)
    case invalidResponse
    case apiError(Int, String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .encodingError(let error):
            return "Failed to encode request: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from server"
        case .apiError(let code, let message):
            return "API Error \(code): \(message)"
        }
    }
}

// MARK: - Mock Data for Development

extension MealPlanService {
    
    /// Generates a mock meal plan for development/testing
    func generateMockMealPlan() async throws -> MealPlanResponse {
        // Simulate API delay
        try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        let mockResponse = MealPlanResponse(
            dailyTotals: DailyTotals(
                totalCalories: 1850,
                totalCarbs: 208.5,
                totalProtein: 115.2,
                totalFat: 61.8,
                caloriesRemaining: 150
            ),
            meals: [
                MealPlanMeal(
                    mealType: .breakfast,
                    mealName: "Power Breakfast",
                    items: [
                        MealItem(
                            name: "Oatmeal",
                            amount: 50,
                            calories: 190,
                            carbs: 34,
                            protein: 7,
                            fat: 3.2,
                            usdaFoodId: 168463
                        ),
                        MealItem(
                            name: "Banana",
                            amount: 120,
                            calories: 105,
                            carbs: 27,
                            protein: 1.3,
                            fat: 0.4,
                            usdaFoodId: 173944
                        ),
                        MealItem(
                            name: "Almonds",
                            amount: 15,
                            calories: 87,
                            carbs: 3.2,
                            protein: 3.2,
                            fat: 7.5,
                            usdaFoodId: 170567
                        )
                    ],
                    totals: MealTotals(
                        totalCalories: 382,
                        totalCarbs: 64.2,
                        totalProtein: 11.5,
                        totalFat: 11.1
                    )
                ),
                MealPlanMeal(
                    mealType: .lunch,
                    mealName: "Balanced Lunch",
                    items: [
                        MealItem(
                            name: "Grilled Chicken Breast",
                            amount: 150,
                            calories: 248,
                            carbs: 0,
                            protein: 46.2,
                            fat: 5.4,
                            usdaFoodId: 171077
                        ),
                        MealItem(
                            name: "Brown Rice",
                            amount: 80,
                            calories: 111,
                            carbs: 23,
                            protein: 2.6,
                            fat: 0.9,
                            usdaFoodId: 169292
                        ),
                        MealItem(
                            name: "Steamed Broccoli",
                            amount: 100,
                            calories: 34,
                            carbs: 6.6,
                            protein: 2.8,
                            fat: 0.4,
                            usdaFoodId: 170379
                        )
                    ],
                    totals: MealTotals(
                        totalCalories: 393,
                        totalCarbs: 29.6,
                        totalProtein: 51.6,
                        totalFat: 6.7
                    )
                ),
                MealPlanMeal(
                    mealType: .dinner,
                    mealName: "Light Dinner",
                    items: [
                        MealItem(
                            name: "Salmon Fillet",
                            amount: 120,
                            calories: 208,
                            carbs: 0,
                            protein: 22.4,
                            fat: 12.2,
                            usdaFoodId: 175167
                        ),
                        MealItem(
                            name: "Sweet Potato",
                            amount: 100,
                            calories: 86,
                            carbs: 20.1,
                            protein: 1.6,
                            fat: 0.1,
                            usdaFoodId: 168482
                        ),
                        MealItem(
                            name: "Mixed Vegetables",
                            amount: 80,
                            calories: 25,
                            carbs: 5.2,
                            protein: 1.2,
                            fat: 0.2,
                            usdaFoodId: 169248
                        )
                    ],
                    totals: MealTotals(
                        totalCalories: 319,
                        totalCarbs: 25.3,
                        totalProtein: 25.2,
                        totalFat: 12.5
                    )
                )
            ],
            planId: "mock-plan-\(UUID().uuidString)",
            generatedAt: ISO8601DateFormatter().string(from: Date())
        )
        
        print("✅ MealPlanService: Generated mock meal plan")
        return mockResponse
    }
}
