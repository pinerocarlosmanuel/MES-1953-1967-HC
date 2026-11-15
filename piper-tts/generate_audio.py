#!/usr/bin/env python3
"""
Generador de audio del Cine Histórico Inmersivo.

Lee db/scenes_data.json y, por cada escena, sintetiza con Piper TTS:
  - intro.mp3           (script.intro, voz de narrador)
  - narrative.mp3       (narrative completa, voz de narrador)
  - b<idx>.mp3          (cada beat del script; voz de personaje si tiene speaker real,
                        sino voz de narrador). <idx> es 0-based y coincide con el beat
                        del reproductor (cine2d.js -> s._beats[st.beatIdx]).

Voces (en piper-tts/voices/):
  - es_MX-claude-high.onnx     -> narrador (LATAM, alta calidad)
  - es_ES-sharvard-medium.onnx -> personajes

Es idempotente: si el MP3 ya existe lo omite (usar --force para regenerar).
"""
import os
import sys
import json
import subprocess
import datetime

HERE = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(HERE)                      # rutas_historicas/
SCENES_JSON = os.path.join(PROJECT_ROOT, "db", "scenes_data.json")
AUDIO_ROOT = os.path.join(PROJECT_ROOT, "public", "audio", "scenes")
VOICES = os.path.join(PROJECT_ROOT, "piper-tts", "voices")
NARRATOR_MODEL = os.path.join(VOICES, "es_MX-claude-high.onnx")
CHAR_MODEL = os.path.join(VOICES, "es_ES-sharvard-medium.onnx")
PIPER = os.path.join(PROJECT_ROOT, "piper-tts", "venv", "bin", "piper")
LOG_PATH = os.path.join(PROJECT_ROOT, "log", "audio_generator.log")

FORCE = "--force" in sys.argv
NARRATOR_LIKE = {"narrador", "locutor", "pueblo", "voz", "none", "", "narración", "narrativa"}

# Voces por personaje (opcional): todos los diálogos usan sharvard por defecto.
def voice_for_beat(beat):
    sp = (beat.get("speaker") or "").strip().lower()
    if sp and sp not in NARRATOR_LIKE:
        return CHAR_MODEL, 1.0          # diálogo de personaje
    return NARRATOR_MODEL, 1.1          # narración lenta

def log(msg):
    line = "[%s] %s" % (datetime.datetime.now().strftime("%H:%M:%S"), msg)
    print(line, flush=True)
    try:
        os.makedirs(os.path.dirname(LOG_PATH), exist_ok=True)
        with open(LOG_PATH, "a", encoding="utf-8") as f:
            f.write(line + "\n")
    except Exception:
        pass

def synth_wav(text, model, out_wav, length_scale):
    if not text or not text.strip():
        return False
    try:
        p = subprocess.run(
            [PIPER, "--model", model, "--output_file", out_wav,
             "--length-scale", str(length_scale), "--noise-scale", "0.6",
             "--sentence-silence", "0.35"],
            input=text, text=True, capture_output=True, timeout=120)
    except Exception as e:
        log("  ERROR piper: %s" % e)
        return False
    return p.returncode == 0 and os.path.exists(out_wav)

def to_mp3(out_wav, out_mp3):
    try:
        subprocess.run(["ffmpeg", "-y", "-i", out_wav, "-codec:a", "libmp3lame",
                        "-q:a", "5", out_mp3], capture_output=True, timeout=120)
    except Exception:
        return False
    return os.path.exists(out_mp3)

def make_audio(text, model, out_mp3, length_scale):
    if os.path.exists(out_mp3) and os.path.getsize(out_mp3) > 1500 and not FORCE:
        return "skip"
    out_wav = out_mp3[:-4] + ".wav"
    if synth_wav(text, model, out_wav, length_scale):
        if to_mp3(out_wav, out_mp3):
            try: os.remove(out_wav)
            except Exception: pass
            return "ok"
        return "err-mp3"
    return "err-wav"

def main():
    if not os.path.exists(SCENES_JSON):
        log("ERROR: no existe %s" % SCENES_JSON)
        sys.exit(1)
    with open(SCENES_JSON, "r", encoding="utf-8") as f:
        scenes = json.load(f)
    log("Iniciando generación: %d escenas (FORCE=%s)" % (len(scenes), FORCE))
    total = {"ok": 0, "skip": 0, "err": 0}
    for sc in scenes:
        pos = sc.get("position")
        if pos is None:
            continue
        folder = os.path.join(AUDIO_ROOT, str(pos))
        os.makedirs(folder, exist_ok=True)
        title = sc.get("title", "")
        log("Escena %s: %s" % (pos, title))

        # intro + narrative (siempre narrador)
        if sc.get("script") and sc["script"].get("intro"):
            r = make_audio(sc["script"]["intro"], NARRATOR_MODEL,
                           os.path.join(folder, "intro.mp3"), 1.1)
            total["ok" if r == "ok" else ("skip" if r == "skip" else "err")] += 1
        if sc.get("narrative"):
            r = make_audio(sc["narrative"], NARRATOR_MODEL,
                           os.path.join(folder, "narrative.mp3"), 1.1)
            total["ok" if r == "ok" else ("skip" if r == "skip" else "err")] += 1

        # beats
        beats = (sc.get("script") or {}).get("beats") or []
        for i, beat in enumerate(beats):
            txt = beat.get("text") or beat.get("line") or beat.get("subtitle") or ""
            if not txt.strip():
                continue
            model, ls = voice_for_beat(beat)
            r = make_audio(txt, model, os.path.join(folder, "b%d.mp3" % i), ls)
            total["ok" if r == "ok" else ("skip" if r == "skip" else "err")] += 1
    log("FIN -> ok=%d skip=%d err=%d" % (total["ok"], total["skip"], total["err"]))

if __name__ == "__main__":
    main()
