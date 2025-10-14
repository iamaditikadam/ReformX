//
//  LogCaloriesView.swift
//  ReformX
//
//  Created by Assistant on 28/8/2025.
//  Updated: 9/10/2025 - Added USDA Food Database integration with proportional macro calculation
//

import SwiftUI

struct FoodItem: Identifiable {
    let id: UUID
    let name: String
    let caloriesPer100g: Int
    let icon: String
    let protein: Double
    let carbs: Double
    let fats: Double
}

struct LogCaloriesView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var foodService = USDAFoodService()
    @StateObject private var dailyTrackingManager = DailyTrackingManager()
    @StateObject private var loggedFoodManager = LoggedFoodManager()
    
    @State private var searchText = ""
    @State private var selectedUSDAFood: USDAFood?
    @State private var portionSize: Double = 100
    @State private var isViewAnimated = false
    @State private var showingSuccessAlert = false
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92
    
    // Computed property to get foods for display
    var displayFoods: [USDAFood] {
        switch foodService.searchState {
        case .loaded(let foods):
            return foods
        case .idle, .searching, .error, .empty:
            return [] // No mock data - only real USDA API data
        }
    }
    
    var filteredFoods: [FoodItem] {
        let foods = displayFoods.map { $0.toFoodItem() }
        if searchText.isEmpty {
            return foods
        } else {
            return foods.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    // Helper to get filtered USDA foods that match the filtered FoodItems
    var filteredUSDAFoods: [USDAFood] {
        if searchText.isEmpty {
            return displayFoods
        } else {
            return displayFoods.filter { $0.description.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    // Enhanced food item with proportional macro calculation
    var enhancedSelectedFood: EnhancedFoodItem? {
        guard let selectedUSDAFood = selectedUSDAFood else { return nil }
        return EnhancedFoodItem(usdaFood: selectedUSDAFood, portionSize: portionSize)
    }
    
    var selectedFood: FoodItem? {
        guard let selectedUSDAFood = selectedUSDAFood else { return nil }
        return selectedUSDAFood.toFoodItem()
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Animated Header
                HStack {
                    Button("Close") {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            dismiss()
                        }
                    }
                    .foregroundColor(.black)
                    .font(.system(size: 16, weight: .medium))
                    .scaleEffect(isViewAnimated ? 1.0 : 0.8)
                    .opacity(isViewAnimated ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8), value: isViewAnimated)
                    
                    Spacer()
                    
                    Text("Log Calories")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                        .offset(y: isViewAnimated ? 0 : 20)
                        .opacity(isViewAnimated ? 1.0 : 0.0)
                        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.1), value: isViewAnimated)
                    
                    Spacer()
                    
                    // Invisible spacer for centering
                    Button("Close") { }
                        .foregroundColor(.clear)
                        .font(.system(size: 16, weight: .medium))
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
                
                // Animated Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                        .font(.system(size: 16))
                    
                    TextField("Search for food...", text: $searchText)
                        .font(.system(size: 16))
                        .foregroundColor(.black)
                        .onChange(of: searchText) {
                            // Debounce search to avoid too many API calls
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                performSearch(searchText)
                            }
                        }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.black.opacity(0.2), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
                .offset(y: isViewAnimated ? 0 : 20)
                .opacity(isViewAnimated ? 1.0 : 0.0)
                .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isViewAnimated)
                
                // Animated Food List
                ScrollView {
                    VStack(spacing: 12) {
                        // Debug info (remove in production)
                        if !displayFoods.isEmpty {
                            Text("Debug: Found \(displayFoods.count) foods, \(filteredFoods.count) filtered")
                                .font(.system(size: 10))
                                .foregroundColor(.gray)
                                .padding(.horizontal)
                        }
                        
                        // Welcome message when no search has been performed
                        if case .idle = foodService.searchState, searchText.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 48))
                                    .foregroundColor(.gray.opacity(0.6))
                                
                                Text("Search Food Items")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.black)
                                
                                Text("Start typing in the search bar above to find and log your favorite foods")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                            .padding(.vertical, 60)
                            .offset(x: isViewAnimated ? 0 : -20)
                            .opacity(isViewAnimated ? 1.0 : 0.0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3), value: isViewAnimated)
                        }
                        
                        // Search state indicator
                        if foodService.isLoading {
                            HStack {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("Searching foods...")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .offset(x: isViewAnimated ? 0 : -20)
                            .opacity(isViewAnimated ? 1.0 : 0.0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3), value: isViewAnimated)
                        } else if case .error(let message) = foodService.searchState {
                            Text("Search error: \(message)")
                                .font(.system(size: 14))
                                .foregroundColor(.red)
                                .padding()
                                .offset(x: isViewAnimated ? 0 : -20)
                                .opacity(isViewAnimated ? 1.0 : 0.0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3), value: isViewAnimated)
                        } else if case .empty = foodService.searchState {
                            Text("No foods found. Try a different search term.")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                                .padding()
                                .offset(x: isViewAnimated ? 0 : -20)
                                .opacity(isViewAnimated ? 1.0 : 0.0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3), value: isViewAnimated)
                        } else {
                            ForEach(Array(filteredFoods.enumerated()), id: \.offset) { index, food in
                                FoodItemRow(
                                    food: food,
                                    isSelected: selectedUSDAFood?.fdcId == filteredUSDAFoods[index].fdcId,
                                    onTap: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            // Find the corresponding USDA food from filtered results
                                            if index < filteredUSDAFoods.count {
                                                let usdaFood = filteredUSDAFoods[index]
                                                selectedUSDAFood = usdaFood
                                                portionSize = usdaFood.defaultServingSize
                                                print("🔍 LogCaloriesView: Selected \(usdaFood.description) with \(usdaFood.calories) calories per 100g")
                                                print("🔍 LogCaloriesView: Selection state updated - isSelected: true")
                                            }
                                        }
                                    }
                                )
                                .offset(x: isViewAnimated ? 0 : -20)
                                .opacity(isViewAnimated ? 1.0 : 0.0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3 + Double(index) * 0.1), value: isViewAnimated)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                // Floating Serving Size Bar
                if selectedFood != nil {
                    VStack(spacing: 0) {
                        // Spacer to push the floating bar to the bottom
                        Spacer()
                        
                        // Floating bar with shadow and rounded corners
                        VStack(spacing: 16) {
                            // Macro Nutrients Display - Compact Style
                            if let enhancedFood = enhancedSelectedFood {
                                HStack(spacing: 8) {
                                    // Carbs
                                    MacroLabel(
                                        value: "\(Int(enhancedFood.carbs))C",
                                        color: Color(red: 0.0, green: 0.478, blue: 1.0), // Light blue
                                        backgroundColor: Color(red: 0.0, green: 0.478, blue: 1.0).opacity(0.2)
                                    )
                                    
                                    // Protein
                                    MacroLabel(
                                        value: "\(Int(enhancedFood.protein))P",
                                        color: Color(red: 0.5, green: 0.0, blue: 0.5), // Purple
                                        backgroundColor: Color(red: 0.5, green: 0.0, blue: 0.5).opacity(0.2)
                                    )
                                    
                                    // Fat
                                    MacroLabel(
                                        value: "\(Int(enhancedFood.fats))F",
                                        color: Color(red: 1.0, green: 0.5, blue: 0.0), // Orange
                                        backgroundColor: Color(red: 1.0, green: 0.5, blue: 0.0).opacity(0.2)
                                    )
                                    
                                    Spacer()
                                    
                                    // Total calories
                                    Text("\(enhancedFood.calories) kcal")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.black)
                                }
                            }
                            
                            // Serving size controls
                            VStack(spacing: 12) {
                                HStack {
                                    Text("Amount (grams)")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.black)
                                    
                                    Spacer()
                                    
                                    TextField("", value: $portionSize, format: .number)
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.black)
                                        .multilineTextAlignment(.center)
                                        .frame(width: 80)
                                        .padding(.vertical, 8)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(Color.white)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .stroke(accentPink.opacity(0.3), lineWidth: 1)
                                                )
                                        )
                                }
                                
                                Slider(value: $portionSize, in: 1...500, step: 1)
                                    .accentColor(accentPink)
                            }
                            
                            // Log Food Button
                            Button(action: {
                                logFoodToDailyTracking()
                            }) {
                                Text("Log Food")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(accentPink)
                                    )
                            }
                            .disabled(selectedFood == nil || (enhancedSelectedFood?.calories ?? 0) <= 0)
                            .opacity((selectedFood == nil || (enhancedSelectedFood?.calories ?? 0) <= 0) ? 0.5 : 1.0)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white)
                                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: -5)
                                .shadow(color: Color.black.opacity(0.05), radius: 20, x: 0, y: -10)
                        )
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                        .offset(y: isViewAnimated ? 0 : 100)
                        .opacity(isViewAnimated ? 1.0 : 0.0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.5), value: isViewAnimated)
                    }
                }
            }
            .background(Color.white)
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation {
                isViewAnimated = true
            }
            // No initial data loading - users must search for real foods
        }
        .transition(.asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .move(edge: .bottom).combined(with: .opacity)
        ))
        .alert("Food Logged Successfully!", isPresented: $showingSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            if let selectedFood = selectedFood {
                Text("\(selectedFood.name) - \(enhancedSelectedFood?.calories ?? 0) kcal logged successfully!")
            }
        }
    }
    
    // MARK: - Private Methods
    
    /// Performs search with debouncing
    private func performSearch(_ query: String) {
        if query.count >= 2 {
            // Search real USDA Food Database API
            foodService.searchFoods(query: query)
            
            // No fallback - only real API data
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                if case .error = self.foodService.searchState {
                    print("🔄 USDA API failed - no fallback data available")
                }
            }
        } else if query.isEmpty {
            foodService.resetSearch()
        }
    }
    
    /// Logs the selected food to daily tracking
    private func logFoodToDailyTracking() {
        guard let selectedUSDAFood = selectedUSDAFood else {
            print("❌ LogCaloriesView: No food selected")
            return
        }

        // Debug: Print food details
        print("🔍 LogCaloriesView: Selected food: \(selectedUSDAFood.description)")
        print("🔍 LogCaloriesView: Food calories per 100g: \(selectedUSDAFood.calories)")
        print("🔍 LogCaloriesView: Portion size: \(portionSize)g")
        print("🔍 LogCaloriesView: Default serving size: \(selectedUSDAFood.defaultServingSize)g")
        print("🔍 LogCaloriesView: Available nutrients: \(selectedUSDAFood.nutrients.map { "\($0.name): \($0.amount) \($0.unitName)" })")
        
        let loggedFood = LoggedFood(
            usdaFood: selectedUSDAFood,
            servingSize: portionSize,
            loggedAt: Date(),
            mealType: .snack // Default meal type since we removed selection
        )
        
        print("🔍 LogCaloriesView: Calculated calories for \(portionSize)g: \(loggedFood.calories)")

        // Check if calories are valid
        guard loggedFood.calories > 0 else {
            print("❌ LogCaloriesView: Invalid calorie calculation - calories = \(loggedFood.calories)")
            return
        }

        // Add the logged food item
        loggedFoodManager.addLoggedFood(loggedFood) { success, error in
            DispatchQueue.main.async {
                if success {
                    print("✅ LogCaloriesView: Successfully logged \(loggedFood.calories) calories from \(selectedUSDAFood.description)")
                    
                    // Also update daily tracking for compatibility
                    dailyTrackingManager.addCalories(loggedFood.calories) { success, error in
                        if success {
                            print("✅ LogCaloriesView: Also updated daily tracking")
                        } else {
                            print("⚠️ LogCaloriesView: Failed to update daily tracking: \(error ?? "Unknown error")")
                        }
                    }
                    
                    showingSuccessAlert = true
                } else {
                    print("❌ LogCaloriesView: Failed to log food: \(error ?? "Unknown error")")
                    // Show error alert if needed
                }
            }
        }
    }
}

// MARK: - Macro Label Component (Meal Page Style)

struct MacroLabel: View {
    let value: String
    let color: Color
    let backgroundColor: Color
    
    var body: some View {
        Text(value)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(backgroundColor)
            )
    }
}

// MARK: - Macro Nutrient Card Component (Legacy)

struct MacroNutrientCard: View {
    let label: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.gray)
            
            Text(unit)
                .font(.system(size: 8, weight: .regular))
                .foregroundColor(.gray)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.1))
        )
    }
}


struct FoodItemRow: View {
    let food: FoodItem
    let isSelected: Bool
    let onTap: () -> Void
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92
    
    var body: some View {
        Button(action: {
            print("🔍 FoodItemRow: Tapped on \(food.name)")
            onTap()
        }) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 16) {
                    Image(systemName: food.icon)
                        .font(.system(size: 20))
                        .foregroundColor(.black)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(food.name)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.black)
                        
                        Text("\(food.caloriesPer100g) kcal / 100 g")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(accentPink)
                    } else {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
                
                // Macro nutrients in meal page style
                HStack(spacing: 8) {
                    MacroLabel(
                        value: "\(Int(food.carbs))C",
                        color: Color(red: 0.0, green: 0.478, blue: 1.0), // Light blue
                        backgroundColor: Color(red: 0.0, green: 0.478, blue: 1.0).opacity(0.2)
                    )
                    
                    MacroLabel(
                        value: "\(Int(food.protein))P",
                        color: Color(red: 0.5, green: 0.0, blue: 0.5), // Purple
                        backgroundColor: Color(red: 0.5, green: 0.0, blue: 0.5).opacity(0.2)
                    )
                    
                    MacroLabel(
                        value: "\(Int(food.fats))F",
                        color: Color(red: 1.0, green: 0.5, blue: 0.0), // Orange
                        backgroundColor: Color(red: 1.0, green: 0.5, blue: 0.0).opacity(0.2)
                    )
                    
                    Spacer()
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? accentPink.opacity(0.15) : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? accentPink : Color.black.opacity(0.1), lineWidth: isSelected ? 3 : 1)
                    )
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    LogCaloriesView()
}

