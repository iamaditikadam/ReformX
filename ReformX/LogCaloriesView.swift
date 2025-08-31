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
    @State private var isViewAnimated = false
    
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
                        ForEach(Array(filteredFoods.enumerated()), id: \.offset) { index, food in
                            FoodItemRow(
                                food: food,
                                isSelected: selectedFood?.id == food.id,
                                onTap: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedFood = food
                                    }
                                }
                            )
                            .offset(x: isViewAnimated ? 0 : -20)
                            .opacity(isViewAnimated ? 1.0 : 0.0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3 + Double(index) * 0.1), value: isViewAnimated)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                // Animated Serving Size Section
                if selectedFood != nil {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Amount (grams)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.black)
                            .offset(x: isViewAnimated ? 0 : -20)
                            .opacity(isViewAnimated ? 1.0 : 0.0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.4), value: isViewAnimated)
                        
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
                                .offset(x: isViewAnimated ? 0 : -20)
                                .opacity(isViewAnimated ? 1.0 : 0.0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.5), value: isViewAnimated)
                            
                            Spacer()
                            
                            Text("\(totalCalories) kcal")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black)
                                .offset(x: isViewAnimated ? 0 : 20)
                                .opacity(isViewAnimated ? 1.0 : 0.0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6), value: isViewAnimated)
                        }
                        
                        Slider(value: $servingSize, in: 1...500, step: 1)
                            .accentColor(accentPink)
                            .offset(y: isViewAnimated ? 0 : 20)
                            .opacity(isViewAnimated ? 1.0 : 0.0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.7), value: isViewAnimated)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
                
                // Animated Log Food Button
                Button(action: {
                    if let selectedFood = selectedFood {
                        print("Logging food: \(selectedFood.name) - \(totalCalories) kcal (\(servingSize)g)")
                    }
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        dismiss()
                    }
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
                .scaleEffect(isViewAnimated ? 1.0 : 0.8)
                .opacity(isViewAnimated ? (selectedFood == nil ? 0.5 : 1.0) : 0.0)
                .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.8), value: isViewAnimated)
            }
            .background(Color.white)
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation {
                isViewAnimated = true
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .move(edge: .bottom).combined(with: .opacity)
        ))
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
