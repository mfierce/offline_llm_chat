#!/bin/bash
# Build APK on Debian/Linux

echo "=========================================="
echo "  OFFLINE LLM CHAT - APK BUILD SCRIPT"
echo "=========================================="
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found!"
    echo ""
    echo "Install Flutter first:"
    echo "1. sudo apt update"
    echo "2. sudo apt install -y curl git unzip xz-utils zip libglu1-mesa clang cmake ninja-build pkg-config libgtk-3-dev"
    echo "3. git clone https://github.com/flutter/flutter.git -b stable ~/flutter"
    echo "4. export PATH=\"\$PATH:\$HOME/flutter/bin\""
    echo "5. flutter doctor"
    echo ""
    exit 1
fi

echo "✓ Flutter found: $(flutter --version | head -n 1)"
echo ""

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Build APK
echo "🔨 Building APK (this may take 5-10 minutes)..."
flutter build apk --release

# Check if build succeeded
if [ -f "build/app/outputs/flutter-apk/app-release.apk" ]; then
    echo ""
    echo "=========================================="
    echo "  ✅ BUILD SUCCESSFUL!"
    echo "=========================================="
    echo ""
    echo "APK Location:"
    echo "  build/app/outputs/flutter-apk/app-release.apk"
    echo ""
    echo "APK Size:"
    ls -lh build/app/outputs/flutter-apk/app-release.apk | awk '{print "  " $5}'
    echo ""
    echo "To copy to Windows:"
    echo "  cp build/app/outputs/flutter-apk/app-release.apk /mnt/d/"
    echo ""
else
    echo ""
    echo "❌ Build failed! Check errors above."
    exit 1
fi
