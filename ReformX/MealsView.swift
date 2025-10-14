//
//  MealsView.swift
//  ReformX
//

import SwiftUI

private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92

private struct Meal: Identifiable {
    let id = UUID()
    let name: String
    let calories: Int
    let carbs: Int
    let protein: Int
    let fats: Int
    let cookTimeMinutes: Int
    let description: String
    let steps: [String]
}

private struct MacroPill: View {
    let label: String
    let value: Int
    let color: Color
    
    var body: some View {
        Text("\(value)\(label)")
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.2))
            .cornerRadius(5)
            .foregroundColor(color)
    }
}

private struct MealRow: View {
    let meal: Meal
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(meal.name)
                    .font(.headline)
                    .foregroundColor(.black)
                Text("\(meal.calories) kcal")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                HStack(spacing: 8) {
                    MacroPill(label: "C", value: meal.carbs, color: .blue)
                    MacroPill(label: "P", value: meal.protein, color: .purple)
                    MacroPill(label: "F", value: meal.fats, color: .orange)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
    }
}

// MARK: - Animated Header Component
private struct MealsHeader: View {
    let isViewAnimated: Bool
    let onClose: () -> Void
    let onGeneratePlan: () -> Void
    let isLoading: Bool
    
    var body: some View {
        HStack {
            Button("Close", action: onClose)
                .foregroundColor(.black)
                .font(.system(size: 16, weight: .medium))
                .scaleEffect(isViewAnimated ? 1.0 : 0.8)
                .opacity(isViewAnimated ? 1.0 : 0.0)
                .animation(.spring(response: 0.8, dampingFraction: 0.8), value: isViewAnimated)
            
            Spacer()
            
            Text("Meals")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)
                .offset(y: isViewAnimated ? 0 : 20)
                .opacity(isViewAnimated ? 1.0 : 0.0)
                .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.1), value: isViewAnimated)
            
            Spacer()
            
            Button(action: onGeneratePlan) {
                HStack(spacing: 8) {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 16, weight: .medium))
                    }
                    
                    Text(isLoading ? "Generating..." : "Generate")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(accentPink)
                        .opacity(isLoading ? 0.7 : 1.0)
                )
                .scaleEffect(isViewAnimated ? 1.0 : 0.8)
                .opacity(isViewAnimated ? 1.0 : 0.0)
                .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isViewAnimated)
            }
            .disabled(isLoading)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 24)
    }
}


struct MealsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var mealPlanService = MealPlanService()
    @StateObject private var authManager = AuthenticationManager.shared
    @StateObject private var dailyTrackingManager = DailyTrackingManager()
    
    @State private var isViewAnimated = false
    @State private var preferences = MealPlanPreferences.defaultPreferences
    
    // Computed property to get user-specific meal preferences
    private var userMealPreferences: MealPlanPreferences {
        guard let user = authManager.currentUser else {
            return MealPlanPreferences.defaultPreferences
        }
        
        // Use user's calculated goal calories
        let goalCalories = user.goalCalories ?? 2000
        
        // DEBUG: Log user data from onboarding
        print("🔍 MealsView: User data from onboarding:")
        print("📊 Goal Calories: \(goalCalories)")
        print("📊 Dietary Requirements: \(user.dietaryRequirements ?? [])")
        print("📊 Dietary Requirements Count: \(user.dietaryRequirements?.count ?? 0)")
        print("📊 First Dietary Requirement: \(user.dietaryRequirements?.first ?? "nil")")
        print("📊 Fitness Goal: \(user.goal ?? "none")")
        
        // Use dietary requirements directly from onboarding (no mapping needed)
        let diet: String?
        if let requirements = user.dietaryRequirements, !requirements.isEmpty {
            let firstRequirement = requirements.first?.lowercased()
            // If user selected "None", treat as null (balanced)
            diet = firstRequirement == "none" ? nil : firstRequirement
        } else {
            diet = nil // No dietary requirements = balanced
        }
        
        // DEBUG: Log diet from onboarding
        print("📊 Diet from Onboarding: \(diet ?? "balanced (none)")")
        
        // Extract allergens and dislikes from dietary requirements
        let (allergens, dislikes) = extractAllergensAndDislikes(user.dietaryRequirements)
        
        // Determine macro split based on fitness goal
        let macroSplit = determineMacroSplit(for: user.goal)
        
        // DEBUG: Log macro split calculation
        print("📊 Fitness Goal: \(user.goal ?? "none")")
        print("📊 Calculated Macro Split: \(Int(macroSplit.protein))%P, \(Int(macroSplit.carbs))%C, \(Int(macroSplit.fat))%F")
        
        return MealPlanPreferences(
            goalCalories: goalCalories,
            macroSplit: macroSplit,
            diet: diet,
            allergens: allergens,
            dislikes: dislikes,
            mealsPerDay: 3 // Default to 3 meals per day
        )
    }
    
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                MealsHeader(
                    isViewAnimated: isViewAnimated,
                    onClose: {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            dismiss()
                        }
                    },
                    onGeneratePlan: {
                        Task {
                            await mealPlanService.generateMealPlan(preferences: userMealPreferences)
                        }
                    },
                    isLoading: mealPlanService.isLoading
                )
                
                // Daily Recommended Meal Plan Content
                ScrollView {
                    VStack(spacing: 20) {
                        // Header Title
                        VStack(spacing: 8) {
                            Text("Our Recommended Meal Plan")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.black)
                            
                            Text("Powered by AWS & USDA Nutrition Data")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                            
        // Debug: Show user preferences being used
        if let user = authManager.currentUser {
            VStack(spacing: 4) {
                Text("Personalized for you:")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
                
                HStack(spacing: 8) {
                    Text("\(userMealPreferences.goalCalories) cal")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.blue)
                    
                    Text((userMealPreferences.diet ?? "none").capitalized)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.green)
                    
                    Text("\(Int(userMealPreferences.macroSplit.protein))%P")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.purple)
                }
                
                // Show fitness goal
                if let goal = user.goal {
                    Text("Goal: \(goal)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.blue)
                }
                
                // DEBUG: Show raw dietary requirements
                if let requirements = user.dietaryRequirements, !requirements.isEmpty {
                    Text("Diet: \(requirements.joined(separator: ", "))")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.orange)
                }
            }
            .padding(.top, 4)
        }
                        }
                        .padding(.top, 20)
                        .offset(y: isViewAnimated ? 0 : 20)
                        .opacity(isViewAnimated ? 1.0 : 0.0)
                        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.1), value: isViewAnimated)
                        
                        // Daily Summary Card
                        if case .loaded(let mealPlan) = mealPlanService.mealPlanState {
                            DailySummaryCard(
                                dailyTotals: mealPlan.dailyTotals,
                                isViewAnimated: isViewAnimated
                            )
                            .padding(.horizontal, 20)
                        }
                        
                        // Meal Plan Content
                        switch mealPlanService.mealPlanState {
                        case .idle:
                            MealPlanEmptyState(
                                isViewAnimated: isViewAnimated,
                                onGeneratePlan: {
                                    Task {
                                        await mealPlanService.generateMealPlan(preferences: userMealPreferences)
                                    }
                                }
                            )
                            
                        case .loading:
                            MealPlanLoadingState(isViewAnimated: isViewAnimated)
                            
                        case .loaded(let mealPlan):
                            LazyVStack(spacing: 16) {
                                ForEach(Array(mealPlan.meals.enumerated()), id: \.offset) { index, meal in
                                    MealCard(
                                        meal: meal,
                                        isViewAnimated: isViewAnimated,
                                        animationDelay: Double(index) * 0.1
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            
                        case .error(let message):
                            MealPlanErrorState(
                                message: message,
                                isViewAnimated: isViewAnimated,
                                onRetry: {
                                    Task {
                                        await mealPlanService.generateMealPlan(preferences: userMealPreferences)
                                    }
                                }
                            )
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .background(Color.white)
            .navigationBarHidden(true)
            .onAppear {
                withAnimation {
                    isViewAnimated = true
                }
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .move(edge: .bottom).combined(with: .opacity)
        ))
    }
}

// MARK: - Add Meal Sheet
private struct AddMealSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var meals: [Meal]
    @State private var newName: String = ""
    @State private var newCalories: String = ""
    @State private var newCarbs: String = ""
    @State private var newProtein: String = ""
    @State private var newFats: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Meal Details") {
                    TextField("Meal Name", text: $newName)
                    TextField("Calories (kcal)", text: $newCalories)
                        .keyboardType(.numberPad)
                    TextField("Carbohydrates (g)", text: $newCarbs)
                        .keyboardType(.numberPad)
                    TextField("Protein (g)", text: $newProtein)
                        .keyboardType(.numberPad)
                    TextField("Fats (g)", text: $newFats)
                        .keyboardType(.numberPad)
                }
                
                Button("Add Meal") {
                    let calories = Int(newCalories) ?? 0
                    let carbs = Int(newCarbs) ?? 0
                    let protein = Int(newProtein) ?? 0
                    let fats = Int(newFats) ?? 0
                    let meal = Meal(
                        name: newName.isEmpty ? "Custom Meal" : newName,
                        calories: calories,
                        carbs: carbs,
                        protein: protein,
                        fats: fats,
                        cookTimeMinutes: 10,
                        description: "Custom meal added by you.",
                        steps: ["Prepare ingredients", "Cook to your preference"]
                    )
                    meals.insert(meal, at: 0)
                    dismiss()
                }
                .disabled(newName.isEmpty || newCalories.isEmpty)
            }
            .navigationTitle("Add New Meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.black)
                }
            }
        }
    }
}

// MARK: - Meal Detail View
private struct MealDetailView: View {
    let meal: Meal
    @Environment(\.dismiss) var dismiss
    @State private var showingLogCalories = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(meal.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                    
                    Text("\(meal.calories) kcal • \(meal.cookTimeMinutes) min cook time")
                        .font(.title2)
                        .foregroundColor(.gray)
                    
                    HStack(spacing: 10) {
                        MacroPill(label: "Carbs", value: meal.carbs, color: .blue)
                        MacroPill(label: "Protein", value: meal.protein, color: .purple)
                        MacroPill(label: "Fats", value: meal.fats, color: .orange)
                    }
                    
                    Text("Description")
                        .font(.headline)
                        .foregroundColor(.black)
                    Text(meal.description)
                        .font(.body)
                        .foregroundColor(.black)
                    
                    Text("Steps")
                        .font(.headline)
                        .foregroundColor(.black)
                    ForEach(meal.steps.indices, id: \.self) { index in
                        Text("\(index + 1). \(meal.steps[index])")
                            .font(.body)
                            .foregroundColor(.black)
                    }
                    
                    Button(action: {
                        showingLogCalories = true
                    }) {
                        Text("Log Calories")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(accentPink)
                            )
                    }
                    .padding(.top, 20)
                }
                .padding()
            }
            .navigationTitle("Meal Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.black)
                }
            }
            .sheet(isPresented: $showingLogCalories) {
                LogCaloriesView()
            }
        }
    }
}

// MARK: - Helper Functions for User Data Mapping

extension MealsView {
    
    
    /// Extracts allergens and dislikes from dietary requirements
    private func extractAllergensAndDislikes(_ requirements: [String]?) -> (allergens: [String], dislikes: [String]) {
        guard let requirements = requirements else {
            return ([], [])
        }
        
        var allergens: [String] = []
        var dislikes: [String] = []
        
        for requirement in requirements {
            let lowercased = requirement.lowercased()
            
            // Map dietary requirements to allergens
            if lowercased.contains("dairy") || lowercased.contains("lactose") {
                allergens.append("dairy")
            }
            if lowercased.contains("gluten") {
                allergens.append("gluten")
            }
            if lowercased.contains("nuts") {
                allergens.append("nuts")
            }
            if lowercased.contains("soy") {
                allergens.append("soy")
            }
            if lowercased.contains("eggs") {
                allergens.append("eggs")
            }
            if lowercased.contains("shellfish") {
                allergens.append("shellfish")
            }
            
            // For vegan/vegetarian, avoid animal products
            if lowercased.contains("vegan") {
                allergens.append(contentsOf: ["dairy", "eggs", "meat", "fish", "shellfish"])
            }
            if lowercased.contains("vegetarian") {
                allergens.append(contentsOf: ["meat", "fish", "shellfish"])
            }
        }
        
        // Remove duplicates
        allergens = Array(Set(allergens))
        
        return (allergens, dislikes)
    }
    
    /// Determines macro split based on fitness goal
    private func determineMacroSplit(for goal: String?) -> MealPlanRequest.MacroSplit {
        guard let goal = goal else {
            return MealPlanRequest.MacroSplit(carbs: 45.0, protein: 25.0, fat: 30.0)
        }
        
        let lowercasedGoal = goal.lowercased()
        
        // Match exact goal strings from onboarding
        switch lowercasedGoal {
        case "lose weight":
            // Higher protein, moderate carbs for weight loss and muscle preservation
            return MealPlanRequest.MacroSplit(carbs: 30.0, protein: 40.0, fat: 30.0)
            
        case "build muscle":
            // High protein, moderate carbs for muscle building
            return MealPlanRequest.MacroSplit(carbs: 35.0, protein: 45.0, fat: 20.0)
            
        case "maintain current weight":
            // Balanced macros for maintenance
            return MealPlanRequest.MacroSplit(carbs: 45.0, protein: 25.0, fat: 30.0)
            
        case "gain weight":
            // Higher protein and carbs for muscle building and weight gain
            return MealPlanRequest.MacroSplit(carbs: 40.0, protein: 35.0, fat: 25.0)
            
        case "improve fitness":
            // Balanced macros for general fitness
            return MealPlanRequest.MacroSplit(carbs: 45.0, protein: 25.0, fat: 30.0)
            
        default:
            // Default balanced macros
            return MealPlanRequest.MacroSplit(carbs: 45.0, protein: 25.0, fat: 30.0)
        }
    }
}

#Preview {
    MealsView()
}


