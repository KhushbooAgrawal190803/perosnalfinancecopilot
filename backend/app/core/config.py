"""
Application configuration settings
"""

from pydantic_settings import BaseSettings
from typing import List
import os

class Settings(BaseSettings):
    # App
    APP_NAME: str = "AI Personal Finance Copilot"
    ENVIRONMENT: str = "development"
    LOG_LEVEL: str = "INFO"
    
    # Database
    # PostgreSQL: "postgresql://postgres:postgres@localhost:5432/finance_copilot"
    # SQLite (for local development without Docker):
    DATABASE_URL: str = "sqlite:///./finance_copilot.db"
    
    # Redis
    REDIS_URL: str = "redis://localhost:6379/0"
    
    # JWT
    JWT_SECRET_KEY: str = "your-secret-key-change-in-production"
    JWT_ALGORITHM: str = "HS256"
    JWT_EXPIRATION_HOURS: int = 24
    
    # CORS
    CORS_ORIGINS: List[str] = ["*"]
    
    # LLM Providers
    OPENAI_API_KEY: str = ""
    ANTHROPIC_API_KEY: str = ""
    LLM_PROVIDER: str = "openai"  # openai, anthropic, huggingface
    
    # Vector DB
    VECTOR_DB_TYPE: str = "faiss"  # faiss, pinecone, weaviate
    PINECONE_API_KEY: str = ""
    PINECONE_ENVIRONMENT: str = ""
    PINECONE_INDEX_NAME: str = ""
    WEAVIATE_URL: str = ""
    
    # OCR
    TESSERACT_CMD: str = "/usr/bin/tesseract"
    
    # File Upload
    UPLOAD_DIR: str = "./uploads"
    MAX_UPLOAD_SIZE: int = 10 * 1024 * 1024  # 10MB
    ALLOWED_EXTENSIONS: List[str] = [".pdf", ".png", ".jpg", ".jpeg"]
    
    class Config:
        env_file = ".env"
        case_sensitive = True

settings = Settings()

