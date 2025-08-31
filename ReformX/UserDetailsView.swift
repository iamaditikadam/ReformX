//
//  UserDetailsView.swift
//  ReformX
//
//  This is the initial setup view that collects user information before they
//  can access the main app. It's designed as a one-time setup flow with
//  smooth animations and form validation. Users provide their age, height,
//  weight, gender, workout frequency, and fitness goals.
//

import SwiftUI

// MARK: - Custom Text Field Component
// This creates a consistent text field style across the form
// Features: rounded corners, light shadow, no borders, and proper padding
struct CardTextField: View {
    let placeholder: String
    @Binding var text: String
    let keyboard: UIKeyboardType
    
    var body: some View {
        TextField(placeholder, text: $text)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(.black)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
            .keyboardType(keyboard)
    }
}

// MARK: - Custom Dropdown Component
// Creates a dropdown-style selection with a chevron indicator
// The selected value is displayed prominently, and tapping opens the options
struct DropdownCard: View {
    let title: String
    @Binding var value: String
    let options: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.black)
            
            Menu {
                ForEach(options, id: \.self) { option in
                    Button(option) {
                        value = option
                    }
                }
            } label: {
                HStack {
                    Text(value.isEmpty ? "Select" : value)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(value.isEmpty ? .gray : .black)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
            }
        }
    }
}

// MARK: - Main User Details View
// This is the first screen users see when opening the app
// It collects essential information to personalize their fitness experience
struct UserDetailsView: View {
    // MARK: - Form Data State
    @State private var age = ""
    @State private var heightCm = ""
    @State private var heightFeet = ""
    @State private var heightInches = ""
    @State private var weight = ""
    @State private var heightUnit = "cms"      // Toggle between cm and ft/in
    @State private var weightUnit = "lbs"      // Toggle between lbs and kg
    @State private var selectedGender = ""
    @State private var selectedWorkoutFrequency = ""
    @State private var selectedGoal = ""
    @State private var isFormAnimated = false  // Controls staggered animations
    
    // MARK: - Constants & Configuration
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573) // #FB6F92
    
    // Form validation limits - based on realistic human ranges
    private let maxAge = 120
    private let maxHeightCm = 272  // Tallest recorded human: 8'11" (272 cm)
    private let maxHeightFeet = 8
    private let maxHeightInches = 11
    
    // UI styling constants
    private let controlHeight: CGFloat = 44
    private let controlCorner: CGFloat = 8
    
    // MARK: - Data Options
    // These arrays provide the selection options for dropdown fields
    private let genders = ["Male", "Female", "Other", "Prefer not to say"]
    private let workoutFrequencies = [
        "Never", "1-2 times per week", "3-4 times per week", 
        "5-6 times per week", "Every day"
    ]
    private let goals = [
        "Lose weight", "Build muscle", "Improve fitness", 
        "Maintain current weight", "Gain weight"
    ]
    
    var body: some View {
        ZStack {
            // MARK: - Background
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // MARK: - Scrollable Form Content
                ScrollView {
                    VStack(spacing: 32) {
                        // MARK: - Animated Header Section
                        // App branding and welcome message with staggered animations
                        VStack(spacing: 16) {
                            HStack(spacing: 0) {
                                Text("Reform")
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(accentPink)
                                    .scaleEffect(isFormAnimated ? 1.0 : 0.8)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.8, dampingFraction: 0.8), value: isFormAnimated)
                                
                                Image("logo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 42, height: 42)
                                    .scaleEffect(isFormAnimated ? 1.0 : 0.8)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.1), value: isFormAnimated)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.bottom, 4)
                            
                            Text("Tell us a bit about you")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .offset(y: isFormAnimated ? 0 : 20)
                                .opacity(isFormAnimated ? 1.0 : 0.0)
                                .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isFormAnimated)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                        
                        // MARK: - Animated Form Section
                        // Form fields animate in sequence with increasing delays
                        VStack(spacing: 24) {
                            // Age Section - Simple number input with validation
                            VStack(alignment: .leading, spacing: 12) {
                                Text("How old are you?")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.black)
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3), value: isFormAnimated)
                                
                                CardTextField(placeholder: "Enter your age", text: $age, keyboard: .numberPad)
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.4), value: isFormAnimated)
                                    .onChange(of: age) { _, newValue in
                                        // Filter to numbers only and enforce maximum age
                                        let digitsOnly = newValue.filter { $0.isNumber }
                                        if digitsOnly != newValue { age = digitsOnly }
                                        if let val = Int(digitsOnly), val > maxAge { age = "\(maxAge)" }
                                    }
                            }
                            .padding(.horizontal, 24)
                            
                            // Height Section - Dynamic input based on unit selection
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Height")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.black)
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.5), value: isFormAnimated)
                                
                                HStack(spacing: 16) {
                                    // Height input fields - changes based on selected unit
                                    if heightUnit == "cms" {
                                        // Centimeters input (single field)
                                        CardTextField(placeholder: "Height in cm", text: $heightCm, keyboard: .numberPad)
                                            .offset(x: isFormAnimated ? 0 : -20)
                                            .opacity(isFormAnimated ? 1.0 : 0.0)
                                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6), value: isFormAnimated)
                                            .onChange(of: heightCm) { _, newValue in
                                                // Filter to numbers only and enforce maximum height
                                                let digitsOnly = newValue.filter { $0.isNumber }
                                                if digitsOnly != newValue { heightCm = digitsOnly }
                                                if let cm = Int(digitsOnly), cm > maxHeightCm { heightCm = "\(maxHeightCm)" }
                                            }
                                    } else {
                                        // Feet and inches inputs (two fields)
                                        HStack(spacing: 12) {
                                            CardTextField(placeholder: "Feet", text: $heightFeet, keyboard: .numberPad)
                                                .offset(x: isFormAnimated ? 0 : -20)
                                                .opacity(isFormAnimated ? 1.0 : 0.0)
                                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6), value: isFormAnimated)
                                                .onChange(of: heightFeet) { _, newValue in
                                                    let digitsOnly = newValue.filter { $0.isNumber }
                                                    if digitsOnly != newValue { heightFeet = digitsOnly }
                                                    if let ft = Int(digitsOnly), ft > maxHeightFeet { heightFeet = "\(maxHeightFeet)" }
                                                    // If at max feet, limit inches accordingly
                                                    if heightFeet == "\(maxHeightFeet)", let inchesVal = Int(heightInches), inchesVal > maxHeightInches {
                                                        heightInches = "\(maxHeightInches)"
                                                    }
                                                }
                                            
                                            CardTextField(placeholder: "Inches", text: $heightInches, keyboard: .numberPad)
                                                .offset(x: isFormAnimated ? 0 : -20)
                                                .opacity(isFormAnimated ? 1.0 : 0.0)
                                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.7), value: isFormAnimated)
                                                .onChange(of: heightInches) { _, newValue in
                                                    let digitsOnly = newValue.filter { $0.isNumber }
                                                    if digitsOnly != newValue { heightInches = digitsOnly }
                                                    if let inchesVal = Int(digitsOnly) {
                                                        // Inches must be 0-11
                                                        if inchesVal > maxHeightInches { heightInches = "\(maxHeightInches)" }
                                                        if inchesVal < 0 { heightInches = "0" }
                                                    }
                                                    // If at max feet, limit inches
                                                    if heightFeet == "\(maxHeightFeet)", let inchesVal = Int(heightInches), inchesVal > maxHeightInches {
                                                        heightInches = "\(maxHeightInches)"
                                                    }
                                                }
                                        }
                                    }
                                    
                                    // MARK: - Height Unit Toggle
                                    // Animated toggle between centimeters and feet/inches
                                    HStack(spacing: 0) {
                                        Button(action: { 
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                heightUnit = "cms"
                                            }
                                        }) {
                                            Text("cm")
                                                .font(.system(size: 14, weight: .semibold))
                                                .frame(height: controlHeight)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: controlCorner)
                                                        .fill(heightUnit == "cms" ? accentPink : Color.white)
                                                )
                                                .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
                                                .foregroundColor(heightUnit == "cms" ? .white : .black)
                                        }
                                        .scaleEffect(heightUnit == "cms" ? 1.05 : 1.0)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: heightUnit)
                                        
                                        Button(action: { 
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                heightUnit = "ft/in"
                                            }
                                        }) {
                                            Text("ft/in")
                                                .font(.system(size: 14, weight: .semibold))
                                                .frame(height: controlHeight)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: controlCorner)
                                                        .fill(heightUnit == "ft/in" ? accentPink : Color.white)
                                                )
                                                .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
                                                .foregroundColor(heightUnit == "ft/in" ? .white : .black)
                                        }
                                        .scaleEffect(heightUnit == "ft/in" ? 1.05 : 1.0)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: heightUnit)
                                    }
                                    .frame(height: controlHeight)
                                    .offset(x: isFormAnimated ? 0 : 20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.8), value: isFormAnimated)
                                }
                            }
                            .padding(.horizontal, 24)
                            
                            // Weight Section - Number input with unit toggle
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Weight")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.black)
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.9), value: isFormAnimated)
                                
                                HStack(spacing: 16) {
                                    CardTextField(placeholder: "Enter your weight", text: $weight, keyboard: .decimalPad)
                                        .offset(x: isFormAnimated ? 0 : -20)
                                        .opacity(isFormAnimated ? 1.0 : 0.0)
                                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.0), value: isFormAnimated)
                                    
                                    // MARK: - Weight Unit Toggle
                                    // Animated toggle between pounds and kilograms
                                    HStack(spacing: 0) {
                                        Button(action: { 
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                weightUnit = "lbs"
                                            }
                                        }) {
                                            Text("lbs")
                                                .font(.system(size: 14, weight: .semibold))
                                                .frame(height: controlHeight)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: controlCorner)
                                                        .fill(weightUnit == "lbs" ? accentPink : Color.white)
                                                )
                                                .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
                                                .foregroundColor(weightUnit == "lbs" ? .white : .black)
                                        }
                                        .scaleEffect(weightUnit == "lbs" ? 1.05 : 1.0)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: weightUnit)
                                        
                                        Button(action: { 
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                weightUnit = "kg"
                                            }
                                        }) {
                                            Text("kg")
                                                .font(.system(size: 14, weight: .semibold))
                                                .frame(height: controlHeight)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: controlCorner)
                                                        .fill(weightUnit == "kg" ? accentPink : Color.white)
                                                )
                                                .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
                                                .foregroundColor(weightUnit == "kg" ? .white : .black)
                                        }
                                        .scaleEffect(weightUnit == "kg" ? 1.05 : 1.0)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: weightUnit)
                                    }
                                    .frame(height: controlHeight)
                                    .offset(x: isFormAnimated ? 0 : 20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.1), value: isFormAnimated)
                                }
                            }
                            .padding(.horizontal, 24)
                            
                            // MARK: - Dropdown Selection Fields
                            // These use our custom DropdownCard component for consistent styling
                            VStack(spacing: 20) {
                                DropdownCard(title: "Gender", value: $selectedGender, options: genders)
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.2), value: isFormAnimated)
                                
                                DropdownCard(title: "How often do you workout?", value: $selectedWorkoutFrequency, options: workoutFrequencies)
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.3), value: isFormAnimated)
                                
                                DropdownCard(title: "What is your goal?", value: $selectedGoal, options: goals)
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.4), value: isFormAnimated)
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        // Bottom spacing to ensure button is visible
                        Spacer(minLength: 100)
                    }
                }
                
                // MARK: - Animated Submit Button
                // This button takes users to the main app after completing setup
                VStack {
                    NavigationLink(destination: HomeView()) {
                        Text("Let's Begin!")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(accentPink)
                            )
                            .shadow(color: accentPink.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
                    .scaleEffect(isFormAnimated ? 1.0 : 0.8)
                    .opacity(isFormAnimated ? 1.0 : 0.0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(1.5), value: isFormAnimated)
                }
                .background(Color.white)
            }
        }
        .onAppear {
            // MARK: - Animation Trigger
            // Start the staggered animation sequence when the view appears
            withAnimation {
                isFormAnimated = true
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: .leading).combined(with: .opacity),
            removal: .move(edge: .trailing).combined(with: .opacity)
        ))
    }
}

// MARK: - Preview
// Shows the view in Xcode's canvas for design review
#Preview {
    UserDetailsView()
}


