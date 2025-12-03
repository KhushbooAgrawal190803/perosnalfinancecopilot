#!/bin/bash

# Quick script to run the Flutter app locally

echo "🚀 Finance Copilot - Quick Start"
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed or not in PATH"
    echo "Please install Flutter from https://flutter.dev"
    exit 1
fi

echo "✅ Flutter found: $(flutter --version | head -n 1)"
echo ""

# Check if we're in the right directory
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ pubspec.yaml not found. Are you in the mobile directory?"
    exit 1
fi

echo "📦 Installing dependencies..."
flutter pub get

echo ""
echo "🔨 Generating code..."
flutter pub run build_runner build --delete-conflicting-outputs

echo ""
echo "📱 Checking for devices..."
flutter devices

echo ""
echo "🎯 Starting app..."
echo "Press 'r' to hot reload, 'R' to hot restart, 'q' to quit"
echo ""

flutter run

