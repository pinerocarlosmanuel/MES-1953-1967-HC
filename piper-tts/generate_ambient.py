#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Genera ambientaciones (sonido de fondo) por environment_type, como WAV mono 22.05 kHz.
Uso: python3 piper-tts/generate_ambient.py
Salida: public/audio/ambient/<type>.wav (40 s, apto para loop)
Sustituibles por grabaciones CC0 reales conservando el mismo nombre de archivo.
"""
import math
import os
import random
import struct
import wave

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(BASE, "public", "audio", "ambient")
SR = 22050
DUR = 40

random.seed(20260806)


def write_wav(path, samples):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        data = bytearray()
        for v in samples:
            v = max(-1.0, min(1.0, v))
            data += struct.pack("<h", int(v * 32767))
        w.writeframes(bytes(data))


def lowpass(prev, x, alpha):
    return prev + alpha * (x - prev)


def noise(n):
    return [random.uniform(-1, 1) for _ in range(n)]


def ocean():
    """Olas: ruido filtrado con modulación lenta de amplitud."""
    out, lp = [], 0.0
    phase = random.uniform(0, math.tau)
    for i in range(SR * DUR):
        t = i / SR
        wave_amp = 0.5 + 0.5 * math.sin(t * 0.35 + phase)
        lp = lowpass(lp, random.uniform(-1, 1), 0.04)
        break_env = math.exp(-2.0 * ((t + phase / 6.0) % 3.2) / 3.2)
        out.append(lp * (0.35 + 0.55 * wave_amp) * break_env * 0.85)
    return out


def wind(intensity=0.6):
    """Viento: ruido pasabajo con LFO lento."""
    out, lp = [], 0.0
    for i in range(SR * DUR):
        t = i / SR
        lfo = 0.5 + 0.5 * math.sin(t * 0.22 + random.uniform(0, 6))
        lp = lowpass(lp, random.uniform(-1, 1), 0.015)
        gust = 0.6 + 0.4 * math.sin(t * 0.09 + math.sin(t * 0.4) * 2.0)
        out.append(lp * lfo * gust * intensity * 0.8)
    return out


def crowd(intensity=0.5):
    """Multitud: murmullo pasabanda con oleadas aleatorias."""
    out, lp1, lp2 = [], 0.0, 0.0
    for i in range(SR * DUR):
        t = i / SR
        lp1 = lowpass(lp1, random.uniform(-1, 1), 0.12)
        lp2 = lowpass(lp2, lp1, 0.015)
        wave = 0.6 + 0.4 * math.sin(t * 0.13) * math.sin(t * 0.031)
        out.append((lp2 - lp1 * 0.6) * wave * intensity * 0.9)
    return out


def fire():
    """Campamento: chisporroteo de leña sobre viento suave."""
    out = [0.0] * (SR * DUR)
    crack = 0.35
    for _ in range(900):
        start = random.randint(0, SR * DUR - SR // 5)
        length = random.randint(40, 400)
        vol = random.uniform(0.15, 0.75)
        for j in range(length):
            if start + j < len(out):
                out[start + j] += (random.uniform(-1, 1) * (1 - j / length) * vol) * crack
    for i, v in enumerate(wind(0.35)):
        out[i] += v
    return out


def engines():
    """Internacional/puerto: zumbido grave de motores + viento."""
    out, lp = [], 0.0
    for i in range(SR * DUR):
        t = i / SR
        hum = 0.5 * math.sin(2 * math.pi * 55 * t) + 0.25 * math.sin(2 * math.pi * 110.5 * t + 0.7)
        lp = lowpass(lp, random.uniform(-1, 1), 0.02)
        phase = 0.5 + 0.5 * math.sin(t * 0.08)
        out.append((hum * 0.6 + lp * 0.5) * (0.55 + 0.45 * phase) * 0.5)
    return out


def city():
    """Ciudad: rumor de tráfico y sirenas lejanas moduladas."""
    out, lp = [], 0.0
    horn_t = random.randint(SR * 8, SR * 16)
    for i in range(SR * DUR):
        t = i / SR
        lp = lowpass(lp, random.uniform(-1, 1), 0.06)
        car = 0.5 + 0.5 * math.sin(t * 0.05 + math.sin(t * 0.11) * 3.0)
        distant_siren = 0.0
        if i > horn_t and i < horn_t + SR * 2:
            ph = (i - horn_t) / SR
            distant_siren = 0.18 * math.sin(2 * math.pi * (430 + 140 * math.sin(ph * 4.0)) * ph)
        out.append(lp * car * 0.45 + distant_siren)
    return out


def school():
    """Escuela: murmullo de aula + campanilla ocasional."""
    out, lp1, lp2 = [], 0.0, 0.0
    for i in range(SR * DUR):
        t = i / SR
        lp1 = lowpass(lp1, random.uniform(-1, 1), 0.16)
        lp2 = lowpass(lp2, lp1, 0.02)
        chatter = (lp2 - lp1 * 0.55) * 0.7
        bell = 0.0
        if 0 < t % 12.0 < 0.6:
            bell = 0.12 * math.sin(2 * math.pi * 1400 * (t % 12.0))
        out.append(chatter + bell)
    return out


def battle_night():
    """Noche en campaña (fortaleza/moncada/refugio): insectos + viento."""
    out, lp = [], 0.0
    for i in range(SR * DUR):
        t = i / SR
        lp = lowpass(lp, random.uniform(-1, 1), 0.012)
        crickets = (0.05 * math.sin(2 * math.pi * 4200 * t) *
                    (0.5 + 0.5 * math.sin(2 * math.pi * 31 * t)))
        out.append(lp * 0.5 + crickets)
    return out


def plaza():
    return crowd(0.6)


def campo():
    """Campo: viento suave + pájaros lejanos."""
    out = [v * 0.8 for v in wind(0.5)]
    for _ in range(40):
        start = random.randint(0, SR * DUR - SR)
        for j in range(int(0.5 * SR)):
            t = j / SR
            out[start + j] += 0.10 * math.sin(2 * math.pi * (2400 + 200 * math.sin(t * 9)) * t) * (1 - j / (0.5 * SR))
    return out


def bosque():
    return [v * 0.85 for v in wind(0.45)]


GENERATORS = {
    "ciudad": city,
    "mar": ocean,
    "playa": ocean,
    "sierra": wind,
    "campamento": fire,
    "fortaleza": battle_night,
    "moncada": battle_night,
    "refugio": battle_night,
    "bosque": bosque,
    "escuela": school,
    "plaza": plaza,
    "palacio": plaza,
    "internacional": engines,
    "campo": campo,
}


def main():
    import json
    data = os.path.join(BASE, "db", "scenes_data.json")
    scenes = json.load(open(data, encoding="utf-8"))
    types = sorted({s["environment_type"] for s in scenes})
    print(f"Generando {len(types)} ambientaciones: {', '.join(types)}")
    for t in types:
        gen = GENERATORS.get(t)
        if not gen:
            print(f"  [SKIP] {t}: sin generador")
            continue
        path = os.path.join(OUT, f"{t}.wav")
        write_wav(path, gen())
        print(f"  [OK] {t}.wav")
    print("Listo.")


if __name__ == "__main__":
    main()
