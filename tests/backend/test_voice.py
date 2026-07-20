import pytest
from app.modules.voice.stt import SpeechToText


def test_detect_wake_word():
    stt = SpeechToText()

    assert stt.detect_wake_word("Hola Jarvis, ¿cómo estás?") is True
    assert stt.detect_wake_word("Hey Jarvis") is True
    assert stt.detect_wake_word("Oye Jarvis, necesito ayuda") is True
    assert stt.detect_wake_word("¿Qué hora es?") is False
    assert stt.detect_wake_word("Buenos días") is False


def test_detect_wake_word_case_insensitive():
    stt = SpeechToText()

    assert stt.detect_wake_word("HOLA JARVIS") is True
    assert stt.detect_wake_word("hola jarvis") is True
    assert stt.detect_wake_word("Hola Jarvis") is True
