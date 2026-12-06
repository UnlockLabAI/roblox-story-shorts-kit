# Local film tools

Run the commands from the kit folder. These examples use the PowerShell path to the Python 3.11 environment from the main README. In Git Bash, use `./film-env/Scripts/python.exe` as the first word. FFmpeg and ffprobe must both be on your PATH. For any command below, use `--help` to see the inputs. `timeline.py` is not a command. It is a shared library that the other tools use to read word times, draw captions and make review sheets.

## Voice models

Create `models` in the kit folder. Download the two files linked below into it. Keep their file names. The original production used these Kokoro v1.0 models.

- [kokoro-v1.0.onnx](https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.1/kokoro-v1.0.onnx)
- [voices-v1.0.bin](https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.1/voices-v1.0.bin)

Create `models/whisper`. Download the following four files into that folder. Each link below downloads the file itself. The model's page is [English word timing model](https://huggingface.co/Systran/faster-whisper-base.en/tree/main) if you want to see its **Files and versions** list.

- [config.json](https://huggingface.co/Systran/faster-whisper-base.en/resolve/main/config.json?download=true)
- [model.bin](https://huggingface.co/Systran/faster-whisper-base.en/resolve/main/model.bin?download=true)
- [tokenizer.json](https://huggingface.co/Systran/faster-whisper-base.en/resolve/main/tokenizer.json?download=true)
- [vocabulary.txt](https://huggingface.co/Systran/faster-whisper-base.en/resolve/main/vocabulary.txt?download=true)

```text
models/
  kokoro-v1.0.onnx
  voices-v1.0.bin
  whisper/
    config.json
    model.bin
    tokenizer.json
    vocabulary.txt
```

The two Kokoro files take about 353 MB. The word timing model takes about 148 MB. To check the downloads, run `Get-ChildItem models, models/whisper | Select-Object Name,Length` in PowerShell. All names must match the list above. Your browser may add `(1)` or `.txt` to a name. If so, rename the file. `kokoro-v1.0.onnx` should be about 325 MB and `model.bin` about 145 MB. Once these files and the Python packages are in place, speech and word timing run locally. If you recorded your own voice, you only need the four Whisper files. A local base.en snapshot made by the original film tools also works inside `models/whisper`.

## Make a clock

`voice.py` makes the narration clock that all later steps follow. Put the spoken English script in `work/script.txt`, one spoken line per row. Do not include headings or stage directions. Choose a fresh folder for each new take.

```text
.\film-env\Scripts\python.exe tools/voice.py --script work/script.txt --models models --out work/voice
```

The output is `work/voice/voice.wav` and `work/voice/words.json`. In each word entry, `w` is the script word, `s` and `e` are seconds, and `line` starts at 1. Listen at any word marked `interp`. Its time is an estimate. For your own recording, add `--recording work/narration.wav`. The recording must match the script, in order. To try another local synthetic voice, pass `--voice <VOICE_ID>` and choose a new output folder.

## Prepare the scene and frames

The worker writes a self-contained Luau scene and its shot changes for your own story. It can load that file with `.\film-env\Scripts\python.exe tools/studio.py --place "<PLACE_NAME>" --file work/scene.lua`. If the file defines a separate build function, the worker calls it after loading. The place must already be open in Edit mode. To save to the existing local place file, run this as a separate command: `.\film-env\Scripts\python.exe tools/studio.py --place "<PLACE_NAME>" --save`.

The scene must provide `_G.FM.frame(t)`. Each call sets every moving part to its pose at that absolute time in seconds. Return a string of seven comma-separated numbers giving the camera position (x, y, z), target (x, y, z) and vertical field of view in degrees. The extended form `cx,cy,cz,lx,ly,lz,vfov,line|anchors|changed` also works. Set `changed` to 1 when lighting or sets change so capture waits for exposure. The capture tool supplies `_G.FM.L[line]` with fields `s` and `e`. It supplies `_G.FM.WT[line]` with an ordered list of words. Each entry contains the normalized word `k` and the times `s` and `e`.

```text
.\film-env\Scripts\python.exe tools/capture.py --place "<PLACE_NAME>" --out work/stills --at 0.5 2.0
.\film-env\Scripts\python.exe tools/capture.py --place "<PLACE_NAME>" --out work/frames10 --fps 10
```

Pick real times inside your narration. The first command produces captioned stills and `sheet.jpg`. The second produces one JPEG per real scene time and `frames.json`. It first takes a warm-up picture. It stops if the viewport size changes. At the end it restores the editor camera, quality setting, hover outline and selection. Rolled capture is the production method. It sets a Scriptable camera, holds it on every rendered frame until the capture ends, reads back its roll, then rotates the picture upright. If testing ordinary upright capture, add `--camera-mode upright`. This sends camera position and target with the screenshot request and uses a smaller crop.

`capture.py` writes `frames.json` for you. You only need its format if you want to test mixing and assembly without Studio, using pictures you drew yourself. Use 1080 by 1920 JPEGs named `000000.jpg`, `000001.jpg` and so on. The number of frames is the voice length times the frame rate, rounded up to a whole frame. For example, 4.805 seconds at 10 fps needs 49 frames, numbered 0 to 48. Write `frames.json` in the same folder like this. The example shows only the first two of the 49 frame entries. Yours needs one entry for every frame:

```json
{
  "fps": 10,
  "total": 49,
  "viewport": [1600, 900],
  "mode": "rolled",
  "voice_sha256": "<SHA256_OF_voice.wav>",
  "words_sha256": "<SHA256_OF_words.json>",
  "frames": {
    "0": {"t": 0.0, "cam": [0, 10, -20, 0, 5, 0, 70], "line": 1},
    "1": {"t": 0.1, "cam": [0, 10, -20, 0, 5, 0, 70], "line": 1}
  }
}
```

The frame keys are zero-based frame numbers written as text. `viewport` is the Studio viewport size that was measured, not the output size. The two hashes must come from the exact `voice.wav` and `words.json` you use, because `assemble.py` refuses a different word file. In PowerShell, `(Get-FileHash work/voice/words.json).Hash.ToLower()` prints a hash.

Capture keeps a lit Windows display awake for its entire run. You can also run `.\film-env\Scripts\python.exe tools/awake.py --seconds 3600` in a second terminal between stages. Press Ctrl+C there to release the request early.

## Mix and export

The sound generator makes a wind bed, a pop and a soft landing. Choose the effect time by reading the matching word time in `words.json`. Replace the example time with your own. Omit the bed and effect options for a narration-only mix.

```text
.\film-env\Scripts\python.exe tools/synth_audio.py --out work/sounds
.\film-env\Scripts\python.exe tools/mix.py --voice work/voice/voice.wav --bed work/sounds/wind.wav --effect 1.2 work/sounds/pop.wav --out work/mix.wav
.\film-env\Scripts\python.exe tools/assemble.py --frames work/frames10 --audio work/mix.wav --out work/animatic.mp4
.\film-env\Scripts\python.exe tools/grid.py --video work/animatic.mp4 --rate 5 --out work/grid10
```

Read each grid row from left to right. The animatic captures 10 different pictures per second. Its MP4 plays at 30 fps, so each picture holds for three output frames. When the director approves the animatic, capture again at 30 fps in `work/frames30`. Assemble that new folder with the approved mix. A full render captures every output frame in Studio. To zoom in on a sequence, choose `--rate 10 --start <SECONDS> --end <SECONDS>` and a fresh grid folder. For the full final overview, use `--rate 2`.

## Replace one shot

Use zero-based whole frame numbers. For a cut at time `t`, the first frame of the new shot is the first frame whose time is at least `t`. At 30 fps, an edit from 1.0 through just before 2.0 seconds replaces frames 30 through 59. Capture three extra frames on either available side. Leave out overlap that would fall outside the film.

```text
.\film-env\Scripts\python.exe tools/capture.py --place "<PLACE_NAME>" --fps 30 --start-frame 27 --end-frame 63 --out work/patch
.\film-env\Scripts\python.exe tools/patch.py --base work/frames30 --replacement work/patch --start-frame 30 --end-frame 60 --out work/frames30-v2
.\film-env\Scripts\python.exe tools/assemble.py --frames work/frames30-v2 --audio work/mix.wav --out work/final-v2.mp4
.\film-env\Scripts\python.exe tools/grid.py --video work/final-v2.mp4 --seams 30 60 --out work/seams
```

The end frame is excluded. The patch tool compares the overlap, keeps the base pictures there and checks every outside picture byte for byte. Reuse the same voice, word file, mix, camera mode, frame rate and viewport. Open both seam strips from the new MP4 and inspect the two frames on either side of each cut.
