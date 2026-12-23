Task: add a local leaderboard for successful escapes.

Read .junie/guidelines.md first and follow it.

## Context
The game is played at an event booth: many different visitors, short runs, quick restarts. Only **successful escapes** ("extracted") get a score. Failed runs (caught, left behind) score nothing and never appear on the leaderboard.

The end-of-run flow lives in `Scripts/Core/ending_screen.gd` (scene `Scenes/UI/ending_screen.tscn`, a `CanvasLayer` with Process Mode **Always**, shown while the game tree is paused):
- `_stage == 0`: ending lines playing (SPACE skips)
- `_stage == 1`: lines finished (SPACE shows the Hive Scouting Report)
- `_stage == 2`: report showing (SPACE restarts with `get_tree().reload_current_scene()` after unpausing)

The ending screen already knows `_ending` (`"caught"`, `"left_behind"` or `"extracted"`), `_score` (int, only non-zero for escapes) and `_elapsed` (seconds). The detection count is `Hive.detections`. The input action `restart` is SPACE and R.

## What to build

### 1. A Leaderboard Autoload: `Scripts/Core/leaderboard.gd`
- Register it as an Autoload named `Leaderboard` (this is the only change allowed in `project.godot`).
- Keep the **top 10** entries, highest score first. Each entry: `initials` (String, 1–3 letters), `score` (int), `time` (int seconds), `detections` (int).
- On equal scores, the older entry stays above the newer one.
- Save to and load from `user://leaderboard.json` with `FileAccess` and JSON. Load once when the game starts. Save after every new entry.
- If the file is missing or broken, start with an empty leaderboard. Never crash.
- Functions:
  - `qualifies(score: int) -> bool`: true if the score is above 0 and would make the top 10
  - `add_entry(initials: String, score: int, time: int, detections: int) -> int`: inserts, saves, returns the new entry's rank (1-based)
  - `get_entries() -> Array`
- It must work in the **Web export** too (`user://` maps to browser storage there). Don't use threads or OS-specific paths.

### 2. Initials entry and leaderboard view (in the ending screen)
New flow **after the report**, for escapes only:
- If `_ending == "extracted"` and `Leaderboard.qualifies(_score)`: pressing SPACE on the report shows **"NEW TOP ESCAPE: ENTER YOUR INITIALS"** with a `LineEdit` for up to 3 letters.
  - Letters A–Z only, forced to uppercase, max 3 characters.
  - ENTER submits (1–3 letters required). While the LineEdit has focus, typing must **not** trigger the restart action.
  - After submitting, show the leaderboard.
- If the run was an escape but doesn't qualify, pressing SPACE on the report shows the leaderboard (without a new entry).
- Failed runs keep the current behaviour: SPACE on the report restarts.
- **Leaderboard view:** title `TOP ESCAPES`, then up to 10 rows: rank, initials, score, time, detections, aligned in columns (a `GridContainer` or monospace-style layout is fine). **Highlight the new entry** (for example in amber `Color(1.0, 0.8, 0.4)`). Prompt: `SPACE to try again`.
- If the leaderboard is empty, show `No escapes yet. Be the first.`
- Use Godot's default font and large, readable text (event booth). No images or third-party assets.
- Keep using `_stage` for the flow; add new stage numbers as needed and comment what each one means.

## Files you may change or create
- `Scripts/Core/leaderboard.gd` (new)
- `project.godot` (Autoload registration only)
- `Scripts/Core/ending_screen.gd`
- `Scenes/UI/ending_screen.tscn`

**Don't change** `game_manager.gd`, `hive_manager.gd`, `infected.gd` or any other file. The ending lines, report text and existing stages must stay exactly as they are.

## Done when
- A failed run: ending lines, then report, then SPACE restarts (unchanged).
- A qualifying escape: ending lines, then report, then the initials prompt, then ENTER shows the leaderboard with the new entry highlighted, then SPACE restarts.
- Typing initials never restarts the game, and digits and symbols are ignored.
- The leaderboard is sorted by score and capped at 10 entries.
- Scores persist after closing and reopening the game.
- A missing or corrupted `user://leaderboard.json` doesn't cause errors.
- No new errors or warnings in the Output or Debugger panels.

When you're done, list every file you changed or created and explain how the leaderboard and the new end-of-run flow work.