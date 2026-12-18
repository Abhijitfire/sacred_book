from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import select, text
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.core.database import get_db
from app.models.scripture import Scripture, ScriptureChapter, ScripturePassage
from app.schemas.scripture import ChapterOut, LineOut, PassageOut, ScriptureOut

router = APIRouter(prefix="/scriptures", tags=["Scriptures"])


def _to_passage_out(p: ScripturePassage, lang: str) -> PassageOut:
    translation = next(
        (t.translated_text for t in p.translations if t.language_code == lang),
        p.translations[0].translated_text if p.translations else None,
    )
    transliteration = (
        p.transliterations[0].transliteration_text if p.transliterations else None
    )
    return PassageOut(
        id=p.id,
        canonical_ref=p.canonical_ref,
        passage_type=p.passage_type,
        order_index=p.order_index,
        adhyaya_number=p.adhyaya_number,
        shloka_number=p.shloka_number,
        ang_number=p.ang_number,
        raag_name=p.raag_name,
        shabad_number=p.shabad_number,
        mahalla=p.mahalla,
        original_text=p.original_text,
        transliteration=transliteration,
        translation=translation,
        lines=[
            LineOut(line_number=l.line_number, original_text=l.original_text)
            for l in sorted(p.lines, key=lambda x: x.line_number)
        ],
    )


@router.get("/languages")
async def list_languages(db: AsyncSession = Depends(get_db)):
    rows = (
        await db.execute(
            text(
                "SELECT code, name, native_name, script_name FROM scripture_languages ORDER BY name"
            )
        )
    ).mappings().all()
    return [dict(r) for r in rows]


@router.get("", response_model=list[ScriptureOut])
async def list_scriptures(db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Scripture).order_by(Scripture.name))
    return [
        ScriptureOut(
            id=s.id,
            slug=s.slug,
            name=s.name,
            native_name=s.native_name,
            tradition=s.tradition,
            structure_type=s.structure_type,
            description=s.description,
        )
        for s in result.scalars().all()
    ]


@router.get("/gita/chapters", response_model=list[ChapterOut])
async def list_gita_chapters(db: AsyncSession = Depends(get_db)):
    scripture = (
        await db.execute(select(Scripture).where(Scripture.slug == "bhagavad_gita"))
    ).scalar_one_or_none()
    if not scripture:
        raise HTTPException(status_code=404, detail="Bhagavad Gita not found.")

    chapters = (
        await db.execute(
            select(ScriptureChapter)
            .where(ScriptureChapter.scripture_id == scripture.id)
            .order_by(ScriptureChapter.chapter_number)
        )
    ).scalars().all()

    return [
        ChapterOut(
            id=c.id,
            chapter_number=c.chapter_number,
            unit_type=c.unit_type,
            title=c.title,
            native_title=c.native_title,
            summary=c.summary,
        )
        for c in chapters
    ]


@router.get("/gita/chapters/{adhyaya}/shlokas", response_model=list[PassageOut])
async def get_gita_shlokas(
    adhyaya: int,
    lang: str = Query(default="en"),
    db: AsyncSession = Depends(get_db),
):
    scripture = (
        await db.execute(select(Scripture).where(Scripture.slug == "bhagavad_gita"))
    ).scalar_one_or_none()
    if not scripture:
        raise HTTPException(status_code=404, detail="Bhagavad Gita not found.")

    passages = (
        await db.execute(
            select(ScripturePassage)
            .where(
                ScripturePassage.scripture_id == scripture.id,
                ScripturePassage.adhyaya_number == adhyaya,
            )
            .options(
                selectinload(ScripturePassage.lines),
                selectinload(ScripturePassage.translations),
                selectinload(ScripturePassage.transliterations),
            )
            .order_by(ScripturePassage.shloka_number)
        )
    ).scalars().all()

    return [_to_passage_out(p, lang) for p in passages]


@router.get("/gurbani/angs/{ang}", response_model=list[PassageOut])
async def get_gurbani_ang(
    ang: int,
    lang: str = Query(default="en"),
    db: AsyncSession = Depends(get_db),
):
    scripture = (
        await db.execute(
            select(Scripture).where(Scripture.slug == "sri_guru_granth_sahib")
        )
    ).scalar_one_or_none()
    if not scripture:
        raise HTTPException(
            status_code=404, detail="Sri Guru Granth Sahib Ji not found."
        )

    passages = (
        await db.execute(
            select(ScripturePassage)
            .where(
                ScripturePassage.scripture_id == scripture.id,
                ScripturePassage.ang_number == ang,
            )
            .options(
                selectinload(ScripturePassage.lines),
                selectinload(ScripturePassage.translations),
                selectinload(ScripturePassage.transliterations),
            )
            .order_by(ScripturePassage.shabad_number, ScripturePassage.order_index)
        )
    ).scalars().all()

    return [_to_passage_out(p, lang) for p in passages]


@router.get("/gurbani/raags", response_model=list[str])
async def list_gurbani_raags(db: AsyncSession = Depends(get_db)):
    scripture = (
        await db.execute(
            select(Scripture).where(Scripture.slug == "sri_guru_granth_sahib")
        )
    ).scalar_one_or_none()
    if not scripture:
        return []

    rows = (
        await db.execute(
            select(ScripturePassage.raag_name)
            .where(
                ScripturePassage.scripture_id == scripture.id,
                ScripturePassage.raag_name.is_not(None),
            )
            .distinct()
            .order_by(ScripturePassage.raag_name)
        )
    ).scalars().all()
    return list(rows)
