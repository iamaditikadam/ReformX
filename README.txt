===============================================================================
                            REFORMX iOS APP - SUBMISSION DETAILS
===============================================================================

STUDENT INFORMATION:
===================
Name: Sumit Sharma
Student Number: [S4063897]

Name: Aditi Kadam  
Student Number: [S4070867]

Course: RMIT iOS Development
Semester: S2 2025

===============================================================================

REPOSITORY INFORMATION:
======================
GitHub Repository URL: https://github.com/rmit-iPSE-s2-2025/ReformX.git

Miro Board URL: https://miro.com/welcomeonboard/b3ZzUzIyZ3IyQUxqN0JaR2xpaFBxTVFLUFhleFRXOFM2NU5oUFJiL3I5K2xvck1SOG4vTS9xdGl4YUFWRG94d0tzcnVuSkFDZ0JZNzRaVHdFVnMrYmxqeWJvOENJOGNRbEVYWVVxM1k5bnRhUWw4WXVuTHNDN0ZMUktVam5wZHByVmtkMG5hNDA3dVlncnBvRVB2ZXBnPT0hdjE=?share_link_id=562400042689

===============================================================================

PROJECT OVERVIEW:
================
ReformX is a comprehensive iOS fitness and nutrition tracking application built 
with SwiftUI. The app features:

- Smart calorie tracking with BMR/TDEE calculation
- AI-powered meal plan generation
- Workout management with progress tracking
- Firebase authentication and cloud synchronization
- Secure API key management
- Comprehensive DocC documentation
- Custom UIKit integration with SwiftUI
- Multi-gesture meal logging feature

===============================================================================

TECHNICAL FEATURES IMPLEMENTED:
==============================

1. CORE FUNCTIONALITY:
   - Firebase Authentication (sign up/sign in)
   - User profile management with onboarding
   - Dynamic calorie goal calculation (BMR/TDEE)
   - Real-time calorie tracking
   - Local data persistence with UserDefaults
   - Cloud synchronization with Firebase Firestore

2. ADVANCED FEATURES:
   - AI-powered meal plan generation via AWS Lambda
   - Workout generation and progress tracking
   - USDA Food Database integration
   - Swipe-to-complete exercise functionality
   - Custom UIKit integration (DatePickerInputView)
   - Multi-gesture meal logging (Hold and Log feature)

3. SECURITY & CONFIGURATION:
   - Environment variable management (.env files)
   - Secure API key storage
   - Automated Firebase configuration generation
   - Comprehensive .gitignore for security

4. TESTING & DOCUMENTATION:
   - Comprehensive DocC documentation catalog
   - 10+ unit and integration test cases
   - API reference documentation
   - Step-by-step tutorials
   - Troubleshooting guides

===============================================================================

GENERATIVE AI USAGE DISCLOSURE:
==============================

This project utilized Generative AI assistance for development. Below are the 
key areas where AI assistance was used:


1. DOCUMENTATION:
   - README.md content and structure
   - API reference documentation
   - Tutorial and troubleshooting guide creation

2. TESTING:
   - Unit test structure and assertions
   - Integration test scenarios


3. INFRASTRUCTURE:
   - Terraform configuration for AWS deployment


===============================================================================

AI PROMPTS USED (Summary):
=========================

1. FEATURE DEVELOPMENT:
   - "Add meal plan generation using AI and AWS Lambda"
   - "Implement workout tracking with swipe gestures"
   - "Create custom UIKit components for SwiftUI integration"
   - "Add multi-gesture meal logging functionality"

2. DOCUMENTATION & TESTING:
   - "Generate API reference documentation"
   - "Create troubleshooting guides and tutorials"

3. SECURITY & DEPLOYMENT:
   - "Create Terraform infrastructure for AWS deployment"
   - "Set up automated Firebase configuration generation"

===============================================================================

REFERENCES AND RESOURCES:
========================

1. APPLE DOCUMENTATION:
   - SwiftUI Documentation: https://developer.apple.com/documentation/swiftui/
   - UIKit Documentation: https://developer.apple.com/documentation/uikit/
   - DocC Documentation: https://developer.apple.com/documentation/docc/

2. FIREBASE:
   - Firebase iOS SDK: https://firebase.google.com/docs/ios/setup
   - Firebase Authentication: https://firebase.google.com/docs/auth/ios/start
   - Cloud Firestore: https://firebase.google.com/docs/firestore/ios/start

3. AWS SERVICES:
   - AWS Lambda: https://docs.aws.amazon.com/lambda/
   - API Gateway: https://docs.aws.amazon.com/apigateway/
   - Terraform AWS Provider: https://registry.terraform.io/providers/hashicorp/aws/latest/docs

4. NUTRITION & FITNESS:
   - USDA Food Data Central: https://fdc.nal.usda.gov/
   - BMR/TDEE Calculation: Mifflin-St Jeor Equation
   - Activity Level Multipliers: Standard metabolic calculation tables

5. DEVELOPMENT TOOLS:
   - Xcode: https://developer.apple.com/xcode/
   - Swift Package Manager: https://swift.org/package-manager/
   - Git: https://git-scm.com/

===============================================================================

PROJECT STRUCTURE:
=================

ReformX/
├── ReformX/                    # Main app source code
│   ├── ReformXApp.swift       # App entry point
│   ├── AuthenticationManager.swift
│   ├── ConfigManager.swift
│   ├── LocalStorageManager.swift
│   ├── DailyTrackingManager.swift
│   ├── Views/                 # SwiftUI views
│   ├── Models/               # Data models
│   ├── Services/             # API services
│   └── Assets.xcassets/      # App assets
├── ReformXTests/             # Unit tests
├── ReformXUITests/           # UI tests
├── ReformX.docc/             # DocC documentation
├── scripts/                  # Build and deployment scripts
├── terraform/                # Infrastructure as code
├── aws-infrastructure/       # AWS Lambda functions
├── README.md                 # Project documentation
└── README.txt               # This file

===============================================================================

BUILD AND RUN INSTRUCTIONS:
==========================

1. Prerequisites:
   - Xcode 15.0+
   - iOS 17.0+
   - Swift 5.9+
   - Firebase project with authentication enabled
   - USDA Food Data Central API key

2. Setup:
   - Clone repository: git clone https://github.com/rmit-iPSE-s2-2025/ReformX.git
   - Copy .env.example to .env and fill in your API keys
   - Run: ./scripts/generate-firebase-config.sh
   - Open ReformX.xcodeproj in Xcode
   - Build and run on simulator or device

3. Documentation:
   - Build DocC docs: xcodebuild docbuild -scheme ReformX
   - View documentation in Xcode or generated HTML


===============================================================================
                            END OF SUBMISSION DOCUMENT
===============================================================================
