@echo off
REM Quick script to run the Flutter app locally on Windows

echo 🚀 Finance Copilot - Quick Start
echo.

REM Check if Flutter is installed
where flutter >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ Flutter is not installed or not in PATH
    echo Please install Flutter from https://flutter.dev
    pause
    exit /b 1
)

echo ✅ Flutter found
flutter --version | findstr /C:"Flutter"
echo.

REM Check if we're in the right directory
if not exist "pubspec.yaml" (
    echo ❌ pubspec.yaml not found. Are you in the mobile directory?
    pause
    exit /b 1
)

echo 📦 Installing dependencies...
flutter pub get

echo.
echo 🔨 Generating code...
flutter pub run build_runner build --delete-conflicting-outputs

echo.
echo 📱 Checking for devices...
flutter devices

echo.
echo 🎯 Starting app...
echo Press 'r' to hot reload, 'R' to hot restart, 'q' to quit
echo.

flutter run

pause

