#!/usr/bin/env python3
"""Generates the game sound effects (app/assets/sounds/*.wav).

Everything is synthesised here, so there is no licence to worry about:
marimba and FM-bell notes on a pentatonic scale (it never sounds wrong),
woodblock ticks, a kick for STOP, and a light reverb for a bit of space.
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


os.makedirs(OUT, exist_ok=True)

# A button press: a short wooden "tok", pleasant even when repeated.
save("tap", place(0.18, [(0, marimba(E6, 0.16, 0.8)), (0, noise(0.012, 0.004, hi=3000, vel=0.25))]))

# Message sent: a soft bubble.
save("pop", reverb(place(0.3, [(0, sweep(420, 1500, 0.09, 0.05, 1.0)), (0.06, marimba(G6, 0.14, 0.35))]), 0.15, 0.25))

# The letter spins like a slot machine, then lands on a chime.
ticks = []
time = 0.0
gap = 0.05
for i in range(22):
    ticks.append((time, woodblock(1500 + i * 45, 0.06, 0.7)))
    time += gap
    gap *= 1.05
land = time + 0.05
ticks += [(land, bell(C6, 0.9, 0.9)), (land + 0.02, bell(G6, 0.8, 0.5)), (land + 0.05, noise(0.25, 0.08, hi=6000, vel=0.07))]
save("draw", reverb(place(land + 1.0, ticks), 0.28, 0.6))

# Round starts: a rising arpeggio.
save("start", reverb(place(1.3, [
    (0.00, marimba(C5, 0.35, 0.8)), (0.09, marimba(E5, 0.35, 0.8)),
    (0.18, marimba(G5, 0.35, 0.85)), (0.27, bell(C6, 1.0, 0.95)),
    (0.27, bell(E6, 0.8, 0.35)),
]), 0.3, 0.55))

# STOP: a slap, a thump and a short low horn.
horn = lowpass(np.sign(np.sin(2 * np.pi * 196 * t(0.25))) * 0.5 + np.sin(2 * np.pi * 98 * t(0.25)), 1200) * env(0.25, 0.1, 0.004)
save("stop", reverb(place(0.7, [
    (0, kick(0.4, 1.0)), (0, noise(0.12, 0.03, lo=9000, hi=1500, vel=0.55)),
    (0.03, horn * 0.5), (0.05, bell(A5, 0.5, 0.3)),
]), 0.2, 0.35))

# Last seconds: a clean clock tick.
save("tick", place(0.1, [(0, woodblock(2300, 0.08, 1.0)), (0, noise(0.01, 0.003, hi=4000, vel=0.2))]))

# A good answer: two bright bells going up.
save("correct", reverb(place(1.2, [
    (0.00, bell(C6, 0.8, 0.9)), (0.10, bell(G6, 0.9, 0.85)),
    (0.10, bell(E7, 0.5, 0.18)),
]), 0.3, 0.5))

# A wrong answer: two soft low notes going down, gentle (never harsh).
save("wrong", reverb(place(0.7, [
    (0.00, marimba(G4, 0.35, 0.9)), (0.13, marimba(E4, 0.45, 0.9)),
]), 0.2, 0.4))

# Victory: a fanfare, a held chord and sparkles.
sparkle = [(0.55 + i * 0.07, bell(f, 0.5, 0.18)) for i, f in enumerate([C7, G6, E7, C7, G7, E7, G7])]
save("win", reverb(place(2.6, [
    (0.00, bell(C5, 0.6, 0.8)), (0.12, bell(E5, 0.6, 0.8)),
    (0.24, bell(G5, 0.6, 0.85)), (0.36, bell(C6, 0.7, 0.9)),
    (0.52, bell(C6, 1.8, 0.7)), (0.52, bell(E6, 1.8, 0.55)), (0.52, bell(G6, 1.8, 0.5)),
    (0.52, marimba(C5, 1.2, 0.6)), (0.52, kick(0.3, 0.4)),
] + sparkle), 0.35, 0.8))

# Defeat: a gentle descending "aww", soft and short, not sad.
save("lose", reverb(place(1.4, [
    (0.00, marimba(D5, 0.6, 0.8)), (0.20, marimba(C5, 0.6, 0.8)),
    (0.40, marimba(A4, 0.9, 0.85)), (0.40, marimba(E4, 0.9, 0.4)),
]), 0.3, 0.6))

# New message: a soft two-note "ding-dong".
save("message", reverb(place(0.9, [
    (0.00, bell(E6, 0.5, 0.8)), (0.13, bell(B5, 0.7, 0.85)),
]), 0.25, 0.45))

# Recording starts: a quick rising blip.
save("record", place(0.3, [(0, sweep(600, 1200, 0.08, 0.05, 0.7)), (0.07, bell(E6, 0.22, 0.5))]))
