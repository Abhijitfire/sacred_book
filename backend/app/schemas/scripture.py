import uuid
from pydantic import BaseModel


class ScriptureOut(BaseModel):
    id: uuid.UUID
    slug: str
    name: str
    native_name: str
    tradition: str
    structure_type: str
    description: str | None = None


class ChapterOut(BaseModel):
    id: uuid.UUID
    chapter_number: int
    unit_type: str
    title: str | None = None
    native_title: str | None = None
    summary: str | None = None


class LineOut(BaseModel):
    line_number: int
    original_text: str


class PassageOut(BaseModel):
    id: uuid.UUID
    canonical_ref: str
    passage_type: str
    order_index: int
    adhyaya_number: int | None = None
    shloka_number: int | None = None
    ang_number: int | None = None
    raag_name: str | None = None
    shabad_number: int | None = None
    mahalla: str | None = None
    original_text: str
    transliteration: str | None = None
    translation: str | None = None
    lines: list[LineOut] = []
