#!/bin/bash

# App Demo Setup Script
# This script automates the setup process for the App Demo Flutter project

echo "🚀 Setting up App Demo..."
echo "=========================="

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first:"
    echo "   https://flutter.dev/docs/get-started/install"
    exit 1
fi

# Check Flutter version
FLUTTER_VERSION=$(flutter --version | grep -o "Flutter [0-9]\+\.[0-9]\+\.[0-9]\+" | head -1)
echo "✅ Flutter version: $FLUTTER_VERSION"

# Clean and get dependencies
echo "📦 Installing dependencies..."
flutter clean
flutter pub get

# iOS setup
echo "🍎 Setting up iOS dependencies..."
cd ios
pod install
cd ..

echo "✅ Setup complete!"
echo ""
echo "🎯 Next steps:"
echo "1. Open iOS Simulator or connect iOS device"
echo "2. Run: flutter run"
echo "3. For release build: flutter build ios --release"
echo ""
echo "📱 App will appear as 'App Demo' on your device"
echo ""
echo "🔧 Optional: Configure Firebase for backend functionality"
echo "   - See README.md for Firebase setup instructions"
