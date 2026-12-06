# Make a Roblox story short

Turn a short script into a vertical movie with a narrator and captions. You choose the story. One Claude writes the shooting brief and reviews the pictures. A second Claude builds the sets and moves the actors and camera in Roblox Studio. You can stop after the first sheet of pictures and change a shot before spending time on a render.

The example is a 60.6-second story about a town where telling a lie makes you float. The finished movie has 1,818 frames at 1080 by 1920, with sound and 30 frames per second (fps). The companion tutorial and the finished short are on the Unlock Lab YouTube channel: https://www.youtube.com/@UnlockLabAI

## What you need

A Windows PC, Roblox Studio with a Roblox account, Claude Code with access to Opus, Python 3.11, and FFmpeg with `ffprobe` on your command path. The kit is free. Claude Code uses your own account's allowance. Voice generation and word timing run on your PC. You will need the Python packages and model files for the first run. The production used Windows 11, Python 3.11.9 and FFmpeg 8.1.2. [Install Roblox Studio](https://create.roblox.com/docs/studio/setup) · [Claude Code](https://claude.com/claude-code) · [Python](https://www.python.org/downloads/) · [FFmpeg](https://ffmpeg.org/download.html)

## Set up once, by hand

1. **Open the kit.** Extract it into a folder whose full path uses plain English letters, digits and simple punctuation. Open that folder in File Explorer. Open PowerShell there. You should see this README when you run `dir`. Keep the terminal in that folder for all commands below.
2. **Open a local place.** Install Studio, sign in, and open a new Baseplate. Choose **File > Save to File**. Give the local file a simple name such as `MyTown.rbxl`. Keep the place open in edit mode. Use the file name without `.rbxl`, here `MyTown`, as the place name in your briefs. Studio's connection lists a local place that was never published as `Place1`, with your file name beside it. The kit's tools find the place by its file name.
3. **Turn on the Studio connection.** In Studio, open **Assistant > … > Manage MCP Servers**. Turn on **Enable Studio as MCP server**. If your version shows **Settings > MCP Servers** under the dots, use that page. MCP lets the worker send commands to the open place. [Studio connection guide](https://create.roblox.com/docs/studio/mcp)
4. **Register Studio with Claude Code.** In PowerShell, run this once. It registers the local Studio launcher under the name used in this kit.

   ```powershell
   claude mcp add --scope user --transport stdio Roblox_Studio -- cmd.exe /c "$env:LOCALAPPDATA\Roblox\mcp.bat"
   ```

   Open a fresh Claude Code session with `claude`. Enter `/mcp`. Check that `Roblox_Studio` is connected. Ask Claude to list the open Studio places and read the Workspace children for your place. Compare the name and children with Studio's Explorer before you let the worker change anything. If it is already registered, start with this check.

5. **Prepare the actors and window.** For scripted arm poses, open **Explorer > StarterPlayer**, then set **AvatarJointUpgrade** to **Disabled** in Properties. Make the Studio window as tall as your screen allows. Collapse the top ribbon or bottom Command Bar if you need more height. Keep the display on, Studio open, and the viewport size steady during capture.
6. **Prepare Python and the voice models.** First check that Python 3.11 is installed. In the kit's PowerShell window, run `py -3.11 --version`. Go on when it prints `Python 3.11.x`. If it says "No installed Python found!" or the command is not found, use the Python link above to install Python 3.11.9 for Windows (64-bit). Keep the Python launcher and pip selected in the installer. Then close PowerShell, open it again in the kit folder and check again.

   Now run the commands below, one at a time. The first creates a private Python environment for your movie. The second must print `Python 3.11.x`. If it does not, stop here and fix the first command. The third installs the versions used here. It can take a few minutes and about 370 MB of disk space. The last two should print version numbers. Then follow the model setup in the tool guide before starting the first brief. [Tool guide](tools/README.md)

   ```powershell
   py -3.11 -m venv film-env
   .\film-env\Scripts\python.exe --version
   .\film-env\Scripts\python.exe -m pip install -r requirements.txt
   ffmpeg -version
   ffprobe -version
   ```

## Make your first film

7. **Write two sentences first.** In the kit folder, create a folder named `work`. Inside it, create `script.txt` in a text editor and save it as UTF-8. Put one spoken line on each row. Choose something you can show in a picture. The example script has 22 lines if you want to see a longer story. [Example script and shot guide](example/README.md)
8. **Start the director.** Open a fresh Claude Code chat in this folder. Paste the director prompt. Give it your exact place name and describe what the first picture should show. The director prompt lists the other details it needs. Ask it to fill in the first brief and save it as `work/01-stills.md`. Text in angle brackets, like `<PLACE_NAME>`, is a field to fill. The voice does not exist yet, so the director cannot know when each word is spoken. In the shot list, the director fills in the line number and the cue word, and writes `pending` for the time. The worker fills in the times after it makes the voice. Let the director plan while a separate worker handles Studio. [Director prompt](director-prompt.md) · [Stills brief](briefs/01-stills.md)
9. **Run the stills brief.** Open a second terminal in the same kit folder. Use the command for your shell in the worker guide. The worker makes the voice and a list of the time each word is spoken. It writes those times into the `pending` cells of the shot list, then builds your scene and captures stills. Show the director the saved sheets and open them yourself. On mute, can you tell who does what in the first picture? Revise that shot if the answer is unclear. [Worker commands](run.md)
10. **Watch a moving preview with sound.** Once the stills pass, ask the director for `work/02-animatic.md`. Run it with the same worker command and the new brief name. The worker captures 10 different pictures per second and makes a preview. Play `work/animatic.mp4` with the sound on. Give the director the full grid at five pictures per second and detail grids at ten. Approve the action, cuts and sound before the final capture. [Preview brief](briefs/02-animatic.md)
11. **Render the final movie.** Have the director fill in `work/03-final-render.md` and choose a new output name such as `work/final.mp4`. Run that brief. The worker captures a fresh picture for every 1/30 second. Play the MP4, check the director's sheets from the export, and read the worker's checks for size, duration, frames, sound and full decode. Keep the approved frame folder for repairs. [Final render brief](briefs/03-final-render.md)
12. **Fix a single shot if needed.** Tell the director the exact time and what you see. Run its filled `work/04-fix-one-shot.md`. The worker checks both ends of the cut, replaces just the affected frames in a new version, and reuses the sound. Review the new cut with its neighbors. [One-shot repair brief](briefs/04-fix-one-shot.md)

## How long did it take?

Measured on an **RTX 3050 Laptop GPU with 6 GB**. These are separate jobs from our production. Review and fixes add time.

| Job | What happened on this machine |
| --- | --- |
| Two-sentence test | About 25 minutes for a 12-second movie, including about 10 minutes lost to one stuck frame. |
| Stills for the longer story | About 33 minutes for the first pass, including voice, sets and six rounds of stills. |
| 10 fps preview | 606 frames in 11.6 minutes for capture alone. The preview including review, fixes and assembly took about 30 minutes on the successful run. |
| 30 fps final | 1,818 frames in 39.8 minutes for capture alone. The first assembly and checks took about four more minutes. |
| One late repair | Seven minutes to fix a cut, replace 64 frames, assemble and check the new movie. |

For missing places, timeouts, blurry pictures or a sideways shot, start with the symptom on the troubleshooting page. [Troubleshooting](TROUBLESHOOTING.md)

## Credits and changes

This workflow uses **roblox-in-this-town** by **laSenu** and the **roblox-in-this-town contributors**. The `skill/roblox-in-this-town/` folder contains their original skill and its MIT notice. The director and worker can read the bundled skill directly. Its own README also explains how to install it in Claude Code. [Original project](https://github.com/laSenu/roblox-in-this-town) · [Bundled skill](skill/roblox-in-this-town/SKILL.md) · [Original license](skill/roblox-in-this-town/LICENSE)

Unlock Lab wrote the example production and adapted its tools and briefs for this kit. Our changes include the 90-degree portrait capture, short capture timeouts, word-timed shot reviews and a repair tool that checks each frame outside a cut. The example scene and camera files are for study. They depend on sets and props from the production place. [Example notes](example/README.md) · [Unlock Lab license](LICENSE)
