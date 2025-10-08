# ReformX - iOS Fitness & Nutrition Tracking App

A SwiftUI-based iOS application that helps users track their fitness journey, log calories, and manage workout routines with a beautiful, animated interface. Features dynamic calorie goal calculation using BMR (Basal Metabolic Rate) and TDEE (Total Daily Energy Expenditure) algorithms.

## App Architecture

### Core Structure
- **ReformXApp.swift** - Main app entry point with Firebase integration and authentication flow
- **AuthenticationManager.swift** - Handles user authentication, data persistence, and dynamic calorie goal calculation
- **CalorieCalculator.swift** - Implements BMR/TDEE calculation algorithms with goal adjustments
- **DailyTrackingManager.swift** - Manages daily calorie tracking and progress monitoring
- **OnboardingStage1View.swift** - Personal details collection (name, DOB, gender)
- **OnboardingStage2View.swift** - Physical data and preferences (height, weight, activity, goals)
- **HomeView.swift** - Main dashboard with real-time nutrition tracking and progress visualization
- **WorkoutView.swift** - Detailed workout routine display
- **LogCaloriesView.swift** - Food logging interface
- **MealsView.swift** - Meal browsing and management
- **ProfileView.swift** - User profile management

### Navigation Flow
```
LandingView → LoginView → OnboardingStage1View → OnboardingStage2View → HomeView
                                                                         ↓
                                                          [Workout, Log Calories, Meals, Profile]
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
- **ExerciseRow** - Individual exercise display component
- **ExerciseListCard** - Container for workout exercises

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

### 4. Workout Management (WorkoutView)
- **Exercise Library**: Comprehensive workout routines
- **Animated Exercise Items**: Smooth animations for exercise displays
- **Detailed Exercise Info**: Sets, reps, and exercise descriptions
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

## Screenshots & Features

### Setup Flow
- One-time user information collection
- Form validation with realistic limits
- Smooth animations and transitions

### Dashboard
- Nutrition progress visualization
- Workout overview with navigation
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
- WorkoutView (Exercises)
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
"all this in one container when someone taps on that we will go to workout page"
"move the meals button inplace of dumbell and add a profile in place of meals"
```

### Animations & Transitions
```
"Okay lets add some transitions and tab bar animations"
"add smooth transitions to the navigation between views and enhance the workout page with animations"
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

### Installation
1. Clone the repository
2. Open `ReformX.xcodeproj` in Xcode
3. Select your target device or simulator
4. Build and run the project

### Project Structure
```
ReformX/
├── ReformX/
│   ├── ReformXApp.swift              # App entry point with Firebase integration
│   ├── AuthenticationManager.swift   # User authentication and data management
│   ├── CalorieCalculator.swift       # BMR/TDEE calculation algorithms
│   ├── DailyTrackingManager.swift    # Daily calorie tracking system
│   ├── LandingView.swift             # Welcome screen
│   ├── LoginView.swift               # Authentication interface
│   ├── OnboardingStage1View.swift    # Personal details collection
│   ├── OnboardingStage2View.swift    # Physical data and preferences
│   ├── HomeView.swift                # Main dashboard with progress tracking
│   ├── WorkoutView.swift             # Workout routines and exercises
│   ├── LogCaloriesView.swift         # Food logging interface
│   ├── MealsView.swift               # Meal browsing and management
│   ├── ProfileView.swift             # User profile management
│   ├── UserDetailsView.swift         # Legacy user setup (deprecated)
│   ├── GoogleService-Info.plist      # Firebase configuration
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
