# API Keys Setup Guide

## Required API Keys

To run the Finance Copilot app, you need to generate and configure the following API key:

### 1. OpenAI API Key (Required)

**What it's used for:**
- Monthly spending summaries
- Natural language queries about your finances
- AI-powered financial insights

**How to get it:**
1. Go to https://platform.openai.com/
2. Sign up or log in to your account
3. Navigate to API Keys: https://platform.openai.com/api-keys
4. Click "Create new secret key"
5. Give it a name (e.g., "Finance Copilot")
6. Copy the key immediately (you won't see it again)

**Cost:**
- GPT-4o-mini is very affordable
- ~$0.15 per 1M input tokens
- ~$0.60 per 1M output tokens
- Typical query costs ~$0.0003

**Setup:**
1. Open `backend/.env` file
2. Add your API key:
   ```
   OPENAI_API_KEY=sk-your-actual-key-here
   ```
3. Save the file
4. Restart the backend server

## Optional: Other Services

### Tesseract OCR (For Receipt Scanning)

**What it's used for:**
- Extracting text from receipt images
- Processing uploaded images

**Installation:**
- **Windows:** Download from https://github.com/UB-Mannheim/tesseract/wiki
- **macOS:** `brew install tesseract`
- **Linux:** `sudo apt-get install tesseract-ocr`

**Setup:**
If Tesseract is not in your PATH, add to `backend/.env`:
```
TESSERACT_CMD=C:\Program Files\Tesseract-OCR\tesseract.exe
```
(Adjust path for your system)

## Configuration File

Create or edit `backend/.env`:

```env
# OpenAI API Key (REQUIRED)
OPENAI_API_KEY=sk-your-key-here

# Tesseract OCR (Optional - only if not in PATH)
TESSERACT_CMD=C:\Program Files\Tesseract-OCR\tesseract.exe

# Database (Already configured in docker-compose.yml)
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/finance_copilot

# Redis (Already configured in docker-compose.yml)
REDIS_URL=redis://localhost:6379/0

# JWT Secret (Change in production)
JWT_SECRET_KEY=your-secret-key-change-in-production
```

## Verification

After setting up your API key:

1. Start the backend:
   ```bash
   cd backend
   docker-compose up -d
   ```

2. Check if the service starts without errors:
   ```bash
   docker-compose logs -f api
   ```

3. If you see errors about missing API key, double-check your `.env` file

## Troubleshooting

**Error: "OPENAI_API_KEY is required"**
- Make sure you created `backend/.env` file
- Check that the key starts with `sk-`
- Restart the backend after adding the key

**Error: "Invalid API key"**
- Verify the key is correct (no extra spaces)
- Check if the key is active in OpenAI dashboard
- Ensure you have credits in your OpenAI account

**Error: "Rate limit exceeded"**
- You've hit OpenAI's rate limit
- Wait a few minutes or upgrade your OpenAI plan

## Security Notes

- Never commit `.env` file to git (it's already in .gitignore)
- Keep your API keys secret
- Rotate keys if they're exposed
- Use environment variables in production deployments

