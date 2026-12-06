# Mix a narration track with optional background sound and timed effects.
# Enter effect times in seconds from the start of the voice track.
# The output is a 48 kHz WAV that lasts as long as the narration.
import argparse
import math
from pathlib import Path
import subprocess
import tempfile


def main():
    parser = argparse.ArgumentParser(description="Make a voice-led mix with FFmpeg.")
    parser.add_argument("--voice", type=Path, default=Path("work/voice/voice.wav"), help="Narration WAV.")
    parser.add_argument("--bed", type=Path, help="Background sound to repeat under the voice.")
    parser.add_argument("--effect", nargs=2, action="append", default=[], metavar=("SECONDS", "FILE"),
                        help="Add a sound effect here. Repeat this option for more effects.")
    parser.add_argument("--out", type=Path, required=True, help="New WAV file.")
    args = parser.parse_args()
    if args.out.suffix.lower() != ".wav" or args.out.exists():
        parser.error("Choose a new .wav file.")
    inputs = ["-i", str(args.voice)]
    filters = ["[0:a]aformat=channel_layouts=mono,loudnorm=I=-16:TP=-2:LRA=11,aresample=48000[a0]"]
    count = 1
    if args.bed:
        inputs += ["-stream_loop", "-1", "-i", str(args.bed)]
        filters.append(f"[{count}:a]aformat=channel_layouts=mono,loudnorm=I=-28:TP=-8:LRA=11,aresample=48000[a{count}]")
        count += 1
    for when, path in args.effect:
        try:
            second = float(when)
        except ValueError:
            parser.error(f"Use a time in seconds for the effect at {when!r}.")
        if not math.isfinite(second) or second < 0:
            parser.error("Use a finite, nonnegative time for each effect.")
        inputs += ["-i", path]
        filters.append(f"[{count}:a]aformat=channel_layouts=mono,aresample=48000,"
                       f"volume=0.45,adelay={round(second * 1000)}:all=1[a{count}]")
        count += 1
    labels = "".join(f"[a{i}]" for i in range(count))
    filters.append(f"{labels}amix=inputs={count}:duration=first:normalize=0,"
                   "loudnorm=I=-15.5:TP=-1.5:LRA=11,aresample=48000,"
                   "alimiter=limit=0.84:attack=4:release=60:level=false:latency=true[mix]")
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=args.out.parent) as temp:
        result = Path(temp) / "mix.wav"
        subprocess.run(["ffmpeg", "-v", "error", "-nostdin", *inputs, "-filter_complex", ";".join(filters),
                        "-map", "[mix]", "-ar", "48000", "-c:a", "pcm_s16le", result], check=True)
        result.replace(args.out)
    print(f"Saved {args.out}. Listen for clear words and effects at the intended times.")


if __name__ == "__main__":
    main()
