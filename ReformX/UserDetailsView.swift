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
                    .overlay(
                        RoundedRectangle(cornerRadius: controlCorner)
                            .stroke(Color.black.opacity(0.6), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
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
                        .overlay(
                            RoundedRectangle(cornerRadius: controlCorner)
                                .stroke(Color.black.opacity(0.6), lineWidth: 1)
                        )
                )
                .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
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
    
    let genders = ["Male", "Female", "Other", "Prefer not to say"]
    let workoutFrequencies = ["Never", "1-2 times per week", "3-4 times per week", "5+ times per week", "Daily"]
    let goals = ["Lose Weight", "Build Muscle", "Improve Fitness", "Maintain Health", "Athletic Performance"]
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                VStack(spacing: 24) {
                    // Title
                    Text("Tell us a bit about you")
                        .font(.system(size: 30, weight: .heavy))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    
                    // Form
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("How old are you?")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.black)
                            CardTextField(placeholder: "Enter age", text: $age, keyboard: .numberPad)
                                .onChange(of: age) { _, newValue in
                                    let digitsOnly = newValue.filter { $0.isNumber }
                                    if digitsOnly != newValue { age = digitsOnly }
                                    if let val = Int(digitsOnly), val > 120 { age = "120" }
                                }
                        }
                        .padding(.horizontal, 20)
                        
                        // Height
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Height")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.black)
                            HStack(spacing: 12) {
                                if heightUnit == "cms" {
                                    CardTextField(placeholder: "cm", text: $heightCm, keyboard: .numberPad)
                                        .onChange(of: heightCm) { _, newValue in
                                            let digitsOnly = newValue.filter { $0.isNumber }
                                            if digitsOnly != newValue { heightCm = digitsOnly }
                                            if let cm = Int(digitsOnly), cm > 272 { heightCm = "272" }
                                        }
                                        .frame(width: 140, alignment: .leading)
                                } else {
                                    CardTextField(placeholder: "feet", text: $heightFeet, keyboard: .numberPad)
                                        .onChange(of: heightFeet) { _, newValue in
                                            let digitsOnly = newValue.filter { $0.isNumber }
                                            if digitsOnly != newValue { heightFeet = digitsOnly }
                                            if let ft = Int(digitsOnly), ft > 8 { heightFeet = "8" }
                                            // If feet is 8, ensure inches doesn't exceed 11 (overall cap ~8'11")
                                            if heightFeet == "8", let inchesVal = Int(heightInches), inchesVal > 11 {
                                                heightInches = "11"
                                            }
                                        }
                                        .frame(width: 80, alignment: .leading)
                                    CardTextField(placeholder: "inches", text: $heightInches, keyboard: .numberPad)
                                        .onChange(of: heightInches) { _, newValue in
                                            let digitsOnly = newValue.filter { $0.isNumber }
                                            if digitsOnly != newValue { heightInches = digitsOnly }
                                            if let inchesVal = Int(digitsOnly) {
                                                if inchesVal > 11 { heightInches = "11" }
                                                if inchesVal < 0 { heightInches = "0" }
                                            }
                                            // If feet is 8, cap inches to 11
                                            if heightFeet == "8", let inchesVal = Int(heightInches), inchesVal > 11 {
                                                heightInches = "11"
                                            }
                                        }
                                        .frame(width: 80, alignment: .leading)
                                }
                                
                                HStack(spacing: 0) {
                                    Button(action: { heightUnit = "cms" }) {
                                        Text("cms")
                                            .font(.system(size: 14, weight: .semibold))
                                            .frame(height: controlHeight)
                                            .padding(.horizontal, 12)
                                            .background(
                                                RoundedRectangle(cornerRadius: controlCorner)
                                                    .fill(heightUnit == "cms" ? Color.blue : Color.white)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: controlCorner)
                                                            .stroke(Color.black.opacity(0.6), lineWidth: 1)
                                                    )
                                            )
                                            .foregroundColor(heightUnit == "cms" ? .white : .black)
                                    }
                                    Button(action: { heightUnit = "ft/in" }) {
                                        Text("ft/in")
                                            .font(.system(size: 14, weight: .semibold))
                                            .frame(height: controlHeight)
                                            .padding(.horizontal, 12)
                                            .background(
                                                RoundedRectangle(cornerRadius: controlCorner)
                                                    .fill(heightUnit == "ft/in" ? Color.blue : Color.white)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: controlCorner)
                                                            .stroke(Color.black.opacity(0.6), lineWidth: 1)
                                                    )
                                            )
                                            .foregroundColor(heightUnit == "ft/in" ? .white : .black)
                                    }
                                }
                                .frame(height: controlHeight)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 20)
                        
                        // Weight
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Weight")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            HStack(spacing: 12) {
                                CardTextField(placeholder: "weight", text: $weight, keyboard: .decimalPad)
                                    .frame(width: 140, alignment: .leading)
                                
                                HStack(spacing: 0) {
                                    Button(action: { weightUnit = "lbs" }) {
                                        Text("lbs")
                                            .font(.system(size: 14, weight: .semibold))
                                            .frame(height: controlHeight)
                                            .padding(.horizontal, 12)
                                            .background(
                                                RoundedRectangle(cornerRadius: controlCorner)
                                                    .fill(weightUnit == "lbs" ? Color.blue : Color.white)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: controlCorner)
                                                            .stroke(Color.black.opacity(0.6), lineWidth: 1)
                                                    )
                                            )
                                            .foregroundColor(weightUnit == "lbs" ? .white : .black)
                                    }
                                    Button(action: { weightUnit = "kg" }) {
                                        Text("kg")
                                            .font(.system(size: 14, weight: .semibold))
                                            .frame(height: controlHeight)
                                            .padding(.horizontal, 12)
                                            .background(
                                                RoundedRectangle(cornerRadius: controlCorner)
                                                    .fill(weightUnit == "kg" ? Color.blue : Color.white)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: controlCorner)
                                                            .stroke(Color.black.opacity(0.6), lineWidth: 1)
                                                    )
                                            )
                                            .foregroundColor(weightUnit == "kg" ? .white : .black)
                                    }
                                }
                                .frame(height: controlHeight)
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Dropdowns
                        DropdownCard(title: "Gender", value: $selectedGender, options: genders)
                            .padding(.horizontal, 20)
                        DropdownCard(title: "How often you workout", value: $selectedWorkoutFrequency, options: workoutFrequencies)
                            .padding(.horizontal, 20)
                        DropdownCard(title: "What is your goal?", value: $selectedGoal, options: goals)
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Bottom button
                NavigationLink(destination: HomeView()) {
                    Text("Let begin !")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.blue)
                        )
                        .shadow(color: Color.blue.opacity(0.25), radius: 10, x: 0, y: 6)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                }
            }
        }
    }
}

#Preview {
    UserDetailsView()
}


