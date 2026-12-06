# Send local calls to one open Roblox Studio place.
# Pass its exact display name and a Luau file or a short expression.
# This client closes its helper process when it finishes.
import argparse
import base64
import json
import os
from pathlib import Path
from queue import Empty, Queue
import subprocess
import sys
import threading
import time


def find_helper():
    root = Path(os.environ["LOCALAPPDATA"]) / "Roblox" / "Versions"
    choices = list(root.glob("*/StudioMCP.exe"))
    if not choices:
        raise FileNotFoundError("Install Roblox Studio first. StudioMCP.exe was not found.")
    return max(choices, key=lambda path: path.stat().st_mtime)


def read_messages(stream, inbox):
    try:
        for line in stream:
            inbox.put(line)
    finally:
        inbox.put(None)


class Studio:
    def __init__(self, place):
        self.place = place
        self.process = None

    def __enter__(self):
        self.connect()
        return self

    def __exit__(self, *_):
        self.close()

    def close(self):
        if self.process:
            self.process.kill()
            self.process.wait()
            self.process.stdin.close()
            self.reader.join()
            self.process.stdout.close()
            self.process = None

    def connect(self):
        self.close()
        self.process = subprocess.Popen([str(find_helper())], stdin=subprocess.PIPE,
                                        stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.inbox = Queue()
        self.reader = threading.Thread(target=read_messages, args=(self.process.stdout, self.inbox), daemon=True)
        self.reader.start()
        self.number = 0
        try:
            self.rpc("initialize", {"protocolVersion": "2025-03-26", "capabilities": {},
                                    "clientInfo": {"name": "film-kit", "version": "1"}})
            self.send({"jsonrpc": "2.0", "method": "notifications/initialized"})
            for attempt in range(10):
                result = self.call("list_roblox_studios", {})
                places = json.loads(result[0]["text"])["studios"]
                # A local place that was never published is listed as "Place1"; match its file name first.
                matches = [p for p in places if Path(p.get("file") or "").stem == self.place]
                matches = matches or [p for p in places if p["name"] == self.place]
                if len(matches) == 1:
                    self.sid = matches[0]["id"]
                    return
                if len(matches) > 1:
                    raise ValueError("Several places have that name. Close the extra ones.")
                if attempt < 9:
                    time.sleep(2)
            raise RuntimeError(f"Could not find {self.place!r}. Open places: "
                               f"{[(p['name'], p.get('file')) for p in places]}")
        except BaseException:
            self.close()
            raise

    def send(self, message):
        self.process.stdin.write((json.dumps(message) + "\n").encode("utf-8"))
        self.process.stdin.flush()

    def rpc(self, method, params, timeout=60):
        self.number += 1
        self.send({"jsonrpc": "2.0", "id": self.number, "method": method, "params": params})
        deadline = time.monotonic() + timeout
        while True:
            try:
                line = self.inbox.get(timeout=max(0, deadline - time.monotonic()))
            except Empty:
                raise TimeoutError(f"{method} timed out after {timeout} seconds") from None
            if line is None:
                raise RuntimeError("StudioMCP closed its output.")
            message = json.loads(line)
            if message.get("id") == self.number:
                if "error" in message:
                    raise RuntimeError(json.dumps(message["error"], ensure_ascii=False))
                return message["result"]

    def call(self, name, args, timeout=60):
        if name != "list_roblox_studios":
            args = dict(args, studio_id=self.sid)
        result = self.rpc("tools/call", {"name": name, "arguments": args}, timeout)
        if result.get("isError"):
            raise RuntimeError("\n".join(v.get("text", "") for v in result["content"]))
        return result["content"]

    def luau(self, code):
        result = self.call("execute_luau", {"code": code, "datamodel_type": "Edit"})
        return "".join(v["text"] for v in result if v["type"] == "text")

    def screenshot(self, camera=None):
        args = {"capture_id": "FilmCapture"}
        if camera is not None:
            args.update(camera_position=camera[:3], look_at_position=camera[3:6])
        result = self.call("screen_capture", args, timeout=15)
        for item in result:
            if item["type"] == "image":
                return base64.b64decode(item["data"], validate=True)
        raise RuntimeError("No image returned: " + " ".join(v.get("text", "") for v in result))


def main():
    parser = argparse.ArgumentParser(description=__doc__ or "Run Luau in an open local place.")
    parser.add_argument("--place", required=True, help="Local file name without .rbxl, or the exact place name.")
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--file", type=Path, help="UTF-8 Luau file.")
    source.add_argument("--code", help="Short Luau expression, including return.")
    source.add_argument("--save", action="store_true", help="Save the place to its existing local file.")
    args = parser.parse_args()
    script = args.file.read_text(encoding="utf-8-sig") if args.file else args.code
    with Studio(args.place) as studio:
        if args.save:
            print(studio.call("save_place", {}))
        else:
            print(studio.luau(script))


if __name__ == "__main__":
    sys.stdout.reconfigure(errors="backslashreplace")
    main()
