from openai import AsyncOpenAI
from app.core.config import settings
from app.modules.ai.prompts import (
    JARVIS_SYSTEM_PROMPT,
    MAX_RESPONSE_TOKENS,
    TEMPERATURE,
)


class AIClient:
    def __init__(self):
        self.client = AsyncOpenAI(api_key=settings.OPENAI_API_KEY)
        self.model = settings.OPENAI_MODEL

    async def chat(
        self,
        messages: list[dict],
        system_prompt: str | None = None,
        temperature: float = TEMPERATURE,
        max_tokens: int = MAX_RESPONSE_TOKENS,
    ) -> tuple[str, int]:
        system_content = system_prompt or JARVIS_SYSTEM_PROMPT

        formatted_messages = [{"role": "system", "content": system_content}]
        formatted_messages.extend(messages)

        response = await self.client.chat.completions.create(
            model=self.model,
            messages=formatted_messages,
            temperature=temperature,
            max_tokens=max_tokens,
        )

        content = response.choices[0].message.content or ""
        tokens = response.usage.total_tokens if response.usage else 0

        return content, tokens

    async def analyze_image(
        self,
        image_url: str,
        prompt: str = "Describe esta imagen en detalle.",
    ) -> tuple[str, int]:
        messages = [
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": prompt},
                    {"type": "image_url", "image_url": {"url": image_url}},
                ],
            }
        ]

        response = await self.client.chat.completions.create(
            model="gpt-4o",
            messages=messages,
            max_tokens=MAX_RESPONSE_TOKENS,
        )

        content = response.choices[0].message.content or ""
        tokens = response.usage.total_tokens if response.usage else 0

        return content, tokens

    async def summarize(self, text: str) -> tuple[str, int]:
        messages = [
            {"role": "user", "content": f"Resume el siguiente texto de forma concisa y clara:\n\n{text}"}
        ]
        return await self.chat(messages, temperature=0.3)


ai_client = AIClient()
