# App Demo

A Flutter project management app with clean architecture and Firebase integration. Features include project creation, favorites management, image upload, and real-time data synchronization.

## Features

- Project management with CRUD operations
- Favorites system with star/unstar functionality
- Image picker (camera/gallery)
- Search and filter projects
- Swipe-to-delete and long-press-to-delete
- iOS-native UI design
- Firebase Cloud Firestore integration
- Comprehensive test suite

## Prerequisites

- Flutter SDK (3.24.4+)
- Xcode (15.0+) for iOS development
- iOS Device or Simulator (iOS 13.0+)

## Quick Start

1. **Clone and setup**
   ```bash
   git clone <repository-url>
   cd app-demo
   flutter pub get
   cd ios && pod install && cd ..
   ```

2. **Run the app**
   ```bash
   # Development
   flutter run
   
   # Release build
   flutter build ios --release
   flutter install --release
   ```

## Firebase Setup (Optional)

The app works without Firebase, but for full functionality:

1. Create a Firebase project
2. Add iOS app and download `GoogleService-Info.plist`
3. Place the file in `ios/Runner/`
4. Enable Cloud Firestore

## Testing

```bash
# Run all tests
flutter test

# Run specific test suites
flutter test test/unit/
flutter test test/widget/
```

## Architecture

Clean Architecture with separation of concerns:
- **Presentation Layer**: UI components and state management
- **Domain Layer**: Business logic and use cases  
- **Data Layer**: Repository pattern with Firebase/mock data sources

## License

MIT License - see [LICENSE](LICENSE) file for details.
