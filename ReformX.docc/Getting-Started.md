# Getting Started with ReformX

Welcome to ReformX! This guide will help you get up and running with the ReformX iOS fitness and nutrition tracking application.

## What is ReformX?

ReformX is a comprehensive iOS application that combines fitness tracking, nutrition management, and personalized meal planning to help users achieve their health goals. Built with SwiftUI and modern iOS development practices, it provides an intuitive and powerful platform for wellness management.

## Key Features

### Smart Calorie Tracking
Track your daily calorie intake with precision using our advanced BMR/TDEE calculation algorithms. The app automatically adjusts your goals based on your personal metrics and activity level.

### Intelligent Meal Planning
Generate personalized meal plans using AI-powered recommendations that consider your dietary preferences, allergies, and nutritional goals.

### Workout Management
Create and track workout routines with our exercise generation system. Mark exercises as complete with intuitive swipe gestures and sync your progress across devices.

### Secure Data Management
Your data is protected with enterprise-grade security, including Firebase authentication and secure API key management.

## Quick Setup

### 1. Prerequisites
Before you begin, ensure you have:
- Xcode 15.0 or later
- iOS 17.0 or later
- A Firebase project with authentication enabled
- A USDA Food Data Central API key

### 2. Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ReformX
   ```

2. **Configure environment variables**
   ```bash
   cp .env.example .env
   # Edit .env with your actual API keys
   ```

3. **Generate Firebase configuration**
   ```bash
   ./scripts/generate-firebase-config.sh
   ```

4. **Open in Xcode**
   ```bash
   open ReformX.xcodeproj
   ```

5. **Build and run**
   - Select your target device or simulator
   - Press Cmd+R to build and run

## First Steps

### Creating Your Profile
1. Launch the app and tap "Get Started"
2. Create an account with your email and password
3. Complete the onboarding process:
   - Enter your personal details (name, date of birth, gender)
   - Set your physical metrics (height, weight, activity level)
   - Choose your health goals (lose weight, maintain, or gain muscle)

### Understanding Your Dashboard
The main dashboard displays:
- Your daily calorie goal and progress
- Current calorie consumption
- Macro breakdown (carbs, protein, fats)
- Quick access to meal logging and workout features

### Logging Your First Meal
1. Tap the "+" button on the dashboard
2. Search for food items using the USDA database
3. Adjust serving sizes as needed
4. Add to your daily log

### Generating Your First Workout
1. Navigate to the Workout section
2. Choose your workout type (Push, Pull, or Legs)
3. Tap "Generate Workout"
4. Complete exercises by swiping right

## Next Steps

- Explore the comprehensive documentation for detailed API references
- Check out the tutorials for advanced features
- Review the security documentation for enterprise deployment
- Test the app using the included test suite

## Need Help?

- Browse the documentation catalog for detailed information
- Check the troubleshooting section for common issues
- Review the API reference for technical details
- Contact the development team for support

Welcome to ReformX - your journey to better health starts here!
