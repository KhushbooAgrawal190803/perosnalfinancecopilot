"""
AI endpoints for queries and insights
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from datetime import datetime

from app.core.database import get_db
from app.api.v1.auth import get_current_user
from app.models.user import User
from app.schemas.ai import AIQuery, AIInsightResponse
from app.services.embedding_service import EmbeddingService
from app.services.insight_service import InsightService
from app.services.transaction_service import TransactionService

router = APIRouter()
embedding_service = EmbeddingService()

def get_insight_service():
    """Get insight service instance, handling missing API key"""
    try:
        return InsightService()
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=str(e)
        )

@router.post("/query", response_model=AIInsightResponse)
async def query_ai(
    query_data: AIQuery,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Answer user query using semantic search and LLM"""
    # Search for relevant transactions
    search_results = embedding_service.search(query_data.query, top_k=20)
    
    # Convert to transaction format
    relevant_txs = [
        {
            "date": r.get("date", ""),
            "merchant": r.get("merchant", ""),
            "amount": r.get("amount", 0),
            "category": r.get("category", ""),
            "description": r.get("description", "")
        }
        for r in search_results
    ]
    
    # Generate answer
    insight_service = get_insight_service()
    answer = await insight_service.answer_query(query_data.query, relevant_txs)
    
    return AIInsightResponse(
        insight=answer,
        summary=None,
        recommendations=None
    )

@router.post("/insights", response_model=AIInsightResponse)
async def generate_insights(
    month: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Generate monthly insights"""
    # Get transactions for month
    transactions = TransactionService.get_transactions(
        db, current_user.id, limit=1000, offset=0, month=month
    )
    
    # Convert to dict format
    tx_dicts = [
        {
            "date": str(tx.date),
            "merchant": tx.merchant,
            "amount": tx.amount,
            "category": tx.category,
            "is_income": tx.is_income,
            "description": tx.description
        }
        for tx in transactions
    ]
    
    # Generate summary
    insight_service = get_insight_service()
    summary = await insight_service.generate_monthly_summary(tx_dicts, month)
    
    return AIInsightResponse(
        insight=summary,
        summary=summary,
        recommendations=None
    )

