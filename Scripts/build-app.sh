#!/bin/bash

# Build the Swift executable
swift build --configuration release

# Create app bundle structure
APP_NAME="terminal-notifier.app"
CONTENTS="$APP_NAME/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

# Clean previous build
rm -rf "$APP_NAME"

# Create directories
mkdir -p "$MACOS"
mkdir -p "$RESOURCES"

# Copy executable
cp ./.build/release/terminal-notifier "$MACOS/"

# Copy Info.plist
cp Resources/Info.plist "$CONTENTS/"

# Copy icon if it exists
if [ -f "Terminal.icns" ]; then
    cp Terminal.icns "$RESOURCES/"
fi

# Make executable
chmod +x "$MACOS/terminal-notifier"

echo "App bundle created: $APP_NAME"
echo "Usage: ./$APP_NAME/Contents/MacOS/terminal-notifier [options]"