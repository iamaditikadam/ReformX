//
//  UserDetailsView.swift
//  ReformX
//
//  Renamed from ContentView to reflect user details intake screen
//

import SwiftUI

private let controlCorner: CGFloat = 6
private let controlHeight: CGFloat = 44

private struct CardTextField: View {
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    
    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(keyboard)
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: controlCorner)
                    .fill(Color.white)
            )
            .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
            .frame(height: controlHeight)
    }
}

private struct DropdownCard: View {
    let title: String
    @Binding var value: String
    let options: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
            
            Menu {
                ForEach(options, id: \.self) { opt in
                    Button(opt) { value = opt }
                }
            } label: {
                HStack {
                    Text(value)
                        .foregroundColor(.black)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.black)
                        .font(.system(size: 12))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: controlCorner)
                        .fill(Color.white)
                )
                .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
                .frame(height: controlHeight)
            }
        }
    }
}

struct UserDetailsView: View {
    @State private var age = ""
    @State private var heightCm = ""
    @State private var heightFeet = ""
    @State private var heightInches = ""
    @State private var weight = ""
    @State private var selectedGender = "select"
    @State private var selectedWorkoutFrequency = "select"
    @State private var selectedGoal = "select"
    @State private var heightUnit = "cms"
    @State private var weightUnit = "lbs"
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    
    let genders = ["Male", "Female", "Other", "Prefer not to say"]
    let workoutFrequencies = ["Never", "1-2 times per week", "3-4 times per week", "5+ times per week", "Daily"]
    let goals = ["Lose Weight", "Build Muscle", "Improve Fitness", "Maintain Health", "Athletic Performance"]
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 32) {
                        // Header Section
                        VStack(spacing: 16) {
                            // App title with logo (matches Home)
                            HStack(spacing: 0) {
                                Text("Reform")
                                    .font(.system(size: 32, weight: .bold))
                                Image("logo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 42, height: 42)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 4)
                            Text("Tell us a bit about you")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                        
                        // Form Section
                        VStack(spacing: 24) {
                            // Age Section
                            VStack(alignment: .leading, spacing: 12) {
                                Text("How old are you?")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.black)
                                CardTextField(placeholder: "Enter your age", text: $age, keyboard: .numberPad)
                                    .onChange(of: age) { _, newValue in
                                        let digitsOnly = newValue.filter { $0.isNumber }
                                        if digitsOnly != newValue { age = digitsOnly }
                                        if let val = Int(digitsOnly), val > 120 { age = "120" }
                                    }
                            }
                            .padding(.horizontal, 24)
                            
                            // Height Section
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Height")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.black)
                                HStack(spacing: 16) {
                                    if heightUnit == "cms" {
                                        CardTextField(placeholder: "Height in cm", text: $heightCm, keyboard: .numberPad)
                                            .onChange(of: heightCm) { _, newValue in
                                                let digitsOnly = newValue.filter { $0.isNumber }
                                                if digitsOnly != newValue { heightCm = digitsOnly }
                                                if let cm = Int(digitsOnly), cm > 272 { heightCm = "272" }
                                            }
                                    } else {
                                        HStack(spacing: 12) {
                                            CardTextField(placeholder: "Feet", text: $heightFeet, keyboard: .numberPad)
                                                .onChange(of: heightFeet) { _, newValue in
                                                    let digitsOnly = newValue.filter { $0.isNumber }
                                                    if digitsOnly != newValue { heightFeet = digitsOnly }
                                                    if let ft = Int(digitsOnly), ft > 8 { heightFeet = "8" }
                                                    if heightFeet == "8", let inchesVal = Int(heightInches), inchesVal > 11 {
                                                        heightInches = "11"
                                                    }
                                                }
                                            CardTextField(placeholder: "Inches", text: $heightInches, keyboard: .numberPad)
                                                .onChange(of: heightInches) { _, newValue in
                                                    let digitsOnly = newValue.filter { $0.isNumber }
                                                    if digitsOnly != newValue { heightInches = digitsOnly }
                                                    if let inchesVal = Int(digitsOnly) {
                                                        if inchesVal > 11 { heightInches = "11" }
                                                        if inchesVal < 0 { heightInches = "0" }
                                                    }
                                                    if heightFeet == "8", let inchesVal = Int(heightInches), inchesVal > 11 {
                                                        heightInches = "11"
                                                    }
                                                }
                                        }
                                    }
                                    
                                    // Unit Toggle
                                    HStack(spacing: 0) {
                                        Button(action: { heightUnit = "cms" }) {
                                            Text("cm")
                                                .font(.system(size: 14, weight: .semibold))
                                                .frame(height: controlHeight)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: controlCorner)
                                                        .fill(heightUnit == "cms" ? accentPink : Color.white)
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: controlCorner)
                                                                .stroke(Color.black.opacity(0.2), lineWidth: 1)
                                                        )
                                                )
                                                .foregroundColor(heightUnit == "cms" ? .white : .black)
                                        }
                                        Button(action: { heightUnit = "ft/in" }) {
                                            Text("ft/in")
                                                .font(.system(size: 14, weight: .semibold))
                                                .frame(height: controlHeight)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: controlCorner)
                                                        .fill(heightUnit == "ft/in" ? accentPink : Color.white)
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: controlCorner)
                                                                .stroke(Color.black.opacity(0.2), lineWidth: 1)
                                                        )
                                                )
                                                .foregroundColor(heightUnit == "ft/in" ? .white : .black)
                                        }
                                    }
                                    .frame(height: controlHeight)
                                }
                            }
                            .padding(.horizontal, 24)
                            
                            // Weight Section
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Weight")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.black)
                                HStack(spacing: 16) {
                                    CardTextField(placeholder: "Enter your weight", text: $weight, keyboard: .decimalPad)
                                    
                                    // Unit Toggle
                                    HStack(spacing: 0) {
                                        Button(action: { weightUnit = "lbs" }) {
                                            Text("lbs")
                                                .font(.system(size: 14, weight: .semibold))
                                                .frame(height: controlHeight)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: controlCorner)
                                                        .fill(weightUnit == "lbs" ? accentPink : Color.white)
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: controlCorner)
                                                                .stroke(Color.black.opacity(0.2), lineWidth: 1)
                                                        )
                                                )
                                                .foregroundColor(weightUnit == "lbs" ? .white : .black)
                                        }
                                        Button(action: { weightUnit = "kg" }) {
                                            Text("kg")
                                                .font(.system(size: 14, weight: .semibold))
                                                .frame(height: controlHeight)
                                                .padding(.horizontal, 16)
                                                .background(
                                                    RoundedRectangle(cornerRadius: controlCorner)
                                                        .fill(weightUnit == "kg" ? accentPink : Color.white)
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: controlCorner)
                                                                .stroke(Color.black.opacity(0.2), lineWidth: 1)
                                                        )
                                                )
                                                .foregroundColor(weightUnit == "kg" ? .white : .black)
                                        }
                                    }
                                    .frame(height: controlHeight)
                                }
                            }
                            .padding(.horizontal, 24)
                            
                            // Dropdowns Section
                            VStack(spacing: 20) {
                                DropdownCard(title: "Gender", value: $selectedGender, options: genders)
                                DropdownCard(title: "How often do you workout?", value: $selectedWorkoutFrequency, options: workoutFrequencies)
                                DropdownCard(title: "What is your goal?", value: $selectedGoal, options: goals)
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        // Bottom spacing for button
                        Spacer(minLength: 100)
                    }
                }
                
                // Bottom Button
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
                }
                .background(Color.white)
            }
        }
    }
}

#Preview {
    UserDetailsView()
}


