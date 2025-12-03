"""
Budget model
"""

from sqlalchemy import Column, String, Float, Date, ForeignKey
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid

from app.core.database import Base

class Budget(Base):
    __tablename__ = "budgets"
    
    id = Column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String(36), ForeignKey("users.id"), nullable=False, index=True)
    category = Column(String(100), nullable=False, index=True)
    limit = Column(Float, nullable=False)
    current_spend = Column(Float, default=0.0)
    month = Column(String(7), nullable=False, index=True)  # YYYY-MM format
    created_at = Column(Date, default=datetime.utcnow)
    updated_at = Column(Date, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    user = relationship("User", backref="budgets")

