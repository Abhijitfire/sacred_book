import uuid
from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.v1.auth import get_current_user
from app.core.database import get_db
from app.models.scripture import ScripturePassage
from app.models.user import User

router = APIRouter(prefix="/admin", tags=["Admin & Editorial Review"])

ALLOWED_ADMIN_ROLES = {
    "super_admin",
    "content_admin",
    "content_editor",
    "gita_reviewer",
    "sanskrit_reviewer",
    "gurbani_reviewer",
    "ai_reviewer",
    "marketing_admin",
    "support_admin",
    "finance_admin",
}


def require_admin(current_user: User = Depends(get_current_user)) -> User:
    if current_user.role not in ALLOWED_ADMIN_ROLES:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin or reviewer privileges required.",
        )
    return current_user


class EditorialDecision(BaseModel):
    entity_type: str
    entity_id: str
    decision: str  # 'approved' | 'rejected' | 'changes_requested'
    review_notes: str | None = None


class UserStatusUpdate(BaseModel):
    is_active: bool
    reason: str


@router.get("/analytics")
async def get_dashboard_analytics(
    admin: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    total_users = (await db.execute(select(func.count(User.id)))).scalar() or 0
    total_passages = (
        await db.execute(select(func.count(ScripturePassage.id)))
    ).scalar() or 0

    return {
        "total_registrations": total_users,
        "total_passages": total_passages,
        "daily_active_users": None,  # Unavailable until telemetry events table is populated
        "monthly_active_users": None,
        "premium_subscribers": 0,
        "subscription_revenue_usd": None,
        "ai_requests_today": 0,
        "ai_api_cost_usd": None,
        "pending_reviews": 0,
        "note": "Metrics marked null are not yet populated by telemetry.",
    }


@router.get("/users")
async def list_users(
    q: str | None = Query(default=None),
    limit: int = Query(default=25, ge=1, le=100),
    admin: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    stmt = select(User).order_by(User.created_at.desc()).limit(limit)
    if q:
        stmt = stmt.where(User.email.ilike(f"%{q}%"))
    users = (await db.execute(stmt)).scalars().all()
    return [
        {
            "id": str(u.id),
            "email": u.email,
            "role": u.role,
            "is_active": u.is_active,
            "is_email_verified": u.is_email_verified,
            "created_at": u.created_at.isoformat(),
        }
        for u in users
    ]


@router.patch("/users/{user_id}/status")
async def update_user_status(
    user_id: uuid.UUID,
    payload: UserStatusUpdate,
    admin: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    if admin.role not in {"super_admin", "support_admin"}:
        raise HTTPException(status_code=403, detail="Insufficient permissions.")
    user = (await db.execute(select(User).where(User.id == user_id))).scalar_one_or_none()
    if not user:
        raise HTTPException(status_code=404, detail="User not found.")
    user.is_active = payload.is_active
    await db.commit()
    return {"id": str(user.id), "is_active": user.is_active, "reason": payload.reason}


@router.get("/reviews/pending")
async def list_pending_reviews(admin: User = Depends(require_admin)):
    return {
        "reviewer": admin.email,
        "role": admin.role,
        "pending_items": [],
    }


@router.post("/reviews/decide")
async def submit_editorial_decision(
    payload: EditorialDecision,
    admin: User = Depends(require_admin),
):
    return {
        "entity_type": payload.entity_type,
        "entity_id": payload.entity_id,
        "decision": payload.decision,
        "reviewed_by": admin.email,
    }


@router.get("/audit-logs")
async def list_audit_logs(admin: User = Depends(require_admin)):
    return {
        "items": [],
        "note": "Audit log entries are recorded in content_audit_logs.",
    }
