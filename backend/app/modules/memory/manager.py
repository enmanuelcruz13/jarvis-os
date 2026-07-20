from datetime import datetime
from sqlalchemy import select, delete
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.models import ConversationMemory
from app.core.config import settings


class MemoryManager:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def store(self, user_id: str, key: str, value: str, importance: int = 1):
        stmt = select(ConversationMemory).where(
            ConversationMemory.user_id == user_id,
            ConversationMemory.key == key,
        )
        result = await self.db.execute(stmt)
        existing = result.scalar_one_or_none()

        if existing:
            existing.value = value
            existing.importance = importance
            existing.last_accessed = datetime.utcnow()
        else:
            memory = ConversationMemory(
                user_id=user_id,
                key=key,
                value=value,
                importance=importance,
            )
            self.db.add(memory)

        await self.db.flush()

    async def recall(self, user_id: str, key: str) -> str | None:
        stmt = select(ConversationMemory).where(
            ConversationMemory.user_id == user_id,
            ConversationMemory.key == key,
        )
        result = await self.db.execute(stmt)
        memory = result.scalar_one_or_none()

        if memory:
            memory.last_accessed = datetime.utcnow()
            await self.db.flush()
            return memory.value

        return None

    async def get_context(self, user_id: str, limit: int | None = None) -> list[dict]:
        max_items = limit or settings.MEMORY_CONTEXT_WINDOW
        stmt = (
            select(ConversationMemory)
            .where(ConversationMemory.user_id == user_id)
            .order_by(
                ConversationMemory.importance.desc(),
                ConversationMemory.last_accessed.desc(),
            )
            .limit(max_items)
        )
        result = await self.db.execute(stmt)
        memories = result.scalars().all()

        return [{"key": m.key, "value": m.value} for m in memories]

    async def forget(self, user_id: str, key: str) -> bool:
        stmt = delete(ConversationMemory).where(
            ConversationMemory.user_id == user_id,
            ConversationMemory.key == key,
        )
        result = await self.db.execute(stmt)
        await self.db.flush()
        return result.rowcount > 0

    async def forget_all(self, user_id: str):
        stmt = delete(ConversationMemory).where(
            ConversationMemory.user_id == user_id
        )
        await self.db.execute(stmt)
        await self.db.flush()

    async def search(self, user_id: str, query: str) -> list[dict]:
        stmt = select(ConversationMemory).where(
            ConversationMemory.user_id == user_id,
            ConversationMemory.key.contains(query)
            | ConversationMemory.value.contains(query),
        )
        result = await self.db.execute(stmt)
        memories = result.scalars().all()

        return [{"key": m.key, "value": m.value, "importance": m.importance} for m in memories]
