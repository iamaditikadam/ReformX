# ReformX

A comprehensive iOS fitness and nutrition tracking application built with SwiftUI.

## Overview

ReformX is a modern iOS application that helps users track their fitness journey, manage nutrition, and achieve their health goals. The app combines advanced calorie calculation algorithms with intuitive user interfaces to provide a complete wellness solution.

## Features

### 🎯 Smart Calorie Tracking
- **BMR/TDEE Calculation**: Scientific calorie goal calculation using the Mifflin-St Jeor equation
- **Dynamic Goal Updates**: Automatic recalculation when user data changes
- **Real-time Progress**: Live calorie consumption monitoring with visual progress indicators

### 🍽️ Intelligent Meal Planning
- **AI-Powered Meal Generation**: Personalized meal plans based on dietary preferences
- **USDA Food Database**: Comprehensive nutritional information from the official USDA database
- **Local Storage**: Offline meal plan storage with cloud synchronization

### 💪 Workout Management
- **Exercise Generation**: AI-generated workout plans for Push, Pull, and Legs routines
- **Progress Tracking**: Swipe-to-complete functionality with local and cloud storage
- **Real-time Sync**: Firebase integration for cross-device workout progress

### 🔐 Secure Authentication
- **Firebase Authentication**: Secure user registration and login
- **Profile Management**: Comprehensive user profile with goal tracking
- **Data Privacy**: Secure API key management with environment variables

## Architecture

### Core Components
- **AuthenticationManager**: Handles user authentication and profile management
- **ConfigManager**: Secure configuration management for API keys
- **LocalStorageManager**: Local data persistence with UserDefaults
- **DailyTrackingManager**: Real-time calorie tracking and progress monitoring

### Data Models
- **User**: Complete user profile with health metrics and goals
- **MealPlanRequest/Response**: Meal planning API data structures
- **WorkoutRequest/Response**: Workout generation and tracking models
- **DailyTracking**: Real-time calorie consumption tracking

### Services
- **USDAFoodService**: Integration with USDA Food Data Central API
- **MealPlanService**: AI-powered meal plan generation
- **WorkoutService**: Exercise plan generation and management
- **WorkoutCloudSync**: Firebase synchronization for workout data

## Getting Started

### Prerequisites
- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+
- Firebase project with authentication enabled
- USDA Food Data Central API key

### Installation

1. **Clone the Repository**
   ```bash
   git clone <repository-url>
   cd ReformX
   ```

2. **Environment Setup**
   ```bash
   cp .env.example .env
   # Edit .env with your actual API keys
   ./scripts/generate-firebase-config.sh
   ```

3. **Build and Run**
   - Open `ReformX.xcodeproj` in Xcode
   - Select your target device or simulator
   - Build and run the project

## Security

ReformX implements comprehensive security measures:

- **Environment Variable Management**: All API keys stored securely in `.env` files
- **Git Protection**: Sensitive files automatically excluded from version control
- **Firebase Security**: Secure authentication and data synchronization
- **API Key Rotation**: Easy rotation and management of API credentials

## Testing

The app includes a comprehensive test suite with 12 test cases covering:
- User authentication and profile management
- Data model validation and business logic
- API integration and error handling
- Performance and memory efficiency
- UI state management and navigation

## Contributing

This project is developed as part of the RMIT iOS Development course by:
- **Sumit Sharma**
- **Aditi Kadam**

## License

This project is developed for educational purposes as part of the RMIT iOS Development course.

---

**Note**: This documentation is generated using Xcode's DocC compiler and provides comprehensive coverage of all app components, features, and implementation details.
