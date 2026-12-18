import uuid
from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.v1.auth import get_current_user
from app.core.database import get_db
from app.models.library import Bookmark, ReadingProgress, UserNote
from app.models.user import User

router = APIRouter(prefix="/library", tags=["Personal Library"])


class BookmarkCreate(BaseModel):
    passage_id: uuid.UUID
    language_code: str = "en"


class NoteCreate(BaseModel):
    passage_id: uuid.UUID
    note_text: str = Field(min_length=1, max_length=5000)


class NoteUpdate(BaseModel):
    note_text: str = Field(min_length=1, max_length=5000)


@router.get("/bookmarks")
async def list_bookmarks(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    rows = (
        await db.execute(
            select(Bookmark)
            .where(Bookmark.user_id == current_user.id)
            .order_by(Bookmark.created_at.desc())
        )
    ).scalars().all()
    return [
        {
            "id": str(b.id),
            "passage_id": str(b.passage_id),
            "language_code": b.language_code,
            "created_at": b.created_at.isoformat(),
        }
        for b in rows
    ]


@router.post("/bookmarks", status_code=status.HTTP_201_CREATED)
async def create_bookmark(
    payload: BookmarkCreate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    bookmark = Bookmark(
        user_id=current_user.id,
        passage_id=payload.passage_id,
        language_code=payload.language_code,
    )
    db.add(bookmark)
    await db.commit()
    await db.refresh(bookmark)
    return {"id": str(bookmark.id), "passage_id": str(bookmark.passage_id)}


@router.delete("/bookmarks/{bookmark_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_bookmark(
    bookmark_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    row = (
        await db.execute(
            select(Bookmark).where(
                Bookmark.id == bookmark_id, Bookmark.user_id == current_user.id
            )
        )
    ).scalar_one_or_none()
    if not row:
        raise HTTPException(status_code=404, detail="Bookmark not found.")
    await db.delete(row)
    await db.commit()


@router.get("/notes")
async def list_notes(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    rows = (
        await db.execute(
            select(UserNote)
            .where(UserNote.user_id == current_user.id)
            .order_by(UserNote.updated_at.desc())
        )
    ).scalars().all()
    return [
        {
            "id": str(n.id),
            "passage_id": str(n.passage_id),
            "note_text": n.note_text,
            "updated_at": n.updated_at.isoformat(),
        }
        for n in rows
    ]


@router.post("/notes", status_code=status.HTTP_201_CREATED)
async def create_note(
    payload: NoteCreate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    note = UserNote(
        user_id=current_user.id,
        passage_id=payload.passage_id,
        note_text=payload.note_text,
    )
    db.add(note)
    await db.commit()
    await db.refresh(note)
    return {"id": str(note.id), "note_text": note.note_text}


@router.put("/notes/{note_id}")
async def update_note(
    note_id: uuid.UUID,
    payload: NoteUpdate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    note = (
        await db.execute(
            select(UserNote).where(
                UserNote.id == note_id, UserNote.user_id == current_user.id
            )
        )
    ).scalar_one_or_none()
    if not note:
        raise HTTPException(status_code=404, detail="Note not found.")
    note.note_text = payload.note_text
    await db.commit()
    return {"id": str(note.id), "note_text": note.note_text}


@router.delete("/notes/{note_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_note(
    note_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    note = (
        await db.execute(
            select(UserNote).where(
                UserNote.id == note_id, UserNote.user_id == current_user.id
            )
        )
    ).scalar_one_or_none()
    if not note:
        raise HTTPException(status_code=404, detail="Note not found.")
    await db.delete(note)
    await db.commit()


@router.get("/history")
async def get_reading_history(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    rows = (
        await db.execute(
            select(ReadingProgress)
            .where(ReadingProgress.user_id == current_user.id)
            .order_by(ReadingProgress.last_read_at.desc())
        )
    ).scalars().all()
    return [
        {
            "scripture_id": str(r.scripture_id),
            "passage_id": str(r.passage_id),
            "last_read_at": r.last_read_at.isoformat(),
        }
        for r in rows
    ]
