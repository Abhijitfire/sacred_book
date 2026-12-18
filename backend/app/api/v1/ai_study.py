from typing import Literal
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.models.scripture import ScripturePassage

router = APIRouter(prefix="/ai", tags=["AI Study & Wisdom Guide"])


class StudyRequest(BaseModel):
    canonical_ref: str
    study_type: Literal[
        "explain_simply",
        "deeper_study",
        "original_language",
        "related_passages",
        "apply_daily_life",
    ]
    language_code: str = "en"


class WisdomGuideRequest(BaseModel):
    question: str = Field(min_length=2, max_length=1000)
    scripture: str | None = None
    canonical_ref: str | None = None
    language_code: str = "en"


@router.post("/study")
async def generate_study(
    payload: StudyRequest,
    db: AsyncSession = Depends(get_db),
):
    passage = (
        await db.execute(
            select(ScripturePassage).where(
                ScripturePassage.canonical_ref == payload.canonical_ref
            )
        )
    ).scalar_one_or_none()

    if not passage:
        raise HTTPException(
            status_code=404,
            detail=f"Verified passage '{payload.canonical_ref}' not found.",
        )

    return {
        "canonical_ref": passage.canonical_ref,
        "study_type": payload.study_type,
        "language_code": payload.language_code,
        "source_attribution": "Grounded in verified Sacred Scroll passage.",
        "is_interpretation": True,
        "content": {
            "summary": f"Structured {payload.study_type.replace('_', ' ')} for {passage.canonical_ref}.",
            "original_text": passage.original_text,
            "note": "Configure LLM_API_KEY in backend .env to enable live RAG synthesis.",
        },
    }


@router.post("/wisdom-guide")
async def ask_wisdom_guide(payload: WisdomGuideRequest):
    return {
        "question": payload.question,
        "scripture": payload.scripture,
        "canonical_ref": payload.canonical_ref,
        "is_interpretation": True,
        "answer": (
            "Wisdom Guide is ready. Connect an LLM provider in backend configuration "
            "to synthesize answers grounded in verified Gita and Gurbani passages."
        ),
        "references": [payload.canonical_ref] if payload.canonical_ref else [],
    }
