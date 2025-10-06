//
//  LoginView.swift
//  ReformX
//
//  This is the authentication page where users can login or register.
//  It features a toggle between login and signup modes with form validation.
//

import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isRegisterMode = false
    
    // Focus management
    @FocusState private var focusedField: Field?
    
    // Authentication manager
    @StateObject private var authManager = AuthenticationManager.shared
    
    // Navigation state
    @State private var navigateToOnboarding = false
    
    enum Field {
        case email, password, confirmPassword
    }
    
    var body: some View {
        NavigationStack {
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
                .onTapGesture {
                    // Dismiss keyboard when tapping on background
                    print("🔘 Background tapped - dismissing keyboard")
                    focusedField = nil
                }
                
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
                            Text("Welcome to ReformX")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.black)
                            
                            // Subtitle
                            Text("Enter your email to get started with your fitness journey")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black.opacity(0.6))
                                .multilineTextAlignment(.center)
                        }
                        
                        // Login/Register toggle
                        HStack {
                            Button(action: { isRegisterMode = false }) {
                                Text("Sign In")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(isRegisterMode ? .gray : Color(red: 0.984, green: 0.435, blue: 0.573))
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 16)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(isRegisterMode ? Color.clear : Color(red: 0.984, green: 0.435, blue: 0.573).opacity(0.1))
                                    )
                            }
                            
                            Button(action: { isRegisterMode = true }) {
                                Text("Sign Up")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(isRegisterMode ? Color(red: 0.984, green: 0.435, blue: 0.573) : .gray)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 16)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(isRegisterMode ? Color(red: 0.984, green: 0.435, blue: 0.573).opacity(0.1) : Color.clear)
                                    )
                            }
                        }
                        .padding(.horizontal, 40)
                        
                        // Form fields
                        VStack(spacing: 20) {
                            // Email field
                            HStack(spacing: 12) {
                                // Icon
                                Image(systemName: "envelope.fill")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                                    .frame(width: 20)
                                
                                // Text field
                                TextField("Enter your email address", text: $email)
                                    .font(.system(size: 16))
                                    .keyboardType(.emailAddress)
                                    .textContentType(.none)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .focused($focusedField, equals: .email)
                                    .submitLabel(.next)
                                    .onSubmit {
                                        focusedField = .password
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
                                    .stroke(focusedField == .email ? Color(red: 0.984, green: 0.435, blue: 0.573) : Color.black.opacity(0.1), lineWidth: focusedField == .email ? 2 : 1)
                            )
                            
                            // Password field
                            HStack(spacing: 12) {
                                // Icon
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                                    .frame(width: 20)
                                
                                // Text field
                                SecureField(isRegisterMode ? "Create a password" : "Enter your password", text: $password)
                                    .font(.system(size: 16))
                                    .textContentType(.none)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .focused($focusedField, equals: .password)
                                    .submitLabel(isRegisterMode ? .next : .done)
                                    .onSubmit {
                                        if isRegisterMode {
                                            focusedField = .confirmPassword
                                        } else {
                                            focusedField = nil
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
                                    .stroke(focusedField == .password ? Color(red: 0.984, green: 0.435, blue: 0.573) : Color.black.opacity(0.1), lineWidth: focusedField == .password ? 2 : 1)
                            )
                            
                            // Confirm password field (only show for registration)
                            if isRegisterMode {
                                HStack(spacing: 12) {
                                    // Icon
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(Color(red: 0.984, green: 0.435, blue: 0.573))
                                        .frame(width: 20)
                                    
                                    // Text field
                                    SecureField("Confirm your password", text: $confirmPassword)
                                        .font(.system(size: 16))
                                        .textContentType(.none)
                                        .autocorrectionDisabled()
                                        .textInputAutocapitalization(.never)
                                        .focused($focusedField, equals: .confirmPassword)
                                        .submitLabel(.done)
                                        .onSubmit {
                                            focusedField = nil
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
                                        .stroke(focusedField == .confirmPassword ? Color(red: 0.984, green: 0.435, blue: 0.573) : Color.black.opacity(0.1), lineWidth: focusedField == .confirmPassword ? 2 : 1)
                                )
                            }
                        }
                        .padding(.horizontal, 40)
                        
                        // Action button
                        Button(action: {
                            print("🔘 BUTTON TAPPED - Starting authentication...")
                            // Add haptic feedback
                            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                            impactFeedback.impactOccurred()
                            handleAuthentication()
                        }) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Text(getButtonText())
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
                                    .fill(Color(red: 0.984, green: 0.435, blue: 0.573))
                                    .shadow(color: Color(red: 0.984, green: 0.435, blue: 0.573).opacity(0.3), radius: 8, x: 0, y: 4)
                            )
                        }
                        .disabled(isLoading)
                        .padding(.horizontal, 40)
                        
                        // Info text
                        Text(getInfoText())
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.black.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                            .padding(.top, 10)
                        
                        // Debug button (remove in production)
                        Button(action: {
                            print("🧪 TEST BUTTON TAPPED - Starting Firestore test...")
                            testFirestoreConnection()
                        }) {
                            Text("Test Firestore Connection")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.blue)
                                .padding(.vertical, 4)
                        }
                        
                        Spacer(minLength: 50)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(isPresented: $navigateToOnboarding) {
            OnboardingStage1View()
        }
        .alert("Authentication Error", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Helper Functions
    private func getButtonText() -> String {
        return isRegisterMode ? "Create Account" : "Sign In"
    }
    
    private func getInfoText() -> String {
        return isRegisterMode ? "Create your account with email and password" : "Sign in with your email and password"
    }
    
    private func validatePassword() -> String? {
        if password.count < 6 {
            return "Password must be at least 6 characters long"
        }
        
        // Check for at least one letter and one number
        let hasLetter = password.rangeOfCharacter(from: .letters) != nil
        let hasNumber = password.rangeOfCharacter(from: .decimalDigits) != nil
        
        if !hasLetter || !hasNumber {
            return "Password must contain at least one letter and one number"
        }
        
        return nil
    }
    
    // MARK: - Authentication Handler
    private func handleAuthentication() {
        print("🔘 Create Account/Sign In button tapped!")
        print("🔘 Email: '\(email)'")
        print("🔘 Password: '\(password)'")
        print("🔘 Confirm Password: '\(confirmPassword)'")
        print("🔘 Register Mode: \(isRegisterMode)")
        print("🔘 Is Loading: \(isLoading)")
        
        // Basic validation
        guard !email.isEmpty else {
            print("❌ Email is empty")
            showAlert(message: "Please enter your email address")
            return
        }
        
        guard isValidEmail(email) else {
            showAlert(message: "Please enter a valid email address")
            return
        }
        
        guard !password.isEmpty else {
            showAlert(message: isRegisterMode ? "Please create a password" : "Please enter your password")
            return
        }
        
        // Additional validation for registration
        if isRegisterMode {
            guard !confirmPassword.isEmpty else {
                showAlert(message: "Please confirm your password")
                return
            }
            
            guard password == confirmPassword else {
                showAlert(message: "Passwords do not match")
                return
            }
            
            if let passwordError = validatePassword() {
                showAlert(message: passwordError)
                return
            }
        }
        
        // Dismiss keyboard
        focusedField = nil
        
        isLoading = true
        
        if isRegisterMode {
            // Create new account
            authManager.createUserWithPassword(email: email, password: password) { success, errorMessage in
                isLoading = false
                
                if success {
                    navigateToOnboarding = true
                } else {
                    showAlert(message: errorMessage ?? "Failed to create account")
                }
            }
        } else {
            // Sign in existing user
            authManager.signInWithPassword(email: email, password: password) { success, errorMessage in
            isLoading = false
            
            if success {
                    navigateToOnboarding = true
            } else {
                    showAlert(message: errorMessage ?? "Failed to sign in")
                }
            }
        }
    }
    
    private func showAlert(message: String) {
        alertMessage = message
        showAlert = true
    }
    
    // MARK: - Debug Functions
    
    private func testFirestoreConnection() {
        print("🧪 Test Firestore button tapped!")
        print("🧪 Testing Firestore connection from LoginView...")
        authManager.checkFirebaseAuth()
        
        authManager.testFirestoreConnection { success, errorMessage in
            print("🧪 Firestore test result: \(success)")
            if success {
                print("✅ Firestore connection successful!")
                showAlert(message: "✅ Firestore connection successful!")
            } else {
                print("❌ Firestore test failed: \(errorMessage ?? "Unknown error")")
                showAlert(message: "❌ Firestore test failed: \(errorMessage ?? "Unknown error")")
            }
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}



// MARK: - Preview
#Preview {
    LoginView()
}
