# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Recipe Ranger is an iOS SwiftUI application targeting iOS 26.0+ built with Xcode 26.0. The app provides recipe management functionality with AI integration, organized around a tab-based interface with authentication flow.

## Build & Development Commands

### Building the Project
```bash
# Build for simulator (from project root)
xcodebuild -project Recipe-Ranger.xcodeproj -scheme Recipe-Ranger -destination 'platform=iOS Simulator,name=iPhone 16 Pro' build

# Build for device
xcodebuild -project Recipe-Ranger.xcodeproj -scheme Recipe-Ranger -destination 'generic/platform=iOS' build
```

### Running Tests
```bash
# Run unit tests
xcodebuild test -project Recipe-Ranger.xcodeproj -scheme Recipe-Ranger -destination 'platform=iOS Simulator,name=iPhone 16 Pro'

# Run UI tests specifically
xcodebuild test -project Recipe-Ranger.xcodeproj -scheme Recipe-Ranger -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:Recipe-RangerUITests
```

### Code Quality
The project uses Xcode's built-in static analysis. Run analysis via:
```bash
xcodebuild analyze -project Recipe-Ranger.xcodeproj -scheme Recipe-Ranger
```

## Architecture

### Core App Structure
- **Recipe_RangerApp.swift**: Main app entry point with authentication state management
- **MainView.swift**: Primary tab container with home screen navigation
- **SignInView.swift**: Authentication interface supporting Google, Apple, and local sign-in
- **Persistence.swift**: Core Data stack configuration with CloudKit integration

### View Hierarchy
```
Recipe_RangerApp (root)
├── SignInView (unauthenticated state)
└── MainView (authenticated state)
    ├── Home Tab (index 0) - Navigation grid to other sections
    ├── RecipesView (index 1) - Recipe browsing with segmented control
    ├── AIView (index 2) - AI recipe assistance
    ├── ShoppingView (index 3) - Shopping list management
    └── PersonalView (index 4) - User preferences and settings
```

### Data Management
- **Core Data Model**: `Recipe_Ranger.xcdatamodeld`
  - `Item` entity: Basic timestamped items (legacy/placeholder)
  - `ShoppingItem` entity: Shopping list items with completion tracking
- **CloudKit Integration**: Enabled via `NSPersistentCloudKitContainer`
- **Context Injection**: Managed object context passed through SwiftUI environment

### UI Patterns
- **Segmented Navigation**: RecipesView and PersonalView use segmented pickers with TabView for content switching
- **Background Images**: Consistent use of "LandingBackground" asset across views
- **Dynamic Theming**: Color scheme adaptation for light/dark modes
- **Custom Tab Bar**: Transparent appearance configuration in MainView

## Key Implementation Details

### SwiftUI Version Compatibility
- Targets iOS 26.0+ with SwiftUI lifecycle
- Uses `@main` app structure with WindowGroup
- Implements SwiftUI previews for development

### State Management
- Authentication state managed in root app via `@State private var isSignedIn`
- Tab selection coordinated between MainView home buttons and RecipesView navigation
- Segmented control state isolated per view with proper binding patterns

### Core Data Integration
- CloudKit sync enabled in data model
- Automatic merge from parent context enabled
- Preview context with sample data for SwiftUI previews

## Development Guidelines

### File Organization
- Views organized in `Views/` directory with `General-Tabs/` subfolder for tab content
- Assets managed through `Assets.xcassets` with organized folders
- Core Data model versioned in `.xcdatamodeld` bundle

### Code Conventions
- SwiftUI view structs with clear separation of concerns
- Environment value injection for Core Data context
- Proper preview provider implementations for all views
- UIKit integration for advanced tab bar and segmented control styling

### Testing Structure
- Unit tests in `Recipe-RangerTests/` target
- UI tests in `Recipe-RangerUITests/` target with launch test coverage
- Preview contexts available for SwiftUI development