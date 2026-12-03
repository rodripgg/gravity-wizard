#!/usr/bin/env python3
"""Genera los efectos de sonido y la música (chiptune) del juego por síntesis.

Uso: python3 tools/make_audio.py   (requiere numpy)
Salida: assets/audio/sfx/*.wav y assets/audio/music/*.wav (mono, 22050 Hz).
"""
import os
import wave

import numpy as np

SR = 22050
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
rng = np.random.default_rng(7)


def t_axis(dur):
    return np.arange(int(SR * dur)) / SR


def note_freq(name):
    names = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}
    pitch, octave = name[:-1], int(name[-1])
    midi = 12 * (octave + 1) + names[pitch]
    return 440.0 * 2 ** ((midi - 69) / 12)


def osc(kind, freq, dur, duty=0.5):
    """freq puede ser un escalar o un array (barrido)."""
    n = int(SR * dur)
    f = np.broadcast_to(np.asarray(freq, dtype=float), (n,)) if np.ndim(freq) else np.full(n, float(freq))
    phase = np.cumsum(f) / SR
    ph = phase % 1.0
    if kind == "square":
        return np.where(ph < duty, 1.0, -1.0)
    if kind == "triangle":
        return 4 * np.abs(ph - 0.5) - 1
    if kind == "sine":
        return np.sin(2 * np.pi * phase)
    if kind == "saw":
        return 2 * ph - 1
    raise ValueError(kind)


def noise(dur):
    return rng.uniform(-1, 1, int(SR * dur))


def env(n, attack=0.005, release=0.05, sustain=1.0, decay=0.0):
    t = np.arange(n) / SR
    dur = n / SR
    e = np.ones(n) * sustain
    if decay > 0:
        e = sustain + (1 - sustain) * np.exp(-t / decay)
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    r = np.clip((dur - t) / max(release, 1e-4), 0, 1)
    return e * a * r


def lowpass(x, alpha):
    y = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += alpha * (v - acc)
        y[i] = acc
    return y


def save(path, x, peak=0.85):
    x = np.asarray(x, dtype=float)
    m = np.max(np.abs(x)) or 1.0
    x = x / m * peak
    data = (x * 32767).astype("<i2").tobytes()
    full = os.path.join(ROOT, path)
    with wave.open(full, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data)
    print("generado", path, "%.2fs" % (len(x) / SR))


def concat(*parts):
    return np.concatenate(parts)


# ---------------------------------------------------------------- efectos
def sfx():
    d = 0.14
    f = np.linspace(280, 640, int(SR * d))
    save("assets/audio/sfx/jump.wav", osc("square", f, d, 0.25) * env(int(SR * d), release=0.06), 0.55)

    d = 0.32
    t = t_axis(d)
    f = np.linspace(700, 1500, len(t)) + 60 * np.sin(2 * np.pi * 30 * t)
    x = osc("sine", f, d) * 0.7 + osc("square", f * 0.5, d, 0.125) * 0.25 + noise(d) * 0.08
    save("assets/audio/sfx/cast.wav", x * env(len(t), release=0.15), 0.6)

    d = 0.36
    t = t_axis(d)
    f = 250 + 450 * np.abs(np.sin(np.pi * t / d * 1.5))
    x = osc("square", f, d, 0.5) * 0.5 + osc("triangle", f * 2, d) * 0.4
    save("assets/audio/sfx/flip.wav", x * env(len(t), attack=0.02, release=0.12), 0.55)

    d = 0.75
    t = t_axis(d)
    f = np.geomspace(520, 70, len(t))
    x = osc("square", f, d, 0.5) * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 18 * t)))
    save("assets/audio/sfx/death.wav", x * env(len(t), release=0.2), 0.6)

    notes = ["C6", "E6", "G6", "C7", "E7"]
    parts = [osc("square", note_freq(nn), 0.07, 0.25) * env(int(SR * 0.07), release=0.03) for nn in notes]
    tail = osc("triangle", note_freq("C7"), 0.35) * env(int(SR * 0.35), release=0.3)
    save("assets/audio/sfx/collect.wav", concat(*parts, tail), 0.6)

    d = 0.07
    x = osc("square", np.linspace(220, 140, int(SR * d)), d, 0.5) + noise(d) * 0.3
    save("assets/audio/sfx/button.wav", x * env(int(SR * d), release=0.04), 0.5)

    a = noise(0.03) * env(int(SR * 0.03), release=0.02)
    b = osc("square", note_freq("A5"), 0.08, 0.25) * env(int(SR * 0.08), release=0.05)
    save("assets/audio/sfx/lever.wav", concat(a, np.zeros(int(SR * 0.02)), b), 0.5)

    x = concat(osc("triangle", note_freq("E6"), 0.1) * env(int(SR * 0.1), release=0.05),
               osc("triangle", note_freq("B6"), 0.3) * env(int(SR * 0.3), release=0.25))
    save("assets/audio/sfx/key.wav", x, 0.6)

    parts = [osc("square", note_freq(nn), 0.06, 0.25) * env(int(SR * 0.06), release=0.03) for nn in ["G5", "D5", "B4", "G4"]]
    save("assets/audio/sfx/unlock.wav", concat(*parts, noise(0.1) * env(int(SR * 0.1), release=0.08) * 0.4), 0.55)

    d = 0.4
    t = t_axis(d)
    f = 180 + 520 * (t / d) + 90 * np.sin(2 * np.pi * 14 * t) * (1 - t / d)
    save("assets/audio/sfx/spring.wav", osc("sine", f, d) * env(len(t), release=0.15), 0.6)

    parts = [osc("triangle", note_freq(nn), 0.06) * env(int(SR * 0.06), release=0.03) for nn in ["A5", "C6", "E6", "A6"]]
    save("assets/audio/sfx/mana.wav", concat(*parts), 0.55)

    d = 0.3
    x = lowpass(noise(d), 0.08) * 3 + osc("square", np.linspace(90, 60, int(SR * d)), d, 0.5) * 0.25
    save("assets/audio/sfx/mechanism.wav", x * env(int(SR * d), attack=0.01, release=0.12), 0.5)

    d = 0.15
    save("assets/audio/sfx/no_mana.wav", osc("square", 110, d, 0.5) * env(int(SR * d), release=0.05), 0.45)

    d = 0.05
    save("assets/audio/sfx/ui.wav", osc("square", note_freq("E6"), d, 0.25) * env(int(SR * d), release=0.03), 0.45)


# ---------------------------------------------------------------- música
CHORDS = {
    "Am": ["A", "C", "E"], "F": ["F", "A", "C"], "C": ["C", "E", "G"], "G": ["G", "B", "D"],
    "E": ["E", "G#", "B"], "Em": ["E", "G", "B"], "Dm": ["D", "F", "A"],
}


def render_song(bpm, chords, melody, lead="square", lead_duty=0.25, arp=True, drums=True, lead_vol=0.32, swing_hat=False):
    """chords: un acorde por compás. melody: lista de compases, cada uno con 8 corcheas
    (nota, '-' para mantener, '.' silencio)."""
    step = 60.0 / bpm / 4  # semicorchea
    bar_steps = 16
    total = int(SR * step * bar_steps * len(chords))
    out = np.zeros(total)

    def add(x, start):
        s = int(start * SR)
        e = min(total, s + len(x))
        out[s:e] += x[:e - s]

    for b, ch in enumerate(chords):
        bar_t = b * bar_steps * step
        notes = CHORDS[ch]
        root = notes[0]
        # bajo (triángulo): corcheas alternando octava
        for i in range(8):
            octv = 2 if i % 2 == 0 else 3
            dur = step * 2
            x = osc("triangle", note_freq(root + str(octv)), dur) * env(int(SR * dur), release=0.03) * 0.45
            add(x, bar_t + i * dur)
        # arpegio (pulso fino, muy suave)
        if arp:
            seq = [notes[0] + "4", notes[1] + "4", notes[2] + "4", notes[0] + "5"]
            for i in range(16):
                nn = seq[i % 4]
                x = osc("square", note_freq(nn), step, 0.125) * env(int(SR * step), release=0.02, decay=0.05, sustain=0.3) * 0.09
                add(x, bar_t + i * step)
        # batería
        if drums:
            for i in range(16):
                ts = bar_t + i * step
                if i in (0, 8):
                    d = 0.12
                    k = osc("sine", np.geomspace(150, 45, int(SR * d)), d) * env(int(SR * d), release=0.06) * 0.6
                    add(k, ts)
                if i in (4, 12):
                    d = 0.1
                    sn = noise(d) * env(int(SR * d), release=0.08, decay=0.03, sustain=0.1) * 0.25
                    add(sn, ts)
                if i % 2 == 0:
                    d = 0.03
                    hh = noise(d) * env(int(SR * d), release=0.02) * (0.07 if i % 4 else 0.1)
                    add(hh, ts + (step * 0.3 if swing_hat and i % 4 == 2 else 0))
        # melodía
        slots = melody[b]
        i = 0
        while i < len(slots):
            nn = slots[i]
            if nn in ("-", "."):
                i += 1
                continue
            length = 1
            while i + length < len(slots) and slots[i + length] == "-":
                length += 1
            dur = length * step * 2
            n = int(SR * dur)
            t = np.arange(n) / SR
            f = note_freq(nn) * (1 + 0.004 * np.sin(2 * np.pi * 5.5 * t) * (t > 0.15))
            x = osc(lead, f, dur, lead_duty) * env(n, attack=0.01, release=0.05, decay=0.25, sustain=0.6) * lead_vol
            add(x, bar_t + i * step * 2)
            i += length
    # eco suave (circular, para que el bucle no tenga corte)
    delay = int(SR * step * 3)
    return out + np.roll(out, delay) * 0.22


def music():
    level_chords = ["Am", "F", "C", "G", "Am", "F", "G", "E", "F", "G", "Em", "Am", "F", "G", "C", "E"]
    m = lambda s: s.split()
    level_melody = [
        m("E5 - A4 C5 E5 - D5 C5"), m("D5 - C5 A4 C5 - - ."), m("G4 - C5 E5 G5 - E5 C5"), m("D5 - B4 G4 B4 - D5 ."),
        m("E5 - A5 - G5 E5 D5 C5"), m("D5 - F5 - E5 D5 C5 A4"), m("B4 - D5 G5 F5 E5 D5 B4"), m("G#4 - B4 - E5 - - ."),
        m("A4 C5 F5 - E5 - C5 ."), m("B4 D5 G5 - F5 - D5 ."), m("G4 B4 E5 - D5 - B4 ."), m("A4 C5 E5 - A5 - - ."),
        m("F5 - E5 - D5 - C5 -"), m("D5 - C5 - B4 - G4 -"), m("C5 E5 G5 E5 C5 E5 G5 C6"), m("B5 - G#5 - E5 - - ."),
    ]
    save("assets/audio/music/level_theme.wav", render_song(120, level_chords, level_melody), 0.7)

    menu_chords = ["Am", "Em", "F", "C", "Dm", "Am", "F", "E"] * 2
    a = [m("A4 - C5 - E5 - D5 -"), m("B4 - - - G4 - - -"), m("A4 - C5 - F5 - E5 -"), m("E5 - - - - - . ."),
         m("D5 - F5 - A5 - G5 -"), m("E5 - - - C5 - - -"), m("D5 - C5 - A4 - C5 -"), m("B4 - - - - - . .")]
    b = [m("A5 - G5 - E5 - C5 -"), m("B4 - D5 - E5 - G5 -"), m("A5 - - - F5 - E5 -"), m("G5 - - - E5 - - -"),
         m("F5 - E5 - D5 - A4 -"), m("C5 - E5 - A5 - - -"), m("F5 - E5 - D5 - C5 -"), m("B4 - G#4 - E4 - . .")]
    save("assets/audio/music/menu_theme.wav",
         render_song(84, menu_chords, a + b, lead="triangle", drums=False, lead_vol=0.45), 0.7)


if __name__ == "__main__":
    sfx()
    music()
