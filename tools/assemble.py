# Combine a full capture and the approved mix into a portrait MP4.
# Draw the script captions on the spoken words at output time.
# Output uses H.264 video at 30 fps and AAC sound at 48 kHz.
import argparse
from pathlib import Path
import subprocess
import tempfile
import wave

from timeline import Captions, digest, frame_name, manifest, read_words


def main():
    parser = argparse.ArgumentParser(description="Encode a captioned 1080 by 1920 film.")
    parser.add_argument("--frames", type=Path, required=True, help="Full folder from capture.py or patch.py.")
    parser.add_argument("--audio", type=Path, required=True, help="Approved WAV from mix.py.")
    parser.add_argument("--words", type=Path, default=Path("work/voice/words.json"), help="Word times used for capture.")
    parser.add_argument("--out", type=Path, required=True, help="New MP4 path.")
    args = parser.parse_args()
    if args.out.suffix.lower() != ".mp4" or args.out.exists():
        parser.error("Choose a new .mp4 file.")
    data = manifest(args.frames)
    fps, total = data["fps"], data["total"]
    if fps not in (10, 30) or total <= 0:
        parser.error("Expected a 10 or 30 fps capture.")
    if digest(args.words) != data["words_sha256"]:
        parser.error("The word list differs from the one used for capture.")
    for i in range(total):
        if str(i) not in data["frames"] or not (args.frames / frame_name(i)).is_file():
            parser.error(f"Frame {i} is missing. Use a complete capture or merge the patch first.")
    with wave.open(str(args.audio), "rb") as audio:
        length = audio.getnframes() / audio.getframerate()
    if abs(length - total / fps) > 1 / fps + 0.01:
        parser.error(f"Audio is {length:.3f}s. The capture lasts {total / fps:.3f}s. Check the mix.")
    from PIL import Image

    captions = Captions(read_words(args.words))
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=args.out.parent) as temp:
        result = Path(temp) / "film.mp4"
        command = ["ffmpeg", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "1080x1920",
                   "-framerate", "30", "-i", "pipe:0", "-i", args.audio, "-map", "0:v:0", "-map", "1:a:0",
                   "-af", "apad", "-t", str(total / fps), "-c:v", "libx264", "-crf", "16", "-preset", "medium",
                   "-pix_fmt", "yuv420p", "-ar", "48000", "-c:a", "aac", "-b:a", "192k",
                   "-movflags", "+faststart", result]
        encoder = subprocess.Popen(command, stdin=subprocess.PIPE)
        try:
            repeat = 30 // fps
            for i in range(total):
                with Image.open(args.frames / frame_name(i)) as source:
                    base = source.convert("RGB")
                if base.size != (1080, 1920):
                    raise ValueError(f"Wrong frame size at {i}: {base.size}")
                for j in range(repeat):
                    image = base.copy() if repeat > 1 else base
                    captions.draw(image, i / fps + j / 30)
                    encoder.stdin.write(image.tobytes())
            encoder.stdin.close()
            if encoder.wait():
                raise subprocess.CalledProcessError(encoder.returncode, command)
        finally:
            if encoder.poll() is None:
                encoder.kill()
            encoder.wait()
            if not encoder.stdin.closed:
                encoder.stdin.close()
        result.replace(args.out)
    print(f"Saved {args.out}. {total} source frames, {total * (30 // fps)} output frames.")


if __name__ == "__main__":
    main()
