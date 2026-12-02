"""Generate original, tiny synth sounds for the graybox build."""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

RATE = 22_050
OUT = Path(__file__).resolve().parents[1] / "audio"
OUT.mkdir(exist_ok=True)


def write_wav(name: str, samples: list[float]) -> None:
    with wave.open(str(OUT / name), "wb") as target:
        target.setnchannels(1)
        target.setsampwidth(2)
        target.setframerate(RATE)
        target.writeframes(
            b"".join(struct.pack("<h", int(max(-1.0, min(1.0, sample)) * 32767)) for sample in samples)
        )


def tone(frequency: float, duration: float, volume: float = 0.23) -> list[float]:
    count = int(duration * RATE)
    values: list[float] = []
    for i in range(count):
        t = i / RATE
        envelope = min(1.0, i / (RATE * 0.012)) * min(1.0, (count - i) / (RATE * 0.07))
        wave_value = math.sin(2 * math.pi * frequency * t) + 0.18 * math.sin(4 * math.pi * frequency * t)
        values.append(volume * envelope * wave_value)
    return values


def sound(name: str, notes: list[tuple[float, float]], volume: float = 0.24) -> None:
    samples: list[float] = []
    for frequency, duration in notes:
        samples.extend(tone(frequency, duration, volume))
    write_wav(name, samples)


sound("terminal.wav", [(440, 0.09), (660, 0.12)], 0.19)
sound("success.wav", [(392, 0.10), (523.25, 0.10), (784, 0.20)], 0.23)
sound("error.wav", [(247, 0.11), (196, 0.18)], 0.17)
sound("damage.wav", [(170, 0.07), (110, 0.15)], 0.23)
sound("boss_hit.wav", [(330, 0.08), (440, 0.08), (659, 0.27)], 0.25)
sound("victory.wav", [(392, 0.12), (523.25, 0.12), (659.25, 0.12), (784, 0.38)], 0.25)
sound("pulse.wav", [(587.33, 0.05), (880, 0.06)], 0.14)
sound("parry.wav", [(1318.5, 0.05), (1760, 0.14)], 0.2)
sound("dash.wav", [(220, 0.04), (330, 0.05)], 0.12)
sound("shield.wav", [(523.25, 0.05), (392, 0.05), (261.63, 0.12)], 0.2)
sound("cell.wav", [(784, 0.05), (1046.5, 0.08)], 0.15)
sound("warning.wav", [(880, 0.06), (880, 0.06)], 0.12)
sound("reprogram.wav", [(261.63, 0.07), (392, 0.07), (523.25, 0.07), (659.25, 0.16)], 0.21)


def music(name: str, melody: list[float], bass: list[float], intensity: float) -> None:
    duration = 8.0
    count = int(duration * RATE)
    samples: list[float] = []
    for i in range(count):
        t = i / RATE
        step = int(t / 0.5) % len(melody)
        beat_phase = t % 0.5
        note = melody[step]
        low = bass[int(t / 2.0) % len(bass)]
        gate = min(1.0, beat_phase / 0.02) * min(1.0, (0.40 - beat_phase) / 0.09) if beat_phase < 0.40 else 0.0
        lead = math.sin(2 * math.pi * note * t) * gate * 0.10
        drone = math.sin(2 * math.pi * low * t) * 0.10
        pulse = math.sin(2 * math.pi * 55 * t) * max(0.0, 1.0 - (t % 0.5) * 9.0) * intensity
        samples.append((lead + drone + pulse) * 0.52)
    write_wav(name, samples)


music("explore.wav", [261.63, 329.63, 392.0, 329.63, 293.66, 329.63, 440.0, 392.0], [130.81, 146.83, 164.81, 146.83], 0.035)
music("boss.wav", [220.0, 261.63, 293.66, 261.63, 196.0, 261.63, 329.63, 293.66], [110.0, 98.0, 123.47, 98.0], 0.10)

print(f"Generated {len(list(OUT.glob('*.wav')))} WAV assets in {OUT}")
