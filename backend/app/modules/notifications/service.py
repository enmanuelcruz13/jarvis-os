import asyncio
from datetime import datetime
from dataclasses import dataclass, field


@dataclass
class Notification:
    id: str
    title: str
    body: str
    type: str = "info"
    read: bool = False
    created_at: datetime = field(default_factory=datetime.utcnow)
    data: dict = field(default_factory=dict)


class NotificationService:
    def __init__(self):
        self._notifications: dict[str, list[Notification]] = {}
        self._subscribers: list[asyncio.Queue] = []

    async def send(self, user_id: str, title: str, body: str, type: str = "info", data: dict | None = None) -> Notification:
        import uuid
        notification = Notification(
            id=str(uuid.uuid4()),
            title=title,
            body=body,
            type=type,
            data=data or {},
        )

        if user_id not in self._notifications:
            self._notifications[user_id] = []
        self._notifications[user_id].append(notification)

        for queue in self._subscribers:
            await queue.put({"user_id": user_id, "notification": notification})

        return notification

    def get_unread(self, user_id: str) -> list[Notification]:
        if user_id not in self._notifications:
            return []
        return [n for n in self._notifications[user_id] if not n.read]

    def mark_read(self, user_id: str, notification_id: str) -> bool:
        if user_id not in self._notifications:
            return False
        for n in self._notifications[user_id]:
            if n.id == notification_id:
                n.read = True
                return True
        return False

    def subscribe(self) -> asyncio.Queue:
        queue: asyncio.Queue = asyncio.Queue()
        self._subscribers.append(queue)
        return queue

    def unsubscribe(self, queue: asyncio.Queue):
        if queue in self._subscribers:
            self._subscribers.remove(queue)


notification_service = NotificationService()
