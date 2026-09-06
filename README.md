# Rutas Históricas de Cuba 1953–1967

Plataforma educativa para estudiar la Revolución Cubana (1953–1967) con **Cine Histórico Inmersivo** (3D + narración), mapas, realidad aumentada, líneas de tiempo, mapas conceptuales y diálogos con personajes históricos.

## Requisitos

- Ruby 3.3+, Rails 8, PostgreSQL 16 + PostGIS
- Python 3.10+ (solo para generar el audio)
- ffmpeg (solo para generar el audio)

## Puesta en marcha

```bash
bundle install
bin/rails db:prepare          # crea BD, migra y ejecuta el seed (60 escenas)
bin/rails server -p 3001
```

Abrir `http://localhost:3001`.

Para levantar todo de nuevo: `./levantar.sh` (lanza solo Rails).

## Cine Histórico Inmersivo

60 escenas de 1953–1967 organizadas por capítulos (Cap. 5: 1953–1958, Cap. 6: 1959–1967, Internacional).

- **Hub 3D** (`/recorridos`): mapa con 60 marcadores numerados, buscador y leyenda. Clic en un marcador vuela a la escena y permite reproducirla.
- **Reproductor** (`/recorridos/:id`): escenario 3D por tipo de entorno (ciudad, sierra, mar, campamento, fortaleza…), subtítulos, preguntas con puntos de gamificación y resultados.

### Audio (narración + ambientación)

El audio se genera **localmente con Piper TTS** (sin servicios en la nube) y queda en `public/audio/`:

| Contenido | Voz | Ubicación |
|---|---|---|
| Narrador | `es_ES-davefx-medium` | `public/audio/scenes/<posicion>/intro.mp3`, `narrative.mp3`, `<beat>.mp3` |
| Personajes | `es_ES-sharvard-medium` | `public/audio/scenes/<posicion>/<beat>.mp3` |
| Ambientación (40 s) | sintética (wav CC0-reemplazable) | `public/audio/ambient/<tipo>.wav` |

Instalación y regeneración:

```bash
# Una sola vez: instalar piper dentro del proyecto
python3 -m venv piper-tts/venv
piper-tts/venv/bin/pip install piper-tts
# Voces en piper-tts/voices/ (es_ES-davefx-medium.onnx(.json), es_ES-sharvard-medium.onnx(.json))
#   https://huggingface.co/rhasspy/piper-voices/tree/main/es/es_ES

# Regenerar audio
piper-tts/venv/bin/python piper-tts/generate_audio.py    # 326 MP3 (idempotente, omite existentes)
python3 piper-tts/generate_ambient.py                    # ambientaciones

# Logs
tail -f log/audio_generator.log
```

El reproductor usa los MP3 por beat; si falta un archivo o no hay audio, cae automáticamente a `speechSynthesis` del navegador. Ver `docs/pipeline_audio.md` (en la raíz del repositorio) para la especificación completa.

## Tests y lint

```bash
bin/rails test      # 22 tests, 108 aserciones
bundle exec rubocop # 0 ofensas
```

## Contenido histórico

- 60 escenas redactadas a partir del libro de Historia de Cuba (10mo grado), período 1953–1967.
- Escenas con `script` (beats con narrador/personajes), preguntas de evaluación y tipos de entorno para el escenario 3D.
- Datos fuente: `db/scenes_data.json` (semilla de la BD) y material del libro en `/tmp/opencode/libro10/` (extracción de PDF).

## Documentación del proyecto

En la raíz del repositorio (`../`): `PRD.md`, `TRD.md`, `UI.md`, `Flujo.md`, `Plan.md`, `Backend.md`, `AGENTS.md`, `docs/pipeline_audio.md`, `docs/evaluacion_stack.md`.
