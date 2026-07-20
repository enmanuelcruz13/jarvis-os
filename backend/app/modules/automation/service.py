import asyncio
from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum


class TriggerType(str, Enum):
    TIME = "time"
    EVENT = "event"
    COMMAND = "command"


class ActionType(str, Enum):
    SEND_MESSAGE = "send_message"
    SET_REMINDER = "set_reminder"
    RUN_SCRIPT = "run_script"
    OPEN_APP = "open_app"
    CUSTOM = "custom"


@dataclass
class Automation:
    id: str
    name: str
    description: str
    trigger_type: TriggerType
    trigger_config: dict
    actions: list[dict]
    enabled: bool = True
    created_at: datetime = field(default_factory=datetime.utcnow)
    last_run: datetime | None = None


class AutomationService:
    def __init__(self):
        self._automations: dict[str, Automation] = {}

    def create(self, automation: Automation) -> Automation:
        self._automations[automation.id] = automation
        return automation

    def get_all(self) -> list[Automation]:
        return list(self._automations.values())

    def get(self, automation_id: str) -> Automation | None:
        return self._automations.get(automation_id)

    def delete(self, automation_id: str) -> bool:
        if automation_id in self._automations:
            del self._automations[automation_id]
            return True
        return False

    def toggle(self, automation_id: str) -> bool:
        automation = self._automations.get(automation_id)
        if automation:
            automation.enabled = not automation.enabled
            return True
        return False

    async def execute(self, automation_id: str) -> str:
        automation = self._automations.get(automation_id)
        if not automation:
            return "Automatización no encontrada."
        if not automation.enabled:
            return "Automatización deshabilitada."

        results = []
        for action in automation.actions:
            action_type = action.get("type")
            if action_type == "send_message":
                results.append(f"Mensaje enviado: {action.get('message', '')}")
            elif action_type == "set_reminder":
                results.append(f"Recordatorio creado: {action.get('title', '')}")
            elif action_type == "open_app":
                results.append(f"Aplicación abierta: {action.get('package', '')}")
            else:
                results.append(f"Acción '{action_type}' ejecutada.")

        automation.last_run = datetime.utcnow()
        return "\n".join(results)


automation_service = AutomationService()
