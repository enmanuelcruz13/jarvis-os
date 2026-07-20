import base64
import tempfile
import os
from gtts import gTTS
from app.core.config import settings


class TextToSpeech:
    def __init__(self):
        self.language = settings.TTS_LANGUAGE

    async def synthesize(self, text: str) -> tuple[str, int]:
        with tempfile.NamedTemporaryFile(suffix=".mp3", delete=False) as tmp_file:
            tmp_path = tmp_file.name

        try:
            tts = gTTS(text=text, lang=self.language, slow=False)
            tts.save(tmp_path)

            with open(tmp_path, "rb") as f:
                audio_bytes = f.read()

            audio_b64 = base64.b64encode(audio_bytes).decode("utf-8")
            duration_ms = len(audio_bytes) // 16

            return audio_b64, duration_ms
        finally:
            if os.path.exists(tmp_path):
                os.unlink(tmp_path)


tts_engine = TextToSpeech()
