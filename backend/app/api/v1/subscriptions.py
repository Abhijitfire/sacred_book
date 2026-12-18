from fastapi import APIRouter, Depends
from pydantic import BaseModel

from app.api.v1.auth import get_current_user
from app.models.user import User

router = APIRouter(prefix="/subscriptions", tags=["Subscriptions"])


class PurchaseVerifyRequest(BaseModel):
    provider: str  # 'google_play' | 'apple_app_store' | 'revenuecat'
    product_id: str
    receipt_token: str


@router.get("/status")
async def get_subscription_status(current_user: User = Depends(get_current_user)):
    return {
        "user_id": str(current_user.id),
        "tier": "free",
        "is_active": True,
        "note": "Sacred source texts remain free. Premium unlocks advanced AI study and offline packs.",
    }


@router.post("/verify")
async def verify_purchase(
    payload: PurchaseVerifyRequest,
    current_user: User = Depends(get_current_user),
):
    return {
        "user_id": str(current_user.id),
        "provider": payload.provider,
        "product_id": payload.product_id,
        "status": "pending_store_verification",
    }
