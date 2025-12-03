"""
Prediction service for forecasting spending
"""

from typing import List, Dict
from datetime import datetime, timedelta
from collections import defaultdict
import numpy as np
from sklearn.linear_model import LinearRegression

class PredictionService:
    @staticmethod
    def predict_monthly_spending(
        transactions: List[Dict],
        target_month: str
    ) -> Dict[str, float]:
        """Predict spending for target month using linear regression"""
        # Group transactions by month
        monthly_totals = defaultdict(float)
        for tx in transactions:
            if not tx.get("is_income", False):
                date = tx.get("date")
                if isinstance(date, str):
                    month = date[:7]  # YYYY-MM
                else:
                    month = date.strftime("%Y-%m")
                monthly_totals[month] += tx.get("amount", 0)
        
        if len(monthly_totals) < 2:
            # Not enough data, use simple average
            avg = sum(monthly_totals.values()) / len(monthly_totals) if monthly_totals else 0
            return {"predicted_total": avg, "confidence": 0.5}
        
        # Prepare data for regression
        sorted_months = sorted(monthly_totals.keys())
        X = np.array([[i] for i in range(len(sorted_months))])
        y = np.array([monthly_totals[m] for m in sorted_months])
        
        # Fit linear regression
        model = LinearRegression()
        model.fit(X, y)
        
        # Predict next month
        next_month_idx = len(sorted_months)
        prediction = model.predict([[next_month_idx]])[0]
        
        # Calculate confidence based on R²
        score = model.score(X, y)
        confidence = max(0.0, min(1.0, score))
        
        return {
            "predicted_total": float(prediction),
            "confidence": float(confidence),
            "historical_avg": float(np.mean(y))
        }
    
    @staticmethod
    def predict_category_spending(
        transactions: List[Dict],
        category: str,
        target_month: str
    ) -> Dict[str, float]:
        """Predict spending for a specific category"""
        category_transactions = [
            tx for tx in transactions
            if tx.get("category") == category and not tx.get("is_income", False)
        ]
        
        return PredictionService.predict_monthly_spending(
            category_transactions,
            target_month
        )

