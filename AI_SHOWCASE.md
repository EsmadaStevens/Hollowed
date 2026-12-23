# AI-Powered Workflow: Building Hollowed

*Working notes for the Best AI-Powered Workflow Story bonus. To be polished before submission.*

## Starting point

I came to this hackathon from cybersecurity, with no experience of Godot, 3D or GDScript. The goal was to build a working stealth game, and to **understand every line** of it rather than paste code I couldn't explain.

## Tools and what each one did

| Tool | What it did |
|---|---|
| **JetBrains Rider** | Where all GDScript was written and edited, alongside the Godot editor. Rider's `.idea` project folder is committed as evidence. *(TODO: connecting Rider to Godot's GDScript language server didn't work at first, so Godot classes showed as "unrecognised". Note here whether this gets fixed.)* |
| **Junie** | *TODO: planned as a code reviewer for the finished project. Record what it found and what was changed as a result.* |
| **JetBrains Air** | *TODO: describe once used.* |
| **AI assistant (Claude)** | Step-by-step tutor: explained each Godot concept before we built it, wrote first drafts of scripts that I typed, read and tested, and helped diagnose bugs from my screenshots of errors and debug output. |

## Milestones so far

1. **Greybox facility**: five rooms and a corridor built from simple shapes, seen through an isometric camera.
2. **Pete**: movement rotated 45° to match the isometric view, plus sprinting and a smooth follow camera.
3. **First infected**: patrol route, 90° vision cone with line-of-sight raycasts, chase and search.
4. **The Hive**: a global Hive Manager. One infected reports Pete's last known position; the others receive it and investigate. **This was the core technical proof of the whole design.**
5. **Visible Hive communication**: a crimson pulse travels from the reporter to each receiver before they react, so players can *see* the Hive talk.
6. **Browser build**: switched to the Compatibility renderer and confirmed the game runs in a web browser.

## Debugging stories

### 1. The invisible space
The game logged 32,000 errors and Pete couldn't move backwards. The Debugger read: *The InputMap action "move_back" doesn't exist. Did you mean "move_back "?* A trailing space in an input action name. **Lesson:** read the error message before changing code.

### 2. Edit the original, not the copy
The second infected crashed with a "null instance" error. The vision marker and pathfinding node had been added to the *first infected's copy* in the main scene, not to the original `infected.tscn`, so new copies didn't get them. **Lesson:** in Godot, edit the original scene to change every copy.

### 3. The navigation bug: guess, measure, fix
After an automatic restart, every infected froze.
- **First guess:** the navigation map wasn't loaded yet. We added a delay, and it made things worse: now they froze on a fresh start too.
- **Measure instead of guessing:** we added a debug print showing map status, path length, the "finished" flag and the distance to target. The output showed the map was ready and a path existed, but the **distance never changed**.
- **Real cause:** the code requested a new path every frame, and every new path started at the infected's own feet. The engine's check for skipping that first point includes height, so "next step = where I'm standing" meant zero movement.
- **Fix:** choose the first path point that is actually somewhere else (ignoring height), and decide "arrived" by flat distance only.

**Lesson:** when a fix makes things worse, stop guessing and measure.

## What I'd tell other builders

*TODO*

## What I learned

Junie's summary listed the wrong files (+1 −1); git diff --stat showed the real changes. Lesson: check the diff, not the summary.
Dragging a script onto a node silently replaced Main's script; found it by searching files for debris.gd.
Testing found that the leaderboard lost scores between sessions. Checking the save file showed that saving worked but loading discarded entries, which narrowed it to JSON number types. Junie was given a precise bug report and fixed it.
*TODO*