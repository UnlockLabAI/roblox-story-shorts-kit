# Make English narration, or use an existing recording.
# Match each script word to the sound and keep its line number.
# Install the local voice models described in the tools guide first.
import argparse
import ctypes
import difflib
import json
import math
import os
from pathlib import Path
import re
import subprocess
import tempfile


def short_path(path):
    if os.name != "nt":
        return str(path)
    buffer = ctypes.create_unicode_buffer(32768)
    size = ctypes.windll.kernel32.GetShortPathNameW(str(path), buffer, len(buffer))
    return buffer.value if 0 < size < len(buffer) else str(path)


def speak(lines, args, output):
    import espeakng_loader
    from kokoro_onnx import EspeakConfig, Kokoro
    import numpy as np
    from phonemizer.backend.espeak.wrapper import EspeakWrapper
    import soundfile as sf

    # The speech engine on Windows needs an ASCII path to its language data.
    data = Path(short_path(espeakng_loader.get_data_path()))
    EspeakWrapper.data_path = property(lambda self: data)
    config = EspeakConfig(lib_path=short_path(espeakng_loader.get_library_path()), data_path=str(data))
    engine = Kokoro(str(args.models / "kokoro-v1.0.onnx"), str(args.models / "voices-v1.0.bin"), espeak_config=config)
    rate = 24000
    chunks = [np.zeros(round(rate * 0.15), np.float32)]
    for line in lines:
        samples, sample_rate = engine.create(line, voice=args.voice, speed=args.speed, lang="en-us")
        if sample_rate != rate:
            raise ValueError(f"Expected {rate} Hz. The voice model returned {sample_rate} Hz.")
        audible = np.flatnonzero(np.abs(samples) > 0.008)
        if not len(audible):
            raise ValueError(f"The voice model produced silence for {line!r}.")
        chunks.append(samples[max(0, audible[0] - 600):audible[-1] + 1200])
        chunks.append(np.zeros(round(rate * args.gap), np.float32))
    chunks[-1] = np.zeros(round(rate * 0.75), np.float32)
    sf.write(output, np.concatenate(chunks), rate)


def norm(word):
    return re.sub(r"[^a-z0-9']", "", word.lower().replace("\u2019", "'")).strip("'")


def local_whisper(models):
    folder = models / "whisper"
    # Accept a manual download or the cache made by the original film tools.
    candidates = [folder, *sorted(folder.glob("models--Systran--faster-whisper-base.en/snapshots/*"))]
    for path in candidates:
        if all((path / name).is_file() for name in ("model.bin", "config.json", "tokenizer.json", "vocabulary.txt")):
            return path
    raise FileNotFoundError("Missing local base.en files. See tools/README.md under Voice models.")


def align(lines, wav, model):
    import numpy as np
    from faster_whisper import WhisperModel

    pcm = subprocess.run(["ffmpeg", "-v", "error", "-i", wav, "-f", "f32le", "-ac", "1", "-ar", "16000", "-"],
                         stdout=subprocess.PIPE, check=True).stdout
    samples = np.frombuffer(pcm, dtype=np.float32)
    duration = len(samples) / 16000
    if not duration:
        raise ValueError("The recording is empty.")
    recognizer = WhisperModel(str(model), device="cpu", compute_type="int8", local_files_only=True)
    segments, _ = recognizer.transcribe(samples, word_timestamps=True, language="en")
    heard = [w for segment in segments for w in segment.words]
    words = [{"w": w, "line": i} for i, line in enumerate(lines, 1) for w in line.split()]
    match = difflib.SequenceMatcher(None, [norm(w["w"]) for w in words], [norm(w.word) for w in heard], autojunk=False)
    count = 0
    for script_i, heard_i, length in match.get_matching_blocks():
        for j in range(length):
            actual = heard[heard_i + j]
            words[script_i + j].update(s=round(min(duration, max(0, actual.start)), 3),
                                       e=round(min(duration, max(0, actual.end)), 3))
            count += 1
    if count == 0:
        raise ValueError("No words matched. Check the script and listen to the recording.")
    i = 0
    while i < len(words):
        if "s" in words[i]:
            i += 1
            continue
        stop = next((k for k in range(i + 1, len(words)) if "s" in words[k]), len(words))
        start_time = words[i - 1]["e"] if i else 0.0
        stop_time = words[stop]["s"] if stop < len(words) else duration
        step = (stop_time - start_time) / (stop - i)
        for j in range(i, stop):
            words[j].update(s=round(start_time + (j - i) * step, 3),
                            e=round(start_time + (j - i + 1) * step, 3), interp=True)
        i = stop
    estimated = len(words) - count
    if estimated:
        print(f"Matched {count}/{len(words)} words. {estimated} times are estimates. "
              "Listen at each word marked interp.")
    else:
        print(f"Matched {count}/{len(words)} words. No times are estimated.")
    return words


def main():
    parser = argparse.ArgumentParser(description="Create voice.wav and words.json from an English script.")
    parser.add_argument("--script", type=Path, required=True, help="UTF-8 text, one spoken line per row.")
    parser.add_argument("--models", type=Path, default=Path("models"), help="Local model folder.")
    parser.add_argument("--out", type=Path, default=Path("work/voice"), help="Output folder.")
    parser.add_argument("--voice", default="af_heart", help="Kokoro English voice ID.")
    parser.add_argument("--speed", type=float, default=1.15, help="Narration speed multiplier.")
    parser.add_argument("--gap", type=float, default=0.25, help="Pause in seconds between lines.")
    parser.add_argument("--recording", type=Path, help="Use this audio file with the exact script.")
    args = parser.parse_args()
    if not math.isfinite(args.speed) or args.speed <= 0 or not math.isfinite(args.gap) or args.gap < 0:
        parser.error("Use a positive speed and a nonnegative gap.")
    lines = [line.strip() for line in args.script.read_text(encoding="utf-8-sig").splitlines() if line.strip()]
    if not lines:
        parser.error("The script has no spoken lines.")
    model = local_whisper(args.models)
    args.out.mkdir(parents=True, exist_ok=True)
    if any((args.out / name).exists() for name in ("voice.wav", "words.json")):
        parser.error("Use a fresh output folder for a new voice take.")
    with tempfile.TemporaryDirectory(dir=args.out) as temp:
        wav = Path(temp) / "voice.wav"
        if args.recording:
            subprocess.run(["ffmpeg", "-v", "error", "-i", args.recording, "-vn", "-ar", "24000",
                            "-ac", "1", "-c:a", "pcm_s16le", wav], check=True)
        else:
            speak(lines, args, wav)
        words = align(lines, wav, model)
        timings = Path(temp) / "words.json"
        timings.write_text(json.dumps(words, indent=2, ensure_ascii=False), encoding="utf-8")
        wav.replace(args.out / wav.name)
        timings.replace(args.out / timings.name)
    print(f"Saved the voice and word times in {args.out}.")


if __name__ == "__main__":
    main()
