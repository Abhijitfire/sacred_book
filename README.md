# Sacred Scroll

**Ancient Wisdom. Deeper Understanding. Everyday Life.**

A production-oriented spiritual scripture application for studying the **Bhagavad Gita** and **Sri Guru Granth Sahib Ji**.

## Monorepo Structure
- `mobile/` — Flutter (Dart, Riverpod, GoRouter, Material 3)
- `backend/` — Python FastAPI, SQLAlchemy (async), PostgreSQL, JWT auth
- `admin/` — Next.js responsive editorial & admin dashboard
- `database/` — PostgreSQL schema migrations (`migrations/`) and sample development seeds (`seeds/`)
- `docs/` — Architecture, API, deployment, and [Content Licensing](docs/LICENSING.md)

## Quick Start
- **Flutter**: `cd mobile && flutter test`
- **Backend**: See `backend/.env.example` and run `uvicorn app.main:app --reload --port 8000`
