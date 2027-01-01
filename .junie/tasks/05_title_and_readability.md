Task: add a title screen and make the text readable from a distance.

Read .junie/guidelines.md first and follow it.

## Context
The game starts directly in `Scenes/main.tscn` (lowercase). In a web browser, sound is blocked until the player presses something, so a title screen also fixes the silent start. The ambience is played by the `Sfx` Autoload and should keep playing on the title screen.

## What to build

### 1. Title screen (`Scenes/UI/title_screen.tscn` and `Scripts/Core/title_screen.gd`)
- Black background, title `HOLLOWED`, smaller line `LAST TRANSMISSION`.
- One line of story: `Find the archive. Reach the Dock. Don't let them learn where you are.`
- Controls in one line: `WASD / left stick: move     SHIFT / A: sprint (they can hear you)`
- A gently pulsing prompt: `PRESS SPACE OR A TO BEGIN`
- The `restart` action starts the game by changing to `res://Scenes/main.tscn`.
- Include an empty `TextureRect` named `Background` behind the text, filling the screen, so artwork can be added later.
- Make this scene the project's main scene.

### 2. Readable text
- `Scenes/UI/radio_subtitles.tscn`: put a dark, half-transparent strip behind the subtitle. It must only show while a line is playing, and must fit a two-line subtitle.
- `Scenes/UI/hud.tscn`: make the `HIVE AWARENESS` label and the status word (CALM / ALERT / HUNTING) at least 20 px.
- Nothing may overlap at 1152x648 or 1920x1080.

## Files you may change or create
- `Scenes/UI/title_screen.tscn`, `Scripts/Core/title_screen.gd` (new)
- `Scenes/UI/radio_subtitles.tscn`, `Scripts/Core/radio_subtitles.gd` (check the script's real path first)
- `Scenes/UI/hud.tscn`
- `project.godot` (main scene only)

Don't change any other file. Don't add fonts, images or sounds.

## Done when
- The game opens on the title screen, and SPACE or A starts a run with 02:00 on the clock.
- Trying again after an ending goes straight into a new run, not back to the title.
- Subtitles are easy to read over both the bright and the dark parts of the floor.
- No new errors or warnings in the Output or Debugger panels.

When you're done, list every file you changed or created and explain how the title screen starts the game.
