from fastapi import APIRouter, Depends, Query
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db

router = APIRouter(prefix="/discover", tags=["Discover & Daily Wisdom"])


@router.get("")
async def get_discover_feed(
    scripture: str | None = Query(default=None),
    category: str | None = Query(default=None),
    difficulty: str | None = Query(default=None),
    db: AsyncSession = Depends(get_db),
):
    query = """
        SELECT d.id, s.slug AS scripture, d.category, d.difficulty_level AS difficulty,
               d.title, d.summary, p.canonical_ref
        FROM discover_items d
        LEFT JOIN scriptures s ON s.id = d.scripture_id
        LEFT JOIN scripture_passages p ON p.id = d.passage_id
        WHERE d.is_published = TRUE
    """
    params: dict[str, str] = {}
    if scripture:
        query += " AND s.slug = :scripture"
        params["scripture"] = scripture
    if category:
        query += " AND d.category = :category"
        params["category"] = category
    if difficulty:
        query += " AND d.difficulty_level = :difficulty"
        params["difficulty"] = difficulty
    query += " ORDER BY d.created_at DESC LIMIT 50"

    rows = (await db.execute(text(query), params)).mappings().all()
    return [dict(r) for r in rows]


@router.get("/daily-wisdom")
async def get_daily_wisdom(db: AsyncSession = Depends(get_db)):
    rows = (
        await db.execute(
            text(
                """
                SELECT s.slug AS scripture, p.canonical_ref, dw.simple_explanation AS title,
                       dw.reflection
                FROM daily_wisdom dw
                JOIN scriptures s ON s.id = dw.scripture_id
                JOIN scripture_passages p ON p.id = dw.passage_id
                WHERE dw.is_published = TRUE
                ORDER BY dw.wisdom_date DESC
                LIMIT 10
                """
            )
        )
    ).mappings().all()

    result: dict[str, dict] = {}
    for r in rows:
        key = "gita" if r["scripture"] == "bhagavad_gita" else "gurbani"
        if key not in result:
            result[key] = {
                "canonical_ref": r["canonical_ref"],
                "title": r["title"],
                "reflection": r["reflection"],
            }
    return result


@router.get("/reading-plans")
async def get_reading_plans(db: AsyncSession = Depends(get_db)):
    rows = (
        await db.execute(
            text(
                """
                SELECT rp.slug, s.slug AS scripture, rp.title, rp.duration_days, rp.is_premium
                FROM reading_plans rp
                LEFT JOIN scriptures s ON s.id = rp.scripture_id
                WHERE rp.is_published = TRUE
                ORDER BY rp.created_at ASC
                """
            )
        )
    ).mappings().all()
    return [dict(r) for r in rows]
