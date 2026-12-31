"""Prepare the 2.53-second stereo fish effect used by mix.cjs."""
import argparse
from pathlib import Path
import wave

import numpy as np
from scipy import signal

SOURCE = Path(__file__).resolve().parents[2] / "Masters" / "Foley" / "Splash.wav"
RATE = 48000


def shape(samples, seconds, gains):
    curve = np.interp(np.arange(len(samples)) / RATE, seconds, gains)
    return samples * curve[:, None]


def edit():
    with wave.open(str(SOURCE), "rb") as source:
        if source.getparams()[:4] != (2, 2, RATE, 216000):
            raise ValueError("Expected 4.5 seconds of stereo 48 kHz 16-bit PCM")
        data = source.readframes(source.getnframes())
    raw = np.frombuffer(data, dtype="<i2").reshape(216000, 2) / 32768
    # Soften the click at the front without losing the first droplets.
    cut = shape(raw[round(.90 * RATE):round(3.43 * RATE)],
                [0, .035, .062, .076, .098, .119, .124, .136, .20, 2.45, 2.53],
                [0, .5, .5, .32, .31, .71, .77, .98, 1, 1, 0])
    for frequency, kind in [(120, "highpass"), (8700, "lowpass")]:
        sections = signal.butter(2, frequency, kind, fs=RATE, output="sos")
        cut = signal.sosfilt(sections, cut, axis=0)

    # Reinforce the lightest drop with spray from the same take.
    spray = shape(cut[round(.38 * RATE):round(.69 * RATE)],
                  [0, .016, .07, .19, .31], [0, .49, .4, .19, 0])
    cut[round(1.70 * RATE):round(2.01 * RATE)] += spray
    cut = shape(cut, [.065, .074, .096, .111, .158, .40, .70, 1.68, 1.705, 1.724, 1.753, 1.94, 2.19],
                [1, .79, .71, 1.12, 1.43, 1.15, 1, 1, 1, .8, 1.38, 1.45, 1])
    return (.21 * np.tanh(cut / .21) * 32767).astype("<i2")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="A new WAV file in a scratch directory")
    output = parser.parse_args().output
    if output.suffix.lower() != ".wav":
        parser.error("Choose a .wav path")
    samples = edit()
    with output.open("xb") as target, wave.open(target, "wb") as audio:
        audio.setparams((2, 2, RATE, 0, "NONE", "PCM"))
        audio.writeframes(samples.tobytes())


if __name__ == "__main__":
    main()
