"""
Transaction schemas
"""

from pydantic import BaseModel
from typing import Optional, Dict, Any
from datetime import date
from uuid import UUID

class TransactionCreate(BaseModel):
    date: date
    merchant: str
    description: Optional[str] = None
    amount: float
    category: str
    is_income: bool = False

class TransactionResponse(BaseModel):
    id: str  # Changed from UUID to str since we're storing as String(36)
    user_id: str  # Changed from UUID to str
    date: date
    merchant: str
    description: Optional[str] = None
    amount: float
    category: str
    is_recurring: bool = False
    is_income: bool = False
    extra_metadata: Dict[str, Any] = {}
    created_at: date
    
    class Config:
        from_attributes = True

class TransactionImport(BaseModel):
    raw_text: str

