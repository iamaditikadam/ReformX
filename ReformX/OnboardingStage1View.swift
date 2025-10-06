//
//  OnboardingStage1View.swift
//  ReformX
//
//  Stage 1 of onboarding: Personal details collection
//  Collects name, height, weight, gender, and date of birth
//

import SwiftUI

struct OnboardingStage1View: View {
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var fullName = ""
    @State private var dateOfBirth = Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date()
    @State private var selectedGender = ""
    @State private var isFormAnimated = false
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var navigateToStage2 = false
    
    private let accentPink = Color(red: 0.984, green: 0.435, blue: 0.573)
    private let genders = ["Male", "Female", "Other", "Prefer not to say"]
    
    var body: some View {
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
                            
                            Text("Tell us about yourself")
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
                            // Full name field
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Full Name")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.black)
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.4), value: isFormAnimated)
                                
                                HStack(spacing: 12) {
                                    // Icon
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                                        .frame(width: 20)
                                    
                                    // Text field
                                    TextField("Enter your full name", text: $fullName)
                                        .font(.system(size: 16))
                                        .textContentType(.none)
                                        .autocorrectionDisabled()
                                        .textInputAutocapitalization(.words)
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
                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.5), value: isFormAnimated)
                            }
                            .padding(.horizontal, 24)
                            
                            // Date of birth field
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Date of Birth")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.black)
                                    .offset(x: isFormAnimated ? 0 : -20)
                                    .opacity(isFormAnimated ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6), value: isFormAnimated)
                                
                                CustomDateField(
                                    placeholder: "Date of Birth",
                                    date: $dateOfBirth,
                                    icon: "calendar"
                                )
                                .offset(x: isFormAnimated ? 0 : -20)
                                .opacity(isFormAnimated ? 1.0 : 0.0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.7), value: isFormAnimated)
                            }
                            .padding(.horizontal, 24)
                            
                            
                            // Gender selection
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Gender")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.black)
                                .offset(x: isFormAnimated ? 0 : -20)
                                .opacity(isFormAnimated ? 1.0 : 0.0)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.8), value: isFormAnimated)
                                
                                HStack(spacing: 12) {
                                    // Icon
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                                        .frame(width: 20)
                                    
                                    // Gender selection
                                    Menu {
                                        ForEach(genders, id: \.self) { gender in
                                            Button(gender) {
                                                selectedGender = gender
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Text(selectedGender.isEmpty ? "Select your gender" : selectedGender)
                                                .font(.system(size: 16))
                                                .foregroundColor(selectedGender.isEmpty ? .gray : .black)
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
                                Text("Continue")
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
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(1.0), value: isFormAnimated)
                    
                    // Test button for debugging
                    Button("Test Navigation (Debug)") {
                        print("🔥 Test navigation button pressed")
                        navigateToStage2 = true
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 10)
                    .foregroundColor(.blue)
                    }
                    .background(Color.white)
                }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $navigateToStage2) {
            OnboardingStage2View()
        }
        .alert("Error", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .onAppear {
            withAnimation {
                isFormAnimated = true
            }
            print("🔥 OnboardingStage1View appeared")
        }
        .onChange(of: navigateToStage2) { newValue in
            print("🔥 navigateToStage2 changed to: \(newValue)")
        }
    }
    
    private func handleContinue() {
        // Validation
        guard !fullName.isEmpty else {
            showAlert(message: "Please enter your full name")
            return
        }
        
        
        guard !selectedGender.isEmpty else {
            showAlert(message: "Please select your gender")
            return
        }
        
        isLoading = true
        
        // Prepare data for stage 1
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dobString = dateFormatter.string(from: dateOfBirth)
        
        let stage1Data: [String: Any] = [
            "displayName": fullName,
            "dob": dobString,
            "gender": selectedGender.lowercased().replacingOccurrences(of: " ", with: "_")
        ]
        
        authManager.saveUserData(stage1Data: stage1Data) { success, errorMessage in
            DispatchQueue.main.async {
                isLoading = false
                
                print("🔥 saveUserData completion: success=\(success), error=\(errorMessage ?? "none")")
                
                if success {
                    print("🔥 Setting navigateToStage2 = true")
                    navigateToStage2 = true
                } else {
                    print("🔥 Showing error alert: \(errorMessage ?? "Failed to save your information")")
                    showAlert(message: errorMessage ?? "Failed to save your information")
                }
            }
        }
    }
    
    private func showAlert(message: String) {
        alertMessage = message
        showAlert = true
    }
}


// MARK: - Custom Date Field Component
struct CustomDateField: View {
    let placeholder: String
    @Binding var date: Date
    let icon: String
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM yyyy" // e.g., "1 October 1999"
        return formatter
    }()
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                .frame(width: 20)
            
            // Date text field
            Text(dateFormatter.string(from: date))
                .font(.system(size: 16))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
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
        .overlay(
            DatePickerInputView(date: $date)
        )
        .onTapGesture {
            // Trigger the hidden text field to become first responder
            DispatchQueue.main.async {
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = windowScene.windows.first {
                    // Find and trigger the hidden text field
                    if let textField = findTextField(in: window) {
                        textField.becomeFirstResponder()
                    }
                }
            }
        }
    }
}


// MARK: - Date Picker Input View (UIKit Integration)
struct DatePickerInputView: UIViewRepresentable {
    @Binding var date: Date
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.isHidden = true
        textField.isUserInteractionEnabled = true
        textField.backgroundColor = UIColor.clear
        textField.tintColor = UIColor.clear // Hide the cursor
        textField.tag = 999 // Give it a unique tag for identification
        
        // Create date picker
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.maximumDate = Date() // Can't select future dates
        datePicker.date = date
        
        // Create toolbar
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        
        // Create done button
        let doneButton = UIBarButtonItem(
            barButtonSystemItem: .done,
            target: context.coordinator,
            action: #selector(Coordinator.donePressed)
        )
        
        // Create flexible space
        let flexibleSpace = UIBarButtonItem(
            barButtonSystemItem: .flexibleSpace,
            target: nil,
            action: nil
        )
        
        // Add items to toolbar
        toolbar.items = [flexibleSpace, doneButton]
        
        // Set input view and accessory view
        textField.inputView = datePicker
        textField.inputAccessoryView = toolbar
        
        // Store references
        context.coordinator.datePicker = datePicker
        context.coordinator.textField = textField
        
        // Ensure the date picker shows the correct initial date
        DispatchQueue.main.async {
            datePicker.date = date
        }
        
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        context.coordinator.datePicker?.date = date
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject {
        let parent: DatePickerInputView
        var datePicker: UIDatePicker?
        var textField: UITextField?
        
        init(_ parent: DatePickerInputView) {
            self.parent = parent
        }
        
        @objc func donePressed() {
            if let datePicker = datePicker {
                parent.date = datePicker.date
            }
            textField?.resignFirstResponder()
        }
    }
}

// MARK: - Helper Function
func findTextField(in view: UIView) -> UITextField? {
    if let textField = view as? UITextField, textField.tag == 999 {
        return textField
    }
    
    for subview in view.subviews {
        if let textField = findTextField(in: subview) {
            return textField
        }
    }
    
    return nil
}


// MARK: - Preview
#Preview {
    OnboardingStage1View()
}

