"""
AI-powered transaction categorization service
"""

from typing import Dict, List
import re

# Category mapping based on keywords
CATEGORY_KEYWORDS = {
    "food": ["restaurant", "cafe", "coffee", "mcdonald", "starbucks", "pizza", "burger", "food", "dining", "eat"],
    "groceries": ["grocery", "supermarket", "walmart", "target", "costco", "safeway", "kroger", "aldi"],
    "rent": ["rent", "housing", "apartment", "lease"],
    "transport": ["uber", "lyft", "taxi", "gas", "fuel", "parking", "metro", "subway", "bus", "train", "airline"],
    "shopping": ["amazon", "store", "shop", "retail", "mall", "clothing", "apparel"],
    "subscriptions": ["netflix", "spotify", "subscription", "membership", "monthly", "recurring"],
    "entertainment": ["movie", "cinema", "theater", "concert", "game", "entertainment"],
    "income": ["salary", "payroll", "deposit", "income", "payment received"],
    "misc": []
}

class CategorizerService:
    @staticmethod
    def categorize_transaction(merchant: str, description: str = "", amount: float = 0.0) -> str:
        """Categorize a transaction using heuristics and keywords"""
        text = f"{merchant} {description}".lower()
        
        # Check each category
        for category, keywords in CATEGORY_KEYWORDS.items():
            if category == "misc":
                continue
            for keyword in keywords:
                if keyword in text:
                    return category
        
        # Income detection
        if amount > 0 and any(word in text for word in ["salary", "payroll", "deposit", "income"]):
            return "income"
        
        # Default to misc
        return "misc"
    
    @staticmethod
    async def categorize_with_ai(merchant: str, description: str, amount: float) -> str:
        """Categorize using AI (LLM) as fallback"""
        # This would call an LLM service
        # For now, return heuristic result
        return CategorizerService.categorize_transaction(merchant, description, amount)
    
    @staticmethod
    def detect_recurring(transactions: List[Dict]) -> List[Dict]:
        """Detect recurring transactions"""
        merchant_counts = {}
        for tx in transactions:
            merchant = tx.get("merchant", "").lower()
            merchant_counts[merchant] = merchant_counts.get(merchant, 0) + 1
        
        # Mark as recurring if merchant appears 2+ times
        for tx in transactions:
            merchant = tx.get("merchant", "").lower()
            tx["is_recurring"] = merchant_counts.get(merchant, 0) >= 2
        
        return transactions

