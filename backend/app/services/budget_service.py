"""
Budget service for managing budgets and tracking spending
"""

from sqlalchemy.orm import Session
from sqlalchemy import and_, func
from typing import List, Optional
from uuid import UUID
from datetime import datetime

from app.models.budget import Budget
from app.models.transaction import Transaction
from app.schemas.budget import BudgetCreate

class BudgetService:
    @staticmethod
    def create_budget(
        db: Session,
        user_id: UUID,
        budget_data: BudgetCreate
    ) -> Budget:
        """Create or update a budget"""
        # Check if budget exists for this category and month
        existing = db.query(Budget).filter(
            and_(
                Budget.user_id == user_id,
                Budget.category == budget_data.category,
                Budget.month == budget_data.month
            )
        ).first()
        
        if existing:
            existing.limit = budget_data.limit
            existing.current_spend = BudgetService._calculate_current_spend(
                db, user_id, budget_data.category, budget_data.month
            )
            db.commit()
            db.refresh(existing)
            return existing
        
        # Create new budget
        current_spend = BudgetService._calculate_current_spend(
            db, user_id, budget_data.category, budget_data.month
        )
        
        db_budget = Budget(
            user_id=user_id,
            category=budget_data.category,
            limit=budget_data.limit,
            current_spend=current_spend,
            month=budget_data.month
        )
        db.add(db_budget)
        db.commit()
        db.refresh(db_budget)
        return db_budget
    
    @staticmethod
    def _calculate_current_spend(
        db: Session,
        user_id: UUID,
        category: str,
        month: str
    ) -> float:
        """Calculate current spending for a category in a month"""
        year, month_num = map(int, month.split('-'))
        
        result = db.query(func.sum(Transaction.amount)).filter(
            and_(
                Transaction.user_id == user_id,
                Transaction.category == category,
                func.extract('year', Transaction.date) == year,
                func.extract('month', Transaction.date) == month_num,
                Transaction.is_income == False
            )
        ).scalar()
        
        return float(result) if result else 0.0
    
    @staticmethod
    def get_budgets(
        db: Session,
        user_id: UUID,
        month: Optional[str] = None
    ) -> List[Budget]:
        """Get budgets for user"""
        query = db.query(Budget).filter(Budget.user_id == user_id)
        
        if month:
            query = query.filter(Budget.month == month)
        
        budgets = query.all()
        
        # Update current_spend for each budget
        for budget in budgets:
            budget.current_spend = BudgetService._calculate_current_spend(
                db, user_id, budget.category, budget.month
            )
        
        db.commit()
        return budgets
    
    @staticmethod
    def get_budget_progress(
        db: Session,
        user_id: UUID,
        month: str
    ) -> dict:
        """Get budget progress summary"""
        budgets = BudgetService.get_budgets(db, user_id, month)
        
        progress = []
        for budget in budgets:
            percentage = (budget.current_spend / budget.limit * 100) if budget.limit > 0 else 0
            progress.append({
                "category": budget.category,
                "limit": budget.limit,
                "current_spend": budget.current_spend,
                "remaining": budget.limit - budget.current_spend,
                "percentage": min(percentage, 100),
                "is_over": budget.current_spend > budget.limit
            })
        
        return {"budgets": progress}

