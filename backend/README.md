# AI Personal Finance Copilot - Backend API

FastAPI backend for the AI Personal Finance Copilot application.

## Features

- **Authentication**: JWT-based user authentication
- **PDF/Image Processing**: Extract transactions from PDFs and images using OCR
- **AI Categorization**: Automatically categorize transactions using heuristics and AI
- **Vector Search**: Semantic search using FAISS vector database
- **AI Insights**: Generate monthly summaries and answer queries using LLM
- **Budget Management**: Track budgets and spending progress
- **Predictions**: Forecast future spending using machine learning

## Tech Stack

- FastAPI (Python 3.11+)
- PostgreSQL
- Redis (for job queues)
- FAISS (vector database)
- OpenAI/Anthropic (LLM)
- Tesseract OCR
- pdfplumber

## Setup

### Prerequisites

- Python 3.11+
- PostgreSQL
- Redis
- Tesseract OCR

### Installation

1. Clone the repository and navigate to backend:
```bash
cd backend
```

2. Create virtual environment:
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

3. Install dependencies:
```bash
pip install -r requirements.txt
```

4. Create `.env` file from `.env.example`:
```bash
cp .env.example .env
```

5. Update `.env` with your configuration:
- Database URL
- JWT secret key
- OpenAI/Anthropic API keys (optional)

6. Run database migrations:
```bash
# The app will create tables automatically on startup
```

7. Start the server:
```bash
uvicorn main:app --reload
```

### Docker Setup

```bash
docker-compose up -d
```

## API Endpoints

### Authentication
- `POST /v1/auth/signup` - Create new user
- `POST /v1/auth/login` - Login and get token
- `GET /v1/auth/me` - Get current user info

### Upload
- `POST /v1/upload/pdf` - Upload and process PDF
- `POST /v1/upload/image` - Upload and process image with OCR

### Transactions
- `POST /v1/transactions/import` - Import transactions from text
- `GET /v1/transactions` - Get transactions (with filters)
- `PATCH /v1/transactions/{id}/category` - Update transaction category

### AI
- `POST /v1/ai/query` - Answer user query
- `POST /v1/ai/insights` - Generate monthly insights

### Budgets
- `POST /v1/budgets` - Create/update budget
- `GET /v1/budgets` - Get budgets
- `GET /v1/budgets/progress` - Get budget progress

## Architecture

```
backend/
├── app/
│   ├── api/v1/          # API endpoints
│   ├── core/            # Configuration, database, security
│   ├── models/          # SQLAlchemy models
│   ├── schemas/         # Pydantic schemas
│   └── services/        # Business logic services
├── main.py              # Application entry point
├── requirements.txt     # Dependencies
└── Dockerfile           # Docker configuration
```

## Development

Run tests:
```bash
pytest
```

Run with hot reload:
```bash
uvicorn main:app --reload
```

## Production

Use Docker Compose for production deployment. Ensure to:
- Set strong JWT_SECRET_KEY
- Configure proper CORS origins
- Use environment variables for secrets
- Set up proper database backups

