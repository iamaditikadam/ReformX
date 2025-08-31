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
    let onAddMeal: () -> Void
    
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
            
            Button(action: onAddMeal) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(accentPink)
                    .scaleEffect(isViewAnimated ? 1.0 : 0.8)
                    .opacity(isViewAnimated ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isViewAnimated)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 24)
    }
}

// MARK: - Animated Search Bar Component
private struct MealsSearchBar: View {
    @Binding var searchText: String
    let isViewAnimated: Bool
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
                .font(.system(size: 16))
            
            TextField("Search meals...", text: $searchText)
                .font(.system(size: 16))
                .foregroundColor(.black)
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
        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.3), value: isViewAnimated)
    }
}

// MARK: - Animated Meal List Component
private struct MealsList: View {
    let meals: [Meal]
    let isViewAnimated: Bool
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(Array(meals.enumerated()), id: \.offset) { index, meal in
                    NavigationLink(destination: MealDetailView(meal: meal)) {
                        MealRow(meal: meal)
                            .scaleEffect(isViewAnimated ? 1.0 : 0.95)
                            .opacity(isViewAnimated ? 1.0 : 0.0)
                            .offset(y: isViewAnimated ? 0 : 20)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.4 + Double(index) * 0.1), value: isViewAnimated)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

struct MealsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var meals: [Meal] = [
        Meal(name: "Chicken & Veggies", calories: 450, carbs: 30, protein: 40, fats: 18, cookTimeMinutes: 30, description: "A healthy and balanced meal with grilled chicken and steamed vegetables.", steps: ["Grill chicken breast.", "Steam mixed vegetables.", "Serve hot."]),
        Meal(name: "Salmon Salad", calories: 380, carbs: 25, protein: 35, fats: 15, cookTimeMinutes: 20, description: "Light and refreshing salad with pan-seared salmon.", steps: ["Cook salmon fillet.", "Prepare mixed greens.", "Combine and dress."]),
        Meal(name: "Lentil Soup", calories: 300, carbs: 45, protein: 18, fats: 8, cookTimeMinutes: 45, description: "Hearty vegetarian lentil soup.", steps: ["Sauté vegetables.", "Add lentils and broth.", "Simmer until tender."])
    ]
    @State private var showingAddMealSheet = false
    @State private var isViewAnimated = false
    
    private var filteredMeals: [Meal] {
        if searchText.isEmpty {
            return meals
        } else {
            return meals.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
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
                    onAddMeal: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            showingAddMealSheet = true
                        }
                    }
                )
                
                MealsSearchBar(searchText: $searchText, isViewAnimated: isViewAnimated)
                
                MealsList(meals: filteredMeals, isViewAnimated: isViewAnimated)
            }
            .background(Color.white)
            .navigationBarHidden(true)
            .onAppear {
                withAnimation {
                    isViewAnimated = true
                }
            }
            .sheet(isPresented: $showingAddMealSheet) {
                AddMealSheet(meals: $meals)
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

#Preview {
    MealsView()
}


