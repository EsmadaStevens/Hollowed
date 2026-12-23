Bug fix: leaderboard entries are lost between sessions.

Read .junie/guidelines.md first and follow it.

## What happens
1. Escape and enter initials EZ (score 2921). The leaderboard shows EZ.
2. Stop and restart the game. Escape again and enter RZ (score 3119).
3. The leaderboard shows only RZ. EZ is gone.
4. user://leaderboard.json now contains only the RZ entry.

So saving works, but entries loaded from the file are being discarded, and the next save then overwrites the file.

## Likely cause
Godot's JSON parser returns every number as a float (2921 becomes 2921.0). If the load validation in `Scripts/Core/leaderboard.gd` requires `int` for score, time or detections, every saved entry fails and is dropped.

## Fix
- When loading, accept numeric values (int or float) and convert them with `int()`.
- Still reject entries that are genuinely broken (missing keys, non-numeric values, empty or non-letter initials).
- If any entry is rejected while loading, print a clear warning with `push_warning` naming the reason, so problems are never silent again.

## Files you may change
- `Scripts/Core/leaderboard.gd` only.

## Done when
- Entries from earlier sessions survive restarts and appear alongside new ones, sorted by score.
- A corrupted file still causes no errors.

Explain what the bug was and how you fixed it.