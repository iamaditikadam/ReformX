# Widget Extension Setup Instructions

## Manual Setup Required in Xcode

Since the widget extension needs to be added through Xcode's interface, please follow these steps:

### 1. Add Widget Extension Target

1. Open `ReformX.xcodeproj` in Xcode
2. Select the project in the navigator
3. Click the "+" button at the bottom of the targets list
4. Choose "Widget Extension" from the template list
5. Configure the extension:
   - **Product Name**: `ReformXWidget`
   - **Bundle Identifier**: `com.test.ReformX.ReformXWidget`
   - **Language**: Swift
   - **Use Core Data**: No
   - **Include Configuration Intent**: No

### 2. Add Files to Widget Target

1. Delete the auto-generated `ReformXWidget.swift` file
2. Add the custom `ReformXWidget/ReformXWidget.swift` file we created
3. Add the `Info.plist` file
4. Add the `ReformXWidget.entitlements` file

### 3. Configure App Groups

1. Select the main app target (`ReformX`)
2. Go to "Signing & Capabilities"
3. Click "+ Capability" and add "App Groups"
4. Add group: `group.com.test.ReformX`

1. Select the widget target (`ReformXWidget`)
2. Go to "Signing & Capabilities"
3. Click "+ Capability" and add "App Groups"
4. Add group: `group.com.test.ReformX`

### 4. Add WidgetKit Framework

1. Select the widget target
2. Go to "Build Phases" → "Link Binary With Libraries"
3. Add `WidgetKit.framework`
4. Add `SwiftUI.framework`

### 5. Update Main App Entitlements

1. Select the main app target
2. Go to "Signing & Capabilities"
3. Add the `ReformX.entitlements` file we created

## Widget Features

The widget displays:
- **Nutrition Ring**: Visual representation of calorie progress
- **Calorie Count**: Current calories consumed vs goal
- **Macro Breakdown**: Carbohydrates, Protein, and Fats indicators
- **Real-time Updates**: Updates every hour with latest data

## Data Sharing

The widget receives data from the main app through:
- **App Groups**: Shared UserDefaults container
- **Timeline Updates**: Automatic refresh every hour
- **Manual Updates**: Triggered when user logs calories

## Testing

1. Build and run the main app
2. Log some calories to generate data
3. Add the widget to your home screen
4. The nutrition ring should display your current progress

## Files Created

- `ReformXWidget/ReformXWidget.swift` - Main widget implementation
- `ReformXWidget/Info.plist` - Widget configuration
- `ReformXWidget/ReformXWidget.entitlements` - Widget entitlements
- `ReformX/ReformX.entitlements` - Main app entitlements
- Updated `LocalStorageManager.swift` - Added widget data sharing
