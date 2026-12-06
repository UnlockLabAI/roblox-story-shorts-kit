# 03. Capture the approved film at 30 fps

**To the studio worker.** The director has approved the preview for `<FILM_TITLE>`. Use the open place `<PLACE_NAME>`. The Studio place list may call an unpublished local place `Place1`. Its `file` must be `<PLACE_NAME>.rbxl`. The remaining changes are `<SHOT_IDS_AND_FIXES>`. Deliver `work/<OUTPUT_NAME>.mp4` and keep the preview.

1. Keep the approved script, voice recording and word times. Cut long lines on words. Check the duration of each camera angle against the 2.5-second limit. Name the movement in each shot. For a block character's height or landing, frame the body and its ground shadow. Avoid foot close-ups.
2. Test the changes in stills, then inspect the affected action at 10 fps. Compare the opening picture, the turning point and the end of each action to the approved preview. If the viewport changed, compare a still from every angle in the new portrait crop. Check faces, headroom, text and shadows.
3. Keep Studio awake and measure the viewport. `capture.py` holds the display awake while it runs, so do not leave a separate awake helper running in the background. Capture all frames at **30 fps** into a fresh folder such as `work/frames30`. Frame number `n` belongs to time `n / 30` seconds. Evaluate the actors and camera at each of those times. Recheck the viewport during capture. If its size changes, stop, settle the layout and review the crop before restarting.
4. Use the approved mix. If a sound effect moved, line it up with the new picture and rebuild the mix. Assemble the portrait video at 1080 by 1920 with timed captions. Keep faces and story clues clear of text.
5. Probe the finished MP4. Record video and audio duration, size, frame rate, frame count and audio stream. Decode it from start to finish. Check loudness, then listen for speech under effects. Mark the listening check as pending if you can only measure loudness.
6. Extract pictures from the **finished MP4**. Make a full-film overview at two cells per second and 10-cell-per-second grids for `<HARD_SHOTS_AND_TIME_RANGES>`. Check the final fraction of a second, too. Look for frozen runs, one-frame flashes, faces cut off, captions over clues and people jumping at a cut.

**Hand back** the MP4, grid folders, probe and decode results, timing and remaining defects with frame numbers. Save the local place with all sets visible. Restore the hover outline if you changed it. The director decides whether a shot needs a repair.

**If capture fails**, give a screenshot 15 seconds and stop after three consecutive failures. Record the exact error text, step, last good frame, display state, fix and elapsed time. Write scripts to files before running them. Keep the same local-only tool limits as in the stills pass.
