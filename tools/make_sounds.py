#!/usr/bin/env python3
"""Generates the game sound effects (app/assets/sounds/*.wav).

Style: bright casual mobile game ("juicy"): plucked harp notes, glissandos,
bubbly pops, brass stabs, sparkles and coin showers. Everything is
synthesised here, so there is no licence to worry about. All notes sit on a
pentatonic scale, so any combination sounds right.
Run:  python3 tools/make_sounds.py
"""
import os
import wave

import numpy as np
from scipy.signal import butter, lfilter

SR = 44100
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "app/assets/sounds")
rng = np.random.default_rng(7)

# C major pentatonic (Hz)
C4, D4, E4, G4, A4 = 261.63, 293.66, 329.63, 392.00, 440.00
C5, D5, E5, G5, A5 = 523.25, 587.33, 659.25, 783.99, 880.00
B5 = 987.77
C6, D6, E6, G6, A6 = 1046.50, 1174.66, 1318.51, 1567.98, 1760.00
C7, E7, G7 = 2093.00, 2637.02, 3135.96


def t(dur):
    return np.arange(int(SR * dur)) / SR


def env(dur, decay, attack=0.003):
    x = t(dur)
    a = np.minimum(1.0, x / attack)
    return a * np.exp(-x / decay)


def lowpass(x, hz):
    b, a = butter(2, hz / (SR / 2), "low")
    return lfilter(b, a, x)


def highpass(x, hz):
    b, a = butter(2, hz / (SR / 2), "high")
    return lfilter(b, a, x)


def marimba(freq, dur=0.5, vel=1.0):
    """Wooden bar: fundamental plus a fast-dying 4th partial and a click."""
    x = t(dur)
    body = np.sin(2 * np.pi * freq * x) * env(dur, dur * 0.35)
    over = 0.45 * np.sin(2 * np.pi * freq * 4.0 * x) * env(dur, 0.05)
    over2 = 0.15 * np.sin(2 * np.pi * freq * 9.2 * x) * env(dur, 0.02)
    return vel * (body + over + over2)


def bell(freq, dur=0.9, vel=1.0):
    """Soft glassy bell: FM with a decaying index."""
    x = t(dur)
    index = 2.6 * np.exp(-x / 0.18)
    mod = np.sin(2 * np.pi * freq * 3.5 * x)
    car = np.sin(2 * np.pi * freq * x + index * mod)
    shimmer = 0.25 * np.sin(2 * np.pi * freq * 2.0 * x) * env(dur, 0.3)
    return vel * (car * env(dur, dur * 0.4, 0.002) + shimmer)


def woodblock(freq=1900, dur=0.07, vel=1.0):
    x = t(dur)
    f = freq * (1 + 0.15 * np.exp(-x / 0.004))
    return vel * np.sin(2 * np.pi * f * x) * env(dur, 0.012, 0.0008)


def kick(dur=0.35, vel=1.0):
    x = t(dur)
    f = 45 + 130 * np.exp(-x / 0.03)
    phase = 2 * np.pi * np.cumsum(f) / SR
    return vel * np.sin(phase) * env(dur, 0.12, 0.001)


def noise(dur, decay, lo=None, hi=None, vel=1.0):
    n = rng.standard_normal(int(SR * dur))
    if hi:
        n = highpass(n, hi)
    if lo:
        n = lowpass(n, lo)
    return vel * n * env(dur, decay, 0.001)


def sweep(f0, f1, dur, decay, vel=1.0):
    x = t(dur)
    f = f0 + (f1 - f0) * (x / dur) ** 0.6
    phase = 2 * np.pi * np.cumsum(f) / SR
    return vel * np.sin(phase) * env(dur, decay, 0.002)


def place(total, parts):
    out = np.zeros(int(SR * total))
    for start, w in parts:
        i = int(SR * start)
        n = min(len(w), len(out) - i)
        if n > 0:
            out[i:i + n] += w[:n]
    return out


_ir_cache = {}


def reverb(x, wet=0.25, size=0.5):
    key = size
    if key not in _ir_cache:
        n = int(SR * size)
        ir = rng.standard_normal(n) * np.exp(-np.arange(n) / (SR * size * 0.28))
        ir = lowpass(ir, 6000)
        _ir_cache[key] = ir / np.sqrt(np.sum(ir ** 2))
    tail = np.convolve(x, _ir_cache[key])[: len(x) + int(SR * size)]
    dry = np.pad(x, (0, len(tail) - len(x)))
    return (1 - wet) * dry + wet * tail * 0.9


def finish(x, peak=0.78):
    x = np.tanh(1.2 * x)  # gentle limiter
    x = x / (np.max(np.abs(x)) + 1e-9) * peak
    fade = int(SR * 0.012)
    x[-fade:] *= np.linspace(1, 0, fade)
    # trim silence at the end
    idx = np.where(np.abs(x) > 0.002)[0]
    if len(idx):
        x = x[: idx[-1] + int(SR * 0.02)]
    return x


def save(name, x):
    pcm = (finish(x) * 32767).astype("<i2")
    with wave.open(os.path.join(OUT, f"{name}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print(f"{name:8s} {len(pcm) / SR:4.2f}s")




def pluck(freq, dur=0.5, vel=1.0):
    """Bright harp / kalimba pluck: harmonics that die at different speeds."""
    x = t(dur)
    out = np.zeros_like(x)
    for k, amp in enumerate([1.0, 0.55, 0.35, 0.22, 0.14, 0.09], start=1):
        out += amp * np.sin(2 * np.pi * freq * k * x) * env(dur, dur * 0.5 / k ** 0.8, 0.001)
    click = noise(0.01, 0.003, hi=4000)
    out[: len(click)] += 0.25 * click
    return vel * out * 0.6


def brass(freq, dur=0.8, vel=1.0):
    """Warm synth brass stab: two slightly detuned saws, soft filter."""
    x = t(dur)
    out = np.zeros_like(x)
    for det in (0.997, 1.003):
        for k in range(1, 9):
            out += np.sin(2 * np.pi * freq * det * k * x) / k
    out = lowpass(out, 2800)
    swell = np.minimum(1.0, x / 0.03) * np.exp(-x / (dur * 0.55))
    return vel * 0.35 * out * swell


def whoosh(dur=0.4, up=True, vel=1.0):
    n = rng.standard_normal(int(SR * dur))
    n = highpass(lowpass(n, 6000), 500)
    x = t(dur)
    shape = np.sin(np.pi * (x / dur) ** (0.7 if up else 1.4)) ** 2
    return vel * n * shape * 0.7


def boing(f0, f1, dur=0.3, vel=1.0):
    x = t(dur)
    f = f0 + (f1 - f0) * x / dur + 12 * np.sin(2 * np.pi * 14 * x)
    return vel * np.sin(2 * np.pi * np.cumsum(f) / SR) * env(dur, dur * 0.5, 0.003)


def clink(freq=2900, dur=0.18, vel=1.0):
    x = t(dur)
    return vel * (np.sin(2 * np.pi * freq * x) + 0.6 * np.sin(2 * np.pi * freq * 1.505 * x)) * env(dur, 0.05, 0.0008)


def harp_gliss(notes, start, gap, vel=0.7):
    return [(start + i * gap, pluck(f, 0.7, vel * (0.7 + 0.3 * i / max(1, len(notes) - 1)))) for i, f in enumerate(notes)]


def sparkles(n, start, span, vel=0.25):
    pool = [C6, E6, G6, A6, C7, E7, G7]
    return [(start + rng.random() * span, bell(pool[rng.integers(len(pool))], 0.45, vel * (0.5 + rng.random() * 0.5))) for _ in range(n)]


def coins(n, start, span, vel=0.35):
    return [(start + rng.random() * span, clink(2400 + rng.random() * 1500, 0.2, vel * (0.5 + rng.random() * 0.5))) for _ in range(n)]


PENTA_UP = [C5, D5, E5, G5, A5, C6, D6, E6, G6, A6, C7]

os.makedirs(OUT, exist_ok=True)

# Button: a juicy little "bloop" with a sparkle.
save("tap", reverb(place(0.25, [(0, sweep(1150, 640, 0.07, 0.035, 0.9)), (0.01, pluck(E6, 0.18, 0.45))]), 0.12, 0.2))

# Message sent: a bubble going up.
save("pop", reverb(place(0.4, [(0, sweep(480, 1700, 0.09, 0.05, 0.95)), (0.07, pluck(C7, 0.2, 0.5))]), 0.15, 0.25))

# The letter spins: a ratchet with a rising pitch and a whoosh, then a harp
# sweep, a bright bell and a rain of sparkles when it lands.
parts = [(0, whoosh(1.9, True, 0.35))]
time, gap = 0.0, 0.05
for i in range(22):
    parts.append((time, woodblock(900 + i * 55, 0.06, 0.7)))
    time += gap
    gap *= 1.05
land = time + 0.05
parts += harp_gliss(PENTA_UP[:9], land, 0.035, 0.7)
parts += [(land + 0.28, bell(C6, 1.2, 0.8)), (land + 0.28, bell(G6, 1.0, 0.45))]
parts += sparkles(8, land + 0.3, 0.7, 0.22)
save("draw", reverb(place(land + 1.8, parts), 0.3, 0.7))

# Round starts: three quick plucks, a whoosh and a brass stab.
save("start", reverb(place(1.3, [
    (0.00, pluck(C5, 0.4, 0.8)), (0.08, pluck(E5, 0.4, 0.8)), (0.16, pluck(G5, 0.4, 0.85)),
    (0.00, whoosh(0.3, True, 0.35)),
    (0.26, brass(C5, 0.7, 0.7)), (0.26, brass(E5, 0.7, 0.55)), (0.26, brass(G5, 0.7, 0.55)), (0.26, brass(C6, 0.7, 0.5)),
] + harp_gliss([C6, E6, G6, C7], 0.30, 0.04, 0.5) + sparkles(5, 0.4, 0.5, 0.2)), 0.3, 0.6))

# STOP: a downward whoosh, a zap, a big impact and a low brass hit.
save("stop", reverb(place(0.9, [
    (0.00, whoosh(0.18, False, 0.5)), (0.00, sweep(1800, 220, 0.16, 0.06, 0.45)),
    (0.14, kick(0.45, 1.0)), (0.14, noise(0.15, 0.04, lo=9000, hi=1200, vel=0.6)),
    (0.14, brass(G4 / 2, 0.45, 0.8)), (0.14, bell(A5, 0.4, 0.25)),
]), 0.22, 0.4))

# Last seconds: a crisp wooden tick.
save("tick", place(0.1, [(0, woodblock(2300, 0.08, 1.0)), (0, noise(0.01, 0.003, hi=4000, vel=0.2))]))

# A good answer: a quick rising harp run, like a match-3 combo.
save("correct", reverb(place(1.3, [
    (0.00, pluck(G5, 0.5, 0.8)), (0.07, pluck(C6, 0.5, 0.85)),
    (0.14, pluck(E6, 0.6, 0.9)), (0.21, pluck(G6, 0.8, 0.95)),
    (0.21, bell(C7, 0.8, 0.35)),
] + sparkles(4, 0.25, 0.4, 0.2)), 0.3, 0.5))

# A wrong answer: a friendly "boing" and two soft notes going down.
save("wrong", reverb(place(0.8, [
    (0.00, boing(420, 190, 0.28, 0.7)),
    (0.10, marimba(G4, 0.4, 0.55)), (0.24, marimba(E4, 0.5, 0.55)),
]), 0.2, 0.4))

# Victory: cymbal swell, brass fanfare, harp sweep, sparkles and a coin shower.
swell = noise(0.5, 10, hi=3500, vel=0.4) * np.linspace(0, 1, int(SR * 0.5)) ** 2
save("win", reverb(place(3.4, [
    (0.00, swell),
    (0.00, pluck(C5, 0.5, 0.7)), (0.10, pluck(E5, 0.5, 0.7)), (0.20, pluck(G5, 0.5, 0.75)), (0.30, pluck(C6, 0.6, 0.8)),
    (0.50, brass(C5, 1.4, 0.8)), (0.50, brass(E5, 1.4, 0.6)), (0.50, brass(G5, 1.4, 0.6)), (0.50, brass(C6, 1.4, 0.55)),
    (0.50, kick(0.4, 0.7)), (0.50, bell(C6, 1.8, 0.5)), (0.50, bell(G6, 1.6, 0.35)),
] + harp_gliss(PENTA_UP, 0.55, 0.05, 0.6) + sparkles(14, 0.7, 1.6, 0.22) + coins(22, 0.8, 1.5, 0.3)), 0.35, 0.9))

# Defeat: a soft cartoon "womp", gentle, not sad.
save("lose", reverb(place(1.5, [
    (0.00, boing(330, 150, 0.55, 0.6)),
    (0.18, marimba(D5, 0.6, 0.6)), (0.38, marimba(C5, 0.6, 0.6)), (0.58, marimba(A4, 0.9, 0.65)),
]), 0.3, 0.6))

# New message: a cute two-bubble "bloop-bloop".
save("message", reverb(place(0.9, [
    (0.00, sweep(800, 1500, 0.06, 0.04, 0.8)), (0.03, pluck(E6, 0.3, 0.6)),
    (0.14, sweep(1000, 1900, 0.06, 0.04, 0.8)), (0.17, pluck(A6, 0.4, 0.6)),
]), 0.25, 0.45))

# Recording starts: a small rising whoosh and a pluck.
save("record", place(0.35, [(0, whoosh(0.12, True, 0.3)), (0.04, sweep(600, 1300, 0.08, 0.05, 0.6)), (0.09, pluck(E6, 0.22, 0.5))]))
