import json
import asyncio
from datetime import datetime
from fastapi import APIRouter, Depends, WebSocket, WebSocketDisconnect
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.models.schemas import (
    ChatRequest, ChatResponse, ConversationCreate, ConversationResponse,
    MessageResponse, ReminderCreate, ReminderResponse,
    UserCreate, UserResponse, VoiceResponse, HealthResponse,
)
from app.modules.chat.service import ChatService
from app.modules.voice.tts import tts_engine
from app.modules.voice.stt import stt_engine
from app.modules.reminders.service import ReminderService
from app.modules.memory.manager import MemoryManager
from app.modules.profile.service import ProfileService
from app.modules.files.service import file_service
from app.modules.camera.service import camera_service
from app.modules.web.service import web_service
from app.modules.automation.service import automation_service
from app.modules.tools.registry import registry
from app.models.models import User, Conversation, Message, Reminder
from sqlalchemy import select

router = APIRouter()
start_time = datetime.utcnow()


@router.get("/health", response_model=HealthResponse)
async def health_check():
    uptime = (datetime.utcnow() - start_time).total_seconds()
    return HealthResponse(status="online", version="1.0.0", uptime=uptime)


@router.post("/users", response_model=UserResponse)
async def create_user(data: UserCreate, db: AsyncSession = Depends(get_db)):
    user = User(username=data.username, display_name=data.display_name)
    db.add(user)
    await db.flush()
    return user


@router.get("/users/{user_id}", response_model=UserResponse)
async def get_user(user_id: str, db: AsyncSession = Depends(get_db)):
    service = ProfileService(db)
    user = await service.get_profile(user_id)
    if not user:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail="Usuario no encontrado")
    return user


@router.post("/chat", response_model=ChatResponse)
async def chat(request: ChatRequest, db: AsyncSession = Depends(get_db)):
    stmt = select(User).limit(1)
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()

    if not user:
        user = User(username="default", display_name="Usuario")
        db.add(user)
        await db.flush()

    service = ChatService(db)
    response = await service.process_message(
        user_id=user.id,
        content=request.message,
        conversation_id=request.conversation_id,
        voice_response=request.voice_response,
    )
    return ChatResponse(**response)


@router.post("/voice/synthesize", response_model=VoiceResponse)
async def synthesize_voice(text: str):
    audio_b64, duration_ms = await tts_engine.synthesize(text)
    return VoiceResponse(audio_base64=audio_b64, text=text, duration_ms=duration_ms)


@router.post("/voice/transcribe")
async def transcribe_voice(audio_base64: str):
    text = await stt_engine.transcribe(audio_base64)
    return {"text": text, "wake_word_detected": stt_engine.detect_wake_word(text)}


@router.get("/conversations")
async def list_conversations(db: AsyncSession = Depends(get_db)):
    stmt = select(Conversation).order_by(Conversation.updated_at.desc()).limit(20)
    result = await db.execute(stmt)
    conversations = result.scalars().all()
    return [ConversationResponse.model_validate(c) for c in conversations]


@router.get("/conversations/{conversation_id}/messages")
async def get_messages(conversation_id: str, db: AsyncSession = Depends(get_db)):
    stmt = (
        select(Message)
        .where(Message.conversation_id == conversation_id)
        .order_by(Message.created_at)
    )
    result = await db.execute(stmt)
    messages = result.scalars().all()
    return [MessageResponse.model_validate(m) for m in messages]


@router.post("/reminders", response_model=ReminderResponse)
async def create_reminder(data: ReminderCreate, db: AsyncSession = Depends(get_db)):
    stmt = select(User).limit(1)
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()
    if not user:
        from fastapi import HTTPException
        raise HTTPException(status_code=400, detail="No hay usuario configurado")

    service = ReminderService(db)
    reminder = await service.create(
        user_id=user.id,
        title=data.title,
        description=data.description,
        remind_at=data.remind_at,
        is_recurring=data.is_recurring,
        recurrence_rule=data.recurrence_rule,
    )
    return reminder


@router.get("/reminders")
async def list_reminders(db: AsyncSession = Depends(get_db)):
    stmt = select(User).limit(1)
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()
    if not user:
        return []

    service = ReminderService(db)
    reminders = await service.get_all(user.id)
    return [ReminderResponse.model_validate(r) for r in reminders]


@router.put("/reminders/{reminder_id}/complete")
async def complete_reminder(reminder_id: str, db: AsyncSession = Depends(get_db)):
    service = ReminderService(db)
    success = await service.complete(reminder_id)
    return {"success": success}


@router.delete("/reminders/{reminder_id}")
async def delete_reminder(reminder_id: str, db: AsyncSession = Depends(get_db)):
    service = ReminderService(db)
    success = await service.delete(reminder_id)
    return {"success": success}


@router.get("/tools")
async def list_tools():
    return registry.list_tools()


@router.post("/files/analyze")
async def analyze_file(file_path: str):
    result = await file_service.analyze_file(file_path)
    return {"analysis": result}


@router.post("/camera/analyze")
async def analyze_camera_image(image_base64: str, prompt: str | None = None):
    result = await camera_service.analyze_image(image_base64, prompt)
    return {"analysis": result}


@router.post("/web/fetch")
async def fetch_web_content(url: str):
    content = await web_service.fetch_url(url)
    return {"content": content}


@router.get("/memory")
async def get_memory(db: AsyncSession = Depends(get_db)):
    stmt = select(User).limit(1)
    result = await db.execute(stmt)
    user = result.scalar_one_or_none()
    if not user:
        return []

    memory = MemoryManager(db)
    return await memory.get_context(user.id)


@router.get("/automations")
async def list_automations():
    return [a.__dict__ for a in automation_service.get_all()]
