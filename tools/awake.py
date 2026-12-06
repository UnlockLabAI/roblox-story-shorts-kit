# Keep a lit Windows display awake during capture.
# The request lasts while the process is running.
# Wake the monitor by hand before starting this tool.
import argparse
from contextlib import contextmanager
import ctypes
import time


@contextmanager
def keep_display():
    set_state = ctypes.windll.kernel32.SetThreadExecutionState
    continuous = 0x80000000
    if not set_state(continuous | 0x00000002 | 0x00000001):
        raise OSError("Windows declined the request to keep the display awake.")
    try:
        yield
    finally:
        set_state(continuous)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Hold a display and system power request.")
    parser.add_argument("--seconds", type=int, default=3600, help="Release the request after this many seconds.")
    args = parser.parse_args()
    if args.seconds <= 0:
        parser.error("Use a positive number of seconds.")
    with keep_display():
        time.sleep(args.seconds)
