import asyncio
import json
from pathlib import Path

from sqlalchemy import select

from app.core.database import AsyncSessionLocal
from app.models.scripture import (
    Scripture,
    ScriptureChapter,
    ScripturePassage,
    Translation,
    Transliteration,
)

DATA_DIR = Path(__file__).resolve().parents[3] / "database" / "seeds" / "gita_dataset" / "data"


async def import_gita() -> None:
    chapters_data = json.loads((DATA_DIR / "chapters.json").read_text(encoding="utf-8"))
    verses_data = json.loads((DATA_DIR / "verse.json").read_text(encoding="utf-8"))
    translations_data = json.loads(
        (DATA_DIR / "translation.json").read_text(encoding="utf-8")
    )

    translations_by_verse: dict[int, list[dict]] = {}
    for t in translations_data:
        translations_by_verse.setdefault(t["verse_id"], []).append(t)

    async with AsyncSessionLocal() as db:
        scripture = (
            await db.execute(
                select(Scripture).where(Scripture.slug == "bhagavad_gita")
            )
        ).scalar_one_or_none()
        if not scripture:
            raise RuntimeError("Bhagavad Gita scripture row not found. Run seeds first.")

        chapter_map: dict[int, ScriptureChapter] = {}
        for ch in chapters_data:
            num = ch["chapter_number"]
            existing_ch = (
                await db.execute(
                    select(ScriptureChapter).where(
                        ScriptureChapter.scripture_id == scripture.id,
                        ScriptureChapter.unit_type == "adhyaya",
                        ScriptureChapter.chapter_number == num,
                    )
                )
            ).scalar_one_or_none()
            if not existing_ch:
                existing_ch = ScriptureChapter(
                    scripture_id=scripture.id,
                    chapter_number=num,
                    unit_type="adhyaya",
                    title=ch.get("name_translation"),
                    native_title=ch.get("name"),
                    summary=ch.get("chapter_summary"),
                )
                db.add(existing_ch)
                await db.flush()
            chapter_map[num] = existing_ch

        inserted = 0
        for v in verses_data:
            adhyaya = v["chapter_number"]
            shloka = v["verse_number"]
            canonical_ref = f"BG {adhyaya}.{shloka}"

            exists = (
                await db.execute(
                    select(ScripturePassage.id).where(
                        ScripturePassage.scripture_id == scripture.id,
                        ScripturePassage.canonical_ref == canonical_ref,
                    )
                )
            ).scalar_one_or_none()
            if exists:
                continue

            passage = ScripturePassage(
                scripture_id=scripture.id,
                chapter_id=chapter_map[adhyaya].id,
                canonical_ref=canonical_ref,
                passage_type="shloka",
                order_index=v.get("verse_order", shloka),
                adhyaya_number=adhyaya,
                shloka_number=shloka,
                original_text=v["text"].strip(),
            )
            db.add(passage)
            await db.flush()

            if v.get("transliteration"):
                db.add(
                    Transliteration(
                        passage_id=passage.id,
                        script_scheme="IAST",
                        transliteration_text=v["transliteration"].strip(),
                        is_verified=True,
                    )
                )

            for t in translations_by_verse.get(v["id"], []):
                lang_raw = (t.get("lang") or "").lower()
                lang_code = "hi" if lang_raw == "hindi" else "en" if lang_raw == "english" else None
                if lang_code and t.get("description"):
                    db.add(
                        Translation(
                            passage_id=passage.id,
                            language_code=lang_code,
                            translated_text=t["description"].strip(),
                            is_verified=True,
                        )
                    )
            inserted += 1

        await db.commit()
        print(f"Imported {len(chapter_map)} chapters and {inserted} Bhagavad Gita shlokas.")


if __name__ == "__main__":
    asyncio.run(import_gita())
