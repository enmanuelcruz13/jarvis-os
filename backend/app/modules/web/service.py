import httpx
from bs4 import BeautifulSoup


class WebService:
    async def fetch_url(self, url: str, max_length: int = 5000) -> str:
        async with httpx.AsyncClient() as client:
            try:
                response = await client.get(url, timeout=15, follow_redirects=True)
                response.raise_for_status()
                soup = BeautifulSoup(response.text, "html.parser")

                for tag in soup(["script", "style", "nav", "footer", "header"]):
                    tag.decompose()

                text = soup.get_text(separator="\n", strip=True)
                return text[:max_length] if text else "No se encontró contenido."
            except Exception as e:
                return f"Error accediendo a la URL: {str(e)}"

    async def search_and_summarize(self, query: str) -> str:
        from app.modules.tools.builtin import web_search
        return await web_search(query)


web_service = WebService()
