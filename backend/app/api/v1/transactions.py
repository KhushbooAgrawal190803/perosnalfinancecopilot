"""
Transaction endpoints
"""

from fastapi import APIRouter, Depends, Query, HTTPException, status
from sqlalchemy.orm import Session
from typing import List, Optional
from uuid import UUID

from app.core.database import get_db
from app.api.v1.auth import get_current_user
from app.models.user import User
from app.schemas.transaction import TransactionCreate, TransactionResponse, TransactionImport
from app.services.transaction_service import TransactionService
from app.services.categorizer_service import CategorizerService
from app.services.embedding_service import EmbeddingService

router = APIRouter()
embedding_service = EmbeddingService()

@router.post("/import", response_model=List[TransactionResponse])
async def import_transactions(
    import_data: TransactionImport,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Import transactions from raw text"""
    # Parse transactions from text
    parsed_txs = TransactionService.parse_transactions_from_text(import_data.raw_text)
    
    # Categorize and detect recurring
    parsed_txs = CategorizerService.detect_recurring(parsed_txs)
    for tx in parsed_txs:
        tx["category"] = CategorizerService.categorize_transaction(
            tx.get("merchant", ""),
            tx.get("description", ""),
            tx.get("amount", 0)
        )
    
    # Create transactions
    created_txs = []
    for tx_data in parsed_txs:
        tx_create = TransactionCreate(**tx_data)
        db_tx = TransactionService.create_transaction(db, current_user.id, tx_create)
        
        # Create embedding
        embedding_service.upsert_transaction(
            str(db_tx.id),
            db_tx.merchant,
            db_tx.amount,
            str(db_tx.date),
            db_tx.category,
            db_tx.description or ""
        )
        
        created_txs.append(db_tx)
    
    return created_txs

@router.get("", response_model=List[TransactionResponse])
async def get_transactions(
    limit: int = Query(50, ge=1, le=100),
    offset: int = Query(0, ge=0),
    month: Optional[str] = Query(None, regex=r'^\d{4}-\d{2}$'),
    category: Optional[str] = None,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get transactions with filters"""
    transactions = TransactionService.get_transactions(
        db, current_user.id, limit, offset, month, category
    )
    return transactions

@router.patch("/{transaction_id}/category")
async def update_transaction_category(
    transaction_id: UUID,
    category: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Update transaction category"""
    try:
        transaction = TransactionService.update_transaction_category(
            db, transaction_id, current_user.id, category
        )
        return {"message": "Category updated", "transaction": transaction}
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=str(e)
        )

