#!/usr/bin/env python3
"""Synthesizes every sound the app bundles: the reeds of the concertina, the notes of the book,
the breath cues and the two background loops.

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


def chime(name, notes, length, attack=0.35):
    """A soft, steady chime: pure sine notes that swell in and fade out, with no pitch slide.
    A faint, slow shimmer keeps it warm instead of electronic."""
    samples = []
    for i in range(int(length * RATE)):
        t = i / RATE
        rise = 0.5 - 0.5 * math.cos(math.pi * min(1.0, t / attack))
        fall = math.exp(-max(0.0, t - attack) * 2.2)
        value = 0.0
        for index, hz in enumerate(notes):
            level = 1.0 if index == 0 else 0.45
            value += level * math.sin(TAU * hz * t) + 0.12 * level * math.sin(TAU * hz * 2 * t)
        shimmer = 1.0 + 0.06 * math.sin(TAU * 4.5 * t)
        samples.append(value * rise * fall * shimmer * envelope(t, length, 0.01, 0.3))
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


# The reeds: one soft chord while the bellows opens and another while it closes, for each kind of breath.
# They loop for as long as the bellows moves, so they are stored without loss (AAC would leave a gap).
REEDS = {
    "calm": ([174.61, 220.0, 261.63, 329.63], [130.81, 196.0, 261.63, 329.63]),
    "sleep": ([146.83, 174.61, 220.0], [98.0, 130.81, 164.81, 196.0]),
    "energize": ([196.0, 246.94, 293.66, 392.0], [146.83, 220.0, 293.66, 369.99]),
    "focus": ([146.83, 220.0, 293.66], [110.0, 164.81, 220.0]),
    "relief": ([116.54, 174.61, 233.08, 293.66], [87.31, 130.81, 220.0, 261.63]),
    "balance": ([98.0, 146.83, 196.0, 246.94], [130.81, 196.0, 261.63, 329.63]),
}
REED_RATE = 24_000


def reeds(name, notes, length=4.0):
    """A held chord of paired reeds with a breath of air in it. Every partial completes whole cycles in
    the loop and the air is filtered around the loop, so the end runs into the start without a seam."""
    count = int(length * REED_RATE)
    samples = [0.0] * count
    for index, hz in enumerate(notes):
        level = 1.0 if index == 0 else 0.62
        # The second reed of each note beats at its own slow pace, so the chord shimmers and never pulses.
        for detune, part in ((0.0, 1.0), ((0.5, -0.75, 0.25, 1.0)[index], 0.26)):
            for partial in range(1, 9):
                exact = round((hz * partial + detune) * length) / length
                strength = level * part * (1.0 if partial % 2 else 0.7) / partial ** 1.75
                step, phase = TAU * exact / REED_RATE, index * 1.3 + partial * 0.7
                for i in range(count):
                    samples[i] += strength * math.sin(step * i + phase)
    random.seed(11)
    air = [random.uniform(-1, 1) for _ in range(count)]
    low = lower = 0.0
    for turn in range(2):
        for i in range(count):
            low += 0.22 * (air[i] - low)
            lower += 0.03 * (low - lower)
            if turn == 1:
                samples[i] += 0.9 * (low - lower)
    lossless(name, samples)


def lossless(name, samples):
    """Every reed file gets the same loudness, so no kind of breath is louder than another."""
    power = math.sqrt(sum(s * s for s in samples) / len(samples))
    gain = min(0.16 / power, 0.7 / max(abs(s) for s in samples))
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, name + ".wav")
        with wave.open(path, "wb") as f:
            f.setnchannels(1)
            f.setsampwidth(2)
            f.setframerate(REED_RATE)
            f.writeframes(b"".join(struct.pack("<h", int(s * gain * 32767)) for s in samples))
        subprocess.run(["afconvert", "-f", "caff", "-d", "alac", path, os.path.join(OUT, name + ".caf")], check=True)
    print(f"{name}.caf  {len(samples) / REED_RATE:.1f} s")


def pluck(hz, length=1.5):
    """One note of the book: a short reed that opens softly and dies away."""
    samples = []
    for i in range(int(length * RATE)):
        t = i / RATE
        value = sum(math.sin(TAU * hz * n * t) / n ** 1.9 for n in range(1, 7))
        samples.append(value * min(1.0, t / 0.02) * math.exp(-t * 2.6) * envelope(t, length, 0.01, 0.2))
    return samples


def punch(name):
    """A small hole punched in thick card."""
    random.seed(3)
    samples, low = [], 0.0
    for i in range(int(0.12 * RATE)):
        t = i / RATE
        low += 0.3 * (random.uniform(-1, 1) - low)
        samples.append(low * math.exp(-t * 90) + 0.5 * math.sin(TAU * 170 * t) * math.exp(-t * 60))
    write(name, samples)


if __name__ == "__main__":
    for kind, (opening, closing) in REEDS.items():
        reeds(f"reed-{kind}-in", opening)
        reeds(f"reed-{kind}-out", closing)
    for kind, hz in zip(("sleep", "calm", "relief", "balance", "focus", "energize"),
                        (261.63, 293.66, 329.63, 392.0, 440.0, 523.25)):
        write(f"note-{kind}", pluck(hz))
    punch("punch")
    chime("cue-inhale", [329.63, 493.88], 1.6)
    chime("cue-exhale", [220.0, 329.63], 1.9, attack=0.45)
    write("cue-hold", bell([392.0], 1.4))
    write("cue-finish", bell([392.0, 493.88, 587.33, 783.99], 3.2, spacing=0.22))
    tide("loop-tide")
    drift("loop-drift")
