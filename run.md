# Run one worker brief

Keep the director chat open. Use a second terminal in the folder that contains `README.md`. First have the director fill in every field of `work/01-stills.md`. The only exception is the time cells in the shot list. They stay `pending` until the worker makes the voice. Open that file and check the place name. The worker reads the file as its instruction. It can use Studio and write files in this project. Run one worker at a time.

## Windows PowerShell

If you use Windows PowerShell 5.1, set `$OutputEncoding = [System.Text.UTF8Encoding]::new($false)` once in the worker terminal. This keeps punctuation from the brief intact when PowerShell sends it to Claude.

```powershell
Get-Content -Raw -Encoding UTF8 work/01-stills.md | claude -p --model opus --output-format stream-json --verbose --allowedTools "mcp__Roblox_Studio" "Bash" "PowerShell" "Write" "Edit" "Read" "Glob" "Grep" "Skill" --disallowedTools "mcp__Roblox_Studio__open_cloud_invoke" "mcp__Roblox_Studio__upload_image" "mcp__Roblox_Studio__store_image" "mcp__Roblox_Studio__submit_feedback" "mcp__Roblox_Studio__create_skill" "mcp__Roblox_Studio__edit_skill" "mcp__Roblox_Studio__user_mouse_input" "mcp__Roblox_Studio__user_keyboard_input" "Agent" "Task" > work/01-events.log 2> work/01-worker.err
```

## Git Bash on Windows

```bash
claude -p --model opus --output-format stream-json --verbose --allowedTools "mcp__Roblox_Studio" "Bash" "PowerShell" "Write" "Edit" "Read" "Glob" "Grep" "Skill" --disallowedTools "mcp__Roblox_Studio__open_cloud_invoke" "mcp__Roblox_Studio__upload_image" "mcp__Roblox_Studio__store_image" "mcp__Roblox_Studio__submit_feedback" "mcp__Roblox_Studio__create_skill" "mcp__Roblox_Studio__edit_skill" "mcp__Roblox_Studio__user_mouse_input" "mcp__Roblox_Studio__user_keyboard_input" "Agent" "Task" < work/01-stills.md > work/01-events.log 2> work/01-worker.err
```

The terminal may look quiet. Both commands write progress to `work/01-events.log` and errors to `work/01-worker.err`. Let the command finish. Read the worker's notes and open its output pictures. For each new pass, change the input file and both log names. For example, use `work/02-animatic.md`, `work/02-events.log` and `work/02-worker.err`. A repeat run also needs fresh log names. Keep run logs on your own computer.

## What the switches do

`-p` reads the brief in a single headless run. `--model opus` selects the model used in the production. `--output-format stream-json --verbose` writes one progress event per line. `--allowedTools` gives the worker the local Studio tools, both shells, project file tools and the ability to read a skill. These commands use the same model, output options, allow list and deny list as the production worker. Git Bash reads the brief with `<`. PowerShell feeds the file through a pipe.

`--disallowedTools` names the individual tools below. The brief must also say to use the local place only, use only free assets, avoid paid services, and keep the result local. Shell access can do more than the Studio tools listed here.

| Tool removed | Why it stays off |
| --- | --- |
| `open_cloud_invoke` | Blocks the Studio route to Open Cloud operations. The deliverable is a local movie. |
| `upload_image` | Keeps project pictures off Roblox's upload service. |
| `store_image` | Keeps frame images on the local disk, outside the Studio image store. |
| `submit_feedback` | Prevents the worker from sending feedback about the session. |
| `create_skill` | Keeps the worker from creating a Studio skill while filming. |
| `edit_skill` | Protects existing Studio skills from edits. |
| `user_mouse_input` | Leaves clicking, dragging and window control to you. |
| `user_keyboard_input` | Leaves typing and shortcuts in Studio to you. |
| `Agent` | Keeps this worker from starting another agent. |
| `Task` | Blocks the other task-delegation tool name used in the production command. |

The Studio tool names include the registered server name `Roblox_Studio`. Use the registration command in the setup guide so those names match. [Setup guide](README.md)
