# AstronomyApp

A native iOS app displaying NASA's Astronomy Picture of the Day (APOD) with offline caching, built with Swift 6 and SwiftUI.

## Project Setup

First time use of this project requires running the setup script:

```bash
./scripts/process.sh
```

This script will:
- Check for swift-format installation
- Configure git hooks to enforce code formatting
- Set up the development environment

## Features

### Core Features
- **APOD Display** - View today's Astronomy Picture of the Day on app launch  
- **Date Browsing** - Browse APOD for any date since June 16, 1995  
- **Media Handling** - Seamlessly displays both images and embedded videos  
- **Offline Caching** - Last successful request and image cached automatically  
- **Smart Fallback** - Loads cached data when network fails  

### Platform Support
- **Dark Mode** - Full light and dark mode support  
- **iPad & iPhone** - Responsive layout adapts to device and orientation  
- **Dynamic Type** - Supports accessibility text sizing  
- **Accessibility** - VoiceOver-ready with comprehensive labels  

### Design
- **No external dependencies** - Pure SwiftUI, Foundation, and Core Data  
- **Concurrent architecture** - Async/await with actor-based thread safety  
- **Error handling** - Comprehensive error types with user-friendly messages  

## Prerequisites

- Xcode 16.0 or later  
- iOS 18.0+ deployment target  
- Swift 6  
- swift-format (install via `brew install swift-format`)
- NASA API key (free from [https://api.nasa.gov](https://api.nasa.gov))  

## Configuration

### NASA API Key

The app reads the API key in priority order:

1. **Environment variable**: `NASA_API_KEY`
2. **Build settings** / Info.plist: `NASA_API_KEY`
3. **Fallback**: `DEMO_KEY` (rate-limited public key for development)

#### Development Setup

```bash
export NASA_API_KEY="your_key_here"
./scripts/process.sh
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj -scheme AstronomyApp build
```

#### Xcode Build Settings

Add to Target → Build Settings:
```
NASA_API_KEY = your_api_key_here
```

## Build & Test

```bash
# Format code
./scripts/format.sh

# Lint code
./scripts/lint.sh

# Build for simulator
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj \
  -scheme AstronomyApp \
  -destination 'platform=iOS Simulator,name=iPhone 17'

# Run tests
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj \
  -scheme AstronomyApp test \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Code Quality

Swift code is automatically formatted via git pre-commit hook:

- **2-space indentation** (configured in `.swift-format`)
- **120-character line length**
- **Organized imports**
- **No trailing semicolons**
- **Proper access control**

### Formatting Workflow

1. Edit Swift files
2. `git add file.swift`
3. `git commit` - pre-commit hook automatically formats staged files
4. Push to repository

To skip hooks for a specific commit:
```bash
git commit --no-verify
```

## Architecture

### Layered Design
```
Views (SwiftUI)
    ↓
ViewModels (MVVM)
    ↓
Services (Networking, Caching)
    ↓
Models & Persistence (Core Data)
```

### Key Components

**Views** (`Views/`)
- `ContentView` - Tab-based navigation hub  
- `CurrentAPODView` - Today's APOD display  
- `BrowseAPODView` - Date picker for browsing history  
- `APODDetailView` - APOD detail with image/video  
- `ErrorView` - User-friendly error messaging  

**ViewModel** (`ViewModels/APODViewModel.swift`)
- Published properties for reactive UI updates  
- Orchestrates network and cache operations  
- Error handling and state management  
- Marked with `@MainActor` for thread-safe UI updates  

**Networking** (`Networking/NetworkService.swift`)
- Async actor for concurrent, thread-safe API calls  
- Validates API key, date format, and response status  
- Comprehensive error handling with specific APODError types  
- Configurable timeout and retry logic  

**Persistence** (`Persistence/CacheManager.swift`)
- Actor-based Core Data management  
- Background context for non-blocking writes  
- Automatic cache pruning (30-day expiration)  
- Stores both metadata and downloaded images  

**Models** (`Models/`)
- `APODResponse` - API response model with validation  
- `APODError` - Domain-specific error types  
- `APODItem` - Core Data entity for caching  

**Utilities** (`Utilities/`)
- `AppConfig` - Centralized configuration  
- `DateValidator` - YYYY-MM-DD format and range validation  
- `Constants` - App-wide constants  

### Thread Safety
- **NetworkService & CacheManager** are `actor` types for automatic isolation  
- **ViewModel** uses `@MainActor` to ensure UI updates on main thread  
- **URLSession** operations use async/await with proper context management  

### Data Flow
1. User requests APOD for a date  
2. ViewModel validates date and calls NetworkService  
3. NetworkService fetches from NASA API  
4. Response validated and cached via CacheManager  
5. Image downloaded and cached separately  
6. ViewModel updates @Published properties  
7. Views reflect changes reactively  

On network failure:
1. Error caught in ViewModel  
2. CacheManager checks for cached data  
3. If found, loads from cache and displays  
4. If not found, shows error with retry option  

## Configuration

All configuration is centralized in `Utilities/AppConfig.swift`:

```swift
struct AppConfig {
    static let nasaAPIKey: String = /* from env or Info.plist */
    static let nasaBaseURL = "https://api.nasa.gov/planetary/apod"
    static let cacheExpirationDays = 30
    static let networkTimeoutInterval: TimeInterval = 30.0
    static let maxRetries = 3
}
```

## Error Handling

Custom `APODError` type handles:
- **apiKeyInvalid** - Missing or invalid API key  
- **invalidDate** - Invalid date format or out of range  
- **rateLimited** - NASA API rate limit reached  
- **networkError** - Network connectivity issues  
- **decodingError** - JSON parsing failures  
- **missingRequiredField** - Validation failures  

All errors include user-friendly `errorDescription` and `recoverySuggestion`.

## Testing

Unit tests cover core logic:

```bash
xcodebuild -project AstronomyApp/AstronomyApp.xcodeproj \
  -scheme AstronomyApp test \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

### Test Coverage
- `APODResponseTests` - URL resolution, media type detection, validation  
- `DateValidatorTests` - Date format and range validation  
- `APODErrorTests` - Error messages and recovery suggestions  

Tests use Swift 6's `@Test` macro framework.

## Performance Considerations

- **Image Caching** - Only images cached; videos streamed via URL  
- **Memory Management** - 100 MB in-memory cache limit  
- **Background Operations** - Core Data writes on background context  
- **Network Timeout** - 30-second default timeout for API calls  

## Accessibility

- **VoiceOver** - All interactive elements have accessibility labels  
- **Dynamic Type** - Text scales with system font size settings  
- **Color Contrast** - Follows WCAG AA standards  
- **Keyboard Navigation** - Full keyboard support for navigation  

## Security

- **API Key** - Externalized via environment variable (not hardcoded)  
- **HTTPS Only** - All network calls use HTTPS  
- **Data Protection** - Core Data uses device encryption  
- **No Sensitive Logging** - No API keys logged in production  

## Deployment

### Minimum Requirements
- iOS 18.0+  
- Swift 6  
- 100 MB free storage (cache)  

### App Store Considerations
- No third-party frameworks (no pods required)  
- No private APIs  
- Compliant with App Store guidelines  
- Accessibility compliance in place  

## Development

### Project Structure
```
AstronomyApp/
├── AstronomyApp/              # Source code
│   ├── Views/                 # SwiftUI views
│   ├── ViewModels/            # MVVM view models
│   ├── Models/                # Data models & errors
│   ├── Networking/            # API client
│   ├── Persistence/           # Core Data
│   ├── Utilities/             # Helpers
│   └── AstronomyAppApp.swift  # App entry point
├── AstronomyAppTests/         # Unit tests
├── AstronomyAppUITests/       # UI tests
├── scripts/                   # Build and formatting scripts
├── hooks/                     # Git hooks
└── AstronomyApp.xcodeproj     # Xcode project
```

### Code Style

Code follows swift-format configuration defined in `.swift-format`:
- 2-space indentation
- 120-character line length
- Organized imports
- MARK: comments for logical grouping
- Comprehensive documentation

Use the formatting scripts to maintain consistency:
```bash
./scripts/format.sh              # Format all files
./scripts/format.sh file.swift   # Format specific file
./scripts/lint.sh                # Check formatting
```

## Resources

- **NASA APOD API** - [https://github.com/nasa/apod-api](https://github.com/nasa/apod-api)  
- **Swift Concurrency** - [https://developer.apple.com/swift/concurrency](https://developer.apple.com/swift/concurrency)  
- **SwiftUI** - [https://developer.apple.com/SwiftUI](https://developer.apple.com/SwiftUI)  
- **Core Data** - [https://developer.apple.com/core-data](https://developer.apple.com/core-data)
- **swift-format** - [https://github.com/apple/swift-format](https://github.com/apple/swift-format)
