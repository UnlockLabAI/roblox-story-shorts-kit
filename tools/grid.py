# Read the encoded MP4 and label review pictures with their exact times.
# Each row covers one second. Each sheet covers up to twelve rows.
# Use the seams option to inspect four consecutive frames at a cut.
import argparse
from fractions import Fraction
import json
import math
from pathlib import Path
import subprocess

from timeline import sheet


def pictures(video, first, stop, fps, stride):
    from PIL import Image

    width, height = 190, 338
    frame_bytes = width * height * 3
    # Seek to the first source frame, then select exact frame indices.
    command = ["ffmpeg", "-v", "error", "-nostdin", "-ss", f"{first / fps:.9f}", "-i", video,
               "-map", "0:v:0", "-an", "-vf", f"select=not(mod(n\\,{stride})),scale={width}:{height}",
               "-frames:v", str(len(range(first, stop, stride))), "-fps_mode", "passthrough",
               "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
    proc = subprocess.Popen(command, stdout=subprocess.PIPE)
    try:
        for index in range(first, stop, stride):
            raw = proc.stdout.read(frame_bytes)
            if len(raw) != frame_bytes:
                raise ValueError(f"Short decoded frame at index {index}. Check the movie length.")
            yield index, Image.frombytes("RGB", (width, height), raw)
        if proc.wait():
            raise subprocess.CalledProcessError(proc.returncode, command)
    finally:
        if proc.poll() is None:
            proc.kill()
        proc.wait()
        proc.stdout.close()


def main():
    parser = argparse.ArgumentParser(description="Make labeled review grids from an encoded kit film.")
    parser.add_argument("--video", type=Path, required=True, help="MP4 made by assemble.py.")
    parser.add_argument("--rate", type=int, choices=(2, 5, 10), default=5, help="Pictures per second.")
    parser.add_argument("--start", type=float, default=0, help="First time in seconds.")
    parser.add_argument("--end", type=float, help="Stop before this time in seconds.")
    parser.add_argument("--seams", type=int, nargs="+", help="Instead, inspect cuts at these zero-based frame indices.")
    parser.add_argument("--out", type=Path, required=True, help="A new or empty output folder.")
    args = parser.parse_args()
    result = subprocess.check_output(["ffprobe", "-v", "error", "-select_streams", "v:0",
                                      "-show_entries", "stream=r_frame_rate,nb_frames", "-of", "json", args.video])
    stream = json.loads(result)["streams"][0]
    fps = Fraction(stream["r_frame_rate"])
    if fps.denominator != 1 or fps.numerator % args.rate:
        parser.error("Use a kit MP4 with a constant 30 fps frame rate.")
    fps, total = int(fps), int(stream["nb_frames"])
    end = total / fps if args.end is None else args.end
    if not 0 <= args.start < end <= total / fps + 0.000001:
        parser.error(f"Choose a time range from zero to {total / fps:.3f}s.")
    if args.seams and (args.start or args.end is not None):
        parser.error("Use either a time range or seam indices.")
    if args.seams and any(n < 0 or n > total for n in args.seams):
        parser.error(f"Seam indices must be from 0 to {total}.")
    args.out.mkdir(parents=True, exist_ok=True)
    if any(args.out.iterdir()):
        parser.error("Use an empty output folder so sheets from an older cut do not mix with this one.")
    if args.seams:
        for cut in args.seams:
            items = [(img, f"f{i} {i / fps:.3f}s" + ("  CUT" if i == cut else ""))
                     for i, img in pictures(args.video, max(0, cut - 2), min(total, cut + 2), fps, 1)]
            sheet(items, args.out / f"seam-{cut:06d}.jpg", len(items))
        print(f"Saved {len(args.seams)} seam strips in {args.out}.")
        return
    first, stop = math.ceil(args.start * fps - 1e-7), min(total, math.ceil(end * fps - 1e-7))
    if first >= stop:
        parser.error("This time range contains no frames.")
    batch = []
    page = 1
    for i, image in pictures(args.video, first, stop, fps, fps // args.rate):
        batch.append((image, f"{i / fps:.3f}s"))
        if len(batch) == args.rate * 12:
            sheet(batch, args.out / f"grid-{page:03d}.jpg", args.rate)
            batch = []
            page += 1
    if batch:
        sheet(batch, args.out / f"grid-{page:03d}.jpg", args.rate)
    print(f"Saved grids in {args.out}.")


if __name__ == "__main__":
    main()
