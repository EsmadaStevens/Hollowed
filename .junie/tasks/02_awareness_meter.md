Task: add a Hive Awareness meter to the HUD.

Read .junie/guidelines.md first and follow it.

## Context
The global Autoload `Hive` (`Scripts/Hive/hive_manager.gd`) now tracks `awareness`, a float from 0 to 100. It emits `awareness_changed(value: float)` whenever awareness changes: it rises slowly over time and jumps when an infected sees or hears Pete. `Hive.reset()` is called at the start of every run, which sets it back to 0.

The HUD is `Scenes/UI/hud.tscn` with the script `Scripts/Core/hud.gd`. It already shows the objective (top-left) and the detonation countdown (top-right).

## What to build
Add a **HIVE AWARENESS** meter to the HUD, at the **top centre** of the screen.

- A small label above it reading `HIVE AWARENESS`.
- A horizontal bar (a `ProgressBar` with the percentage text hidden, or a `TextureProgressBar`) showing 0–100. Width about 300 px.
- A status word beside or under the bar that changes with the level:
  - 0–33: `CALM`
  - 34–66: `ALERT`
  - 67–100: `HUNTING`
- The bar's fill colour matches the level:
  - CALM: pale grey-white
  - ALERT: amber
  - HUNTING: crimson `Color(0.9, 0.1, 0.15)` (the Hive's colour used elsewhere in the game)
- The bar should **move smoothly** towards the new value rather than jumping instantly (a short tween or lerp is fine).
- Connect to `Hive.awareness_changed` in `hud.gd`. Also read `Hive.awareness` once in `_ready` so the bar is correct from the first frame.
- Keep the text large and readable (event booth). Use Godot's default font.
- Don't use any images or third-party assets. Style the bar with a `StyleBoxFlat` created in the scene or in code.

## Files you may change
- `Scenes/UI/hud.tscn`
- `Scripts/Core/hud.gd`

**Don't change `Scripts/Hive/hive_manager.gd`** or any other file. Only read from `Hive`.

## Done when
- The meter shows at the top centre and starts at 0 / CALM each run, including after a restart.
- It creeps up slowly over time.
- It jumps visibly when an infected spots Pete or when Pete sprints or steps on debris.
- The status word and colour change at 34 and 67.
- The objective and countdown still work exactly as before.
- No new errors or warnings in the Output or Debugger panels.

When you're done, list every file you changed and explain how the meter works.