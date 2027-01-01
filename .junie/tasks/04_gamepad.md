Task: make the whole game playable with a gamepad.

Read .junie/guidelines.md first and follow it.

## Context
The game will be played at an event booth with a controller. Input actions already exist in `project.godot` for the keyboard: `move_left`, `move_right`, `move_forward`, `move_back`, `sprint` and `restart`. `Scripts/Player/pete.gd` reads movement with `Input.get_vector` and sprint with `Input.is_action_pressed`.

After a qualifying escape, `Scripts/Core/ending_screen.gd` shows a `LineEdit` (stage 3) where the player types 1 to 3 initials. That is impossible with a gamepad.

## What to build

### 1. Gamepad bindings (in `project.godot`)
Add these to the existing actions. Keep every keyboard binding.
- Movement: left stick and D-pad, for all four directions. Use a deadzone of about 0.25.
- `sprint`: right trigger and the bottom face button (A / Cross).
- `restart`: bottom face button (A / Cross) and Start.

### 2. Entering initials with a gamepad (in the ending screen)
Keep keyboard typing exactly as it works now, and add a gamepad way:
- As soon as a gamepad is used in stage 3, show three letter slots starting at `AAA`.
- Up/down on the D-pad or stick changes the current letter (A to Z, wrapping). Holding the direction repeats at a comfortable speed.
- Left/right moves between slots. Highlight the current slot in amber `Color(1.0, 0.8, 0.4)`.
- The bottom face button moves to the next slot, and submits on the last one.
- The button press that opened the initials screen must not also count as the first letter confirmation.

### 3. Prompts that match the device
On the ending screen, show `SPACE` in the prompts after keyboard input and `A` after gamepad input. Switch when the player changes device.

## Files you may change
- `project.godot` (input actions only)
- `Scripts/Core/ending_screen.gd`
- `Scenes/UI/ending_screen.tscn`

Don't change any other file. Ending lines, report text and the leaderboard must stay as they are.

## Done when
- A full run, including initials and restarting, works using only a gamepad.
- A full run still works using only the keyboard, and typing R or SPACE while entering initials doesn't restart the game.
- No new errors or warnings in the Output or Debugger panels.

When you're done, list every file you changed and explain how the gamepad initials work.
