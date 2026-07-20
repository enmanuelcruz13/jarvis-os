from datetime import datetime, timedelta


class CalendarService:
    async def get_events(self, date: datetime | None = None) -> list[dict]:
        target = date or datetime.utcnow()
        return [
            {
                "title": "Día actual",
                "date": target.strftime("%Y-%m-%d"),
                "day_of_week": target.strftime("%A"),
            }
        ]

    async def create_event(
        self, title: str, start: datetime, end: datetime, description: str = ""
    ) -> dict:
        return {
            "title": title,
            "start": start.isoformat(),
            "end": end.isoformat(),
            "description": description,
            "created": True,
        }

    async def get_next_events(self, days: int = 7) -> list[dict]:
        now = datetime.utcnow()
        return []

    async def parse_date_from_text(self, text: str) -> datetime | None:
        text_lower = text.lower()
        now = datetime.utcnow()

        if "hoy" in text_lower:
            return now
        elif "mañana" in text_lower:
            return now + timedelta(days=1)
        elif "pasado mañana" in text_lower:
            return now + timedelta(days=2)
        elif "próxima semana" in text_lower:
            return now + timedelta(weeks=1)

        return None


calendar_service = CalendarService()
