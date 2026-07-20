import asyncio
from datetime import datetime
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.models import Conversation, Message, User
from app.modules.ai.client import ai_client
from app.modules.memory.manager import MemoryManager
from app.modules.voice.tts import tts_engine


class ChatService:
    def __init__(self, db: AsyncSession):
        self.db = db
        self.memory = MemoryManager(db)

    async def get_or_create_conversation(
        self, user_id: str, conversation_id: str | None = None
    ) -> Conversation:
        if conversation_id:
            stmt = select(Conversation).where(
                Conversation.id == conversation_id,
                Conversation.user_id == user_id,
            )
            result = await self.db.execute(stmt)
            conv = result.scalar_one_or_none()
            if conv:
                return conv

        conv = Conversation(user_id=user_id, title="Nueva conversación")
        self.db.add(conv)
        await self.db.flush()
        return conv

    async def get_conversation_history(
        self, conversation_id: str, limit: int = 50
    ) -> list[dict]:
        stmt = (
            select(Message)
            .where(Message.conversation_id == conversation_id)
            .order_by(Message.created_at.desc())
            .limit(limit)
        )
        result = await self.db.execute(stmt)
        messages = list(reversed(result.scalars().all()))

        return [{"role": m.role, "content": m.content} for m in messages]

    async def process_message(
        self,
        user_id: str,
        content: str,
        conversation_id: str | None = None,
        voice_response: bool = False,
    ) -> dict:
        conv = await self.get_or_create_conversation(user_id, conversation_id)

        user_message = Message(
            conversation_id=conv.id, role="user", content=content
        )
        self.db.add(user_message)
        await self.db.flush()

        history = await self.get_conversation_history(conv.id)
        memories = await self.memory.get_context(user_id)

        context_parts = []
        if memories:
            context_parts.append("Memoria del usuario:")
            for m in memories:
                context_parts.append(f"- {m['key']}: {m['value']}")
            context_parts.append("")

        messages = []
        if context_parts:
            messages.append({"role": "system", "content": "\n".join(context_parts)})
        messages.extend(history)

        response_text, tokens = await ai_client.chat(messages)

        ai_message = Message(
            conversation_id=conv.id,
            role="assistant",
            content=response_text,
            tokens_used=tokens,
        )
        self.db.add(ai_message)

        if conv.title == "Nueva conversación":
            conv.title = content[:100]
        conv.updated_at = datetime.utcnow()
        await self.db.flush()

        audio_url = None
        if voice_response:
            audio_b64, _ = await tts_engine.synthesize(response_text)
            audio_url = f"data:audio/mp3;base64,{audio_b64}"

        return {
            "response": response_text,
            "conversation_id": conv.id,
            "message_id": ai_message.id,
            "audio_url": audio_url,
            "tokens_used": tokens,
        }

    async def summarize_conversation(self, conversation_id: str) -> str:
        history = await self.get_conversation_history(conversation_id)
        full_text = "\n".join(
            [f"{m['role']}: {m['content']}" for m in history]
        )
        summary, _ = await ai_client.summarize(full_text)
        return summary
