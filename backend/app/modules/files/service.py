import os
import aiofiles
from pathlib import Path
import tempfile


class FileService:
    def __init__(self, upload_dir: str = "uploads"):
        self.upload_dir = Path(upload_dir)
        self.upload_dir.mkdir(exist_ok=True)

    async def save_file(self, filename: str, content: bytes) -> str:
        file_path = self.upload_dir / filename
        async with aiofiles.open(file_path, "wb") as f:
            await f.write(content)
        return str(file_path)

    async def read_file(self, file_path: str) -> bytes:
        async with aiofiles.open(file_path, "rb") as f:
            return await f.read()

    async def read_text(self, file_path: str) -> str:
        async with aiofiles.open(file_path, "r", encoding="utf-8") as f:
            return await f.read()

    async def list_files(self, directory: str = ".") -> list[dict]:
        target = self.upload_dir / directory
        files = []
        for item in target.iterdir():
            files.append({
                "name": item.name,
                "path": str(item),
                "is_dir": item.is_dir(),
                "size": item.stat().st_size if item.is_file() else 0,
            })
        return files

    async def delete_file(self, file_path: str) -> bool:
        try:
            os.remove(file_path)
            return True
        except FileNotFoundError:
            return False

    def get_file_extension(self, filename: str) -> str:
        return Path(filename).suffix.lower()

    async def analyze_file(self, file_path: str) -> str:
        ext = self.get_file_extension(file_path)
        content = await self.read_text(file_path)

        if ext in [".txt", ".md", ".py", ".js", ".ts", ".dart", ".json", ".yaml", ".yml"]:
            preview = content[:3000]
            return f"Archivo {ext} ({len(content)} caracteres):\n\n{preview}"
        elif ext == ".pdf":
            return f"Archivo PDF detectado. Contenido no previsualizable directamente."
        else:
            return f"Archivo {ext} ({len(content)} bytes). Tipo no soportado para vista previa."


file_service = FileService()
