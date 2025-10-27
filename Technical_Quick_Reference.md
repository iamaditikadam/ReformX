# 🚀 ReformX Technical Quick Reference Card

## 🧮 **BMR/TDEE Calculation (Memorize This!)**

### **Mifflin-St Jeor Equation**:
```swift
// Male: BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) + 5
// Female: BMR = 10 × weight(kg) + 6.25 × height(cm) - 5 × age(years) - 161

private static func calculateBMR(weight: Double, height: Double, age: Int, isMale: Bool) -> Double {
    let baseBMR = 10 * weight + 6.25 * height - 5 * Double(age)
    return isMale ? baseBMR + 5 : baseBMR - 161
}
```

### **Activity Multipliers**:
- **Sedentary**: 1.2 (little to no exercise)
- **Light**: 1.375 (light exercise 1-3 days/week)
- **Moderate**: 1.55 (moderate exercise 3-5 days/week)
- **Active**: 1.725 (hard exercise 6-7 days/week)
- **Athlete**: 1.9 (very hard exercise, physical job)

### **Goal Adjustments**:
- **Lose Weight**: TDEE × 0.8 (20% deficit)
- **Maintain Weight**: TDEE × 1.0 (maintenance)
- **Gain Weight**: TDEE × 1.15 (15% surplus)

---

## 🏗️ **Architecture Summary**

### **Pattern**: MVVM + Service Layer
### **Key Components**:
- **AuthenticationManager**: Firebase Auth + profile management
- **CalorieCalculator**: BMR/TDEE calculations
- **DailyTrackingManager**: Real-time calorie tracking
- **MealPlanService**: AWS Bedrock integration
- **WorkoutService**: Exercise generation
- **USDAFoodService**: Nutritional data integration

---

## ☁️ **AWS Bedrock Integration**

### **Model**: `anthropic.claude-3-haiku-20240307-v1:0`
### **Features**:
- **Token Limit**: 4000 tokens
- **Response Time**: Sub-3 seconds
- **Fallback**: Intelligent fallback to curated meal plans
- **Integration**: USDA food database (26,000+ foods)

### **Prompt Engineering**:
- Professional nutritionist persona
- Structured JSON response format
- Real food data from USDA
- Dietary restrictions handling

---

## 🔥 **Firebase Architecture**

### **Data Structure**:
```
users/{uid}
├── goalCalories: Int (PRIMARY GOAL)
├── email, displayName, dob, gender
├── heightCm, weightKg, activityLevel, goal
└── dietaryRequirements: [String]

users/{uid}/days/{YYYY-MM-DD}
├── goalCalories: Int (COPY OF USER'S GOAL)
├── totalCaloriesEaten: Int
└── timestamps
```

### **Why Denormalized**:
- **Performance**: No joins needed for daily queries
- **Offline Support**: Daily data can be cached locally
- **Real-time Updates**: Goal changes immediately reflect

---

## 🧪 **Testing Strategy (12 Tests)**

### **Test Coverage**:
1. **Authentication Flow**: User registration, login, session management
2. **Meal Plan Generation**: Data integrity, macro validation
3. **Workout System**: Exercise management, completion tracking
4. **Local Storage**: Data persistence, UserDefaults
5. **Daily Tracking**: Calorie calculations, progress monitoring
6. **Input Validation**: Email regex, password strength, numeric bounds
7. **BMR/TDEE Calculations**: Scientific formula validation
8. **Performance**: Memory usage, processing speed
9. **Integration**: Cross-component communication
10. **UI State**: Navigation, state management
11. **API Communication**: JSON serialization, error handling
12. **Mathematical Operations**: Edge cases, boundary conditions

### **Success Rate**: 100% (12/12 tests passing)
### **Execution Time**: ~2 seconds per test suite

---

## 🔒 **Security Implementation**

### **API Key Protection**:
- **Environment Variables**: `.env` files excluded from version control
- **Template System**: `.env.example` for secure setup
- **Validation**: Built-in checks for required variables

### **Data Privacy**:
- **Firebase Security Rules**: User data access controls
- **Input Validation**: Sanitization and bounds checking
- **Error Handling**: No sensitive data in error messages

---

## 📊 **Key Metrics to Remember**

- **26,000+ Foods**: USDA database integration
- **Sub-3 Seconds**: AI response time
- **100% Test Coverage**: 12 comprehensive tests
- **Real-time Sync**: Firebase offline-first
- **Enterprise AI**: AWS Bedrock with Claude 3
- **Scientific Accuracy**: Mifflin-St Jeor equation

---

## 🎯 **Interview Talking Points**

### **Problem You Solved**:
"Built a comprehensive iOS fitness app that solves personalized health goal management with real-time data synchronization, scientific calorie calculations, and AI-powered meal/workout generation."

### **Why It Was Challenging**:
1. **Scientific Accuracy**: Implementing validated BMR/TDEE calculations
2. **Real-time Sync**: Firebase integration with offline-first architecture
3. **Multi-service Architecture**: iOS + AWS + Firebase + USDA integration
4. **Data Consistency**: Managing user profile updates and daily tracking
5. **Security**: Protecting API keys and sensitive health data

### **Your Competitive Advantages**:
1. **Full-Stack Understanding**: iOS + AWS + Firebase integration
2. **Scientific Approach**: Evidence-based BMR/TDEE calculations
3. **Production-Ready**: Comprehensive testing, monitoring, deployment
4. **Security-First**: Proper API key management and data protection
5. **Scalable Architecture**: Microservices and infrastructure as code
6. **Real-World Impact**: Solves actual health and fitness challenges

---

## 💬 **Behavioral Question Framework**

### **Context-Action-Result (CAR)**:
- **Context**: Set the scene, explain the situation
- **Action**: Describe what you did, your specific actions
- **Result**: Share the outcome, what you achieved

### **Example**:
**Context**: "In ReformX, I needed to implement real-time calorie tracking that would sync across devices while maintaining data consistency."

**Action**: "I designed a denormalized data architecture where user goal calories are copied to daily tracking documents. I implemented Firebase offline-first capabilities with conflict resolution, and created a comprehensive testing strategy covering 12 different scenarios."

**Result**: "The solution achieved 100% test coverage, sub-second sync times, and zero data loss during network interruptions. Users can seamlessly switch between devices and see their progress updated in real-time."

---

## 🚀 **Questions to Ask REA Group**

### **Technical**:
1. "How does REA ensure reliability and uptime across its services on AWS and GCP?"
2. "What tools or observability stacks do your Systems Engineers rely on most?"
3. "Do interns get to contribute to production systems, or do we shadow engineers?"

### **Cultural**:
4. "How do you encourage experimentation and innovation inside a large, mature company?"
5. "What's the most exciting technical challenge the team is working on right now?"
6. "What learning and development opportunities are available for interns?"

---

**Remember**: You've built something genuinely impressive that demonstrates systems thinking, technical depth, and production readiness. The combination of scientific accuracy, modern architecture, and comprehensive testing shows you understand both the technical and business aspects of software development! 🎯

