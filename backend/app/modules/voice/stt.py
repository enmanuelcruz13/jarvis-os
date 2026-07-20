import base64
import tempfile
import os
import speech_recognition as sr
from app.core.config import settings


class SpeechToText:
    def __init__(self):
        self.recognizer = sr.Recognizer()
        self.language = settings.STT_LANGUAGE

    async def transcribe(self, audio_base64: str) -> str:
        audio_bytes = base64.b64decode(audio_base64)

        with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp_file:
            tmp_file.write(audio_bytes)
            tmp_path = tmp_file.name

        try:
            with sr.AudioFile(tmp_path) as source:
                audio_data = self.recognizer.record(source)

            text = self.recognizer.recognize_google(audio_data, language=self.language)
            return text
        except sr.UnknownValueError:
            return ""
        except sr.RequestError as e:
            raise Exception(f"Error en el servicio de reconocimiento: {str(e)}")
        finally:
            if os.path.exists(tmp_path):
                os.unlink(tmp_path)

    def detect_wake_word(self, text: str) -> bool:
        wake_words = ["hola jarvis", "hey jarvis", "jarvis", "oye jarvis"]
        text_lower = text.lower().strip()
        return any(word in text_lower for word in wake_words)


stt_engine = SpeechToText()
