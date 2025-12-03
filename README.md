# Finance Copilot

AI-powered personal finance management app.

## Quick Start

### 1. Setup API Keys (Required)

**Before starting the backend, you must configure your OpenAI API key:**

1. Get your OpenAI API key from: https://platform.openai.com/api-keys
2. Create `backend/.env` file:
   ```env
   OPENAI_API_KEY=sk-your-key-here
   ```

See `API_KEYS_SETUP.md` for detailed instructions.

### 2. Start Backend

```bash
cd backend
docker-compose up -d
```
Backend runs on http://localhost:8000

### 3. Start Mobile App

```bash
cd mobile
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

## Features

- Transaction management with auto-categorization
- Budget tracking with visual progress
- AI-powered insights and queries
- PDF/image upload with OCR
- Beautiful charts and analytics
- Secure authentication

See `APP_FLOW.md` for complete feature list.
