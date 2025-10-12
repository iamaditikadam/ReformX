//
//  USDAFoodService.swift
//  ReformX
//
//  Created by Assistant on 9/10/2025.
//

import Foundation
import Combine

/// Configuration for the USDA Food Data Central API.
struct USDAAPIConfig {
    static let apiKey = "KpGKqBkBJ22R4BcZCRSNpeLbjbW2aH9zkaHBfFcp"
    static let baseURL = "https://api.nal.usda.gov/fdc/v1"
}

/// Represents the various states of a food search operation.
enum FoodSearchState {
    case idle
    case searching
    case loaded([USDAFood])
    case empty
    case error(String)
}

/// A service class for interacting with the USDA Food Data Central API.
class USDAFoodService: ObservableObject {
    @Published var searchState: FoodSearchState = .idle
    @Published var isLoading: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    private var searchTask: Task<Void, Never>?
    
    // Simple in-memory cache for search results
    private var searchCache: [String: (Date, [USDAFood])] = [:]
    private let cacheDuration: TimeInterval = 5 * 60 // 5 minutes

    /// Searches for food items in the USDA Food Database.
    /// - Parameter query: The search term for food items.
    func searchFoods(query: String) {
        searchTask?.cancel() // Cancel any previous search task

        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            searchState = .idle
            isLoading = false
            return
        }

        // Check cache first
        if let (timestamp, cachedFoods) = searchCache[query], Date().timeIntervalSince(timestamp) < cacheDuration {
            print("✅ USDAFoodService: Serving '\(query)' from cache.")
            searchState = cachedFoods.isEmpty ? .empty : .loaded(cachedFoods)
            isLoading = false
            return
        }

        isLoading = true
        searchState = .searching
        
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "\(USDAAPIConfig.baseURL)/foods/search?query=\(encodedQuery)&api_key=\(USDAAPIConfig.apiKey)") else {
            searchState = .error("Invalid URL")
            isLoading = false
            return
        }

        searchTask = Task {
            do {
                let (data, response) = try await URLSession.shared.data(from: url)
                
                // Debug: Print response details
                if let httpResponse = response as? HTTPURLResponse {
                    print("🔍 USDA API Response Status: \(httpResponse.statusCode)")
                    if httpResponse.statusCode != 200 {
                        let responseString = String(data: data, encoding: .utf8) ?? "No response body"
                        print("❌ Error Response: \(responseString)")
                    }
                }
                
                // Debug: Print raw JSON for inspection
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("📄 Raw API Response: \(jsonString.prefix(500))...")
                }
                
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    throw URLError(.badServerResponse)
                }
                
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let searchResponse = try decoder.decode(FoodSearchResponse.self, from: data)
                
                DispatchQueue.main.async {
                    if Task.isCancelled { return }
                    if searchResponse.foods.isEmpty {
                        self.searchState = .empty
                        self.searchCache[query] = (Date(), [])
                    } else {
                        self.searchState = .loaded(searchResponse.foods)
                        self.searchCache[query] = (Date(), searchResponse.foods)
                    }
                    self.isLoading = false
                }
            } catch {
                if Task.isCancelled { return }
                DispatchQueue.main.async {
                    print("❌ USDA API Error: \(error)")
                    self.searchState = .error("Failed to fetch foods: \(error.localizedDescription)")
                    self.isLoading = false
                }
            }
        }
    }
    
    /// Resets the search state to idle.
    func resetSearch() {
        searchTask?.cancel()
        searchState = .idle
        isLoading = false
    }
    
    // MARK: - Mock Data for Development
    
    /// Searches mock food data for development purposes.
    /// - Parameter query: The search term.
    func searchMockFoods(query: String) {
        isLoading = true
        searchState = .searching
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { // Simulate network delay
            let filteredFoods = USDAFoodService.mockFoods.filter { food in
                query.isEmpty || food.description.localizedCaseInsensitiveContains(query)
            }
            
            if filteredFoods.isEmpty && !query.isEmpty {
                self.searchState = .empty
            } else {
                self.searchState = .loaded(filteredFoods)
            }
            self.isLoading = false
        }
    }
    
    /// Comprehensive mock food database with realistic macro nutrients
    static let mockFoods: [USDAFood] = [
        // Grains & Cereals
        USDAFood(
            id: "170379",
            description: "Oats, dry",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 389),
                Nutrient(name: "Protein", unitName: "G", amount: 13.15),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 6.52),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 67.7),
                Nutrient(name: "Fiber, total dietary", unitName: "G", amount: 10.1),
                Nutrient(name: "Sugars, total including NLEA", unitName: "G", amount: 0.99),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 2)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        ),
        
        // Dairy
        USDAFood(
            id: "171286",
            description: "Yogurt, Greek, plain, nonfat",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 59),
                Nutrient(name: "Protein", unitName: "G", amount: 10.19),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 0.4),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 3.6),
                Nutrient(name: "Sugars, total including NLEA", unitName: "G", amount: 3.6),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 36)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        ),
        
        // Fruits
        USDAFood(
            id: "173944",
            description: "Bananas, raw",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 89),
                Nutrient(name: "Protein", unitName: "G", amount: 1.09),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 0.33),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 22.84),
                Nutrient(name: "Fiber, total dietary", unitName: "G", amount: 2.6),
                Nutrient(name: "Sugars, total including NLEA", unitName: "G", amount: 12.23),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 1)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        ),
        
        USDAFood(
            id: "173944",
            description: "Apples, raw, with skin",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 52),
                Nutrient(name: "Protein", unitName: "G", amount: 0.26),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 0.17),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 13.81),
                Nutrient(name: "Fiber, total dietary", unitName: "G", amount: 2.4),
                Nutrient(name: "Sugars, total including NLEA", unitName: "G", amount: 10.39),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 1)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        ),
        
        // Proteins
        USDAFood(
            id: "171051",
            description: "Chicken breast, roasted, skinless",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 165),
                Nutrient(name: "Protein", unitName: "G", amount: 31.02),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 3.57),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 0),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 74)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        ),
        
        USDAFood(
            id: "170405",
            description: "Salmon, Atlantic, farmed, cooked, dry heat",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 208),
                Nutrient(name: "Protein", unitName: "G", amount: 20.42),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 13.42),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 0),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 59)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        ),
        
        // Legumes
        USDAFood(
            id: "170555",
            description: "Lentils, raw",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 352),
                Nutrient(name: "Protein", unitName: "G", amount: 24.63),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 1.06),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 63.35),
                Nutrient(name: "Fiber, total dietary", unitName: "G", amount: 10.7),
                Nutrient(name: "Sugars, total including NLEA", unitName: "G", amount: 1.8),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 6)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        ),
        
        // Vegetables
        USDAFood(
            id: "169291",
            description: "Broccoli, raw",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 34),
                Nutrient(name: "Protein", unitName: "G", amount: 2.82),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 0.37),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 6.64),
                Nutrient(name: "Fiber, total dietary", unitName: "G", amount: 2.6),
                Nutrient(name: "Sugars, total including NLEA", unitName: "G", amount: 1.7),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 33)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        ),
        
        // Nuts & Seeds
        USDAFood(
            id: "172421",
            description: "Almonds, raw",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 579),
                Nutrient(name: "Protein", unitName: "G", amount: 21.15),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 49.93),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 21.55),
                Nutrient(name: "Fiber, total dietary", unitName: "G", amount: 12.5),
                Nutrient(name: "Sugars, total including NLEA", unitName: "G", amount: 4.35),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 1)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        ),
        
        // Rice & Grains
        USDAFood(
            id: "169395",
            description: "Rice, white, long-grain, regular, raw",
            brandOwner: nil,
            nutrients: [
                Nutrient(name: "Energy", unitName: "KCAL", amount: 365),
                Nutrient(name: "Protein", unitName: "G", amount: 7.13),
                Nutrient(name: "Total lipid (fat)", unitName: "G", amount: 0.66),
                Nutrient(name: "Carbohydrate, by difference", unitName: "G", amount: 79.95),
                Nutrient(name: "Fiber, total dietary", unitName: "G", amount: 1.3),
                Nutrient(name: "Sugars, total including NLEA", unitName: "G", amount: 0.12),
                Nutrient(name: "Sodium, Na", unitName: "MG", amount: 5)
            ],
            servingSize: 100,
            servingSizeUnit: "g"
        )
    ]
}


