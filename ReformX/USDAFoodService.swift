//
//  USDAFoodService.swift
//  ReformX
//
//  Created by Assistant on 9/10/2025.
//

import Foundation
import Combine

/// Configuration for the USDA Food Data Central API.
/// Now uses secure configuration management through ConfigManager
struct USDAAPIConfig {
    /// USDA API key loaded securely from environment variables
    static let apiKey: String = ConfigManager.USDAConfig.apiKey
    static let baseURL = ConfigManager.USDAConfig.baseURL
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
        let fullURL = "\(USDAAPIConfig.baseURL)/foods/search?query=\(encodedQuery)&api_key=\(USDAAPIConfig.apiKey)"
        print("🔍 USDAFoodService: Making request to: \(fullURL)")
        
        guard let url = URL(string: fullURL) else {
            print("❌ USDAFoodService: Invalid URL constructed")
            searchState = .error("Invalid URL")
            isLoading = false
            return
        }

        searchTask = Task {
            do {
                print("🔍 USDAFoodService: Starting network request...")
                let (data, response) = try await URLSession.shared.data(from: url)
                print("🔍 USDAFoodService: Network request completed")
                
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
                    print("❌ Error details: \(error)")
                    if let urlError = error as? URLError {
                        print("❌ URLError code: \(urlError.code.rawValue)")
                        print("❌ URLError description: \(urlError.localizedDescription)")
                    }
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
    /// Mock search method removed - now uses only real USDA API
    
    // MARK: - Mock Data Removed
    
    /// Mock data has been removed - app now uses only real USDA API data
}


