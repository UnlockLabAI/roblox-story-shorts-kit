# Replace one shot in a new frame folder and keep the approved base.
# Give the first frame and the first frame after the shot.
# Compare the overlap and verify every picture outside the cut.
import argparse
import filecmp
from pathlib import Path
import shutil
import tempfile

from timeline import frame_name, manifest, save_manifest


def edge_difference(before, after):
    from PIL import Image, ImageChops, ImageStat

    with Image.open(before) as a, Image.open(after) as b:
        difference = ImageChops.difference(a.convert("RGB"), b.convert("RGB"))
        return sum(ImageStat.Stat(difference).mean) / 3


def main():
    parser = argparse.ArgumentParser(description="Build a new full capture from one replacement range.")
    parser.add_argument("--base", type=Path, required=True, help="Approved full frame folder.")
    parser.add_argument("--replacement", type=Path, required=True, help="Partial capture with overlap.")
    parser.add_argument("--start-frame", type=int, required=True, help="First replacement frame, counted from zero.")
    parser.add_argument("--end-frame", type=int, required=True, help="First frame to keep from the old cut after the shot.")
    parser.add_argument("--out", type=Path, required=True, help="New full frame folder.")
    args = parser.parse_args()
    base, patch = manifest(args.base), manifest(args.replacement)
    for field in ("fps", "total", "viewport", "mode", "words_sha256", "voice_sha256"):
        if base[field] != patch[field]:
            parser.error(f"The base and replacement differ in {field}. Use the same camera and clock.")
    first, stop, total = args.start_frame, args.end_frame, base["total"]
    if not 0 <= first < stop <= total:
        parser.error(f"Choose a nonempty frame range between 0 and {total} (end excluded).")
    for source in (args.base, args.replacement):
        if args.out.resolve().is_relative_to(source.resolve()):
            parser.error("Choose an output folder outside both source folders.")
    if args.out.exists() and (not args.out.is_dir() or any(args.out.iterdir())):
        parser.error("Use a new or empty output folder.")
    for i in range(max(0, first - 3), min(total, stop + 3)):
        if str(i) not in patch["frames"] or not (args.replacement / frame_name(i)).is_file():
            parser.error(f"Missing replacement frame {i}. Include three overlap frames on each available side.")
        if i < first or i >= stop:
            diff = edge_difference(args.base / frame_name(i), args.replacement / frame_name(i))
            print(f"Overlap f{i} at {i / base['fps']:.3f}s, mean pixel difference {diff:.2f}. Keeping base.")
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=args.out.parent) as temp:
        staged = Path(temp) / "take"
        staged.mkdir()
        selected = dict(base["frames"])
        for i in range(total):
            filename = frame_name(i)
            if str(i) not in base["frames"] or not (args.base / filename).is_file():
                parser.error(f"The base is incomplete at frame {i}.")
            if first <= i < stop:
                shutil.copyfile(args.replacement / filename, staged / filename)
                selected[str(i)] = patch["frames"][str(i)]
            else:
                shutil.copyfile(args.base / filename, staged / filename)
                if not filecmp.cmp(args.base / filename, staged / filename, shallow=False):
                    raise OSError(f"Outside frame {i} differs from the base.")
        save_manifest(staged, dict(base, frames=selected))
        if args.out.is_dir():
            args.out.rmdir()
        staged.rename(args.out)
    print(f"Replaced {stop - first} frames. Verified {total - (stop - first)} outside frames against the base.")


if __name__ == "__main__":
    main()
