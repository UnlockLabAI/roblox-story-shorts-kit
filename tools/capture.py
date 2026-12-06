# Capture portrait stills or a numbered sequence from an open Studio place.
# Use word times to set the scene clock before calling its frame function.
# Each screenshot has a 15 second deadline and at most three attempts.
import argparse
from contextlib import contextmanager
import io
import json
import math
from pathlib import Path
import statistics
import sys
import time
import uuid
import wave

from awake import keep_display
from studio import Studio
from timeline import Captions, digest, frame_name, read_words, save_manifest, sheet
from voice import norm


def set_clock(studio, words):
    rows = []
    for w in words:
        if len(rows) < w["line"]:
            rows.append([])
        rows[-1].append(w)
    lines = ",".join(f"{{s={row[0]['s']},e={row[-1]['e']}}}" for row in rows)
    timing = []
    for row in rows:
        items = ",".join(f'{{k={json.dumps(norm(w["w"]))},s={w["s"]},e={w["e"]}}}' for w in row)
        timing.append("{" + items + "}")
    studio.luau("assert(_G.FM and _G.FM.frame, 'Load the scene and build it first.'); "
                + "_G.FM.L={" + lines + "}; _G.FM.WT={" + ",".join(timing) + "}; "
                + "_G.FM.curLight=nil; return 1")


@contextmanager
def capture_view(studio):
    slot = "_G.FilmView_" + uuid.uuid4().hex
    studio.luau("local c=workspace.CurrentCamera; local r=settings().Rendering; "
                f"{slot}={{cf=c.CFrame,focus=c.Focus,kind=c.CameraType,fov=c.FieldOfView,quality=r.EditQualityLevel,"
                "hover=settings().Studio['Show Hover Over'],selection=game:GetService('Selection'):Get()}; return 1")
    try:
        studio.luau("settings().Rendering.EditQualityLevel=Enum.QualityLevel.Level21; "
                    "settings().Studio['Show Hover Over']=false; game:GetService('Selection'):Set({}); return 1")
        yield
    finally:
        primary_error = sys.exc_info()[0]
        try:
            studio.luau(f"local saved=assert({slot},'Missing capture view'); local c=workspace.CurrentCamera; "
                        "if _G.FilmRollHold then _G.FilmRollHold:Disconnect() end; _G.FilmRollHold=nil; _G.FilmRollView=nil; "
                        "settings().Rendering.EditQualityLevel=saved.quality; settings().Studio['Show Hover Over']=saved.hover; "
                        "game:GetService('Selection'):Set(saved.selection); c.CameraType=Enum.CameraType.Scriptable; "
                        "c.CFrame=saved.cf; c.Focus=saved.focus; c.FieldOfView=saved.fov; c.CameraType=saved.kind; "
                        f"{slot}=nil; return 1")
        except Exception as error:
            if primary_error is None:
                raise
            print(f"Could not restore the Studio view: {error}", file=sys.stderr)


def raw_image(studio, camera=None):
    from PIL import Image

    with Image.open(io.BytesIO(studio.screenshot(camera))) as source:
        return source.convert("RGB")


def attempt(studio, action):
    for number in range(1, 4):
        try:
            return action()
        except (RuntimeError, OSError, ValueError) as error:
            print(f"Attempt {number}/3: {error}", file=sys.stderr, flush=True)
            if number == 3:
                raise
            if isinstance(error, (TimeoutError, BrokenPipeError)):
                studio.connect()
                time.sleep(2)


class ViewportChanged(Exception):
    pass


def shoot(studio, second, viewport, mode):
    from PIL import Image, ImageFilter, ImageStat

    reply = studio.luau(f"return _G.FM.frame({second:.8f})")
    fields = reply.strip().split("|")
    values = fields[0].split(",")
    if len(values) < 7:
        raise ValueError(f"Expected camera position, target and FOV. Frame returned {reply!r}")
    cam = [float(v) for v in values[:7]]
    if not all(map(math.isfinite, cam)) or not 0 < cam[6] < 180 or cam[:3] == cam[3:6]:
        raise ValueError(f"Invalid camera: {cam}")
    line = int(values[7]) if len(values) > 7 else None
    width, height = viewport
    crop_height = min(width, round(height * 16 / 9))
    crop_width = round(crop_height * 9 / 16)
    fov = cam[6]
    roll = 0
    if mode == "rolled":
        fov = math.degrees(2 * math.atan(math.tan(math.radians(fov / 2)) * height / crop_height))
        roll = 90
    position = ",".join(map(str, cam[:3]))
    target = ",".join(map(str, cam[3:6]))
    # Studio's edit camera can level a rolled camera between two calls. In rolled mode a RenderStepped
    # connection puts the camera back on every frame until capture_view removes it.
    hold = ""
    if mode == "rolled":
        hold = ("_G.FilmRollView={cf=cf,fov=c.FieldOfView}; if not _G.FilmRollHold then "
                "_G.FilmRollHold=game:GetService('RunService').RenderStepped:Connect(function() "
                "local v=_G.FilmRollView; if v then local k=workspace.CurrentCamera; "
                "k.CameraType=Enum.CameraType.Scriptable; k.FieldOfView=v.fov; k.CFrame=v.cf end end) end; ")
    camera = (f"local c=workspace.CurrentCamera; c.CameraType=Enum.CameraType.Scriptable; "
              f"c.FieldOfView={fov:.6f}; local cf=CFrame.lookAt(Vector3.new({position}),Vector3.new({target}))"
              f"*CFrame.Angles(0,0,math.rad({roll})); {hold}c.CFrame=cf; task.wait(); c.CFrame=cf; return 1")
    studio.luau(camera)
    direct = cam if mode == "upright" else None
    if len(fields) >= 3 and fields[2] == "1":
        time.sleep(1)
        raw_image(studio, direct)
        time.sleep(0.5)
    image = raw_image(studio, direct)
    if image.size != viewport:
        raise ViewportChanged(f"VIEWPORT_CHANGED {viewport} -> {image.size}. Restore the size and capture again.")
    brightness = ImageStat.Stat(image.convert("L").resize((64, 36)))
    if brightness.stddev[0] < 4 or not 6 <= brightness.mean[0] <= 248:
        raise ValueError(f"Blank or very dark frame at {second:.3f}s. Check the display and lighting.")
    if mode == "rolled":
        up = float(studio.luau("return math.abs(workspace.CurrentCamera.CFrame.UpVector.Y)"))
        if up >= 0.5:
            raise ValueError(f"Studio reset the camera roll (UpVector.Y={up}).")
        image = image.transpose(Image.Transpose.ROTATE_90)
    else:
        crop_height, crop_width = height, round(height * 9 / 16)
        if crop_width > width:
            raise ValueError("Widen the Studio viewport for an upright camera.")
    x = (image.width - crop_width) // 2
    y = (image.height - crop_height) // 2
    image = image.crop((x, y, x + crop_width, y + crop_height))
    image = image.resize((1080, 1920), Image.Resampling.LANCZOS)
    return image.filter(ImageFilter.UnsharpMask(1.4, 55, 2)), {"t": second, "cam": cam, "line": line}


def main():
    parser = argparse.ArgumentParser(description="Capture from the scene function _G.FM.frame(t).")
    parser.add_argument("--place", required=True, help="Local file name without .rbxl, or the exact place name.")
    parser.add_argument("--out", type=Path, required=True, help="A new or empty output folder.")
    parser.add_argument("--voice", type=Path, default=Path("work/voice/voice.wav"), help="Clock WAV.")
    parser.add_argument("--words", type=Path, default=Path("work/voice/words.json"), help="Line and word times.")
    parser.add_argument("--at", type=float, nargs="+", help="Capture stills at these times in seconds.")
    parser.add_argument("--fps", type=int, choices=(10, 30), default=10, help="Different pictures per second.")
    parser.add_argument("--start-frame", type=int, help="First zero-based frame to capture.")
    parser.add_argument("--end-frame", type=int, help="Stop before this zero-based frame.")
    parser.add_argument("--camera-mode", choices=("rolled", "upright"), default="rolled",
                        help="Rolled uses the taller portrait crop. Upright sends the camera points directly.")
    args = parser.parse_args()
    words = read_words(args.words)
    with wave.open(str(args.voice), "rb") as audio:
        duration = audio.getnframes() / audio.getframerate()
    if words[-1]["e"] > duration + 0.01:
        parser.error("The words extend past the end of the narration. Use the matching WAV.")
    count = math.ceil(duration * args.fps - 1e-8)
    first = 0 if args.start_frame is None else args.start_frame
    stop = count if args.end_frame is None else args.end_frame
    if args.at:
        if args.start_frame is not None or args.end_frame is not None:
            parser.error("Use either still times or a frame range.")
        if any(not 0 <= t < duration for t in args.at):
            parser.error(f"Still times must be between zero and the voice end at {duration:.3f}s.")
    elif not 0 <= first < stop <= count:
        parser.error(f"Use a nonempty frame range between 0 and {count} (end excluded).")
    args.out.mkdir(parents=True, exist_ok=True)
    if any(args.out.iterdir()):
        parser.error("The output folder must be empty. Use a new name for a new take.")
    captions = Captions(words)
    entries = {}
    stills = []
    elapsed = []
    with keep_display(), Studio(args.place) as studio, capture_view(studio):
        set_clock(studio, words)
        viewport = attempt(studio, lambda: raw_image(studio).size)
        print(f"Viewport {viewport[0]} x {viewport[1]}. Voice {duration:.3f}s. Total frames {count}.", flush=True)
        warm_time = args.at[0] if args.at else first / args.fps
        attempt(studio, lambda: shoot(studio, warm_time, viewport, args.camera_mode))
        times = enumerate(args.at) if args.at else ((i, i / args.fps) for i in range(first, stop))
        for index, t in times:
            start = time.monotonic()
            image, data = attempt(studio, lambda: shoot(studio, t, viewport, args.camera_mode))
            if args.at:
                captions.draw(image, t)
                image.save(args.out / f"still-{index + 1:03d}.jpg", quality=93)
                image.thumbnail((270, 480))
                stills.append((image, f"{t:.3f}s"))
            else:
                image.save(args.out / frame_name(index), quality=93)
                entries[str(index)] = data
            elapsed.append(time.monotonic() - start)
            if index % 20 == 0:
                print(f"Frame {index}, time {t:.3f}s, viewport {viewport}", flush=True)
    if args.at:
        sheet(stills, args.out / "sheet.jpg", min(6, len(stills)), width=270)
    else:
        save_manifest(args.out, {"fps": args.fps, "total": count, "viewport": list(viewport), "mode": args.camera_mode,
                                 "voice_sha256": digest(args.voice), "words_sha256": digest(args.words), "frames": entries})
    print(f"Captured {len(elapsed)} pictures. Median {statistics.median(elapsed):.2f}s. Total {sum(elapsed):.1f}s.")


if __name__ == "__main__":
    main()
