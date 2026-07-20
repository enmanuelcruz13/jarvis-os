# JARVIS OS

## Resumen

JARVIS OS es un asistente de IA para Android con interfaz futurista inspirada en Iron Man.

## Estructura

- **Backend**: Python + FastAPI + SQLAlchemy + OpenAI
- **Frontend**: Flutter + Riverpod + GoRouter + Animaciones custom
- **Comunicación**: WebSockets en tiempo real
- **Base de datos**: SQLite (migrable a PostgreSQL)

## Módulos

1. **Chat** - Conversación con IA
2. **Voz** - STT/TTS + wake word
3. **IA** - OpenAI + herramientas + memoria
4. **Memoria** - Contexto persistente
5. **Calendario** - Eventos
6. **Recordatorios** - Alertas
7. **Notificaciones** - Push local
8. **Archivos** - Lectura/análisis
9. **Cámara** - Análisis de imágenes
10. **Internet** - Búsqueda web
11. **Automatización** - Acciones automáticas
12. **Perfil** - Configuración usuario

## Inicio Rápido

### Backend
```bash
cd backend
pip install -r requirements.txt
cp .env.example .env
python -m app
```

### Frontend
```bash
cd frontend
flutter pub get
flutter run
```

## Requisitos

- Python 3.12+
- Flutter 3.16+
- OpenAI API key (opcional, preparado para modelos locales)
