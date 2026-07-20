import httpx
from app.modules.tools.registry import registry, Tool


async def web_search(query: str) -> str:
    async with httpx.AsyncClient() as client:
        try:
            response = await client.get(
                "https://api.duckduckgo.com/",
                params={"q": query, "format": "json", "no_html": 1},
                timeout=10,
            )
            data = response.json()
            results = []
            if data.get("AbstractText"):
                results.append(data["AbstractText"])
            for topic in data.get("RelatedTopics", [])[:5]:
                if isinstance(topic, dict) and "Text" in topic:
                    results.append(topic["Text"])
            return "\n".join(results) if results else "No se encontraron resultados relevantes."
        except Exception as e:
            return f"Error en la búsqueda: {str(e)}"


async def get_weather(city: str) -> str:
    async with httpx.AsyncClient() as client:
        try:
            response = await client.get(
                f"https://wttr.in/{city}?format=3&lang=es",
                timeout=10,
            )
            return response.text.strip()
        except Exception as e:
            return f"Error obteniendo clima: {str(e)}"


registry.register(Tool(
    name="web_search",
    description="Busca información en internet sobre un tema específico.",
    parameters={
        "type": "object",
        "properties": {
            "query": {"type": "string", "description": "La consulta de búsqueda"}
        },
        "required": ["query"],
    },
    function=web_search,
))

registry.register(Tool(
    name="get_weather",
    description="Obtiene el clima actual de una ciudad.",
    parameters={
        "type": "object",
        "properties": {
            "city": {"type": "string", "description": "Nombre de la ciudad"}
        },
        "required": ["city"],
    },
    function=get_weather,
))
