"""
Transaction service for processing and managing transactions
"""

from sqlalchemy.orm import Session
from sqlalchemy import and_, func
from typing import List, Optional
from datetime import date, datetime
from uuid import UUID
import re

from app.models.transaction import Transaction
from app.schemas.transaction import TransactionCreate

class TransactionService:
    @staticmethod
    def parse_transactions_from_text(raw_text: str) -> List[dict]:
        """Parse transactions from raw bank statement text"""
        transactions = []
        
        # Common patterns for bank statements
        # Date patterns: MM/DD/YYYY, DD/MM/YYYY, YYYY-MM-DD
        date_pattern = r'(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})'
        # Amount patterns: $123.45, -$123.45, 123.45
        amount_pattern = r'[\$]?(-?\d+\.?\d*)'
        
        lines = raw_text.split('\n')
        current_date = None
        
        for line in lines:
            line = line.strip()
            if not line:
                continue
            
            # Try to extract date
            date_match = re.search(date_pattern, line)
            if date_match:
                try:
                    date_str = date_match.group(1)
                    # Try to parse date
                    for fmt in ['%m/%d/%Y', '%d/%m/%Y', '%Y-%m-%d', '%m-%d-%Y']:
                        try:
                            current_date = datetime.strptime(date_str, fmt).date()
                            break
                        except:
                            continue
                except:
                    pass
            
            # Try to extract amount
            amount_matches = re.findall(amount_pattern, line)
            if amount_matches and current_date:
                try:
                    amount = float(amount_matches[-1].replace('$', ''))
                    # Extract merchant/description (everything except date and amount)
                    merchant = re.sub(date_pattern, '', line)
                    merchant = re.sub(amount_pattern, '', merchant)
                    merchant = re.sub(r'[\$]', '', merchant).strip()
                    
                    if merchant and abs(amount) > 0.01:  # Ignore very small amounts
                        transactions.append({
                            'date': current_date,
                            'merchant': merchant[:255],  # Limit length
                            'description': line[:500],  # Limit length
                            'amount': abs(amount),
                            'is_income': amount > 0
                        })
                except:
                    continue
        
        return transactions
    
    @staticmethod
    def create_transaction(
        db: Session,
        user_id: UUID,
        transaction_data: TransactionCreate
    ) -> Transaction:
        """Create a new transaction"""
        db_transaction = Transaction(
            user_id=user_id,
            **transaction_data.dict()
        )
        db.add(db_transaction)
        db.commit()
        db.refresh(db_transaction)
        return db_transaction
    
    @staticmethod
    def get_transactions(
        db: Session,
        user_id: UUID,
        limit: int = 50,
        offset: int = 0,
        month: Optional[str] = None,
        category: Optional[str] = None
    ) -> List[Transaction]:
        """Get transactions with filters"""
        query = db.query(Transaction).filter(Transaction.user_id == user_id)
        
        if month:
            # month format: YYYY-MM
            year, month_num = map(int, month.split('-'))
            query = query.filter(
                and_(
                    func.extract('year', Transaction.date) == year,
                    func.extract('month', Transaction.date) == month_num
                )
            )
        
        if category:
            query = query.filter(Transaction.category == category)
        
        return query.order_by(Transaction.date.desc()).offset(offset).limit(limit).all()
    
    @staticmethod
    def update_transaction_category(
        db: Session,
        transaction_id: str,
        user_id: str,
        category: str
    ) -> Transaction:
        """Update transaction category"""
        transaction = db.query(Transaction).filter(
            and_(
                Transaction.id == transaction_id,
                Transaction.user_id == user_id
            )
        ).first()
        
        if not transaction:
            raise Exception("Transaction not found")
        
        transaction.category = category
        db.commit()
        db.refresh(transaction)
        return transaction
    
    @staticmethod
    def update_transaction(
        db: Session,
        transaction_id: str,
        user_id: str,
        transaction_data: TransactionCreate
    ) -> Transaction:
        """Update a transaction"""
        transaction = db.query(Transaction).filter(
            and_(
                Transaction.id == transaction_id,
                Transaction.user_id == user_id
            )
        ).first()
        
        if not transaction:
            raise Exception("Transaction not found")
        
        # Update fields
        transaction.merchant = transaction_data.merchant
        transaction.amount = transaction_data.amount
        transaction.category = transaction_data.category
        transaction.date = transaction_data.date
        transaction.is_income = transaction_data.is_income
        transaction.is_recurring = transaction_data.is_recurring
        transaction.description = transaction_data.description
        transaction.extra_metadata = transaction_data.extra_metadata
        
        db.commit()
        db.refresh(transaction)
        return transaction
    
    @staticmethod
    def delete_transaction(
        db: Session,
        transaction_id: str,
        user_id: str
    ) -> None:
        """Delete a transaction"""
        transaction = db.query(Transaction).filter(
            and_(
                Transaction.id == transaction_id,
                Transaction.user_id == user_id
            )
        ).first()
        
        if not transaction:
            raise Exception("Transaction not found")
        
        db.delete(transaction)
        db.commit()

