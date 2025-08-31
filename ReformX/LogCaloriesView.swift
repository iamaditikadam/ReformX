//
//  LogCaloriesView.swift
//  ReformX
//
//  Created by Assistant on 28/8/2025.
//

import SwiftUI

struct FoodItem: Identifiable {
    let id = UUID()
    let name: String
    let caloriesPer100g: Int
    let icon: String
}

struct LogCaloriesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedFood: FoodItem?
    @State private var servingSize: Double = 100
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92
    
    private let sampleFoods: [FoodItem] = [
        FoodItem(name: "Oats (dry)", caloriesPer100g: 389, icon: "fork.knife"),
        FoodItem(name: "Greek Yogurt (plain)", caloriesPer100g: 59, icon: "cup.and.saucer"),
        FoodItem(name: "Banana", caloriesPer100g: 89, icon: "leaf")
    ]
    
    var filteredFoods: [FoodItem] {
        if searchText.isEmpty {
            return sampleFoods
        } else {
            return sampleFoods.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var totalCalories: Int {
        guard let selectedFood = selectedFood else { return 0 }
        return Int((Double(selectedFood.caloriesPer100g) * servingSize) / 100.0)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.black)
                    .font(.system(size: 16, weight: .medium))
                    
                    Spacer()
                    
                    Text("Log Calories")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    // Invisible button to balance the layout
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.clear)
                    .font(.system(size: 16, weight: .medium))
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
                
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                        .font(.system(size: 16))
                    
                    TextField("Search foods (e.g., oats, bana...)", text: $searchText)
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
                
                // Food List
                VStack(spacing: 12) {
                    ForEach(filteredFoods) { food in
                        FoodItemRow(
                            food: food,
                            isSelected: selectedFood?.id == food.id
                        ) {
                            selectedFood = food
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Serving Size Section
                if selectedFood != nil {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Amount (grams)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.black)
                        
                        HStack {
                            TextField("", value: $servingSize, format: .number)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.black)
                                .multilineTextAlignment(.center)
                                .frame(width: 80)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.white)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(Color.black.opacity(0.2), lineWidth: 1)
                                        )
                                )
                            
                            Spacer()
                            
                            Text("\(totalCalories) kcal")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black)
                        }
                        
                        Slider(value: $servingSize, in: 1...500, step: 1)
                            .accentColor(accentPink)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
                
                // Log Food Button
                Button(action: {
                    // TODO: Log the food to database
                    // For now, just show basic UI feedback
                    if let selectedFood = selectedFood {
                        print("Logging food: \(selectedFood.name) - \(totalCalories) kcal (\(servingSize)g)")
                        // In a real app, this would save to Core Data or a database
                    }
                    dismiss()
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
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .disabled(selectedFood == nil)
                .opacity(selectedFood == nil ? 0.5 : 1.0)
            }
            .background(Color.white)
        }
        .navigationBarHidden(true)
    }
}

struct FoodItemRow: View {
    let food: FoodItem
    let isSelected: Bool
    let onTap: () -> Void
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92
    
    var body: some View {
        Button(action: onTap) {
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
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? accentPink : Color.black.opacity(0.1), lineWidth: isSelected ? 2 : 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    LogCaloriesView()
}
