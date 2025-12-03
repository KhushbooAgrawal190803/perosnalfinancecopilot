"""
AI-related schemas
"""

from pydantic import BaseModel
from typing import Optional, Dict, Any

class AIQuery(BaseModel):
    query: str

class AIInsightResponse(BaseModel):
    insight: str
    summary: Optional[str] = None
    recommendations: Optional[list] = None
    metadata: Optional[Dict[str, Any]] = None

