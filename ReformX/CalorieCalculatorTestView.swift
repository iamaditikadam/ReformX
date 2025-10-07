//
//  CalorieCalculatorTestView.swift
//  ReformX
//
//  Test view to demonstrate calorie calculation functionality
//

import SwiftUI

struct CalorieCalculatorTestView: View {
    @State private var gender = "male"
    @State private var age = 25
    @State private var height = 175.0 // cm
    @State private var weight = 70.0 // kg
    @State private var selectedActivityLevel = CalorieCalculator.ActivityLevel.moderate
    @State private var selectedGoal = CalorieCalculator.Goal.loseWeight
    @State private var calculationResult: CalorieCalculator.CalculationResult?
    @State private var showResult = false
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Calorie Calculator Test")
                            .font(.title.bold())
                            .foregroundColor(.black)
                        
                        Text("Test the BMR and TDEE calculations")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top)
                    
                    // Input Form
                    VStack(spacing: 20) {
                        // Gender Selection
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Gender")
                                .font(.headline)
                            Picker("Gender", selection: $gender) {
                                Text("Male").tag("male")
                                Text("Female").tag("female")
                            }
                            .pickerStyle(SegmentedPickerStyle())
                        }
                        
                        // Age
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Age: \(age) years")
                                .font(.headline)
                            Slider(value: Binding(
                                get: { Double(age) },
                                set: { age = Int($0) }
                            ), in: 16...80, step: 1)
                        }
                        
                        // Height
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Height: \(Int(height)) cm")
                                .font(.headline)
                            Slider(value: $height, in: 120...220, step: 1)
                        }
                        
                        // Weight
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Weight: \(Int(weight)) kg")
                                .font(.headline)
                            Slider(value: $weight, in: 40...150, step: 1)
                        }
                        
                        // Activity Level
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Activity Level")
                                .font(.headline)
                            Picker("Activity Level", selection: $selectedActivityLevel) {
                                ForEach(CalorieCalculator.ActivityLevel.allCases, id: \.self) { level in
                                    Text(level.displayName).tag(level)
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                        }
                        
                        // Goal
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Goal")
                                .font(.headline)
                            Picker("Goal", selection: $selectedGoal) {
                                ForEach(CalorieCalculator.Goal.allCases, id: \.self) { goal in
                                    Text(goal.displayName).tag(goal)
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    
                    // Calculate Button
                    Button(action: calculateCalories) {
                        HStack {
                            Text("Calculate Daily Calories")
                                .font(.headline)
                                .foregroundColor(.white)
                            Image(systemName: "calculator")
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(accentPink)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    // Results
                    if showResult, let result = calculationResult {
                        VStack(spacing: 16) {
                            Text("Calculation Results")
                                .font(.title2.bold())
                                .foregroundColor(.black)
                            
                            VStack(spacing: 12) {
                                ResultRow(title: "Age", value: "\(result.age) years")
                                ResultRow(title: "BMR (Basal Metabolic Rate)", value: "\(Int(result.bmr)) cal/day")
                                ResultRow(title: "TDEE (Total Daily Energy Expenditure)", value: "\(Int(result.tdee)) cal/day")
                                ResultRow(title: "Activity Multiplier", value: "×\(result.activityMultiplier)")
                                ResultRow(title: "Goal Multiplier", value: "×\(result.goalMultiplier)")
                                
                                Divider()
                                
                                ResultRow(
                                    title: "Daily Calorie Goal",
                                    value: "\(result.goalCalories) cal/day",
                                    isHighlight: true
                                )
                                
                                // Validation
                                HStack {
                                    Image(systemName: CalorieCalculator.validateCalorieTarget(result.goalCalories) ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .foregroundColor(CalorieCalculator.validateCalorieTarget(result.goalCalories) ? .green : .red)
                                    Text(CalorieCalculator.validateCalorieTarget(result.goalCalories) ? "Valid range (1000-4000 cal)" : "Outside valid range")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 50)
                }
                .padding()
            }
            .navigationTitle("Calorie Calculator")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func calculateCalories() {
        // Create date of birth from age
        let calendar = Calendar.current
        let birthYear = calendar.component(.year, from: Date()) - age
        let dateOfBirth = calendar.date(from: DateComponents(year: birthYear, month: 1, day: 1)) ?? Date()
        
        // Create user data
        let userData = CalorieCalculator.UserData(
            gender: gender,
            dateOfBirth: dateOfBirth,
            heightCm: height,
            weightKg: weight,
            activityLevel: selectedActivityLevel,
            goal: selectedGoal
        )
        
        // Calculate
        calculationResult = CalorieCalculator.calculateDailyCalorieTarget(for: userData)
        
        // Print detailed breakdown
        CalorieCalculator.printCalculationBreakdown(calculationResult!, userData: userData)
        
        withAnimation {
            showResult = true
        }
    }
}

struct ResultRow: View {
    let title: String
    let value: String
    var isHighlight: Bool = false
    
    var body: some View {
        HStack {
            Text(title)
                .font(isHighlight ? .headline : .body)
                .foregroundColor(isHighlight ? .primary : .secondary)
            
            Spacer()
            
            Text(value)
                .font(isHighlight ? .title2.bold() : .body.bold())
                .foregroundColor(isHighlight ? Color(red: 0.984, green: 0.435, blue: 0.573) : .primary)
        }
    }
}

// MARK: - Preview
#Preview {
    CalorieCalculatorTestView()
}
