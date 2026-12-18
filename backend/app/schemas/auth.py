import uuid
from pydantic import BaseModel, EmailStr, Field


class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    display_name: str | None = Field(default=None, max_length=120)
    preferred_scripture: str = Field(default="both", pattern="^(bhagavad_gita|sri_guru_granth_sahib|both)$")
    preferred_language: str = Field(default="en", min_length=2, max_length=16)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class RefreshTokenRequest(BaseModel):
    refresh_token: str


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class UserProfileResponse(BaseModel):
    id: uuid.UUID
    email: EmailStr
    display_name: str | None
    preferred_scripture: str
    preferred_language: str
    daily_goal_minutes: int
    is_email_verified: bool
    role: str
