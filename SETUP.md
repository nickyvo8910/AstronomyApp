# AstronomyApp Setup Guide

## Building the App

### Prerequisites
- Xcode 26.2 or later
- iOS 26.2+ deployment target
- Swift 6

### API Key Configuration

The app uses NASA's Astronomy Picture of the Day (APOD) API. You must configure an API key to use the app:

#### Option 1: Environment Variable (Recommended)
```bash
export NASA_API_KEY="your_api_key_here"
```

#### Option 2: Build Settings
Add to your Xcode build settings:
```
NASA_API_KEY = your_api_key_here
```

#### Option 3: Info.plist
Add key `NASA_API_KEY` to Info.plist

### Getting an API Key
1. Visit [https://api.nasa.gov](https://api.nasa.gov)
2. Sign up for a free API key
3. Use the key in one of the methods above

### Building
```bash
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj -scheme AstronomyApp build
```

### Running Tests
```bash
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj -scheme AstronomyApp test
```

## Features

### Basic Features
✅ View today's APOD on app launch  
✅ Browse APOD for any date since June 16, 1995  
✅ Handle image and video media types  
✅ Offline caching of last successful request + image  
✅ Automatic fallback to cache on network failure  

### Bonus Features
✅ Dark mode support (iOS standard light/dark)  
✅ iPad support with adaptive layouts  
✅ Dynamic Type accessibility  
✅ No third-party frameworks (pure SwiftUI + Core Data)  

## Architecture

### Folder Structure
```
AstronomyApp/
├── Views/              # SwiftUI components
├── ViewModels/         # State management
├── Models/             # Data structures
├── Networking/         # API integration
├── Persistence/        # Core Data and caching
├── Utilities/          # Helpers and configuration
└── Assets/             # Images and resources
```

### Key Components

**APODViewModel** - Manages APOD data fetching and caching  
**NetworkService** - Handles NASA API communication  
**CacheManager** - Core Data-based persistence  
**APODResponse** - API response model with validation  

### Data Flow
Views → ViewModel → NetworkService/CacheManager → Persistence

## Testing

Run the test suite to verify functionality:
```bash
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj test
```

Test coverage includes:
- CacheManager Core Data operations
- ViewModel state transitions
- Network error handling
- Cache fallback behavior
