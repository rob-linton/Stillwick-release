"""Cut two independently mixable insect beds to the exact market loop."""
from pathlib import Path
import wave
import numpy as np

HERE = Path(__file__).resolve().parent
RATE = 48000
FRAMES = 45 * RATE


def read(name):
    with wave.open(str(HERE.parents[1] / "Masters" / "Night" / (name + ".wav"))) as audio:
        assert (audio.getframerate(), audio.getnchannels(), audio.getsampwidth()) == (RATE, 2, 2)
        return np.frombuffer(audio.readframes(audio.getnframes()), "<i2").reshape(-1, 2) / 32768


def layer(target, recording, start, end, at, fade, pan, level):
    clip = recording[round(RATE * start):round(RATE * end)]
    n = round(RATE * fade)
    edge = np.sin(np.linspace(0, np.pi / 2, n)) ** 2
    gain = np.ones(len(clip))
    gain[:n], gain[-n:] = edge, edge[::-1]
    offset = (round(at * RATE) + np.arange(len(clip))) % FRAMES
    target[offset] += clip * (gain * level)[:, None] * np.sqrt([1 - pan, 1 + pan])


def write(name, samples, rms):
    # Leave the fish splash headroom even while both insect beds are audible.
    samples *= 10 ** (rms / 20) / np.sqrt(np.mean(samples ** 2))
    samples = 0.41 * np.tanh(samples / 0.41)
    with wave.open(str(HERE / ("Night" + name + ".wav")), "wb") as audio:
        audio.setparams((2, 2, RATE, 0, "NONE", "PCM"))
        audio.writeframes(np.rint(samples * 32767).astype("<i2").tobytes())


def edit():
    source = read("Cicadas")
    bed = np.zeros((FRAMES, 2))
    for i, start in enumerate([-5.1, 9.3, 24.9]):
        layer(bed, source, 0, 21, start, 5.6, [-0.23, 0.16, -0.05][i], [1, 0.84, 1.13][i])
    write("Cicadas", bed, -27)

    source = read("Crickets")
    bed = np.zeros((FRAMES, 2))
    # A distant sustained trill behind short, irregular answering phrases.
    for i, start in enumerate([-3, 2.8, 8.1, 13.6, 19.4, 25, 30.8, 36.2]):
        layer(bed, source, 8.7, 15.9, start, 1.6, 0.14 * (-1) ** i, 0.24)
    for start, length, pan, level in [(-1.7, 4.9, -0.5, 0.91), (10, 6.3, 0.37, 0.72),
                                       (20.8, 3.4, -0.26, 1), (34.7, 5.2, 0.43, 0.75)]:
        layer(bed, source, 0.3, 0.3 + length, start, 0.6, pan, level)
    for start, length, pan, level in [(3.3, 5.4, 0.46, 0.75), (14.8, 3.9, -0.45, 0.64),
                                       (26.8, 6.5, 0.16, 0.68), (38.9, 4.1, -0.42, 0.63)]:
        layer(bed, source, 17.8, 17.8 + length, start, 0.72, pan, level)
    write("Crickets", bed, -25)


if __name__ == "__main__":
    edit()
