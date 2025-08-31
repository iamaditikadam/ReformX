# ReformX - iOS Fitness & Nutrition Tracking App

A SwiftUI-based iOS application that helps users track their fitness journey, log calories, and manage workout routines with a beautiful, animated interface.

## 🏗️ App Architecture

### Core Structure
- **ReformXApp.swift** - Main app entry point, launches UserDetailsView
- **UserDetailsView.swift** - Initial setup screen for user information
- **HomeView.swift** - Main dashboard with nutrition tracking and workout overview
- **WorkoutView.swift** - Detailed workout routine display
- **LogCaloriesView.swift** - Food logging interface
- **MealsView.swift** - Meal browsing and management
- **ProfileView.swift** - User profile placeholder

### Navigation Flow
```
UserDetailsView (Setup) → HomeView (Dashboard) → Feature Pages
                                    ↓
                            [Workout, Log Calories, Meals, Profile]
```

## 🎨 UI Components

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

## 🚀 Features

### 1. User Setup (UserDetailsView)
- Age, height, weight input with validation
- Unit toggles (cm/ft-in, lbs/kg)
- Gender, workout frequency, and goal selection
- Staggered form field animations

### 2. Home Dashboard (HomeView)
- Nutrition progress ring with dynamic colors
- Macro breakdown (carbs, protein, fats)
- Daily workout overview
- Custom bottom navigation with animations

### 3. Workout Management (WorkoutView)
- Exercise list with descriptions
- Animated exercise items
- Smooth navigation back to home

### 4. Calorie Logging (LogCaloriesView)
- Food search functionality
- Serving size adjustment
- Calorie calculation
- Smooth sheet presentation

### 5. Meal Management (MealsView)
- Meal browsing with search
- Nutritional information display
- Custom meal addition
- Detailed meal views

## 🔧 Technical Implementation

### State Management
- `@State` for local view state
- `@Binding` for parent-child communication
- `@Environment(\.dismiss)` for view dismissal

### Animations
- **Spring animations** with custom damping and response
- **Staggered animations** for form fields
- **Custom transitions** between views
- **Interactive animations** for button states

### Custom Layouts
- Custom bottom navigation (replaces TabView)
- Custom shape modifications
- Custom animation timing
- Custom component hierarchies

### Data Structures
```swift
struct ExerciseItem: Identifiable {
    let id = UUID()
    let title: String
    let systemImage: String
    let detail: String
}

struct Meal: Identifiable {
    let id = UUID()
    let name: String
    let calories: Int
    let carbs: Int
    let protein: Int
    let fats: Int
    let cookTimeMinutes: Int
    let description: String
    let steps: [String]
}
```

## 📱 Screenshots & Features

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

## 🛠️ Development Requirements Met

### ✅ SwiftUI Layouts
- All views use proper SwiftUI layouts
- Custom components built with SwiftUI
- Responsive design with proper constraints

### ✅ Custom Layouts
- Custom bottom navigation bar
- Custom shape components
- Custom animation systems
- Custom component architecture

### ✅ Data Structures
- In-memory data management
- Struct-based data models
- No external databases or iCloud

### ✅ Connected Screens
- UserDetailsView (Setup)
- HomeView (Dashboard)
- WorkoutView (Exercises)
- LogCaloriesView (Food Logging)
- MealsView (Meal Management)
- ProfileView (User Profile)

### ✅ Code Quality
- Efficient SwiftUI implementation
- Modular component design
- Comprehensive commenting
- Clean architecture patterns

## 🤖 AI Development Prompts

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

## 🚀 Getting Started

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
│   ├── ReformXApp.swift          # App entry point
│   ├── UserDetailsView.swift     # User setup screen
│   ├── HomeView.swift            # Main dashboard
│   ├── WorkoutView.swift         # Workout display
│   ├── LogCaloriesView.swift     # Food logging
│   ├── MealsView.swift           # Meal management
│   ├── ProfileView.swift         # User profile
│   └── Assets.xcassets/          # App icons and images
├── ReformXTests/                 # Unit tests
└── ReformXUITests/               # UI tests
```

## 🎯 Future Enhancements

### Planned Features
- Core Data integration for persistent storage
- User authentication and profiles
- Social features and sharing
- Advanced workout tracking
- Nutrition analytics and insights

### Technical Improvements
- MVVM architecture implementation
- Unit test coverage
- UI test automation
- Performance optimization
- Accessibility improvements

## 📄 License

This project is developed for educational purposes as part of the RMIT iOS Development course.

## 👥 Contributors

- **Developer:** Sumit Sharma
- **Course:** RMIT iOS Development
- **Instructor:** Course Staff
- **AI Assistant:** Claude Sonnet 4

## 📞 Support

For questions or issues related to this project, please contact the development team or refer to the course materials.

---

**Note:** This app demonstrates advanced SwiftUI concepts including custom layouts, animations, and component architecture. It serves as a comprehensive example of modern iOS development practices.
