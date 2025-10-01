//
//  LoginView.swift
//  ReformX
//
//  This is the authentication page where users can login or register.
//  It features a toggle between login and signup modes with form validation.
//

import SwiftUI

struct LoginView: View {
    @State private var isLoginMode = true
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var fullName = ""
    @State private var dateOfBirth = Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date()
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    // Authentication manager
    @StateObject private var authManager = AuthenticationManager.shared
    
    // Navigation state
    @State private var navigateToHome = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white,
                        Color(red: 0.984, green: 0.435, blue: 0.573).opacity(0.05)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Header
                        VStack(spacing: 16) {
                            // Logo
                            HStack(spacing: 8) {
                                Text("Reform")
                                    .font(.system(size: 36, weight: .bold))
                                    .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                                Image("logo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 45, height: 45)
                            }
                            .padding(.top, 20)
                            
                            // Title
                            Text(isLoginMode ? "Welcome Back" : "Create Account")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.black)
                            
                            // Subtitle
                            Text(isLoginMode ? "Sign in to continue your journey" : "Join us and start your transformation")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black.opacity(0.6))
                                .multilineTextAlignment(.center)
                        }
                        
                        // Mode toggle
                        HStack {
                            Button(action: { withAnimation(.easeInOut(duration: 0.3)) { isLoginMode = true } }) {
                                Text("Login")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(isLoginMode ? .white : Color(red: 0.984, green: 0.435, blue: 0.573))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(
                                        RoundedRectangle(cornerRadius: 25)
                                            .fill(isLoginMode ? Color(red: 0.984, green: 0.435, blue: 0.573) : Color.clear)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 25)
                                            .stroke(Color(red: 0.984, green: 0.435, blue: 0.573), lineWidth: 2)
                                            .opacity(isLoginMode ? 0 : 1)
                                    )
                            }
                            
                            Button(action: { withAnimation(.easeInOut(duration: 0.3)) { isLoginMode = false } }) {
                                Text("Register")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(!isLoginMode ? .white : Color(red: 0.984, green: 0.435, blue: 0.573))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(
                                        RoundedRectangle(cornerRadius: 25)
                                            .fill(!isLoginMode ? Color(red: 0.984, green: 0.435, blue: 0.573) : Color.clear)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 25)
                                            .stroke(Color(red: 0.984, green: 0.435, blue: 0.573), lineWidth: 2)
                                            .opacity(!isLoginMode ? 0 : 1)
                                    )
                            }
                        }
                        .padding(.horizontal, 40)
                        
                        // Form fields
                        VStack(spacing: 20) {
                            // Full name field (only for registration)
                            if !isLoginMode {
                                CustomTextField(
                                    placeholder: "Full Name",
                                    text: $fullName,
                                    icon: "person.fill"
                                )
                            }
                            
                            // Email field
                            CustomTextField(
                                placeholder: "Email",
                                text: $email,
                                icon: "envelope.fill",
                                keyboardType: .emailAddress
                            )
                            
                            // Date of birth field (only for registration)
                            if !isLoginMode {
                                CustomDateField(
                                    placeholder: "Date of Birth",
                                    date: $dateOfBirth,
                                    icon: "calendar"
                                )
                            }
                            
                            // Password field
                            CustomPasswordField(
                                placeholder: "Password",
                                text: $password,
                                showPassword: $showPassword
                            )
                            
                            // Confirm password field (only for registration)
                            if !isLoginMode {
                                CustomPasswordField(
                                    placeholder: "Confirm Password",
                                    text: $confirmPassword,
                                    showPassword: $showConfirmPassword
                                )
                            }
                        }
                        .padding(.horizontal, 40)
                        
                        // Action button
                        Button(action: handleAuthentication) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Text(isLoginMode ? "Sign In" : "Create Account")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(
                                RoundedRectangle(cornerRadius: 27.5)
                                    .fill(Color(red: 0.984, green: 0.435, blue: 0.573))
                                    .shadow(color: Color(red: 0.984, green: 0.435, blue: 0.573).opacity(0.3), radius: 8, x: 0, y: 4)
                            )
                        }
                        .disabled(isLoading)
                        .padding(.horizontal, 40)
                        
                        // Forgot password (only for login)
                        if isLoginMode {
                            Button(action: {}) {
                                Text("Forgot Password?")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                            }
                            .padding(.top, 10)
                        }
                        
                        Spacer(minLength: 50)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $navigateToHome) {
            UserDetailsView()
        }
        .alert("Authentication Error", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Authentication Handler
    private func handleAuthentication() {
        // Basic validation
        guard !email.isEmpty, !password.isEmpty else {
            showAlert(message: "Please fill in all required fields")
            return
        }
        
        guard isValidEmail(email) else {
            showAlert(message: "Please enter a valid email address")
            return
        }
        
        if !isLoginMode {
            guard !fullName.isEmpty, !confirmPassword.isEmpty else {
                showAlert(message: "Please fill in all required fields")
                return
            }
            
            guard password == confirmPassword else {
                showAlert(message: "Passwords do not match")
                return
            }
            
            guard password.count >= 6 else {
                showAlert(message: "Password must be at least 6 characters long")
                return
            }
        }
        
        isLoading = true
        
        if isLoginMode {
            authManager.login(email: email, password: password) { success, errorMessage in
                isLoading = false
                
                if success {
                    showAlert(message: "Login successful! Welcome back!")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        navigateToHome = true
                    }
                } else {
                    showAlert(message: errorMessage ?? "Login failed")
                }
            }
        } else {
            authManager.register(email: email, password: password, fullName: fullName) { success, errorMessage in
                isLoading = false
                
                if success {
                    showAlert(message: "Account created successfully! Welcome to ReformX!")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        navigateToHome = true
                    }
                } else {
                    showAlert(message: errorMessage ?? "Registration failed")
                }
            }
        }
    }
    
    private func showAlert(message: String) {
        alertMessage = message
        showAlert = true
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}

// MARK: - Custom Text Field Component
struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                .frame(width: 20)
            
            // Text field
            if isSecure {
                SecureField(placeholder, text: $text)
                    .font(.system(size: 16))
                    .keyboardType(keyboardType)
                    .textContentType(.password)
            } else {
                TextField(placeholder, text: $text)
                    .font(.system(size: 16))
                    .keyboardType(keyboardType)
                    .textContentType(placeholder.lowercased().contains("email") ? .emailAddress : .none)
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
}

// MARK: - Custom Password Field with Show/Hide Toggle
struct CustomPasswordField: View {
    let placeholder: String
    @Binding var text: String
    @Binding var showPassword: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Lock icon
            Image(systemName: "lock.fill")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                .frame(width: 20)
            
            // Password field
            if showPassword {
                TextField(placeholder, text: $text)
                    .font(.system(size: 16))
                    .textContentType(.password)
            } else {
                SecureField(placeholder, text: $text)
                    .font(.system(size: 16))
                    .textContentType(.password)
            }
            
            // Show/hide password button
            Button(action: {
                showPassword.toggle()
            }) {
                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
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
    LoginView()
}
