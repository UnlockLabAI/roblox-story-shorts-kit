# Inside the floating-town film

Sam lives in a town where telling a lie makes you float. The opening shows a man reading a newspaper in midair. A rope runs from his waist down to the base of a lamp. You can see the rule before the narrator finishes the first line.

`script.txt` is the original English narration. Each of its 22 lines is one spoken beat. The finished story runs 60.6 seconds. Use it to see how much story fits in a minute.

## Read the scene and shot scripts

- `scene.lua` is the first half of the production scene. It builds the street, bedroom and clouds. It also defines the actors, lights, poses and props.
- `shots.lua` is the second half. The entries in `SH` have a `stage` function for the actors and a `cam` function for the camera. Later entries replace shots the director sent back. Near the end, `FM.frame(t)` selects a shot and returns its camera at time `t` in seconds.

These two files originally shared one Luau scope. The second half uses variables from the first. The saved Studio place contained named models in `ServerStorage.Lib`. The capture code supplied the line and word times. These are reading examples. An exact rerender would also require the original place, model library, timing files, audio and overlay setup. For your own film, the worker writes a new scene from your first brief.

## Follow the pictures

| Line | Spoken cue | What happens on screen |
| --- | --- | --- |
| 1 | “you float” | Push toward the tethered reader. Keep the air under his shoes, his shadow and the knot in the picture. |
| 2 | “one inch” | A child rises beside an adult. A small bracket measures the gap. |
| 3 | “a rope” | A bigger jump pulls the rope tight. The figure swings, then settles. |
| 4 | “He needs six” | Show the car lot and the dealer hanging above his customers. Six ropes reach the ground. |
| 5 | “three hundred feet” | Follow a long rope up from the roof. The tiny mayor is still giving his speech. |
| 6 | “Except me” | Show three adults hovering beside one grounded child. Push toward the child as he speaks. |
| 7 | “I'm Sam” | Stay with him and tilt down to the ground. The same adults keep hovering behind him. |
| 8 | “Everything is fine” | Open wide on the bedroom. Cut to the red hat, the blanket, Dad's smile and the gap opening above the rug. |
| 9 | “out the window” | From inside, watch Dad float out. Cut outside as he rises past the roof. |
| 10 | “my twelfth birthday” | Lower the camera into the town square and find Sam among the onlookers. |
| 11 | “Ten feet” | Sam speaks, bends and shoots up in front of the crowd. |
| 12 | “A hundred” | The camera follows. The rooftops drop below him. |
| 13 | “at all” | Sam looks away, then flies past the mayor and knocks off his hat. |
| 14 | “a dot” | Roads lead into a shrinking town. Sam breaks through the clouds. |
| 15 | “Same old red hat” | Clouds part to show a figure in a red hat. He turns and reveals his face. |
| 16 | “I lied to you” | Cut between their faces as Dad confesses. He kneels to the child's height. |
| 17 | “dropped an inch” | Both bodies drop. A little cloud stirs below them. |
| 18 | “the other half” | Move sideways and rise. Two small people hang above the drifting clouds. |
| 19 | “there to hear it” | Show Dad alone in a sea of clouds, then return to the child listening. |
| 20 | “every single day” | Show Sam, cut to Dad's reaction, then show them falling in a hug. |
| 21 | “home before dinner” | They touch down. Pull back to the mailbox and lit window. |
| 22 | “in the comments” | Sam points down, then looks up. Dad tells one last small lie and rises again. |

## One cut worth studying

The first version of line 6 showed block shoes close to the lens. The colored blocks filled the frame and hid the gap above the ground. In the final version, whole figures and separate shadows make the idea visible. At 13.73 seconds the camera arrives at the view used for line 7. Keeping the same adults and the same bobbing motion behind the child made the cut work. Find the comments starting with “Final line 6” and “Final line 7” in `shots.lua`.
