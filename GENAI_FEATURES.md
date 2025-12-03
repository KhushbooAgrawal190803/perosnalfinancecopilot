# GenAI Features

## Overview

The app uses Generative AI (LLMs) for intelligent financial analysis. Here are all GenAI features:

## 1. Monthly Spending Summaries

**What it does:**
- Generates intelligent monthly financial summaries using OpenAI GPT-4o-mini
- Analyzes spending patterns and trends
- Identifies unusual spending
- Provides actionable recommendations

**How it works:**
- Aggregates all transactions for the month
- Calculates totals by category
- Sends structured data to GPT-4o-mini
- LLM generates 2-3 paragraph summary

**Example:**
"Your spending this month shows a 15% increase in food expenses. You've spent $1,200 on dining out, which exceeds your $1,000 budget. The main contributors were frequent restaurant visits. Consider meal planning and limiting restaurant visits to weekends."

**Location:** `backend/app/services/insight_service.py`
**API:** `POST /v1/ai/insights?month=2024-05`

## 2. Natural Language Query (RAG)

**What it does:**
- Answers questions about finances in natural language
- Uses RAG: Vector search + LLM generation
- Finds relevant transactions semantically
- Generates answers based on your actual data

**How it works:**
1. User asks: "Why did I overspend on food last month?"
2. Vector search finds relevant transactions
3. Top 20 transactions sent to LLM as context
4. GPT-4o-mini generates intelligent answer

**Example queries:**
- "Why did I overspend on food last month?"
- "What are my largest expenses this month?"
- "Show me all coffee purchases"
- "How much did I spend on subscriptions?"

**Location:** `backend/app/services/insight_service.py`
**API:** `POST /v1/ai/query`

## 3. Semantic Transaction Search

**What it does:**
- Finds transactions by meaning, not keywords
- Understands context and intent
- Works with natural language

**How it works:**
- Each transaction converted to embedding vector (384 dimensions)
- Stored in FAISS vector database
- Query converted to embedding
- Vector similarity search finds relevant transactions

**Example searches:**
- "coffee spending" → Finds Starbucks, cafes, coffee shops
- "large unexpected charges" → Finds high-amount transactions
- "recurring payments" → Finds subscriptions

**Model:** sentence-transformers/all-MiniLM-L6-v2
**Location:** `backend/app/services/embedding_service.py`

## 4. Transaction Categorization

**Current:** Keyword-based heuristics (fast, accurate)
**Future:** AI fallback for ambiguous transactions

**Categories:** food, groceries, rent, transport, shopping, subscriptions, entertainment, income, misc

**Location:** `backend/app/services/categorizer_service.py`

## 5. Recurring Transaction Detection

**What it does:**
- Identifies recurring transactions automatically
- Marks subscriptions and regular payments

**How it works:**
- Pattern analysis
- Detects merchants appearing multiple times
- Marks as recurring if appears 2+ times

**Location:** `backend/app/services/categorizer_service.py`

## Technical Details

### LLM Provider

**Primary:** OpenAI GPT-4o-mini
- Model: gpt-4o-mini
- Max tokens: 300-500 per response
- Temperature: 0.7
- System prompt: "You are a helpful personal finance assistant."

**Fallback:** Rule-based summaries if API key not set

### Vector Database

**Technology:** FAISS
- Embedding model: sentence-transformers/all-MiniLM-L6-v2
- Dimension: 384
- Index: L2 distance
- Storage: Local file system

### RAG Pipeline

1. **Indexing:**
   - Transaction → Text representation
   - Generate embedding → Store in FAISS
   - Metadata stored separately

2. **Query:**
   - User question → Query embedding
   - Vector search → Top-k transactions
   - Format context → Send to LLM
   - Generate answer

## Mobile Integration

### Insights Screen
- Monthly summary card (AI-generated)
- Chat interface for questions
- Query input field
- Chat history

### Dashboard
- Quick insight card
- AI-generated alerts
- Recommendations

## Configuration

**Required in .env:**
```
OPENAI_API_KEY=your-key-here
```

**Without API key:**
- App still works
- Uses rule-based fallbacks
- No LLM-generated insights

## Cost

**OpenAI GPT-4o-mini:**
- Very affordable
- ~$0.15 per 1M input tokens
- ~$0.60 per 1M output tokens
- Typical query: ~500 tokens = $0.0003

## Summary

**GenAI Features:**
1. Monthly summaries (GPT-4o-mini)
2. Natural language queries (RAG)
3. Semantic search (sentence-transformers)
4. Transaction categorization (heuristics, AI fallback ready)
5. Recurring detection (pattern analysis)

**All features work with fallbacks if API key not set**
