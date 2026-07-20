from datetime import datetime
from sqlalchemy import select, update, delete
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.models import Reminder


class ReminderService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def create(
        self,
        user_id: str,
        title: str,
        remind_at: datetime,
        description: str | None = None,
        is_recurring: bool = False,
        recurrence_rule: str | None = None,
    ) -> Reminder:
        reminder = Reminder(
            user_id=user_id,
            title=title,
            description=description,
            remind_at=remind_at,
            is_recurring=is_recurring,
            recurrence_rule=recurrence_rule,
        )
        self.db.add(reminder)
        await self.db.flush()
        return reminder

    async def get_pending(self, user_id: str) -> list[Reminder]:
        stmt = (
            select(Reminder)
            .where(
                Reminder.user_id == user_id,
                Reminder.is_completed == False,
                Reminder.remind_at <= datetime.utcnow(),
            )
            .order_by(Reminder.remind_at)
        )
        result = await self.db.execute(stmt)
        return list(result.scalars().all())

    async def get_all(self, user_id: str) -> list[Reminder]:
        stmt = (
            select(Reminder)
            .where(Reminder.user_id == user_id)
            .order_by(Reminder.remind_at.desc())
        )
        result = await self.db.execute(stmt)
        return list(result.scalars().all())

    async def complete(self, reminder_id: str) -> bool:
        stmt = (
            update(Reminder)
            .where(Reminder.id == reminder_id)
            .values(is_completed=True)
        )
        result = await self.db.execute(stmt)
        await self.db.flush()
        return result.rowcount > 0

    async def delete(self, reminder_id: str) -> bool:
        stmt = delete(Reminder).where(Reminder.id == reminder_id)
        result = await self.db.execute(stmt)
        await self.db.flush()
        return result.rowcount > 0
