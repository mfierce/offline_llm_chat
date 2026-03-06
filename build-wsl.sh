#!/bin/bash
# Build APK using WSL (Windows Subsystem for Linux)

echo "Building APK in WSL..."
flutter clean
flutter pub get
flutter build apk --release

echo ""
echo "✓ Build complete!"
echo "APK location: build/app/outputs/flutter-apk/app-release.apk"
