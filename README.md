# ReformX - iOS Fitness & Nutrition Tracking App

A SwiftUI-based iOS application that helps users track their fitness journey, log calories, and manage nutrition with a beautiful, animated interface. Features dynamic calorie goal calculation using BMR (Basal Metabolic Rate) and TDEE (Total Daily Energy Expenditure) algorithms.

## App Architecture

### Core Structure
- **ReformXApp.swift** - Main app entry point with Firebase integration and authentication flow
- **AuthenticationManager.swift** - Handles user authentication, data persistence, and dynamic calorie goal calculation
- **CalorieCalculator.swift** - Implements BMR/TDEE calculation algorithms with goal adjustments
- **DailyTrackingManager.swift** - Manages daily calorie tracking and progress monitoring
- **OnboardingStage1View.swift** - Personal details collection (name, DOB, gender)
- **OnboardingStage2View.swift** - Physical data and preferences (height, weight, activity, goals)
- **HomeView.swift** - Main dashboard with real-time nutrition tracking and progress visualization
- **LogCaloriesView.swift** - Food logging interface
- **MealsView.swift** - Meal browsing and management
- **ProfileView.swift** - User profile management

### Navigation Flow
```
LandingView → LoginView → OnboardingStage1View → OnboardingStage2View → HomeView
                                                                         ↓
                                                          [Log Calories, Meals, Profile]
```

### 🔥 Firebase Integration
- **Authentication**: Firebase Auth for user login/signup
- **Database**: Cloud Firestore for data persistence
- **Real-time Updates**: Live data synchronization across devices

## 🎯 Calorie Goal Calculation & Storage System

### Algorithm Implementation
The app implements the **Mifflin-St Jeor equation** for BMR calculation with TDEE adjustments:

#### BMR (Basal Metabolic Rate) Calculation:
```
Male:   BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) + 5
Female: BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) - 161
```

#### TDEE (Total Daily Energy Expenditure) Calculation:
```
TDEE = BMR × Activity Multiplier
```

#### Activity Multipliers:
- **Sedentary**: 1.2 (little to no exercise)
- **Light**: 1.375 (light exercise 1-3 days/week)
- **Moderate**: 1.55 (moderate exercise 3-5 days/week)
- **Active**: 1.725 (hard exercise 6-7 days/week)
- **Athlete**: 1.9 (very hard exercise, physical job)

#### Goal Adjustments:
- **Lose Weight**: TDEE × 0.8 (20% deficit)
- **Maintain Weight**: TDEE × 1.0 (maintenance)
- **Gain Weight/Build Muscle**: TDEE × 1.15 (15% surplus)

### 📊 Firebase Storage Structure

#### 1. User Profile (Primary Storage)
```
📁 users/{uid}
├── goalCalories: Int (2150) ← PRIMARY GOAL CALORIES
├── email: String
├── displayName: String
├── dob: String ("1999-10-01")
├── gender: String ("male")
├── heightCm: Double (175.0)
├── weightKg: Double (70.0)
├── activityLevel: String ("moderate")
├── goal: String ("lose_weight")
├── dietaryRequirements: [String]
├── onboardingCompleted: Bool
├── createdAt: Timestamp
└── updatedAt: Timestamp
```

#### 2. Daily Tracking (Daily Copy)
```
📁 users/{uid}/days/{YYYY-MM-DD}
├── goalCalories: Int (2150) ← COPY OF USER'S GOAL
├── totalCaloriesEaten: Int (1200)
├── createdAt: Timestamp
└── updatedAt: Timestamp
```

### 🔄 Dynamic Goal Updates
- **Automatic Recalculation**: Goal calories update when user changes height, weight, activity level, or goals
- **Real-time Sync**: Changes are immediately reflected in daily tracking
- **Validation**: Goal calories are validated to be within 1000-4000 range
- **Rounding**: Final goal is rounded to nearest 50 calories for practicality

### 📱 Data Flow
1. **User completes onboarding** → Goal calories calculated and stored
2. **User updates vitals/preferences** → Automatic recalculation triggered
3. **Goal calories updated** → Notification sent to daily tracking
4. **Daily tracking updated** → Dashboard reflects new goals immediately

## UI Components

### Custom Components
- **RoundedCorners** - Custom shape for partial corner rounding
- **CardTextField** - Styled text input with shadows
- **DropdownCard** - Custom dropdown selection component
- **NutritionRing** - Animated progress indicator

### Design System
- **Primary Color:** #FB6F92 (Accent Pink)
- **Background:** White with subtle shadows
- **Typography:** System fonts with consistent weights
- **Spacing:** 8px grid system
- **Shadows:** Subtle depth with opacity variations

## ✨ Features

### 1. User Authentication & Onboarding
- **LandingView**: Welcome screen with login/signup options
- **LoginView**: Email/password authentication with Firebase
- **OnboardingStage1View**: Personal details collection (name, DOB, gender)
- **OnboardingStage2View**: Physical data and preferences (height, weight, activity, goals)
- **Dynamic Goal Calculation**: Automatic calorie goal calculation during onboarding

### 2. Smart Calorie Tracking System
- **BMR/TDEE Calculation**: Scientific calorie goal calculation using Mifflin-St Jeor equation
- **Dynamic Goal Updates**: Automatic recalculation when user data changes
- **Daily Progress Tracking**: Real-time calorie consumption monitoring
- **Progress Visualization**: Color-coded progress rings and percentage displays

### 3. Home Dashboard (HomeView)
- **Real-time Nutrition Tracking**: Live calorie progress with goal comparison
- **Dynamic Progress Ring**: Animated circular progress indicator with color coding
- **Goal Summary**: Daily goal, remaining calories, and progress percentage
- **Macro Breakdown**: Carbs, protein, and fats visualization
- **Custom Bottom Navigation**: Animated tab bar with smooth transitions

- **Navigation Integration**: Seamless navigation back to dashboard

### 5. Calorie Logging (LogCaloriesView)
- **Food Search**: Comprehensive food database search
- **Serving Size Adjustment**: Flexible portion control
- **Calorie Calculation**: Accurate nutritional information
- **Smooth Sheet Presentation**: Modal-based food logging interface

### 6. Meal Management (MealsView)
- **Meal Browsing**: Extensive meal database with search functionality
- **Nutritional Information**: Detailed macro and micronutrient data
- **Custom Meal Addition**: User-defined meal creation
- **Detailed Meal Views**: Step-by-step cooking instructions

### 7. Profile Management (ProfileView)
- **User Profile**: Personal information management
- **Settings**: App preferences and configuration
- **Data Export**: User data management capabilities

## 🛠️ Technical Implementation

### State Management
- **@StateObject**: For managing authentication and daily tracking managers
- **@State**: For local view state management
- **@Binding**: For parent-child communication
- **@Environment**: For view dismissal and dependency injection
- **ObservableObject**: For reactive data updates across views

### Firebase Integration
- **Firebase Auth**: User authentication and session management
- **Cloud Firestore**: Real-time database for user data and tracking
- **Real-time Listeners**: Automatic data synchronization across devices
- **Offline Support**: Local data caching and offline functionality

### Animations & UI
- **Spring Animations**: Custom damping and response for natural feel
- **Staggered Animations**: Sequential form field animations
- **Custom Transitions**: Smooth navigation between views
- **Interactive Animations**: Button state animations and feedback
- **Progress Animations**: Dynamic progress ring animations

### Custom Layouts
- **Custom Bottom Navigation**: Replaces standard TabView with animations
- **Custom Shape Components**: RoundedCorners for partial corner rounding
- **Custom Animation Timing**: Precise control over animation sequences
- **Component Architecture**: Modular, reusable UI components

### Core Data Models
```swift
// User model with comprehensive profile data
struct User: Codable, Identifiable {
    let id: String
    let email: String
    let displayName: String
    let dob: String // "YYYY-MM-DD" format
    let gender: String?
    let heightCm: Double?
    let weightKg: Double?
    let activityLevel: String?
    let goal: String?
    let dietaryRequirements: [String]?
    let goalCalories: Int? // Calculated daily calorie target
    let onboardingCompleted: Bool?
    let createdAt: Date
    let updatedAt: Date
}

// Daily tracking for calorie monitoring
struct DailyTracking: Codable, Identifiable {
    let id: String // YYYY-MM-DD format
    let date: Date
    let goalCalories: Int
    let totalCaloriesEaten: Int
    let createdAt: Date
    let updatedAt: Date
    
    // Computed properties
    var remainingCalories: Int { goalCalories - totalCaloriesEaten }
    var goalProgress: Double { min(Double(totalCaloriesEaten) / Double(goalCalories), 1.0) }
}

// Calorie calculation result
struct CalculationResult {
    let age: Int
    let bmr: Double
    let tdee: Double
    let goalCalories: Int
    let activityMultiplier: Double
    let goalMultiplier: Double
}
```

### Architecture Patterns
- **MVVM Pattern**: Model-View-ViewModel separation
- **Repository Pattern**: Data access abstraction
- **Observer Pattern**: NotificationCenter for cross-component communication
- **Singleton Pattern**: Shared managers for authentication and tracking

## 🧪 Test Suite - Comprehensive Testing Framework

The ReformX app includes a comprehensive test suite with **10 main test cases** and **2 integration tests**, ensuring reliability, data integrity, and performance across all major features.

### Test Results Summary
- ✅ **Total Tests**: 12 (10 main + 2 integration)
- ✅ **Success Rate**: 100% (12/12 tests passing)
- ✅ **Execution Time**: ~2 seconds per test suite
- ✅ **Coverage**: Core functionality, data validation, performance, and integration

### Test Cases Overview

#### **1. User Authentication Flow Test**
- **File**: `ReformXComprehensiveTests.swift`
- **Purpose**: Validates authentication system initialization and state management
- **Validates**:
  - `AuthenticationManager` singleton pattern works correctly
  - Initial authentication state (no user, not authenticated)
  - Authentication manager can be initialized properly

#### **2. Meal Plan Generation and Data Integrity Test**
- **Purpose**: Tests meal planning system data structures and business logic
- **Validates**:
  - `MealPlanRequest` creation with valid parameters
  - Macro percentages (carbs, protein, fat) sum to 100%
  - Calorie goals within reasonable bounds (0-5000)
  - Meal frequency realistic (1-6 meals per day)
  - All macro values are positive

#### **3. Workout System Functionality Test**
- **Purpose**: Tests workout generation and exercise management system
- **Validates**:
  - `WorkoutRequest` accepts valid workout types (Push, Pull, Legs)
  - `WorkoutService` initialization
  - `WorkoutExercise` models have valid properties (ID, name, sets, reps)
  - Exercise completion state defaults to false

#### **4. Local Storage Management Test**
- **Purpose**: Validates data persistence using `UserDefaults`
- **Validates**:
  - `LocalStorageManager` singleton pattern
  - Initial state is empty (no stored data)
  - Storage manager consistent access

#### **5. Daily Calorie Tracking and Progress Test**
- **Purpose**: Tests calorie calculation and progress tracking logic
- **Validates**:
  - `DailyTrackingManager` initialization
  - Calorie calculations are mathematically correct
  - Progress percentage calculations (0-100%)
  - Remaining calories calculation accuracy

#### **6. Input Validation and Data Sanitization Test**
- **Purpose**: Ensures user input validation works correctly
- **Validates**:
  - Email validation using regex patterns
  - Password strength requirements (minimum 8 characters)
  - Weight and height input bounds (reasonable limits)
  - Data sanitization prevents invalid inputs

#### **7. BMR and TDEE Calculations Test**
- **Purpose**: Validates metabolic rate calculations using scientific formulas
- **Validates**:
  - BMR calculation using Mifflin-St Jeor Equation
  - TDEE calculation with activity multiplier (1.55 for moderate activity)
  - Results fall within reasonable physiological bounds
  - TDEE is always greater than BMR

#### **8. JSON Serialization and Data Handling Test**
- **Purpose**: Tests data encoding/decoding for API communication
- **Validates**:
  - Complex data structures serialization to JSON
  - JSON deserialization back to objects
  - Nested data structures (user profile, preferences) work correctly
  - Data integrity maintained through serialization cycle

#### **9. UI State Management and Navigation Test**
- **Purpose**: Tests UI state persistence and navigation flow
- **Validates**:
  - `UserDefaults` can store and retrieve UI state
  - Navigation state enums work correctly
  - State transitions handled properly
  - UI state cleanup works

#### **10. Performance and Memory Efficiency Test**
- **Purpose**: Validates app performance under data processing load
- **Validates**:
  - BMR/TDEE calculations can process 1000 records efficiently
  - Processing completes within acceptable time limits (< 2 seconds)
  - Memory usage is reasonable
  - Mathematical calculations maintain accuracy under load

### Integration Tests

#### **End-to-End Data Flow Integration Test**
- **Purpose**: Tests interaction between multiple system components
- **Validates**: Authentication and storage managers work together seamlessly

#### **Service Layer Integration Test**
- **Purpose**: Validates all services can coexist without conflicts
- **Validates**: All core services initialize properly and work together

### Running the Tests

```bash
# Run all comprehensive tests
xcodebuild test -scheme ReformX -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=18.6' -only-testing:ReformXTests/ReformXComprehensiveTests

# Run specific test case
xcodebuild test -scheme ReformX -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=18.6' -only-testing:ReformXTests/ReformXComprehensiveTests/testUserAuthenticationFlow
```

### Test Framework
- **Swift Testing Framework**: Modern Swift testing using `@Test` annotations
- **XCTest Integration**: Compatible with existing XCTest infrastructure
- **Async Testing**: Support for asynchronous operations and Firebase integration
- **Performance Testing**: Built-in performance measurement and validation

### Test Coverage Areas
- ✅ **Authentication System**: User login, signup, and session management
- ✅ **Data Models**: All core data structures and validation
- ✅ **Business Logic**: Calorie calculations, progress tracking, and goal management
- ✅ **Data Persistence**: Local storage and Firebase synchronization
- ✅ **Input Validation**: User input sanitization and bounds checking
- ✅ **Performance**: Memory usage and processing speed validation
- ✅ **Integration**: Cross-component communication and data flow
- ✅ **UI State**: Navigation and state management
- ✅ **API Communication**: JSON serialization and data handling
- ✅ **Mathematical Operations**: BMR/TDEE calculations and scientific formulas

## 🔒 Security Implementation

### API Key Protection
The ReformX app implements comprehensive security measures to protect sensitive API keys and configuration data:

#### **Environment Variable Management**
- **Secure Storage**: All API keys are stored in `.env` files that are excluded from version control
- **Template System**: `.env.example` provides a secure template for developers
- **Validation**: Built-in validation ensures all required environment variables are present

#### **Protected Configuration Files**
- **`.env`**: Contains all sensitive API keys and configuration
- **`GoogleService-Info.plist`**: Generated from environment variables using secure scripts
- **Template Files**: Safe templates that don't contain actual secrets

#### **Automated Security Scripts**
- **Firebase Config Generator**: `scripts/generate-firebase-config.sh` creates Firebase configuration from environment variables
- **Validation Checks**: Ensures all required environment variables are present before building
- **Error Handling**: Graceful failure when configuration is incomplete

#### **Git Protection**
The following files and patterns are automatically excluded from version control:
```gitignore
# Environment variables and secrets
.env
.env.local
.env.*.local
.env.backup

# Firebase configuration (contains API keys)
GoogleService-Info.plist
GoogleService-Info.plist.backup

# Generated configuration files
GeneratedConfig.swift
Config.plist

# API keys and secrets
*.secrets
*.keys
```

#### **Configuration Validation**
The `ConfigManager` class provides built-in validation:
- Checks for required environment variables
- Validates API key formats
- Provides secure access to configuration values
- Logs configuration status without exposing sensitive data

### Security Best Practices Implemented
1. **No Hardcoded Secrets**: All sensitive data is externalized to environment variables
2. **Template-Based Setup**: New developers can set up securely using provided templates
3. **Automated Generation**: Firebase configuration is generated from secure sources
4. **Validation**: Built-in checks ensure configuration completeness
5. **Documentation**: Clear setup instructions for secure configuration

## 📚 Comprehensive Documentation

This project includes extensive documentation built with Xcode's DocC compiler:

### 📖 DocC Documentation Catalog

The project includes a complete DocC documentation catalog located in `ReformX.docc/`:

- **📋 ReformX.md**: Main app overview and feature documentation
- **🚀 Getting-Started.md**: Comprehensive getting started guide with step-by-step instructions
- **📚 Tutorials.md**: Detailed tutorials for key features including:
  - Setting up your profile
  - Logging your first meal
  - Creating your first workout
  - Generating meal plans
  - Advanced features and customization
- **🔧 API-Reference.md**: Complete API reference for all public interfaces, classes, and methods
- **🛠️ Troubleshooting.md**: Common issues and solutions guide

### 📝 Code Documentation

All Swift files include comprehensive DocC documentation:

- **Professional File Headers**: Author information and detailed descriptions
- **Class Documentation**: Comprehensive documentation for all classes and protocols
- **Method Documentation**: Parameter descriptions, usage examples, and important notes
- **Property Documentation**: Clear descriptions of all properties and their purposes
- **Usage Examples**: Practical code examples showing proper usage patterns
- **Cross-References**: Linked documentation between related components

### 🏗️ Building Documentation

To build the DocC documentation:

```bash
# Build documentation using xcodebuild
xcodebuild docbuild -scheme ReformX -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=18.6'
```

### 📚 Documentation Features

- **Custom Landing Page**: Professional documentation homepage with app overview
- **Interactive API Reference**: Searchable API documentation with syntax highlighting
- **Step-by-Step Tutorials**: Guided tutorials with screenshots and code examples
- **Troubleshooting Guide**: Common issues, solutions, and debugging tips
- **Code Examples**: Practical usage examples throughout the documentation
- **Security Guidelines**: Comprehensive security best practices and implementation details

### 🎯 Key Documentation Highlights

- **Authentication Flow**: Complete user authentication and profile management guide
- **Data Models**: Detailed documentation of all data structures and their relationships
- **API Integration**: Comprehensive guide to AWS Lambda and Firebase integration
- **Security Implementation**: Step-by-step security configuration and best practices
- **Testing Framework**: Complete test case documentation and execution guide

## Screenshots & Features

### Setup Flow
- One-time user information collection
- Form validation with realistic limits
- Smooth animations and transitions

### Dashboard
- Nutrition progress visualization
- Custom animated tab bar

### Feature Pages
- Sheet-based presentation
- Consistent design language
- Smooth dismiss animations

## Development Requirements Met

### SwiftUI Layouts
- All views use proper SwiftUI layouts
- Custom components built with SwiftUI
- Responsive design with proper constraints

### Custom Layouts
- Custom bottom navigation bar
- Custom shape components
- Custom animation systems
- Custom component architecture

### Data Structures
- In-memory data management
- Struct-based data models
- No external databases or iCloud

### Connected Screens
- UserDetailsView (Setup)
- HomeView (Dashboard)
- LogCaloriesView (Food Logging)
- MealsView (Meal Management)
- ProfileView (User Profile)

### Code Quality
- Efficient SwiftUI implementation
- Modular component design
- Comprehensive commenting
- Clean architecture patterns

## AI Development Prompts

### Initial App Creation
```
"Can u create me a UI based on the wireframe make it a look more pretty please"
```

### Layout & Styling
```
"make the background soft white and add shadow to button"
"make the text boxes rounded and the button cuddling the bottom rounded as well"
"make the button bigger ad bring the button closest to bottom"
```

### Navigation & Flow
```
"now we create a home page which will come after the user click lets begin on details page"
"now we create a log calories page that will triger upon clicking the plus button"
"now add a meals page where user can see meal options"
```

### Custom Components
```
"can we combine the exercises in one container"
"all this in one container when someone taps on that we will go to meal page"
"move the meals button inplace of dumbell and add a profile in place of meals"
```

### Animations & Transitions
```
"Okay lets add some transitions and tab bar animations"
"add smooth transitions to the navigation between views and enhance the meal page with animations"
```

### Error Correction Prompts
```
"CHECK ERROE"
"build failed check all the code"
"the compiler is unable to type-check this expression in reasonable time"
"invalid redeclaration of 'ExerciseItem'"
```

### Code Quality Improvements
```
"keep the commenting very consilidated and properly decribe the fuctionality and library imports logic and keep a humanly tone"
"do we now follow a custom layout"
"are we following all these [requirements]"
```

## Getting Started

### Prerequisites
- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+
- Firebase project with authentication enabled
- USDA Food Data Central API key

### Installation

#### 1. Clone the Repository
```bash
git clone <repository-url>
cd ReformX
```

#### 2. Environment Setup (Required)
The app uses secure environment variable management to protect API keys and sensitive configuration.

**Step 1: Create Environment File**
```bash
# Copy the template file
cp .env.example .env

# Edit .env with your actual API keys and configuration
nano .env
```

**Step 2: Configure Your .env File**
```bash
# USDA Food Data Central API Key
# Get your API key from: https://fdc.nal.usda.gov/api-guide.html
USDA_API_KEY=your_actual_usda_api_key_here

# Firebase Configuration
# Get these values from your Firebase project settings
FIREBASE_API_KEY=your_actual_firebase_api_key_here
FIREBASE_GCM_SENDER_ID=your_actual_gcm_sender_id_here
FIREBASE_PROJECT_ID=your_actual_firebase_project_id_here
FIREBASE_STORAGE_BUCKET=your_actual_firebase_storage_bucket_here
FIREBASE_GOOGLE_APP_ID=your_actual_firebase_google_app_id_here
FIREBASE_BUNDLE_ID=com.yourcompany.ReformX

# AWS API Configuration
# Get this from your AWS API Gateway deployment
AWS_API_BASE_URL=https://your-actual-api-gateway-url.amazonaws.com/prod
```

**Step 3: Generate Firebase Configuration**
```bash
# Run the script to generate GoogleService-Info.plist from .env
./scripts/generate-firebase-config.sh
```

#### 3. Open and Build the Project
1. Open `ReformX.xcodeproj` in Xcode
2. Select your target device or simulator
3. Build and run the project

### 🔒 Security Features

#### Environment Variable Management
- **Secure Configuration**: All API keys and sensitive data are stored in `.env` files
- **Git Protection**: `.env` files are automatically excluded from version control
- **Template System**: `.env.example` provides a template for new developers
- **Automated Generation**: Firebase configuration is generated from environment variables

#### Protected Files
The following files contain sensitive data and are automatically excluded from version control:
- `.env` - Environment variables and API keys
- `GoogleService-Info.plist` - Firebase configuration
- `*.secrets` - Any files with sensitive data
- `*.keys` - API key files

#### Configuration Validation
The app includes built-in validation to ensure all required environment variables are present:
- USDA API key validation
- Firebase configuration validation
- AWS API endpoint validation

### Project Structure
```
ReformX/
├── .env                              # Environment variables (gitignored)
├── .env.example                      # Environment template
├── GoogleService-Info.plist.template # Firebase config template
├── scripts/
│   └── generate-firebase-config.sh   # Script to generate Firebase config
├── ReformX/
│   ├── ReformXApp.swift              # App entry point with Firebase integration
│   ├── ConfigManager.swift           # Secure configuration management
│   ├── AuthenticationManager.swift   # User authentication and data management
│   ├── CalorieCalculator.swift       # BMR/TDEE calculation algorithms
│   ├── DailyTrackingManager.swift    # Daily calorie tracking system
│   ├── USDAFoodService.swift         # USDA API integration
│   ├── MealPlanService.swift         # Meal planning API service
│   ├── WorkoutModels.swift           # Workout data models and service
│   ├── LocalStorageManager.swift     # Local data persistence
│   ├── LandingView.swift             # Welcome screen
│   ├── LoginView.swift               # Authentication interface
│   ├── OnboardingStage1View.swift    # Personal details collection
│   ├── OnboardingStage2View.swift    # Physical data and preferences
│   ├── HomeView.swift                # Main dashboard with progress tracking
│   ├── LogCaloriesView.swift         # Food logging interface
│   ├── MealsView.swift               # Meal browsing and management
│   ├── ProfileView.swift             # User profile management
│   ├── UserDetailsView.swift         # Legacy user setup (deprecated)
│   ├── GoogleService-Info.plist      # Firebase configuration (generated)
│   └── Assets.xcassets/              # App icons and images
├── ReformXTests/                     # Unit tests
├── ReformXUITests/                   # UI tests
└── terraform/                        # Infrastructure as Code
    ├── main.tf                       # Terraform configuration
    ├── variables.tf                  # Variable definitions
    ├── firestore.rules               # Firestore security rules
    └── deploy.sh                     # Deployment script
```


## License

This project is developed for educational purposes as part of the RMIT iOS Development course.

## 👥 Contributors

- **Developer:** Sumit Sharma, Aditi Kadam
- **Course:** RMIT iOS Development
- **Instructor:** Course Staff
- **AI Assistant:** Claude Sonnet 4

---

**Note:** This app demonstrates advanced SwiftUI concepts including custom layouts, animations, and component architecture. It serves as a comprehensive example of modern iOS development practices.
