# 01. Build the sets and show one still per beat

**To the studio worker.** Make a portrait storyboard for `<FILM_TITLE>`. Use the open place named `<PLACE_NAME>`. The Studio place list may call an unpublished local place `Place1`. Its `file` must be `<PLACE_NAME>.rbxl`. Read `work/script.txt`, one spoken line per row. Keep its wording. The viewer should understand `<STORY_RULE>` in the opening picture. Our main character is `<CHARACTER_AND_DISTINCTIVE_DETAIL>`. Use `<LOCATIONS>`. The director will review stills before you capture motion.

1. **Make the voice first.** Follow `tools/README.md` to make `work/voice/voice.wav` and `work/voice/words.json`. Match the spoken words to the script in order. Record the duration and any mismatches. The voice is the clock. Use the start of an actual word for each cut. Keep the same voice and word times through later passes.
2. **Fill in the cut times.** The director wrote the shot list below before the voice existed, so every time cell says `pending`. Open `work/voice/words.json`. For each row, find the cue word on that row's script line. If the word appears more than once on the line, use the one the director meant. Replace `pending` with that word's start time `s` in seconds. Then check each shot's length. Split a long line across camera angles. Keep each angle at 2.5 seconds or less. If you split or add a shot, add a row and tell the director. Give every shot a visible action or camera move. Show the result of the action as well as its cause.
3. **Build the sets.** Give each location a different color and light. Keep the main character's clothes and story prop consistent. Start with simple parts. If using free models, record the asset ID, title and creator in your local notes. Remove scripts, sounds and remote events from inserted models. Save the place after each set. Test one arm pose before building a whole sequence.
4. **Write the scene file.** Save your own `work/scene.lua` before running it. Use the camera interface in `tools/README.md`. Stage the actors for time `t` and return the camera position, target and field of view. Keep the scene and camera repeatable when you visit the same time twice. Build sets and actors before asking for frames.
5. **Check the portrait crop.** Measure the Studio viewport and capture a test picture with the shot's camera. Compare a straight crop with a 90-degree camera roll if needed. Rotate the rolled picture upright and check the signs, shadows and faces. Record the source size, cropped size and scale to 1080 by 1920. Give the opening a readable subject from the first frame.
6. **Capture the boards.** Use `tools/capture.py --at` with a time in each beat. Collect at least one still per line and one per distinct camera angle. Include captions. Take an opening strip at quarter-second intervals through the first three seconds. Sample the main action at half-second intervals. Put each group in its own folder. Review the sheets at thumbnail size and open any unclear cell at full size.

The director fills one row per shot. Use script line numbers starting at 1. Repeat a line number if the line spans two shots. Leave the time as `pending`. The worker replaces it in step 2. "Shot size" means how much the camera shows, such as a wide shot, a medium shot or a close-up. If the camera stays still, write "locked camera" under camera move.

Example row, before the voice exists: `2` | `rang` at `pending` | garden, medium shot | Pip rings the bell | locked camera | the mouse opens its eyes and waves

| Line | Cut word and time in seconds | Place and shot size | Who does what | Camera move | What the viewer can see change |
| --- | --- | --- | --- | --- | --- |
| `<LINE>` | `<WORD>` at `pending` | `<PLACE_AND_SIZE>` | `<ACTION>` | `<MOVE>` | `<VISIBLE_RESULT>` |

**Check the picture.** Mute the sound and cover the captions. Can you see `<STORY_RULE>`? To show a block character floating or landing, use a full body, a strip of ground and a shadow. Avoid foot close-ups. In the sample film the three adults have air between their shoes and shadows, while the child's shoes touch the ground. Leave space for captions below faces and props.

**Stop here.** Return the shot list with every time filled in, one labeled sheet with the line or shot IDs, the opening and action strips, and the folders with individual stills. Ask the director to review the pictures.

**On every pass.** Work locally. Skip publishing, uploads, purchases and mouse or keyboard control. Give each screenshot a 15-second timeout. After three consecutive failures, stop capture, record display state and report the last good frame. Record the step, exact error text, attempted fix and time spent in your local notes. Write scripts to files before running them.
