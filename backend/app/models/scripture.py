import uuid
from datetime import datetime, timezone

from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, String, Text
from sqlalchemy.dialects.postgresql import JSONB, UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class Scripture(Base):
    __tablename__ = "scriptures"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    slug: Mapped[str] = mapped_column(String(64), unique=True, nullable=False)
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    native_name: Mapped[str] = mapped_column(String(255), nullable=False)
    tradition: Mapped[str] = mapped_column(String(64), nullable=False)
    structure_type: Mapped[str] = mapped_column(String(64), nullable=False)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=lambda: datetime.now(timezone.utc)
    )


class ScriptureChapter(Base):
    __tablename__ = "scripture_chapters"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    scripture_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("scriptures.id", ondelete="CASCADE")
    )
    chapter_number: Mapped[int] = mapped_column(Integer, nullable=False)
    unit_type: Mapped[str] = mapped_column(String(32), nullable=False, default="adhyaya")
    title: Mapped[str | None] = mapped_column(String(255), nullable=True)
    native_title: Mapped[str | None] = mapped_column(String(255), nullable=True)
    summary: Mapped[str | None] = mapped_column(Text, nullable=True)
    metadata_: Mapped[dict] = mapped_column("metadata", JSONB, default=dict)


class ScripturePassage(Base):
    __tablename__ = "scripture_passages"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    scripture_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("scriptures.id", ondelete="CASCADE")
    )
    chapter_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True), ForeignKey("scripture_chapters.id", ondelete="SET NULL")
    )
    canonical_ref: Mapped[str] = mapped_column(String(120), nullable=False)
    passage_type: Mapped[str] = mapped_column(String(32), nullable=False)
    order_index: Mapped[int] = mapped_column(Integer, nullable=False)

    # Gita-specific
    adhyaya_number: Mapped[int | None] = mapped_column(Integer, nullable=True)
    shloka_number: Mapped[int | None] = mapped_column(Integer, nullable=True)

    # Gurbani-specific
    ang_number: Mapped[int | None] = mapped_column(Integer, nullable=True)
    raag_name: Mapped[str | None] = mapped_column(String(120), nullable=True)
    shabad_number: Mapped[int | None] = mapped_column(Integer, nullable=True)
    mahalla: Mapped[str | None] = mapped_column(String(64), nullable=True)

    original_text: Mapped[str] = mapped_column(Text, nullable=False)
    metadata_: Mapped[dict] = mapped_column("metadata", JSONB, default=dict)

    lines: Mapped[list["ScriptureLine"]] = relationship(
        back_populates="passage", cascade="all, delete-orphan"
    )
    translations: Mapped[list["Translation"]] = relationship(
        back_populates="passage", cascade="all, delete-orphan"
    )
    transliterations: Mapped[list["Transliteration"]] = relationship(
        back_populates="passage", cascade="all, delete-orphan"
    )


class ScriptureLine(Base):
    __tablename__ = "scripture_lines"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    passage_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("scripture_passages.id", ondelete="CASCADE")
    )
    line_number: Mapped[int] = mapped_column(Integer, nullable=False)
    original_text: Mapped[str] = mapped_column(Text, nullable=False)

    passage: Mapped["ScripturePassage"] = relationship(back_populates="lines")


class Translation(Base):
    __tablename__ = "translations"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    passage_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("scripture_passages.id", ondelete="CASCADE")
    )
    language_code: Mapped[str] = mapped_column(String(16), nullable=False)
    translated_text: Mapped[str] = mapped_column(Text, nullable=False)
    is_verified: Mapped[bool] = mapped_column(Boolean, default=False)

    passage: Mapped["ScripturePassage"] = relationship(back_populates="translations")


class Transliteration(Base):
    __tablename__ = "transliterations"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    passage_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("scripture_passages.id", ondelete="CASCADE")
    )
    script_scheme: Mapped[str] = mapped_column(String(64), default="IAST")
    transliteration_text: Mapped[str] = mapped_column(Text, nullable=False)
    is_verified: Mapped[bool] = mapped_column(Boolean, default=False)

    passage: Mapped["ScripturePassage"] = relationship(
        back_populates="transliterations"
    )
