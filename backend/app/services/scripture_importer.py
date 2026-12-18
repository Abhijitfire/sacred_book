"""
Verified Scripture Import Interface.

Provides a structured, auditable pipeline for importing licensed Bhagavad Gita
and Sri Guru Granth Sahib Ji datasets into PostgreSQL.
"""

from dataclasses import dataclass
from typing import Protocol


@dataclass(frozen=True)
class SourceAttribution:
    title: str
    author_or_translator: str
    license_type: str
    attribution_text: str
    source_url: str | None = None
    is_verified: bool = False


class ScriptureImporter(Protocol):
    """Protocol for tradition-specific verified scripture importers."""

    def validate_source(self, source: SourceAttribution) -> bool:
        ...

    async def import_from_json(self, file_path: str, source: SourceAttribution) -> int:
        ...
