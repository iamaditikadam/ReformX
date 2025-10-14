//
//  OnboardingStage2View.swift
//  ReformX
//
//  Stage 2 of onboarding: Height, Weight, Dietary Requirements, Activity Level, and Goals
//

import SwiftUI

struct OnboardingStage2View: View {
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var heightValue = ""
    @State private var heightFeet = ""
    @State private var heightInches = ""
    @State private var weightValue = ""
    @State private var isMetricSystem = true
    private let controlHeight: CGFloat = 44
    private let controlCorner: CGFloat = 8
    @State private var selectedDietaryRequirements = ""
    @State private var selectedActivityLevel = ""
    @State private var selectedGoal = ""
    @State private var isFormAnimated = false
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var navigateToHome = false
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    // Real-world caps
    private let maxHeightCm = 272               // ~8'11"
    private let maxWeightKg: Double = 635       // heaviest recorded
    
    private let dietaryOptions = [
        "None",
        "Vegetarian",
        "Vegan",
        "Gluten-free",
        "Dairy-free",
        "Keto",
        "Paleo",
        "Mediterranean",
        "Low-carb",
        "Intermittent fasting"
    ]
    
    private let activityLevels = [
        "Sedentary (little to no exercise)",
        "Lightly active (light exercise 1-3 days/week)",
        "Moderately active (moderate exercise 3-5 days/week)",
        "Very active (hard exercise 6-7 days/week)",
        "Extremely active (very hard exercise, physical job)"
    ]
    
    private let goals = [
        "Lose weight",
        "Build muscle",
        "Improve fitness",
        "Maintain current weight",
        "Gain weight"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white,
                        accentPink.opacity(0.05)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: 32) {
                            // Header
                            VStack(spacing: 16) {
                                HStack(spacing: 8) {
                                    Text("Reform")
                                        .font(.system(size: 36, weight: .bold))
                                        .foregroundColor(accentPink)
                                    Image("logo")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 45, height: 45)
                                }
                                .scaleEffect(isFormAnimated ? 1.0 : 0.8)
                                .opacity(isFormAnimated ? 1.0 : 0.0)
                                .animation(.spring(response: 0.8, dampingFraction: 0.8), value: isFormAnimated)
                                
                                Text("Let's get your details")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.black)
                                    .multilineTextAlignment(.center)
                                    .offset(y: isFormAnimated ? 0 : 20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isFormAnimated)
                            }
                            .padding(.horizontal, 24)
                            .padding(.top, 20)
                            
                            // Form fields
                            VStack(spacing: 24) {
                                // Height and Weight side-by-side (half/half) with same rounded appearance
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text("Height (cm)")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.black)
                                            .offset(x: isFormAnimated ? 0 : -20)
                                            .opacity(isFormAnimated ? 1.0 : 0.0)
                                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.5), value: isFormAnimated)
                                        HStack(spacing: 12) {
                                            Image(systemName: "ruler")
                                                .font(.system(size: 18, weight: .medium))
                                                .foregroundColor(accentPink)
                                                .frame(width: 20)
                                        TextField("cm", text: $heightValue)
                                                .font(.system(size: 16))
                                                .keyboardType(.numberPad)
                                            .onChange(of: heightValue) { _, newValue in
                                                // digits only and clamp to realistic max
                                                let digitsOnly = newValue.filter { $0.isNumber }
                                                if digitsOnly != newValue { heightValue = digitsOnly }
                                                if let cm = Int(digitsOnly), cm > maxHeightCm { heightValue = "\(maxHeightCm)" }
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                        .frame(height: 55)
                                        .background(
                                            RoundedRectangle(cornerRadius: 27.5)
                                                .fill(Color.white)
                                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 27.5)
                                                .stroke(Color.black.opacity(0.1), lineWidth: 1)
                                        )
                                    }
                                    .frame(maxWidth: .infinity)

                                    VStack(alignment: .leading, spacing: 12) {
                                        Text("Weight (kg)")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.black)
                                            .offset(x: isFormAnimated ? 0 : -20)
                                            .opacity(isFormAnimated ? 1.0 : 0.0)
                                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6), value: isFormAnimated)
                                        HStack(spacing: 12) {
                                            Image(systemName: "scalemass")
                                                .font(.system(size: 18, weight: .medium))
                                                .foregroundColor(accentPink)
                                                .frame(width: 20)
                                        TextField("kg", text: $weightValue)
                                                .font(.system(size: 16))
                                                .keyboardType(.decimalPad)
                                            .onChange(of: weightValue) { _, newValue in
                                                // allow numbers and a single decimal point
                                                var cleaned = ""
                                                var dotSeen = false
                                                for ch in newValue {
                                                    if ch.isNumber { cleaned.append(ch) }
                                                    else if ch == "." && !dotSeen { cleaned.append(ch); dotSeen = true }
                                                }
                                                if cleaned != newValue { weightValue = cleaned }
                                                if let kg = Double(cleaned), kg > maxWeightKg { weightValue = String(Int(maxWeightKg)) }
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                        .frame(height: 55)
                                        .background(
                                            RoundedRectangle(cornerRadius: 27.5)
                                                .fill(Color.white)
                                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 27.5)
                                                .stroke(Color.black.opacity(0.1), lineWidth: 1)
                                        )
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                                .padding(.horizontal, 24)
                                
                                // Dietary Requirements field
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Dietary Requirements")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.black)
                                        .offset(x: isFormAnimated ? 0 : -20)
                                        .opacity(isFormAnimated ? 1.0 : 0.0)
                                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.8), value: isFormAnimated)
                                    
                                    HStack(spacing: 12) {
                                        // Icon
                                        Image(systemName: "leaf.fill")
                                            .font(.system(size: 18, weight: .medium))
                                            .foregroundColor(accentPink)
                                            .frame(width: 20)
                                        
                                        // Dietary selection
                                        Menu {
                                            ForEach(dietaryOptions, id: \.self) { option in
                                                Button(option) {
                                                    selectedDietaryRequirements = option
                                                }
                                            }
                                        } label: {
                                            HStack {
                                                Text(selectedDietaryRequirements.isEmpty ? "Select dietary requirements" : selectedDietaryRequirements)
                                                    .font(.system(size: 16))
                                                    .foregroundColor(selectedDietaryRequirements.isEmpty ? .gray : .black)
                                                Spacer()
                                                Image(systemName: "chevron.down")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundColor(.gray)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .frame(height: 55)
                                    .background(
                                        RoundedRectangle(cornerRadius: 27.5)
                                            .fill(Color.white)
                                            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 27.5)
                                            .stroke(Color.black.opacity(0.1), lineWidth: 1)
                                    )
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.9), value: isFormAnimated)
                                }
                                .padding(.horizontal, 24)
                                
                                // Activity Level field
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Activity Level")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.black)
                                        .offset(x: isFormAnimated ? 0 : -20)
                                        .opacity(isFormAnimated ? 1.0 : 0.0)
                                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.0), value: isFormAnimated)
                                    
                                    HStack(spacing: 12) {
                                        // Icon
                                        Image(systemName: "figure.run")
                                            .font(.system(size: 18, weight: .medium))
                                            .foregroundColor(accentPink)
                                            .frame(width: 20)
                                        
                                        // Activity selection
                                        Menu {
                                            ForEach(activityLevels, id: \.self) { level in
                                                Button(level) {
                                                    selectedActivityLevel = level
                                                }
                                            }
                                        } label: {
                                            HStack {
                                                Text(selectedActivityLevel.isEmpty ? "Select your activity level" : selectedActivityLevel)
                                                    .font(.system(size: 16))
                                                    .foregroundColor(selectedActivityLevel.isEmpty ? .gray : .black)
                                                Spacer()
                                                Image(systemName: "chevron.down")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundColor(.gray)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .frame(height: 55)
                                    .background(
                                        RoundedRectangle(cornerRadius: 27.5)
                                            .fill(Color.white)
                                            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 27.5)
                                            .stroke(Color.black.opacity(0.1), lineWidth: 1)
                                    )
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.1), value: isFormAnimated)
                                }
                                .padding(.horizontal, 24)
                                
                                // Goal field
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Fitness Goal")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.black)
                                        .offset(x: isFormAnimated ? 0 : -20)
                                        .opacity(isFormAnimated ? 1.0 : 0.0)
                                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.2), value: isFormAnimated)
                                    
                                    HStack(spacing: 12) {
                                        // Icon
                                        Image(systemName: "target")
                                            .font(.system(size: 18, weight: .medium))
                                            .foregroundColor(accentPink)
                                            .frame(width: 20)
                                        
                                        // Goal selection
                                        Menu {
                                            ForEach(goals, id: \.self) { goal in
                                                Button(goal) {
                                                    selectedGoal = goal
                                                }
                                            }
                                        } label: {
                                            HStack {
                                                Text(selectedGoal.isEmpty ? "Select your fitness goal" : selectedGoal)
                                                    .font(.system(size: 16))
                                                    .foregroundColor(selectedGoal.isEmpty ? .gray : .black)
                                                Spacer()
                                                Image(systemName: "chevron.down")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundColor(.gray)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .frame(height: 55)
                                    .background(
                                        RoundedRectangle(cornerRadius: 27.5)
                                            .fill(Color.white)
                                            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 27.5)
                                            .stroke(Color.black.opacity(0.1), lineWidth: 1)
                                    )
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.3), value: isFormAnimated)
                                }
                                .padding(.horizontal, 24)
                            }
                            
                            Spacer(minLength: 100) // Add space for the fixed button
                        }
                    }
                    
                    // Fixed continue button at bottom
                    VStack {
                        Button(action: handleContinue) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Text("Complete Setup")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.white)
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(
                                RoundedRectangle(cornerRadius: 27.5)
                                    .fill(accentPink)
                                    .shadow(color: accentPink.opacity(0.3), radius: 8, x: 0, y: 4)
                            )
                        }
                        .disabled(isLoading)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 34)
                        .scaleEffect(isFormAnimated ? 1.0 : 0.8)
                        .opacity(isFormAnimated ? 1.0 : 0.0)
                        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(1.4), value: isFormAnimated)
                    }
                    .background(Color.white)
                }
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $navigateToHome) {
            // Navigate to main app
            Text("Welcome to ReformX!")
        }
        .alert("Validation Error", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .onAppear {
            isFormAnimated = true
        }
    }
    
    // MARK: - Actions
    
    private func handleContinue() {
        // Validation and normalization
        var normalizedHeightCm: Double = 0
        var normalizedWeightKg: Double = 0
        
        if isMetricSystem {
            guard !heightValue.isEmpty, let h = Double(heightValue), h > 0 else {
                showAlert(message: "Please enter a valid height in cm")
                return
            }
            normalizedHeightCm = h
        } else {
            // Feet/inches inputs
            guard let feet = Int(heightFeet), feet >= 0 else {
                showAlert(message: "Please enter valid feet")
                return
            }
            let inchesInt = Int(heightInches) ?? 0
            if inchesInt < 0 || inchesInt > 11 {
                showAlert(message: "Inches must be between 0 and 11")
                return
            }
            let totalInches = (feet * 12) + inchesInt
            let cm = Double(totalInches) * 2.54
            normalizedHeightCm = cm
        }
        
        if isMetricSystem {
            guard !weightValue.isEmpty, let w = Double(weightValue), w > 0 else {
                showAlert(message: "Please enter a valid weight in kg")
                return
            }
            normalizedWeightKg = w
        } else {
            guard !weightValue.isEmpty, let lbs = Double(weightValue), lbs > 0 else {
                showAlert(message: "Please enter a valid weight in lbs")
                return
            }
            normalizedWeightKg = lbs * 0.45359237
        }
        
        guard !selectedDietaryRequirements.isEmpty else {
            showAlert(message: "Please select your dietary requirements")
            return
        }
        
        guard !selectedActivityLevel.isEmpty else {
            showAlert(message: "Please select your activity level")
            return
        }
        
        guard !selectedGoal.isEmpty else {
            showAlert(message: "Please select your fitness goal")
            return
        }
        
        isLoading = true
        
        // Prepare data for stage 2
        let dietaryRequirements = selectedDietaryRequirements.isEmpty ? [] : [selectedDietaryRequirements]
        
        let stage2Data: [String: Any] = [
            "heightCm": normalizedHeightCm,
            "weightKg": normalizedWeightKg,
            "preferredUnitSystem": isMetricSystem ? "metric" : "imperial",
            "dietaryRequirements": dietaryRequirements,
            "activityLevel": selectedActivityLevel,
            "goal": selectedGoal
        ]
        
        // DEBUG: Log what we're saving
        print("🔍 OnboardingStage2: Saving stage 2 data:")
        print("📊 Selected Dietary Requirements: '\(selectedDietaryRequirements)'")
        print("📊 Dietary Requirements Array: \(dietaryRequirements)")
        print("📊 Goal: '\(selectedGoal)'")
        print("📊 Activity Level: '\(selectedActivityLevel)'")
        print("📊 Will save dietaryRequirements as: \(type(of: dietaryRequirements))")
        
        authManager.completeOnboarding(stage2Data: stage2Data) { success, errorMessage in
            isLoading = false
            
            if success {
                navigateToHome = true
            } else {
                showAlert(message: errorMessage ?? "Failed to save your information")
            }
        }
    }
    
    private func showAlert(message: String) {
        alertMessage = message
        showAlert = true
    }
}

#Preview {
    OnboardingStage2View()
}
