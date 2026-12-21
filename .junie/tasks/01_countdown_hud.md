Task: add the 120-second detonation countdown and a simple HUD.

Read .junie/guidelines.md first and follow it.

## Context
`Scripts/Core/game_manager.gd` (attached to the root node of `Scenes/Main.tscn`) already spawns the archive in a random spot, sets `has_archive = true` when Pete collects it, and unlocks the `Extraction` area. When Pete reaches extraction with the archive, it prints "[GAME] ESCAPED" and reloads the scene.

## What to build

### 1. Countdown (in `Scripts/Core/game_manager.gd`)
- Add `@export var countdown_seconds: float = 120.0`.
- Track the time left. It starts at `countdown_seconds` when the scene loads and counts down every frame.
- Add two signals:
  - `time_changed(seconds_left: float)`, emitted whenever the time left changes
  - `objective_changed(text: String)`, emitted at the start and when the objective changes
- Objective text:
  - At the start: `"Find the research archive"`
  - After the archive is collected: `"Reach extraction at the Dock"`
- When the time reaches zero (and Pete hasn't escaped), print `"[GAME] DETONATION: Pete was left behind"` and reload the scene with `get_tree().reload_current_scene.call_deferred()`. Make sure this only happens once.
- Stop the countdown after Pete escapes.
- Keep all existing behaviour working.

### 2. HUD (new scene `Scenes/UI/hud.tscn` and script `Scripts/Core/hud.gd`)
- Root node: `CanvasLayer` named `HUD`.
- Top-left: a `Label` showing the current objective.
- Top-right: a `Label` showing the countdown as `MM:SS`, labelled `DETONATION`.
- The countdown text turns **red** when 30 seconds or fewer remain.
- Use large, readable text (it will be shown at a noisy event booth). Use Godot's default font.
- The HUD connects to the Game Manager's signals. Add `@export var game_manager: Node` to the HUD script, or find it in a simple, clearly commented way.
- Add the HUD to `Scenes/Main.tscn`.

## Files you may change or create
- `Scripts/Core/game_manager.gd` (change)
- `Scenes/Main.tscn` (add the HUD instance)
- `Scenes/UI/hud.tscn` (new)
- `Scripts/Core/hud.gd` (new)

Don't change any other files.

## Done when
- Pressing Play shows the objective and a countdown starting at 02:00.
- The countdown turns red at 00:30.
- Collecting the archive changes the objective text.
- At 00:00 the Output panel shows the detonation message and the run restarts.
- Escaping with the archive still works.
- No new errors or warnings in the Output or Debugger panels.

When you're done, list every file you changed or created and explain how the countdown and HUD work.