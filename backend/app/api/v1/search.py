from fastapi import APIRouter, Depends, Query
from sqlalchemy import or_, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.api.v1.scriptures import _to_passage_out
from app.core.database import get_db
from app.models.scripture import Scripture, ScripturePassage, Translation
from app.schemas.scripture import PassageOut

router = APIRouter(prefix="/search", tags=["Search"])


@router.get("", response_model=list[PassageOut])
async def search_scriptures(
    q: str = Query(min_length=1, max_length=200),
    scripture: str | None = Query(default=None),
    lang: str = Query(default="en"),
    limit: int = Query(default=25, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
):
    stmt = (
        select(ScripturePassage)
        .outerjoin(Translation, Translation.passage_id == ScripturePassage.id)
        .where(
            or_(
                ScripturePassage.canonical_ref.ilike(f"%{q}%"),
                ScripturePassage.original_text.ilike(f"%{q}%"),
                Translation.translated_text.ilike(f"%{q}%"),
            )
        )
        .options(
            selectinload(ScripturePassage.lines),
            selectinload(ScripturePassage.translations),
            selectinload(ScripturePassage.transliterations),
        )
        .distinct()
        .limit(limit)
    )

    if scripture:
        stmt = stmt.join(
            Scripture, Scripture.id == ScripturePassage.scripture_id
        ).where(Scripture.slug == scripture)

    passages = (await db.execute(stmt)).scalars().all()
    return [_to_passage_out(p, lang) for p in passages]
