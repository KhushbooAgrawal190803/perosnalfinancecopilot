# Finance Copilot - Startup Guide

## Overview
This is a **full-stack application** with:
- **Backend**: FastAPI (Python) running on http://localhost:8000
- **Frontend**: Flutter mobile app that connects to the backend

**⚠️ IMPORTANT: You MUST start the backend first, then the mobile app.**

---

## Step-by-Step Startup

### Step 1: Setup Environment (One-time)

#### 1.1 Setup OpenAI API Key
```bash
# Create backend/.env file
cd backend
echo "OPENAI_API_KEY=sk-your-actual-key-here" > .env
```

Get your API key from: https://platform.openai.com/api-keys

#### 1.2 Ensure Docker Desktop is Running
- Open Docker Desktop application
- Wait for it to fully start (green icon in system tray)

---

### Step 2: Start Backend Server

```bash
cd backend
docker-compose up -d
```

**Wait for backend to be ready (takes ~30 seconds)**

Verify backend is running:
```bash
# Check if containers are up
docker-compose ps

# Should show 'app' and 'db' containers as 'running'
```

Test in browser: http://localhost:8000/docs
- You should see the FastAPI Swagger documentation

---

### Step 3: Start Mobile App

#### For Android:

```bash
cd mobile
flutter run
```

**Important**: The app is configured for `http://localhost:8000`
- For **Android Emulator**: Backend should be accessible at `http://10.0.2.2:8000`
- For **iOS Simulator**: Backend accessible at `http://localhost:8000`
- For **Physical Device**: Use your computer's IP address

#### Update baseUrl if needed:
Edit `mobile/lib/data/remote/dio_client.dart`:
```dart
baseUrl: 'http://10.0.2.2:8000', // Android Emulator
// OR
baseUrl: 'http://localhost:8000', // iOS Simulator
// OR
baseUrl: 'http://192.168.x.x:8000', // Physical Device (use your computer's IP)
```

---

## Quick Commands Reference

### Backend Commands
```bash
# Start backend
cd backend && docker-compose up -d

# Stop backend
cd backend && docker-compose down

# View logs
cd backend && docker-compose logs -f

# Restart backend
cd backend && docker-compose restart
```

### Mobile Commands
```bash
# Run on any available device
cd mobile && flutter run

# Run on specific device
cd mobile && flutter devices  # List devices
cd mobile && flutter run -d <device-id>

# Hot reload while app is running
# Press 'r' in terminal

# Hot restart
# Press 'R' in terminal
```

---

## Troubleshooting

### Backend Issues

**Problem**: "Cannot connect to Docker daemon"
```bash
# Make sure Docker Desktop is running
# Restart Docker Desktop if needed
```

**Problem**: Port 8000 already in use
```bash
# Find and kill the process using port 8000
lsof -ti:8000 | xargs kill -9
```

**Problem**: Database errors
```bash
# Reset the database
cd backend
docker-compose down -v  # Remove volumes
docker-compose up -d    # Start fresh
```

### Mobile Issues

**Problem**: "Failed to connect to backend"
- Check if backend is running: http://localhost:8000/docs
- For Android emulator, change baseUrl to `http://10.0.2.2:8000`
- For physical device, use your computer's IP address

**Problem**: "Build failed"
```bash
cd mobile
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

**Problem**: No devices available
- For Android: Start Android Studio > AVD Manager > Start an emulator
- For iOS: Open Xcode > Simulator
- Or connect a physical device via USB

---

## Architecture

```
┌─────────────────────────────────────────┐
│  Flutter Mobile App                     │
│  (Android/iOS)                          │
│  Port: Dynamic                          │
└─────────────┬───────────────────────────┘
              │
              │ HTTP/REST API
              │
┌─────────────▼───────────────────────────┐
│  FastAPI Backend                        │
│  http://localhost:8000                  │
│  - Authentication                       │
│  - Transaction Management               │
│  - AI Insights (OpenAI)                 │
│  - Budget Tracking                      │
└─────────────┬───────────────────────────┘
              │
              │ SQL
              │
┌─────────────▼───────────────────────────┐
│  PostgreSQL Database                    │
│  (Running in Docker)                    │
│  Port: 5432 (internal)                  │
└─────────────────────────────────────────┘
```

---

## Development Workflow

1. **Start Backend** (only once per work session)
   ```bash
   cd backend && docker-compose up -d
   ```

2. **Start Mobile** (can restart multiple times)
   ```bash
   cd mobile && flutter run
   ```

3. **Make Changes** to Flutter code
   - Press `r` for hot reload (preserves state)
   - Press `R` for hot restart (resets state)

4. **When Done**, stop backend:
   ```bash
   cd backend && docker-compose down
   ```

---

## First Time Use

After starting both backend and mobile app:

1. **Signup**: Create a new account
2. **Login**: Use your credentials
3. **Upload Transactions**: 
   - Tap the upload button
   - Choose PDF or image
   - AI will extract and categorize transactions
4. **Set Budgets**: Create monthly budgets per category
5. **View Insights**: Ask AI questions about your spending

---

## Need Help?

- **API Documentation**: http://localhost:8000/docs
- **Backend Logs**: `cd backend && docker-compose logs -f`
- **Flutter Logs**: Available in terminal where `flutter run` is executed

