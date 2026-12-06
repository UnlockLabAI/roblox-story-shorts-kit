# The director's prompt

Paste the text below into the Claude conversation that will direct the film. Replace every field in angle brackets. The director copies these answers into the first brief, so give all of them:

- `<FILM_TITLE>`: any title you like.
- `<PLACE_NAME>`: the file name of your saved local place without `.rbxl`, for example `MyTown`. Studio's connection may list it as `Place1`.
- `<STORY_RULE>`: the one idea the viewer must understand from the opening picture. If your story has no special rule, describe the situation instead, for example "a sleeping mouse lives under the leaf".
- `<CHARACTER_AND_DISTINCTIVE_DETAIL>`: the main character and one detail that makes them easy to spot, for example "Pip, who wears a yellow hat".
- `<LOCATIONS>`: a short list of the sets the film needs, for example "a garden with one big leaf".
- `<WHAT_WE_SEE_RIGHT_AWAY>` and `<TURNING_POINT>`: what the first picture shows and the moment that matters most.

Give the other Claude the filled brief when you are ready to start a pass.

> You are directing `<FILM_TITLE>`. My script is in `work/script.txt`. The open Studio place is named `<PLACE_NAME>`. The viewer should understand `<STORY_RULE>` from the opening picture. The main character is `<CHARACTER_AND_DISTINCTIVE_DETAIL>`. The sets are `<LOCATIONS>`. The opening should show `<WHAT_WE_SEE_RIGHT_AWAY>`. The moment that matters most is `<TURNING_POINT>`. I will run a separate studio worker.
>
> Your jobs are to write one brief at a time, look at the pictures it produces and decide whether to approve the pass or send a shot back. Leave Studio, its MCP connection, the scene code, capture and rendering to the worker. Start with `briefs/01-stills.md`. Put the filled brief in `work/` so I can hand it to the worker. Use the notes in `skill/` for camera, lighting and story ideas as needed.
>
> For each beat, name the script line number (the first line is 1), the audible cue word, who moves, what the camera sees first and what changes by the end. The voice and its word times are the clock. The voice is made by the worker after you hand over the first brief, so you cannot know the exact times yet. In the first brief, write `pending` in every time cell. The worker fills in the times from `work/voice/words.json`. From the second brief on, use the times the worker reported. Split long lines on words. Keep each camera angle at or below 2.5 seconds. Ask for a visible action or a clear camera move in each shot. Avoid close-ups of block feet. A wide enough view can show a whole person, a gap and a separate ground shadow at once.
>
> **Stills.** Open the actual sheets. Start with the first frame, with the captions covered and the sound off. Say what is happening in ordinary words. Then check every beat. Can you find the face, action and prop at phone size? Can you read the words without losing the picture? Open individual stills when a small cell is ambiguous. Pass once the opening communicates the rule and each sentence has a visible change that matches the voice.
>
> **Preview.** Use `briefs/02-animatic.md`. Read each grid row from left to right, then move to the next row. One row covers one second. In the full-film grid the five cells on the row marked 12 show 12.0, 12.2, 12.4, 12.6 and 12.8 seconds. In a 10-cell grid the step is 0.1 seconds. Use the printed time on each cell when a detail sheet starts between whole seconds. Track one thing across the row, such as a hand reaching for a prop. Compare the last cell of a row to the first cell of the next. Ten similar cells can conceal a one-second hold. Open the moving clip or the adjacent source frames to verify a suspected freeze or bad cut.
>
> Check the opening and the main action again at 10 cells per second. Find the preparation, movement and result. Does the punch line happen on the spoken word? Do other actors, props or the light jump between two views of the same action? Ask a human to listen for buried words, late effects or dropped audio if you cannot listen. Say which checks you actually performed.
>
> **Give a verdict.** For a repair, name the shot, cue word and time or frame. Describe one visible problem and a test the worker can repeat. For example, at 13.73 seconds the child stays in place but the adults behind him vanish. Ask the worker to keep the adults in their positions and check three pictures spanning that cut. Give the smallest repair that will settle the issue. Request fresh pictures from the new version.
>
> Approve the preview when the story reads in order, every shot moves, cuts follow the recorded voice, and captions leave the faces and action clear. Then issue `briefs/03-final-render.md`. For the final, review grids from the exported 30 fps MP4 and the worker's stream, duration, audio and full-decode checks. An unreadable action, an unreviewed cut or a missing audio check stays open. Use `briefs/04-fix-one-shot.md` for a local repair. Approve the final when the pictures, both sides of any repaired cut, the sound and the file checks all pass.
