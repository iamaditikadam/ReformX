//
//  MealsView.swift
//  ReformX
//

import SwiftUI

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

struct MealsView: View {
    @Environment(\.dismiss) private var dismiss
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    
    @State private var meals: [Meal] = [
        Meal(name: "Oats + Yogurt + Banana", calories: 450, carbs: 70, protein: 18, fats: 10, cookTimeMinutes: 8, description: "A quick breakfast bowl packed with complex carbs and protein.", steps: ["Add oats to bowl", "Top with yogurt", "Slice banana and add on top"]),
        Meal(name: "Grilled Chicken Bowl", calories: 520, carbs: 55, protein: 40, fats: 14, cookTimeMinutes: 20, description: "Balanced lunch with lean protein and grains.", steps: ["Marinate chicken", "Grill for 10–12 min", "Serve over rice with veggies"]),
        Meal(name: "Tofu Stir Fry", calories: 480, carbs: 60, protein: 24, fats: 12, cookTimeMinutes: 15, description: "High-carb, plant-based stir fry.", steps: ["Pan-fry tofu", "Stir fry veggies", "Add sauce and combine"]),
        Meal(name: "Salmon + Quinoa", calories: 560, carbs: 50, protein: 35, fats: 22, cookTimeMinutes: 22, description: "Omega-3 rich salmon with fluffy quinoa.", steps: ["Bake salmon 12–15 min", "Cook quinoa", "Plate with greens"])
    ]
    @State private var searchText: String = ""
    @State private var showingAddSheet = false
    @State private var selectedMeal: Meal?
    @State private var showingMealDetail = false
    @State private var showingLogCaloriesFromMeal = false
    
    // Add Meal fields
    @State private var newName: String = ""
    @State private var newCalories: String = ""
    @State private var newCarbs: String = ""
    @State private var newProtein: String = ""
    @State private var newFats: String = ""
    
    private var filteredMeals: [Meal] {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return meals }
        return meals.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Button("Close") { dismiss() }
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                    Spacer()
                    Text("Meals")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.black)
                    Spacer()
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(accentPink))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                // Search Bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundColor(.gray)
                    TextField("Search meals (e.g., chicken, oats)", text: $searchText)
                        .foregroundColor(.black)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12).fill(Color.white)
                )
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 3)
                .padding(.horizontal, 20)
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(filteredMeals) { meal in
                            Button(action: { selectedMeal = meal; showingMealDetail = true }) {
                                MealRow(meal: meal)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 20)
                        }
                        .padding(.bottom, 16)
                    }
                }
            }
            .background(Color.white)
            .navigationBarHidden(true)
            .sheet(isPresented: $showingMealDetail) {
                if let meal = selectedMeal {
                    MealDetailView(meal: meal, accentPink: accentPink, onLog: {
                        showingMealDetail = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            showingLogCaloriesFromMeal = true
                        }
                    })
                }
            }
            .sheet(isPresented: $showingLogCaloriesFromMeal) {
                LogCaloriesView()
            }
            .sheet(isPresented: $showingAddSheet) {
                AddMealSheet(
                    accentPink: accentPink,
                    newName: $newName,
                    newCalories: $newCalories,
                    newCarbs: $newCarbs,
                    newProtein: $newProtein,
                    newFats: $newFats,
                    onAdd: {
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
                        newName = ""; newCalories = ""; newCarbs = ""; newProtein = ""; newFats = ""
                        showingAddSheet = false
                    },
                    onCancel: { showingAddSheet = false }
                )
            }
        }
    }
}

private struct MacroPill: View {
    let label: String
    let value: Int
    let color: Color
    
    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text("\(label) \(value)g")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.black)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(Color.white)
        )
        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
    }
}

private struct MealRow: View {
    let meal: Meal
    private let carbsColor = Color.blue
    private let proteinColor = Color.purple
    private let fatsColor = Color.orange
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(meal.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
                Spacer()
                Text("\(meal.calories) kcal")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.black.opacity(0.7))
            }
            HStack(spacing: 8) {
                MacroPill(label: "Carbs", value: meal.carbs, color: carbsColor)
                MacroPill(label: "Protein", value: meal.protein, color: proteinColor)
                MacroPill(label: "Fats", value: meal.fats, color: fatsColor)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12).fill(Color.white)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 3)
    }
}

// MARK: - Add Meal Sheet

private struct AddMealSheet: View {
    let accentPink: Color
    @Binding var newName: String
    @Binding var newCalories: String
    @Binding var newCarbs: String
    @Binding var newProtein: String
    @Binding var newFats: String
    let onAdd: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button("Cancel", action: onCancel)
                    .foregroundColor(.black)
                Spacer()
                Text("Add Meal")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                Button("Add", action: onAdd)
                    .foregroundColor(accentPink)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            
            VStack(spacing: 14) {
                TextField("Meal name", text: $newName)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                    .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
                
                HStack(spacing: 12) {
                    TextField("Calories", text: $newCalories)
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
                    TextField("Carbs (g)", text: $newCarbs)
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
                }
                HStack(spacing: 12) {
                    TextField("Protein (g)", text: $newProtein)
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
                    TextField("Fats (g)", text: $newFats)
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 3)
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
        }
        .background(Color.white)
    }
}

// MARK: - Meal Detail View

private struct MealDetailView: View {
    let meal: Meal
    let accentPink: Color
    let onLog: () -> Void
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(meal.name)
                            .font(.system(size: 22, weight: .bold))
                        Text("\(meal.calories) kcal • \(meal.cookTimeMinutes) min")
                            .foregroundColor(.black.opacity(0.7))
                    }
                    .foregroundColor(.black)
                    
                    HStack(spacing: 8) {
                        MacroPill(label: "Carbs", value: meal.carbs, color: .blue)
                        MacroPill(label: "Protein", value: meal.protein, color: .purple)
                        MacroPill(label: "Fats", value: meal.fats, color: .orange)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.system(size: 18, weight: .semibold))
                        Text(meal.description)
                    }
                    .foregroundColor(.black)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Steps")
                            .font(.system(size: 18, weight: .semibold))
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(Array(meal.steps.enumerated()), id: \.offset) { index, step in
                                HStack(alignment: .top, spacing: 8) {
                                    Text("\(index + 1).")
                                        .font(.system(size: 14, weight: .bold))
                                    Text(step)
                                }
                                .foregroundColor(.black)
                            }
                        }
                    }
                    
                    Button(action: onLog) {
                        Text("Log Calories")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 12).fill(accentPink))
                    }
                    .padding(.top, 8)
                }
                .padding(20)
            }
            .background(Color.white)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Meal Details").font(.system(size: 16, weight: .semibold))
                }
            }
        }
    }
}

#Preview {
    MealsView()
}


