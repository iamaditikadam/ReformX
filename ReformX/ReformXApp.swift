//
//  ReformXApp.swift
//  ReformX - Fitness & Nutrition Tracking App
//
//  This is the main entry point of our app. We check authentication status
//  and show the appropriate view based on whether the user is logged in.
//  The app follows this progression: Landing → Login → Setup → Home → Feature Pages
//

import SwiftUI
import FirebaseCore
import FirebaseAuth

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        
        // Check if Firebase is properly configured
        if let app = FirebaseApp.app() {
            print("🔥 Firebase successfully configured!")
            print("📱 App name: \(app.name)")
            print("🔧 App ID: \(app.options.googleAppID)")
        } else {
            print("❌ Firebase configuration failed!")
        }
        
        return true
    }
    
}

@main
struct ReformXApp: App {
    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var authManager = AuthenticationManager.shared
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.isAuthenticated {
                    // User is logged in, check if they've completed onboarding
                    if let user = authManager.currentUser, user.hasCompletedOnboarding {
                        // User has completed onboarding, show the main app
                        HomeView()
                    } else {
                        // User is authenticated but hasn't completed onboarding
                        NavigationStack {
                            OnboardingStage1View()
                        }
                    }
                } else {
                    // User is not logged in, show landing page
                    LandingView()
                }
            }
            .environmentObject(authManager)
            .onAppear {
                checkFirebaseConnection()
            }
        }
    }
    
    private func checkFirebaseConnection() {
        if let app = FirebaseApp.app() {
            print("✅ Firebase is connected and ready!")
            print("📱 Connected to: \(app.name)")
        } else {
            print("⚠️ Firebase connection check: No app instance found")
        }
    }
}
