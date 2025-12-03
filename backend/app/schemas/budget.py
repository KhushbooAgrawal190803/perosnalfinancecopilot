"""
Budget schemas
"""

from pydantic import BaseModel
from typing import Optional
from datetime import date
from uuid import UUID

class BudgetCreate(BaseModel):
    category: str
    limit: float
    month: str  # YYYY-MM format

class BudgetResponse(BaseModel):
    id: UUID
    user_id: UUID
    category: str
    limit: float
    current_spend: float
    month: str
    created_at: date
    updated_at: date
    
    class Config:
        from_attributes = True

