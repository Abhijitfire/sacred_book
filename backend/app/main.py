from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1 import (
    admin,
    ai_study,
    auth,
    discover,
    health,
    library,
    scriptures,
    search,
    subscriptions,
)
from app.core.config import get_settings

settings = get_settings()

is_prod = settings.app_env.lower() == "production"

app = FastAPI(
    title=settings.app_name,
    version="0.1.0",
    description="Backend API for Sacred Scroll (Bhagavad Gita & Sri Guru Granth Sahib Ji).",
    docs_url=None if is_prod else "/docs",
    redoc_url=None if is_prod else "/redoc",
    openapi_url=None if is_prod else "/openapi.json",
)


@app.middleware("http")
async def add_security_headers(request, call_next):
    response = await call_next(request)
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["Referrer-Policy"] = "no-referrer"
    return response

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(health.router, prefix="/api/v1")
app.include_router(auth.router, prefix="/api/v1")
app.include_router(scriptures.router, prefix="/api/v1")
app.include_router(search.router, prefix="/api/v1")
app.include_router(library.router, prefix="/api/v1")
app.include_router(ai_study.router, prefix="/api/v1")
app.include_router(discover.router, prefix="/api/v1")
app.include_router(subscriptions.router, prefix="/api/v1")
app.include_router(admin.router, prefix="/api/v1")
