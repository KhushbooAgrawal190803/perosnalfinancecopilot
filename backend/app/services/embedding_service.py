"""
Embedding service for vector database operations
"""

from typing import List, Dict, Optional
import numpy as np
from sentence_transformers import SentenceTransformer
import faiss
import pickle
import os
from pathlib import Path
from app.core.config import settings

class EmbeddingService:
    def __init__(self):
        self.model = SentenceTransformer('all-MiniLM-L6-v2')
        self.vector_db_path = Path("./vector_db")
        self.vector_db_path.mkdir(exist_ok=True)
        self.index = None
        self.metadata = {}
        self._load_index()
    
    def _load_index(self):
        """Load FAISS index from disk"""
        index_path = self.vector_db_path / "faiss_index.bin"
        metadata_path = self.vector_db_path / "metadata.pkl"
        
        if index_path.exists() and metadata_path.exists():
            try:
                self.index = faiss.read_index(str(index_path))
                with open(metadata_path, 'rb') as f:
                    self.metadata = pickle.load(f)
            except Exception as e:
                print(f"Error loading index: {e}")
                self._create_new_index()
        else:
            self._create_new_index()
    
    def _create_new_index(self):
        """Create a new FAISS index"""
        dimension = 384  # all-MiniLM-L6-v2 dimension
        self.index = faiss.IndexFlatL2(dimension)
        self.metadata = {}
    
    def _save_index(self):
        """Save FAISS index to disk"""
        index_path = self.vector_db_path / "faiss_index.bin"
        metadata_path = self.vector_db_path / "metadata.pkl"
        
        try:
            faiss.write_index(self.index, str(index_path))
            with open(metadata_path, 'wb') as f:
                pickle.dump(self.metadata, f)
        except Exception as e:
            print(f"Error saving index: {e}")
    
    def create_embedding(self, text: str) -> np.ndarray:
        """Create embedding for text"""
        embedding = self.model.encode(text)
        return embedding.astype('float32')
    
    def upsert_transaction(
        self,
        transaction_id: str,
        merchant: str,
        amount: float,
        date: str,
        category: str,
        description: str = ""
    ):
        """Upsert transaction embedding"""
        # Create text representation
        text = f"{merchant} {amount} {date} {category} {description}"
        
        # Create embedding
        embedding = self.create_embedding(text)
        
        # Add to index
        if self.index.ntotal == 0:
            # First vector, ensure dimension matches
            self.index.add(embedding.reshape(1, -1))
        else:
            self.index.add(embedding.reshape(1, -1))
        
        # Store metadata
        idx = self.index.ntotal - 1
        self.metadata[idx] = {
            "transaction_id": transaction_id,
            "merchant": merchant,
            "amount": amount,
            "date": date,
            "category": category,
            "description": description
        }
        
        # Save index
        self._save_index()
    
    def search(
        self,
        query: str,
        top_k: int = 10,
        user_id: Optional[str] = None
    ) -> List[Dict]:
        """Search transactions using semantic search"""
        if self.index.ntotal == 0:
            return []
        
        # Create query embedding
        query_embedding = self.create_embedding(query)
        
        # Search
        k = min(top_k, self.index.ntotal)
        distances, indices = self.index.search(query_embedding.reshape(1, -1), k)
        
        # Get results
        results = []
        for i, idx in enumerate(indices[0]):
            if idx in self.metadata:
                result = self.metadata[idx].copy()
                result["distance"] = float(distances[0][i])
                results.append(result)
        
        return results

