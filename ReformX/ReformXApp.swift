//
//  ReformXApp.swift
//  ReformX - Fitness & Nutrition Tracking App
//
//  This is the main entry point of our app. We check authentication status
//  and show the appropriate view based on whether the user is logged in.
//  The app follows this progression: Landing → Login → Setup → Home → Feature Pages
//

import SwiftUI

@main
struct ReformXApp: App {
    @StateObject private var authManager = AuthenticationManager.shared
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.isAuthenticated {
                    // User is logged in, show the main app
                    UserDetailsView()
                } else {
                    // User is not logged in, show landing page
                    LandingView()
                }
            }
            .environmentObject(authManager)
        }
    }
}
