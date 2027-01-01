# How I built Hollowed with JetBrains tools and AI

*Entry for Best AI-Powered Workflow Story. Working draft: lines marked TODO still need finishing.*

I came to this hackathon from cybersecurity. I had never used Godot, written GDScript or made a 3D game. A few weeks later I had a playable stealth-horror game with enemies that share what they know.

The most useful thing I learned wasn't how to get AI to write code. It was **how to check its work.**

## Who did what

| Tool | Role |
|---|---|
| **Junie** | Built whole features from written specs: the countdown and HUD, the Hive awareness meter, the leaderboard. |
| **JetBrains Rider** | Where I edited scripts, ran Junie, searched the project and reviewed every diff. |
| **Claude** | Tutor and pair programmer: explained Godot, drafted the core scripts and the Junie specs, helped me debug, and generated the sound effects and Pete's walk and idle animations. |
| **Me** | The game's idea, story, characters and level tuning, every playtest, and the decision on what went in. |

Character art was generated with Google Nano Banana 3 and turned into 3D with Meshy. See [CREDITS.md](CREDITS.md).

## How I worked with Junie

1. **Rules first.** [`.junie/guidelines.md`](.junie/guidelines.md) sets the engine version, code style and limits, such as "don't touch the Hive scripts" and "no third-party assets".
2. **One task, one file.** Each job is a spec in [`.junie/tasks/`](.junie/tasks): the context, what to build, which files may change, and a "Done when" checklist.
3. **One-line prompt:** `Do the task described in .junie/tasks/01_countdown_hud.md`
4. **Check the diff, then play the game.** Junie couldn't run Godot in my setup, so testing was always my job.
5. **One commit per task,** labelled `Junie: ...`, so the history shows what it built.

The specs were worth the effort. In all three features, Junie changed only the files it was allowed to.

## Real moments

### The prompt that didn't work, and the one that did
My first try was pasting the whole countdown spec into Junie's terminal. Every line was sent as a separate message. Saving the spec as a file and sending one line pointing to it fixed that, and the specs became part of the repo. Junie then finished the countdown and HUD in **2 minutes 9 seconds**.

### The summary that was wrong
Junie's report on that task listed two files with one changed line each. `git diff --stat` showed 49 changed lines in one file and 30 in another, plus a new scene and script. The work was good, but the summary wasn't.
**Lesson:** review the diff, not the description of the diff.

### The leaderboard that forgot everyone
The leaderboard worked on the first run. I escaped as EZ, restarted, escaped as RZ, and EZ was gone.

I opened the save file and found only RZ. So scores were being saved, then thrown away on loading, and the next save wrote over them. The likely cause was that Godot reads every number in a JSON file back as a decimal, so a check for whole numbers would reject every saved score.

I gave Junie a bug report with the steps, the evidence and the likely cause. It fixed the loading and added warnings, so rejected scores can't disappear silently again. I tested it across restarts with new entries, and every score stayed.
**Lesson:** a precise bug report gets a precise fix.

### Search beats staring
The whole game stopped working after I dragged a script into my scene. Nothing in Godot's scene tree looked wrong. Rider's **Find in Files** showed that my main scene was pointing at `debris.gd`. I had replaced the game manager's script by accident.

### Guess, measure, fix
After a restart, every enemy froze. The first theory was that the navigation map loaded too late. The fix for that made it worse. So we printed the numbers instead: the map was ready and a path existed, but the distance to the target never changed. The code was asking for a new path every frame, and every new path began at the enemy's own feet.
**Lesson:** when a fix makes things worse, stop guessing and measure.

### Code I replaced, and why
Junie's countdown used two flags to stop an ending from happening twice. That was a careful touch I hadn't asked for. When I added a third ending, two flags would have become three, so they were replaced with one flag and one function that every ending goes through.

### The bug Junie caught
*TODO: fill in after the final Junie code review. What it found, what I changed, and what I turned down.*

## What I'd tell other builders
*TODO, in my own words.*

## What I couldn't have done before
*TODO, in my own words.*