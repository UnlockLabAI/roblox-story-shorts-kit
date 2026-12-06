# Read the narration clock and the frame list shared by the tools.
# Draw short captions with the current word in yellow.
# Create labeled picture sheets for the director to review.
from bisect import bisect_right
from functools import lru_cache
import hashlib
import json
import math
from pathlib import Path
import re


def read_words(path):
    words = json.loads(path.read_text(encoding="utf-8-sig"))
    previous_time = -1
    previous_line = 0
    if not words:
        raise ValueError("The word list is empty.")
    for w in words:
        if (not isinstance(w["w"], str) or not w["w"].strip() or not math.isfinite(w["s"])
                or not math.isfinite(w["e"]) or not 0 <= w["s"] <= w["e"]
                or w["s"] < previous_time or type(w["line"]) is not int
                or w["line"] < 1 or not previous_line <= w["line"] <= previous_line + 1):
            raise ValueError(f"Invalid word or timing: {w}")
        previous_time, previous_line = w["s"], w["line"]
    return words


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def manifest(folder):
    return json.loads((folder / "frames.json").read_text(encoding="utf-8"))


def save_manifest(folder, data):
    (folder / "frames.json").write_text(json.dumps(data, indent=2), encoding="utf-8")


def frame_name(index):
    return f"{index:06d}.jpg"


@lru_cache(maxsize=48)
def font(size):
    from PIL import ImageFont

    try:
        return ImageFont.truetype("arialbd.ttf", size)
    except OSError:
        return ImageFont.load_default(size=size)


class Captions:
    def __init__(self, words):
        self.words = words
        self.starts = [w["s"] for w in words]
        self.group_at = []
        group = []
        for i, w in enumerate(words):
            group.append(i)
            self.group_at.append(group)
            if (len(group) == 3 or re.search(r'[,.?!"]$', w["w"])
                    or i + 1 == len(words) or w["line"] != words[i + 1]["line"]):
                group = []

    def draw(self, image, second):
        from PIL import ImageDraw

        i = bisect_right(self.starts, second) - 1
        if i < 0 or second > self.words[i]["e"] + 0.30:
            return
        group = self.group_at[i]
        draw = ImageDraw.Draw(image)
        labels = [self.words[j]["w"].upper().strip('"') for j in group]
        for size in range(80, 11, -2):
            face = font(size)
            widths = [draw.textlength(label, font=face) for label in labels]
            gap = draw.textlength(" ", font=face)
            width = sum(widths) + gap * (len(labels) - 1)
            if width <= 920:
                break
        if width > 920:
            raise ValueError(f"Caption is too wide: {labels}. Shorten the word and try again.")
        x = (1080 - width) / 2
        for j, label, w in zip(group, labels, widths):
            color = (255, 214, 0) if j == i else "white"
            draw.text((x, 1500), label, fill=color, font=face, anchor="ls",
                      stroke_width=max(2, round(size / 10)), stroke_fill=(10, 10, 10))
            x += w + gap


def sheet(items, path, columns, width=190):
    from PIL import Image, ImageDraw

    height = round(width * 16 / 9)
    canvas = Image.new("RGB", (columns * width, math.ceil(len(items) / columns) * (height + 24)), "white")
    draw = ImageDraw.Draw(canvas)
    for i, (image, label) in enumerate(items):
        x, y = (i % columns) * width, (i // columns) * (height + 24)
        canvas.paste(image.resize((width, height), Image.Resampling.LANCZOS), (x, y))
        draw.text((x + 4, y + height + 3), label, fill="black", font=font(14))
    canvas.save(Path(path), quality=88)


if __name__ == "__main__":
    print("timeline.py is a shared library used by the other tools. It has no command of its own. "
          "Run voice.py to make the narration clock.")
