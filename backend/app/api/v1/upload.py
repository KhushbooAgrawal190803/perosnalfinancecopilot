"""
Upload endpoints for PDF and image processing
"""

from fastapi import APIRouter, Depends, UploadFile, File, HTTPException, status
from sqlalchemy.orm import Session
from typing import Optional
import uuid
from pathlib import Path

from app.core.database import get_db
from app.core.config import settings
from app.api.v1.auth import get_current_user
from app.models.user import User
from app.services.upload_service import UploadService
from app.schemas.transaction import TransactionImport

router = APIRouter()
upload_service = UploadService()

@router.post("/pdf")
async def upload_pdf(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Upload and process PDF bank statement"""
    # Validate file type
    if not file.filename.endswith('.pdf'):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="File must be a PDF"
        )
    
    # Save file
    file_id = str(uuid.uuid4())
    filename = f"{file_id}_{file.filename}"
    file_path = await upload_service.save_uploaded_file(file, filename)
    
    try:
        # Extract text
        text = upload_service.extract_text_from_pdf(file_path)
        
        # Cleanup
        upload_service.cleanup_file(file_path)
        
        return {
            "job_id": file_id,
            "extracted_text": text[:1000],  # Return first 1000 chars
            "message": "PDF processed successfully"
        }
    except Exception as e:
        upload_service.cleanup_file(file_path)
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error processing PDF: {str(e)}"
        )

@router.post("/image")
async def upload_image(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Upload and process receipt image with OCR"""
    # Validate file type
    valid_extensions = ['.png', '.jpg', '.jpeg']
    if not any(file.filename.lower().endswith(ext) for ext in valid_extensions):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="File must be an image (PNG, JPG, JPEG)"
        )
    
    # Save file
    file_id = str(uuid.uuid4())
    filename = f"{file_id}_{file.filename}"
    file_path = await upload_service.save_uploaded_file(file, filename)
    
    try:
        # Extract text
        text = upload_service.extract_text_from_image(file_path)
        
        # Cleanup
        upload_service.cleanup_file(file_path)
        
        return {
            "job_id": file_id,
            "extracted_text": text[:1000],  # Return first 1000 chars
            "message": "Image processed successfully"
        }
    except Exception as e:
        upload_service.cleanup_file(file_path)
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error processing image: {str(e)}"
        )

