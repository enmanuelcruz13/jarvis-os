from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.models import User


class ProfileService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_profile(self, user_id: str) -> User | None:
        stmt = select(User).where(User.id == user_id)
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def update_profile(
        self,
        user_id: str,
        display_name: str | None = None,
        avatar_url: str | None = None,
        preferred_language: str | None = None,
        voice_enabled: bool | None = None,
    ) -> User | None:
        user = await self.get_profile(user_id)
        if not user:
            return None

        if display_name is not None:
            user.display_name = display_name
        if avatar_url is not None:
            user.avatar_url = avatar_url
        if preferred_language is not None:
            user.preferred_language = preferred_language
        if voice_enabled is not None:
            user.voice_enabled = voice_enabled

        await self.db.flush()
        return user
