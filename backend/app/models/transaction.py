"""
Transaction model
"""

from sqlalchemy import Column, String, Float, Date, Boolean, Text, ForeignKey, JSON
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid

from app.core.database import Base

class Transaction(Base):
    __tablename__ = "transactions"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False, index=True)
    date = Column(Date, nullable=False, index=True)
    merchant = Column(String(255), nullable=False)
    description = Column(Text)
    amount = Column(Float, nullable=False)
    category = Column(String(100), nullable=False, index=True)
    is_recurring = Column(Boolean, default=False)
    is_income = Column(Boolean, default=False)
    embedding_id = Column(String(255))  # Vector DB ID
    metadata = Column(JSON, default={})
    created_at = Column(Date, default=datetime.utcnow)
    
    user = relationship("User", backref="transactions")

