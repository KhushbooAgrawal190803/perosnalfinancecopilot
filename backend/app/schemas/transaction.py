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
    id: UUID
    user_id: UUID
    date: date
    merchant: str
    description: Optional[str]
    amount: float
    category: str
    is_recurring: bool
    is_income: bool
    metadata: Dict[str, Any]
    created_at: date
    
    class Config:
        from_attributes = True

class TransactionImport(BaseModel):
    raw_text: str

