from pydantic import BaseModel, Field
from datetime import datetime


class UserCreate(BaseModel):
    username: str = Field(..., min_length=3, max_length=50)
    display_name: str = Field(..., min_length=1, max_length=100)


class UserResponse(BaseModel):
    id: str
    username: str
    display_name: str
    avatar_url: str | None
    preferred_language: str
    voice_enabled: bool
    created_at: datetime

    class Config:
        from_attributes = True


class ConversationCreate(BaseModel):
    title: str = "Nueva conversación"


class ConversationResponse(BaseModel):
    id: str
    title: str
    is_active: bool
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class MessageCreate(BaseModel):
    content: str = Field(..., min_length=1, max_length=10000)
    role: str = "user"


class MessageResponse(BaseModel):
    id: str
    role: str
    content: str
    audio_path: str | None
    tokens_used: int
    created_at: datetime

    class Config:
        from_attributes = True


class ChatRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=10000)
    conversation_id: str | None = None
    voice_response: bool = False


class ChatResponse(BaseModel):
    response: str
    conversation_id: str
    message_id: str
    audio_url: str | None = None
    tokens_used: int = 0


class ReminderCreate(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    description: str | None = None
    remind_at: datetime
    is_recurring: bool = False
    recurrence_rule: str | None = None


class ReminderResponse(BaseModel):
    id: str
    title: str
    description: str | None
    remind_at: datetime
    is_completed: bool
    is_recurring: bool
    created_at: datetime

    class Config:
        from_attributes = True


class VoiceResponse(BaseModel):
    audio_base64: str
    text: str
    duration_ms: int


class HealthResponse(BaseModel):
    status: str
    version: str
    uptime: float
