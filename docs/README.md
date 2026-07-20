# JARVIS OS

Asistente de inteligencia artificial para Android inspirado en JARVIS de Iron Man.

## Arquitectura

```
jarvis_os/
├── backend/          # FastAPI + Python
│   └── app/
│       ├── api/      # Routes y WebSocket
│       ├── core/     # Config, DB, Security
│       ├── models/   # SQLAlchemy + Pydantic
│       └── modules/  # AI, Voice, Memory, Tools...
├── frontend/         # Flutter
│   └── lib/
│       ├── core/     # Theme, Router, Services
│       ├── features/ # Home, Chat, Settings...
│       ├── shared/   # Models, Providers, Widgets
│       └── animations/
├── tests/
└── docs/
```

## Backend

### Instalación

```bash
cd backend
python -m venv venv
venv\Scripts\activate   # Windows
pip install -r requirements.txt
cp .env.example .env    # Configurar API keys
python -m app
```

### Endpoints

| Método | Ruta | Descripción |
|--------|------|-------------|
| GET | /api/v1/health | Estado del servidor |
| POST | /api/v1/users | Crear usuario |
| POST | /api/v1/chat | Enviar mensaje |
| GET | /api/v1/conversations | Listar conversaciones |
| GET | /api/v1/conversations/:id/messages | Mensajes |
| POST | /api/v1/reminders | Crear recordatorio |
| GET | /api/v1/memory | Memoria del usuario |
| GET | /api/v1/tools | Herramientas disponibles |
| WS | /ws | WebSocket en tiempo real |

### WebSocket

```json
{"type": "chat", "message": "Hola Jarvis"}
{"type": "voice", "audio": "<base64>"}
{"type": "ping"}
```

## Frontend

### Instalación

```bash
cd frontend
flutter pub get
flutter run
```

### Stack

- Flutter + Material 3
- Riverpod (estado)
- GoRouter (navegación)
- Custom animations (círculo JARVIS, partículas, ondas)
- WebSocket (comunicación en tiempo real)

## Módulos Backend

| Módulo | Responsabilidad |
|--------|-----------------|
| `ai` | Cliente OpenAI, prompts, análisis |
| `voice` | STT, TTS, detección wake word |
| `memory` | Memoria persistente de usuario |
| `chat` | Servicio de conversación |
| `tools` | Registro y ejecución de herramientas |
| `reminders` | Recordatorios |
| `calendar` | Calendario |
| `notifications` | Notificaciones push |
| `files` | Gestión de archivos |
| `camera` | Análisis de imágenes |
| `web` | Búsqueda y scraping web |
| `automation` | Automatizaciones |
| `profile` | Perfil de usuario |

## Seguridad

- API keys en `.env` (nunca en código)
- JWT para autenticación (preparado)
- CORS configurado
- Input validation con Pydantic

## Próximos Pasos

1. Autenticación completa (login/registro)
2. Integración con modelos locales (Llama)
3. Funciones de cámara en tiempo real
4. Notificaciones push nativas
5. Packaged app para Android
