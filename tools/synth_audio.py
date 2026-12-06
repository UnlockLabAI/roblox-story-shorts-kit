# Make a quiet wind bed, a short pop and a soft landing sound.
# The sounds come from local math at 48 kHz.
# Give their output paths to mix.py after choosing cue times.
import argparse
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description="Create three original WAV files for a first mix.")
    parser.add_argument("--out", type=Path, default=Path("work/sounds"), help="New or empty sound folder.")
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    if any(args.out.iterdir()):
        parser.error("Choose a fresh sound folder.")
    import numpy as np
    import soundfile as sf

    rate = 48000
    rng = np.random.default_rng(42)
    t = np.arange(rate * 24) / rate
    noise = np.fft.rfft(rng.standard_normal(len(t)))
    freq = np.fft.rfftfreq(len(t), 1 / rate)
    noise[freq > 700] *= np.exp(-(freq[freq > 700] - 700) / 210)
    wind = np.fft.irfft(noise) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.11 * t) ** 2)
    t = np.arange(round(rate * 0.28)) / rate
    pop = np.sin(2 * np.pi * (300 * t + 900 * t ** 2)) * np.exp(-14 * t)
    t = np.arange(round(rate * 0.45)) / rate
    land = (np.sin(2 * np.pi * (110 - 60 * t) * t) * np.exp(-12 * t)
            + 0.20 * rng.standard_normal(len(t)) * np.exp(-25 * t))
    for name, sound, fade_in, fade_out in (("wind", wind, 0.5, 0.5), ("pop", pop, 0.002, 0.03),
                                            ("land", land, 0.002, 0.05)):
        a, b = round(rate * fade_in), round(rate * fade_out)
        sound[:a] *= np.linspace(0, 1, a)
        sound[-b:] *= np.linspace(1, 0, b)
        sound *= 0.55 / max(1e-9, np.max(np.abs(sound)))
        sf.write(args.out / f"{name}.wav", sound, rate)
    print(f"Saved wind.wav, pop.wav and land.wav in {args.out}.")


if __name__ == "__main__":
    main()
