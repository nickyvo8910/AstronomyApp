# AstronomyApp Setup Guide

## Prerequisites

- Xcode 16.0 or later
- iOS 18.0+ deployment target
- Swift 6
- NASA API key ([get one here](https://api.nasa.gov))

## API Key Configuration

The app reads the NASA API key in the following priority order:

1. **Environment variable** (recommended): `NASA_API_KEY`
2. **Build settings** / Info.plist: `NASA_API_KEY`
3. **Fallback**: `DEMO_KEY` (rate-limited public key)

### Development Setup

```bash
# Set environment variable
export NASA_API_KEY="your_key_here"

# Or set it directly in current shell for a single build
NASA_API_KEY="your_key_here" xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj -scheme AstronomyApp build
```

### Xcode Build Settings

Alternatively, add to your Xcode build settings:
```
NASA_API_KEY = your_api_key_here
```

## Building

```bash
# Build for simulator
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj -scheme AstronomyApp -destination 'platform=iOS Simulator,name=iPhone 15'

# Build for device
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj -scheme AstronomyApp -destination generic/platform=iOS
```

## Running Tests

```bash
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj -scheme AstronomyApp test -destination 'platform=iOS Simulator,name=iPhone 15'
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
