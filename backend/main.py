"""
AI Personal Finance Copilot - FastAPI Backend
Main application entry point
"""

from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from contextlib import asynccontextmanager
import uvicorn

from app.core.config import settings
from app.core.database import engine, Base
from app.api.v1 import auth, upload, transactions, ai, budgets
from app.core.logging import setup_logging

# Setup logging
setup_logging()

# Create database tables
@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup
    Base.metadata.create_all(bind=engine)
    yield
    # Shutdown
    pass

# Initialize FastAPI app
app = FastAPI(
    title="AI Personal Finance Copilot API",
    description="Backend API for AI-powered personal finance management",
    version="1.0.0",
    lifespan=lifespan
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(auth.router, prefix="/v1/auth", tags=["Authentication"])
app.include_router(upload.router, prefix="/v1/upload", tags=["Upload"])
app.include_router(transactions.router, prefix="/v1/transactions", tags=["Transactions"])
app.include_router(ai.router, prefix="/v1/ai", tags=["AI"])
app.include_router(budgets.router, prefix="/v1/budgets", tags=["Budgets"])

@app.get("/")
async def root():
    return {
        "message": "AI Personal Finance Copilot API",
        "version": "1.0.0",
        "status": "running"
    }

@app.get("/health")
async def health_check():
    return {"status": "healthy"}

if __name__ == "__main__":
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=settings.ENVIRONMENT == "development"
    )

