import json
import asyncio
from fastapi import WebSocket, WebSocketDisconnect
from sqlalchemy import select
from app.core.database import async_session_factory
from app.modules.chat.service import ChatService
from app.modules.voice.tts import tts_engine
from app.modules.voice.stt import stt_engine
from app.modules.memory.manager import MemoryManager
from app.models.models import User


class ConnectionManager:
    def __init__(self):
        self.active_connections: list[WebSocket] = []

    async def connect(self, websocket: WebSocket):
        await websocket.accept()
        self.active_connections.append(websocket)

    def disconnect(self, websocket: WebSocket):
        if websocket in self.active_connections:
            self.active_connections.remove(websocket)

    async def send_personal(self, websocket: WebSocket, data: dict):
        await websocket.send_json(data)

    async def broadcast(self, data: dict):
        for connection in self.active_connections:
            try:
                await connection.send_json(data)
            except Exception:
                pass


manager = ConnectionManager()


async def websocket_endpoint(websocket: WebSocket):
    await manager.connect(websocket)
    await manager.send_personal(websocket, {
        "type": "connected",
        "message": "JARVIS OS conectado. Esperando comandos...",
    })

    try:
        while True:
            data = await websocket.receive_json()
            msg_type = data.get("type", "chat")

            async with async_session_factory() as db:
                stmt = select(User).limit(1)
                result = await db.execute(stmt)
                user = result.scalar_one_or_none()

                if not user:
                    user = User(username="default", display_name="Usuario")
                    db.add(user)
                    await db.flush()

                if msg_type == "chat":
                    await _handle_chat(websocket, db, user, data)
                elif msg_type == "voice":
                    await _handle_voice(websocket, db, user, data)
                elif msg_type == "wake_word":
                    await _handle_wake_word(websocket, data)
                elif msg_type == "ping":
                    await manager.send_personal(websocket, {"type": "pong"})
                else:
                    await manager.send_personal(websocket, {
                        "type": "error",
                        "message": f"Tipo de mensaje no reconocido: {msg_type}",
                    })

    except WebSocketDisconnect:
        manager.disconnect(websocket)
    except Exception as e:
        await manager.send_personal(websocket, {
            "type": "error",
            "message": f"Error de conexión: {str(e)}",
        })
        manager.disconnect(websocket)


async def _handle_chat(websocket: WebSocket, db, user, data):
    await manager.send_personal(websocket, {"type": "thinking"})

    service = ChatService(db)
    response = await service.process_message(
        user_id=user.id,
        content=data.get("message", ""),
        conversation_id=data.get("conversation_id"),
        voice_response=data.get("voice_response", False),
    )

    await manager.send_personal(websocket, {
        "type": "response",
        "data": response,
    })


async def _handle_voice(websocket: WebSocket, db, user, data):
    audio_b64 = data.get("audio", "")

    await manager.send_personal(websocket, {"type": "processing_voice"})

    text = await stt_engine.transcribe(audio_b64)

    if not text:
        await manager.send_personal(websocket, {
            "type": "voice_error",
            "message": "No se pudo reconocer el audio.",
        })
        return

    await manager.send_personal(websocket, {
        "type": "transcription",
        "text": text,
    })

    await manager.send_personal(websocket, {"type": "thinking"})

    service = ChatService(db)
    response = await service.process_message(
        user_id=user.id,
        content=text,
        conversation_id=data.get("conversation_id"),
        voice_response=True,
    )

    await manager.send_personal(websocket, {
        "type": "response",
        "data": response,
    })


async def _handle_wake_word(websocket: WebSocket, data):
    text = data.get("text", "")
    detected = stt_engine.detect_wake_word(text)

    await manager.send_personal(websocket, {
        "type": "wake_word_result",
        "detected": detected,
        "text": text,
    })
