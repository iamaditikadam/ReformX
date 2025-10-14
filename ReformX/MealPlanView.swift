//
//  MealPlanView.swift
//  ReformX
//
//  Created by Assistant on 9/10/2025.
//  View for displaying AWS-generated meal plans
//

import SwiftUI

struct MealPlanView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var mealPlanService = MealPlanService()
    @StateObject private var authManager = AuthenticationManager.shared
    @StateObject private var dailyTrackingManager = DailyTrackingManager()
    
    @State private var isViewAnimated = false
    @State private var showingPreferences = false
    @State private var preferences = MealPlanPreferences.defaultPreferences
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                MealPlanHeader(
                    isViewAnimated: isViewAnimated,
                    onClose: {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            dismiss()
                        }
                    },
                    onGeneratePlan: {
                        Task {
                            await mealPlanService.generateMealPlan(preferences: preferences)
                        }
                    },
                    onShowPreferences: {
                        showingPreferences = true
                    },
                    isLoading: mealPlanService.isLoading
                )
                
                // Content
                ScrollView {
                    VStack(spacing: 20) {
                        // Daily Summary Card
                        if case .loaded(let mealPlan) = mealPlanService.mealPlanState {
                            DailySummaryCard(
                                dailyTotals: mealPlan.dailyTotals,
                                isViewAnimated: isViewAnimated
                            )
                            .padding(.horizontal, 20)
                        }
                        
                        // Meal Plans
                        switch mealPlanService.mealPlanState {
                        case .idle:
                            MealPlanEmptyState(
                                isViewAnimated: isViewAnimated,
                                onGeneratePlan: {
                                    Task {
                                        await mealPlanService.generateMealPlan(preferences: preferences)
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
                                        await mealPlanService.generateMealPlan(preferences: preferences)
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
            .sheet(isPresented: $showingPreferences) {
                MealPlanPreferencesSheet(
                    preferences: $preferences,
                    onSave: { newPreferences in
                        preferences = newPreferences
                        showingPreferences = false
                    }
                )
            }
        }
    }
}

// MARK: - Header Component

struct MealPlanHeader: View {
    let isViewAnimated: Bool
    let onClose: () -> Void
    let onGeneratePlan: () -> Void
    let onShowPreferences: () -> Void
    let isLoading: Bool
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button("Close", action: onClose)
                    .foregroundColor(.black)
                    .font(.system(size: 16, weight: .medium))
                    .scaleEffect(isViewAnimated ? 1.0 : 0.8)
                    .opacity(isViewAnimated ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8), value: isViewAnimated)
                
                Spacer()
                
                Text("Meal Plan")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                    .offset(y: isViewAnimated ? 0 : 20)
                    .opacity(isViewAnimated ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.1), value: isViewAnimated)
                
                Spacer()
                
                Button(action: onShowPreferences) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 20))
                        .foregroundColor(accentPink)
                        .scaleEffect(isViewAnimated ? 1.0 : 0.8)
                        .opacity(isViewAnimated ? 1.0 : 0.0)
                        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isViewAnimated)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            
            // Generate Plan Button
            Button(action: onGeneratePlan) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 16, weight: .medium))
                    }
                    
                    Text(isLoading ? "Generating Plan..." : "Generate Meal Plan")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(accentPink)
                        .opacity(isLoading ? 0.7 : 1.0)
                )
            }
            .disabled(isLoading)
            .padding(.horizontal, 20)
            .offset(y: isViewAnimated ? 0 : 20)
            .opacity(isViewAnimated ? 1.0 : 0.0)
            .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.3), value: isViewAnimated)
        }
        .padding(.bottom, 24)
    }
}

// MARK: - Daily Summary Card

struct DailySummaryCard: View {
    let dailyTotals: DailyTotals
    let isViewAnimated: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Daily Summary")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("\(dailyTotals.totalCalories)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    Text("Calories")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("\(Int(dailyTotals.totalCarbs))g")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.blue)
                    Text("Carbs")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 4) {
                    Text("\(Int(dailyTotals.totalProtein))g")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.purple)
                    Text("Protein")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 4) {
                    Text("\(Int(dailyTotals.totalFat))g")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.orange)
                    Text("Fats")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.gray)
                }
            }
            
            if dailyTotals.caloriesRemaining > 0 {
                HStack {
                    Text("Remaining:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                    Text("\(dailyTotals.caloriesRemaining) calories")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.green)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        )
        .offset(y: isViewAnimated ? 0 : 20)
        .opacity(isViewAnimated ? 1.0 : 0.0)
        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isViewAnimated)
    }
}

// MARK: - Meal Card

struct MealCard: View {
    let meal: MealPlanMeal
    let isViewAnimated: Bool
    let animationDelay: Double
    
    private var mealColor: Color {
        switch meal.mealType {
        case .breakfast: return Color(red: 1.0, green: 0.65, blue: 0.0) // Orange
        case .lunch: return Color(red: 0.2, green: 0.8, blue: 0.2) // Green
        case .dinner: return Color(red: 0.25, green: 0.41, blue: 0.88) // Blue
        case .snack: return Color(red: 1.0, green: 0.41, blue: 0.71) // Pink
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Meal Header
            HStack {
                HStack(spacing: 12) {
                    Image(systemName: meal.mealType.icon)
                        .font(.system(size: 20))
                        .foregroundColor(mealColor)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(meal.mealType.displayName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Text(meal.mealName)
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(meal.totals.totalCalories)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                    Text("kcal")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
            }
            
            // Meal Items
            VStack(spacing: 8) {
                ForEach(meal.items) { item in
                    MealItemRow(item: item)
                }
            }
            
            // Meal Macros
            HStack(spacing: 12) {
                MealPlanMacroPill(label: "C", value: Int(meal.totals.totalCarbs), color: .blue)
                MealPlanMacroPill(label: "P", value: Int(meal.totals.totalProtein), color: .purple)
                MealPlanMacroPill(label: "F", value: Int(meal.totals.totalFat), color: .orange)
                
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(mealColor.opacity(0.3), lineWidth: 2)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        )
        .offset(x: isViewAnimated ? 0 : -20)
        .opacity(isViewAnimated ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(animationDelay), value: isViewAnimated)
    }
}

// MARK: - Meal Item Row

struct MealItemRow: View {
    let item: MealItem
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Text("\(Int(item.amount))g")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text("\(item.calories) kcal")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.black)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.05))
        )
    }
}

// MARK: - Macro Pill

struct MealPlanMacroPill: View {
    let label: String
    let value: Int
    let color: Color
    
    var body: some View {
        Text("\(value)\(label)")
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(color.opacity(0.15))
            )
    }
}

// MARK: - Empty State

struct MealPlanEmptyState: View {
    let isViewAnimated: Bool
    let onGeneratePlan: () -> Void
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 64))
                .foregroundColor(accentPink.opacity(0.6))
            
            VStack(spacing: 8) {
                Text("Generate Your Meal Plan")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                
                Text("Get personalized meal suggestions based on your calorie goals and preferences")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button(action: onGeneratePlan) {
                HStack {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 16, weight: .medium))
                    Text("Generate Meal Plan")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(accentPink)
                )
            }
            .padding(.horizontal, 40)
        }
        .padding(.vertical, 60)
        .offset(y: isViewAnimated ? 0 : 20)
        .opacity(isViewAnimated ? 1.0 : 0.0)
        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.3), value: isViewAnimated)
    }
}

// MARK: - Loading State

struct MealPlanLoadingState: View {
    let isViewAnimated: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            
            Text("Generating your personalized meal plan...")
                .font(.system(size: 16))
                .foregroundColor(.gray)
        }
        .padding(.vertical, 60)
        .offset(y: isViewAnimated ? 0 : 20)
        .opacity(isViewAnimated ? 1.0 : 0.0)
        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.3), value: isViewAnimated)
    }
}

// MARK: - Error State

struct MealPlanErrorState: View {
    let message: String
    let isViewAnimated: Bool
    let onRetry: () -> Void
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 64))
                .foregroundColor(.red.opacity(0.6))
            
            VStack(spacing: 8) {
                Text("Failed to Generate Meal Plan")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                
                Text(message)
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button(action: onRetry) {
                Text("Try Again")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(accentPink)
                    )
            }
            .padding(.horizontal, 40)
        }
        .padding(.vertical, 60)
        .offset(y: isViewAnimated ? 0 : 20)
        .opacity(isViewAnimated ? 1.0 : 0.0)
        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.3), value: isViewAnimated)
    }
}

// MARK: - Preferences Sheet

struct MealPlanPreferencesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var preferences: MealPlanPreferences
    
    let onSave: (MealPlanPreferences) -> Void
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Meal Plan Preferences")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding()
                
                // Add preference controls here
                Text("Preferences coming soon...")
                    .foregroundColor(.gray)
                
                Spacer()
                
                Button("Save") {
                    onSave(preferences)
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue)
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    MealPlanView()
}
