"""
AI Insight service for generating financial insights
"""

from typing import List, Dict, Optional
from datetime import datetime, timedelta
from openai import OpenAI
from app.core.config import settings

class InsightService:
    def __init__(self):
        if not settings.OPENAI_API_KEY:
            raise ValueError(
                "OPENAI_API_KEY is required. Please set it in your .env file. "
                "Get your API key from: https://platform.openai.com/api-keys"
            )
        self.client = OpenAI(api_key=settings.OPENAI_API_KEY)
    
    async def generate_monthly_summary(
        self,
        transactions: List[Dict],
        month: str
    ) -> str:
        """Generate monthly spending summary using LLM"""
        
        # Prepare transaction summary
        total_spend = sum(tx.get("amount", 0) for tx in transactions if not tx.get("is_income", False))
        total_income = sum(tx.get("amount", 0) for tx in transactions if tx.get("is_income", False))
        
        category_totals = {}
        for tx in transactions:
            if not tx.get("is_income", False):
                cat = tx.get("category", "misc")
                category_totals[cat] = category_totals.get(cat, 0) + tx.get("amount", 0)
        
        prompt = f"""Generate a concise monthly financial summary for {month}.

Total Income: ${total_income:.2f}
Total Spending: ${total_spend:.2f}
Net: ${total_income - total_spend:.2f}

Category Breakdown:
{chr(10).join(f"- {cat}: ${amt:.2f}" for cat, amt in sorted(category_totals.items(), key=lambda x: x[1], reverse=True))}

Provide insights on:
1. Overall spending patterns
2. Top spending categories
3. Any unusual patterns
4. Recommendations for next month

Keep it concise and actionable (2-3 paragraphs)."""
        
        try:
            response = self.client.chat.completions.create(
                model="gpt-4o-mini",
                messages=[
                    {"role": "system", "content": "You are a helpful personal finance assistant."},
                    {"role": "user", "content": prompt}
                ],
                max_tokens=500,
                temperature=0.7
            )
            return response.choices[0].message.content
        except Exception as e:
            raise Exception(f"Error generating insight: {str(e)}")
    
    async def answer_query(
        self,
        query: str,
        relevant_transactions: List[Dict]
    ) -> str:
        """Answer user query using LLM with RAG"""
        
        # Prepare context from transactions
        context = "\n".join([
            f"{tx.get('date')} - {tx.get('merchant')} - ${tx.get('amount')} - {tx.get('category')}"
            for tx in relevant_transactions[:20]  # Limit context
        ])
        
        prompt = f"""Answer the following question about the user's financial transactions.

User Question: {query}

Relevant Transactions:
{context}

Provide a clear, helpful answer based on the transaction data. If the question cannot be answered from the data, say so."""
        
        try:
            response = self.client.chat.completions.create(
                model="gpt-4o-mini",
                messages=[
                    {"role": "system", "content": "You are a helpful personal finance assistant."},
                    {"role": "user", "content": prompt}
                ],
                max_tokens=300,
                temperature=0.7
            )
            return response.choices[0].message.content
        except Exception as e:
            raise Exception(f"Error answering query: {str(e)}")

