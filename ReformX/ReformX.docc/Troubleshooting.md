# Troubleshooting Guide

Common issues and solutions for the ReformX app.

## Setup and Configuration Issues

### Firebase Configuration Problems

**Issue**: App crashes on launch with Firebase errors
**Symptoms**: 
- App terminates immediately after launch
- Console shows "Firebase not configured" errors
- Authentication fails

**Solutions**:
1. Verify `GoogleService-Info.plist` is present in the project
2. Ensure the file is added to the app target
3. Check that Firebase is properly initialized in `ReformXApp.swift`
4. Verify your Firebase project settings match the configuration file

**Code Check**:
```swift
// In ReformXApp.swift, ensure this is present:
FirebaseApp.configure()
```

### Environment Variable Issues

**Issue**: API calls fail with authentication errors
**Symptoms**:
- 403 "Missing Authentication Token" errors
- USDA API calls return unauthorized
- AWS Lambda functions return errors

**Solutions**:
1. Verify `.env` file exists and contains all required variables
2. Check that API keys are correctly formatted
3. Ensure `.env` file is not committed to version control
4. Run the Firebase configuration script:
   ```bash
   ./scripts/generate-firebase-config.sh
   ```

**Required Environment Variables**:
```bash
USDA_API_KEY=your_usda_api_key_here
FIREBASE_API_KEY=your_firebase_api_key_here
FIREBASE_PROJECT_ID=your_firebase_project_id_here
AWS_API_BASE_URL=your_aws_api_gateway_url_here
```

### Build Configuration Issues

**Issue**: App fails to build with configuration errors
**Symptoms**:
- Xcode build errors related to missing files
- "Cannot find module" errors
- Configuration validation failures

**Solutions**:
1. Clean build folder (Product → Clean Build Folder)
2. Delete derived data
3. Restart Xcode
4. Verify all required files are present:
   - `GoogleService-Info.plist`
   - `.env` file
   - All Swift source files

## Runtime Issues

### Authentication Problems

**Issue**: Users cannot sign in or create accounts
**Symptoms**:
- Login button doesn't respond
- "Invalid credentials" errors
- Account creation fails

**Solutions**:
1. Check Firebase Authentication is enabled in Firebase Console
2. Verify email/password authentication is configured
3. Check network connectivity
4. Ensure Firebase rules allow user creation

**Debug Steps**:
```swift
// Add debug logging to AuthenticationManager
print("🔥 Firebase Auth Status: \(Auth.auth().currentUser?.uid ?? "No user")")
```

### Meal Plan Generation Issues

**Issue**: Meal plans fail to generate
**Symptoms**:
- "Failed to generate meal plan" errors
- Empty meal plan results
- API timeout errors

**Solutions**:
1. Verify AWS Lambda function is deployed and accessible
2. Check API Gateway configuration
3. Ensure user profile is complete (all required fields filled)
4. Verify network connectivity to AWS services

**Debug Information**:
```swift
// Check user profile completeness
if let user = authManager.currentUser {
    print("User profile complete: \(user.onboardingCompleted ?? false)")
    print("Goal calories: \(user.goalCalories ?? 0)")
}
```

### Workout Generation Issues

**Issue**: Workout plans fail to generate
**Symptoms**:
- "Generate Workout" button doesn't respond
- Empty workout results
- API errors

**Solutions**:
1. Verify workout generator Lambda function is deployed
2. Check API Gateway endpoint configuration
3. Ensure valid workout type is selected ("Push", "Pull", "Legs")
4. Test API endpoint directly:
   ```bash
   curl -X POST https://your-api-gateway-url.amazonaws.com/prod/workout-generator \
        -H "Content-Type: application/json" \
        -d '{"workoutType": "Push"}'
   ```

### Data Persistence Issues

**Issue**: User data is not saved or restored
**Symptoms**:
- App data resets on restart
- Workout progress is lost
- Meal plans disappear

**Solutions**:
1. Check UserDefaults permissions
2. Verify LocalStorageManager is working correctly
3. Ensure data is being saved after user actions
4. Check Firebase sync status

**Debug Code**:
```swift
// Test local storage
let storageManager = LocalStorageManager.shared
print("Current meal plan: \(storageManager.getCurrentMealPlan() != nil)")
print("Current workout plan: \(storageManager.getCurrentWorkoutPlan() != nil)")
```

## Performance Issues

### Slow App Launch

**Issue**: App takes too long to start
**Symptoms**:
- Long loading times
- Blank screen for several seconds
- Delayed UI rendering

**Solutions**:
1. Optimize Firebase initialization
2. Reduce initial data loading
3. Implement lazy loading for heavy components
4. Profile app launch time in Xcode Instruments

### Memory Issues

**Issue**: App crashes due to memory pressure
**Symptoms**:
- App terminates unexpectedly
- Memory warnings in console
- Slow performance over time

**Solutions**:
1. Implement proper memory management
2. Use weak references where appropriate
3. Clear unused data from memory
4. Profile memory usage in Xcode Instruments

### Network Timeout Issues

**Issue**: API calls timeout or fail
**Symptoms**:
- "Request timeout" errors
- Slow API responses
- Network connection errors

**Solutions**:
1. Implement proper timeout handling
2. Add retry logic for failed requests
3. Provide offline functionality
4. Optimize API request payloads

## UI/UX Issues

### Layout Problems

**Issue**: UI elements are misaligned or overlapping
**Symptoms**:
- Text cut off or overlapping
- Buttons not properly positioned
- Inconsistent spacing

**Solutions**:
1. Check SwiftUI layout constraints
2. Verify device compatibility
3. Test on different screen sizes
4. Review accessibility settings

### Navigation Issues

**Issue**: Navigation doesn't work correctly
**Symptoms**:
- Back button doesn't work
- Sheet presentations fail
- Tab navigation issues

**Solutions**:
1. Check navigation state management
2. Verify sheet presentation logic
3. Ensure proper view hierarchy
4. Test navigation flows thoroughly

## Testing Issues

### Test Failures

**Issue**: Unit tests or UI tests fail
**Symptoms**:
- Test suite fails to run
- Individual test failures
- Mock data issues

**Solutions**:
1. Verify test target configuration
2. Check mock data setup
3. Ensure test environment is properly configured
4. Review test assertions

### Simulator Issues

**Issue**: App doesn't work correctly in simulator
**Symptoms**:
- Different behavior than on device
- Simulator-specific crashes
- Performance differences

**Solutions**:
1. Test on actual devices
2. Update simulator software
3. Reset simulator content
4. Check simulator-specific limitations

## Getting Help

### Debug Information to Collect

When reporting issues, include:

1. **Device Information**:
   - iOS version
   - Device model
   - App version

2. **Error Messages**:
   - Complete error logs
   - Console output
   - Stack traces

3. **Steps to Reproduce**:
   - Detailed reproduction steps
   - Expected vs actual behavior
   - Frequency of occurrence

4. **Configuration**:
   - Environment setup
   - API key configuration (without exposing keys)
   - Firebase project settings

### Contact Information

For additional support:
- Review the API documentation
- Check the troubleshooting section
- Contact the development team
- Submit issues through the project repository

### Common Solutions Checklist

Before reporting an issue, try these common solutions:

- [ ] Restart the app
- [ ] Check network connectivity
- [ ] Verify API key configuration
- [ ] Clean and rebuild the project
- [ ] Reset simulator content
- [ ] Check Firebase configuration
- [ ] Verify environment variables
- [ ] Test on different devices
- [ ] Review console logs for errors
