# Running Without Docker - Quick Setup

This guide shows you how to run the Finance Copilot backend without Docker using SQLite.

## Prerequisites

- **Python 3.10 or higher** ([Download here](https://www.python.org/downloads/))
- **Flutter** (already installed)
- **OpenAI API Key** ([Get one here](https://platform.openai.com/api-keys))

---

## Step 1: Setup Backend

### 1.1 Create Virtual Environment

```bash
cd backend
python3 -m venv venv
```

### 1.2 Activate Virtual Environment

**On macOS/Linux:**
```bash
source venv/bin/activate
```

**On Windows:**
```bash
venv\Scripts\activate
```

You should see `(venv)` in your terminal prompt.

### 1.3 Install Dependencies

```bash
pip install --upgrade pip
pip install -r requirements.txt
```

This will take a few minutes to install all packages.

### 1.4 Setup Environment Variables

Create a `.env` file in the `backend` directory:

```bash
# Create .env file
cat > .env << 'EOF'
# OpenAI API Key (Required)
OPENAI_API_KEY=sk-your-actual-openai-api-key-here

# Database (SQLite - no installation needed)
DATABASE_URL=sqlite:///./finance_copilot.db

# JWT Secret
JWT_SECRET_KEY=my-super-secret-key-change-in-production

# LLM Provider
LLM_PROVIDER=openai
EOF
```

**⚠️ Important**: Replace `sk-your-actual-openai-api-key-here` with your real OpenAI API key!

### 1.5 Start Backend Server

```bash
python main.py
```

You should see:
```
INFO:     Started server process
INFO:     Uvicorn running on http://0.0.0.0:8000
```

✅ Test it: Open http://localhost:8000/docs in your browser

---

## Step 2: Setup Mobile App

### 2.1 Configure Backend URL

**For iOS Simulator** (if testing on Mac):
- No changes needed, `localhost:8000` works

**For Android Emulator**:
Edit `mobile/lib/data/remote/dio_client.dart` line 11:
```dart
baseUrl: 'http://10.0.2.2:8000', // Android Emulator
```

**For Physical Device**:
1. Find your computer's IP address:
   - **macOS**: `ifconfig | grep "inet " | grep -v 127.0.0.1`
   - **Windows**: `ipconfig` (look for IPv4 Address)
   - **Linux**: `ip addr show`

2. Update `dio_client.dart`:
```dart
baseUrl: 'http://YOUR_IP_ADDRESS:8000', // e.g., http://192.168.1.100:8000
```

### 2.2 Run Mobile App

Open a **NEW terminal** (keep backend running in the first one):

```bash
cd mobile
flutter run
```

---

## Daily Workflow

### Start Backend (Terminal 1)
```bash
cd backend
source venv/bin/activate  # macOS/Linux
# OR
venv\Scripts\activate     # Windows

python main.py
```

### Start Mobile (Terminal 2)
```bash
cd mobile
flutter run
```

When done:
- Press `Ctrl+C` in backend terminal to stop server
- Type `q` in mobile terminal to quit app

---

## Troubleshooting

### "python: command not found"
Try `python3` instead of `python`:
```bash
python3 -m venv venv
python3 main.py
```

### "pip: command not found"
```bash
python3 -m pip install --upgrade pip
python3 -m pip install -r requirements.txt
```

### "ModuleNotFoundError"
Make sure virtual environment is activated (you should see `(venv)` in prompt):
```bash
source venv/bin/activate  # macOS/Linux
venv\Scripts\activate     # Windows
```

### "Address already in use" (Port 8000)
```bash
# Find and kill process on port 8000
lsof -ti:8000 | xargs kill -9  # macOS/Linux
# OR
netstat -ano | findstr :8000   # Windows (note the PID and use Task Manager)
```

### Mobile app shows "Connection refused"
1. Check backend is running: http://localhost:8000/docs
2. For Android emulator, use `http://10.0.2.2:8000`
3. For physical device, use your computer's IP address
4. Make sure your phone and computer are on the same WiFi network

### "Failed to open database"
The database file will be created automatically. If you see errors:
```bash
cd backend
rm finance_copilot.db  # Delete old database
python main.py         # Restart - will create new one
```

---

## File Structure

After setup, your backend directory will look like:
```
backend/
├── venv/                    # Virtual environment (DO NOT commit)
├── finance_copilot.db       # SQLite database (auto-created)
├── .env                     # Your API keys (DO NOT commit)
├── main.py                  # Start server here
├── requirements.txt         # Python dependencies
└── app/
    ├── api/
    ├── core/
    ├── models/
    └── services/
```

---

## Differences from Docker Setup

| Feature | Docker | No Docker (SQLite) |
|---------|--------|-------------------|
| Database | PostgreSQL | SQLite |
| Redis | Yes | No (caching disabled) |
| Setup Time | ~5 min | ~2 min |
| Database GUI | pgAdmin | [DB Browser for SQLite](https://sqlitebrowser.org/) |
| Performance | Better | Good enough for development |
| Production Ready | Yes | No (use PostgreSQL) |

---

## Next Steps

Once both backend and mobile are running:

1. **Create Account**: Tap "Sign Up" in the mobile app
2. **Upload Transactions**: Try uploading a bank statement PDF
3. **Set Budgets**: Create monthly budgets
4. **Ask AI**: Use the AI insights feature

---

## Stopping Everything

1. Backend: Press `Ctrl+C` in terminal 1
2. Mobile: Press `q` in terminal 2
3. Deactivate venv: `deactivate`

---

## Re-running Later

Backend:
```bash
cd backend
source venv/bin/activate  # or venv\Scripts\activate on Windows
python main.py
```

Mobile:
```bash
cd mobile
flutter run
```

That's it! No Docker needed! 🎉

