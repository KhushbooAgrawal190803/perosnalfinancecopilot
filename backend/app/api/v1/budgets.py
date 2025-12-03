"""
Budget endpoints
"""

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import List, Optional

from app.core.database import get_db
from app.api.v1.auth import get_current_user
from app.models.user import User
from app.schemas.budget import BudgetCreate, BudgetResponse
from app.services.budget_service import BudgetService

router = APIRouter()

@router.post("", response_model=BudgetResponse, status_code=201)
async def create_budget(
    budget_data: BudgetCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Create or update a budget"""
    budget = BudgetService.create_budget(db, current_user.id, budget_data)
    return budget

@router.get("", response_model=List[BudgetResponse])
async def get_budgets(
    month: Optional[str] = Query(None, regex=r'^\d{4}-\d{2}$'),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get budgets for current user"""
    budgets = BudgetService.get_budgets(db, current_user.id, month)
    return budgets

@router.get("/progress")
async def get_budget_progress(
    month: str = Query(..., regex=r'^\d{4}-\d{2}$'),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get budget progress summary"""
    progress = BudgetService.get_budget_progress(db, current_user.id, month)
    return progress

