//
//  ReformXApp.swift
//  ReformX - Fitness & Nutrition Tracking App
//
//  This is the main entry point of our app. We launch directly into UserDetailsView
//  without NavigationStack to avoid showing back buttons in the initial setup flow.
//  The app follows a linear progression: Setup → Home → Feature Pages
//

import SwiftUI

@main
struct ReformXApp: App {
    var body: some Scene {
        WindowGroup {
            // Launch directly into user setup - no navigation wrapper needed
            // since this is the starting point of the user journey
            UserDetailsView()
        }
    }
}
