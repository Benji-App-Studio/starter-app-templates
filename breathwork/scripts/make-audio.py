#!/usr/bin/env python3
"""Synthesizes every sound the app bundles: the breath cues and the two background loops.

Nothing is recorded or downloaded. Run it from the template folder:

    python3 scripts/make-audio.py

It writes WAV files to a temp folder and converts them to mono AAC (.m4a) in
Sources/Resources/Sounds with afconvert, which ships with macOS. Only the Python
standard library is used.
"""
import math
import os
import random
import struct
import subprocess
import tempfile
import wave

RATE = 44_100
OUT = os.path.join(os.path.dirname(__file__), "..", "Sources", "Resources", "Sounds")
TAU = 2 * math.pi


def write(name, samples, bitrate=96_000):
    """Normalizes to -3 dBFS, writes a WAV and converts it to AAC."""
    peak = max(abs(s) for s in samples) or 1.0
    gain = 0.707 / peak
    os.makedirs(OUT, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, name + ".wav")
        with wave.open(path, "wb") as f:
            f.setnchannels(1)
            f.setsampwidth(2)
            f.setframerate(RATE)
            f.writeframes(b"".join(struct.pack("<h", int(s * gain * 32767)) for s in samples))
        target = os.path.join(OUT, name + ".m4a")
        subprocess.run(
            ["afconvert", "-f", "m4af", "-d", "aac", "-b", str(bitrate), path, target],
            check=True,
        )
    print(f"{name}.m4a  {len(samples) / RATE:.1f} s")


def envelope(t, length, attack, release):
    """A smooth rise and fall, so no cue starts or ends with a click."""
    if t < attack:
        return 0.5 - 0.5 * math.cos(math.pi * t / attack)
    if t > length - release:
        return 0.5 - 0.5 * math.cos(math.pi * (length - t) / release)
    return 1.0


def glide(name, start_hz, end_hz, length):
    """A soft tone that slides between two notes: up for breathing in, down for breathing out."""
    samples = []
    phase = 0.0
    for i in range(int(length * RATE)):
        t = i / RATE
        mix = 0.5 - 0.5 * math.cos(math.pi * t / length)
        hz = start_hz + (end_hz - start_hz) * mix
        phase += TAU * hz / RATE
        tone = math.sin(phase) + 0.28 * math.sin(2 * phase) + 0.08 * math.sin(3 * phase)
        samples.append(tone * envelope(t, length, 0.22, 0.55))
    write(name, samples)


def bell(notes, length, spacing=0.0):
    """One or more struck notes with bell-like partials that ring out."""
    count = int(length * RATE)
    samples = [0.0] * count
    partials = [(1.0, 1.0, 1.0), (2.0, 0.42, 1.6), (2.76, 0.2, 2.4), (5.4, 0.07, 3.6)]
    for index, hz in enumerate(notes):
        offset = int(index * spacing * RATE)
        for i in range(offset, count):
            t = (i - offset) / RATE
            strike = min(1.0, t / 0.006)
            value = 0.0
            for ratio, level, decay in partials:
                value += level * math.exp(-t * 2.6 * decay) * math.sin(TAU * hz * ratio * t)
            samples[i] += value * strike
    fade = int(0.08 * RATE)
    for i in range(fade):
        samples[count - 1 - i] *= i / fade
    return samples


def tick(name):
    """The short blip of the 3-2-1 countdown."""
    length = 0.16
    samples = []
    for i in range(int(length * RATE)):
        t = i / RATE
        samples.append(math.sin(TAU * 880 * t) * math.exp(-t * 28) * min(1.0, t / 0.004))
    write(name, samples)


def tide(name, length=24.0, swell=8.0):
    """Filtered noise that rises and falls like slow surf. The ends are crossfaded so it loops."""
    random.seed(7)
    count = int(length * RATE)
    overlap = int(1.5 * RATE)
    raw = []
    low = 0.0
    lower = 0.0
    for i in range(count + overlap):
        white = random.uniform(-1, 1)
        low += 0.045 * (white - low)
        lower += 0.004 * (white - lower)
        t = i / RATE
        wave_level = 0.35 + 0.65 * (0.5 - 0.5 * math.cos(TAU * t / swell)) ** 1.6
        raw.append((low * 0.9 + lower * 2.2) * wave_level)
    samples = raw[:count]
    for i in range(overlap):
        mix = i / overlap
        samples[i] = raw[count + i] * (1 - mix) + raw[i] * mix
    write(name, samples, bitrate=80_000)


def drift(name, length=24.0):
    """A warm held chord. Every partial completes whole cycles in the loop, so it repeats seamlessly."""
    count = int(length * RATE)
    voices = [(110.0, 1.0), (164.81, 0.7), (220.0, 0.55), (277.18, 0.35), (329.63, 0.3), (440.0, 0.12)]
    samples = [0.0] * count
    for hz, level in voices:
        for detune, pan_rate in ((-0.35, 1), (0.0, 2), (0.4, 3)):
            cycles = round((hz + detune) * length)
            exact = cycles / length
            slow = pan_rate / length
            for i in range(count):
                t = i / RATE
                shimmer = 0.75 + 0.25 * math.sin(TAU * slow * t + hz)
                samples[i] += level * shimmer * math.sin(TAU * exact * t)
    write(name, samples, bitrate=80_000)


if __name__ == "__main__":
    glide("cue-inhale", 196.0, 293.66, 1.3)
    glide("cue-exhale", 293.66, 196.0, 1.5)
    write("cue-hold", bell([392.0], 1.4))
    write("cue-finish", bell([392.0, 493.88, 587.33, 783.99], 3.2, spacing=0.22))
    tick("cue-tick")
    tide("loop-tide")
    drift("loop-drift")
