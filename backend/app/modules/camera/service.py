import base64
from app.modules.ai.client import ai_client


class CameraService:
    async def analyze_image(self, image_base64: str, prompt: str | None = None) -> str:
        default_prompt = prompt or "Describe esta imagen en detalle. Identifica objetos, personas, texto, y cualquier información relevante."
        data_url = f"data:image/jpeg;base64,{image_base64}"
        response, _ = await ai_client.analyze_image(data_url, default_prompt)
        return response

    async def read_text_from_image(self, image_base64: str) -> str:
        data_url = f"data:image/jpeg;base64,{image_base64}"
        response, _ = await ai_client.analyze_image(
            data_url, "Extrae todo el texto visible de esta imagen. Devuelve solo el texto sin explicaciones adicionales."
        )
        return response

    async def describe_for_accessibility(self, image_base64: str) -> str:
        data_url = f"data:image/jpeg;base64,{image_base64}"
        response, _ = await ai_client.analyze_image(
            data_url, "Describe esta imagen de forma detallada para alguien que no puede verla."
        )
        return response


camera_service = CameraService()
