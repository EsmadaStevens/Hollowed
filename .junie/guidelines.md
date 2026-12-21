# Junie guidelines: Hollowed: Last Transmission

## The project
A short (about 2 minute) isometric stealth-horror game made for the Cloud9 × JetBrains Sky's The Limit Hackathon (Event Mini Game). Pete must find a research archive and reach extraction before a 120-second detonation countdown ends, while three infected hunt him. The infected share sightings through a global Hive.

The developer is new to Godot and is learning as they build. **Clarity matters more than cleverness.**

## Engine and platform
- **Godot 4.8 stable, GDScript only.** No C#, no GDExtension.
- **Compatibility renderer** (`gl_compatibility`). Don't use features that only work in Forward+ or Mobile.
- The game must run as a **single-threaded Web export** and a Windows build. Don't use threads or anything that breaks the web build.

## Code style
- Use static typing everywhere: `var speed: float = 4.0`, `var dir := Vector3.ZERO`, typed function signatures.
- Indent with tabs.
- File names in `snake_case.gd`; node names in `PascalCase`.
- Prefix private variables and helper functions with `_`.
- Use `@export` for anything a designer might want to tune in the Inspector.
- Add short plain-English comments that explain **why**, not just what.
- Prefer signals for communication between systems; don't reach deep into other nodes with long paths.
- Debug output uses tags: `[GAME]`, `[HIVE]`, `[HUD]`.

## Project structure
```
Scenes/Main.tscn            root scene (has game_manager.gd)
Scenes/Map/                 facility
Scenes/Player/              Pete
Scenes/Infected/            infected enemy
Scenes/Objectives/          archive
Scenes/UI/                  HUD and menus
Scripts/Core/               game_manager.gd, follow_camera.gd
Scripts/AI/                 infected.gd
Scripts/Hive/               hive_manager.gd (Autoload named "Hive")
Scripts/Player/             pete.gd
Scripts/World/              archive.gd
```

## Rules
1. **Only change the files the task names.** If another file needs changing, stop and explain why first.
2. **Don't modify** `Scripts/AI/infected.gd` or `Scripts/Hive/hive_manager.gd` unless the task explicitly says so. They are hand-built core systems.
3. Don't change `project.godot` except to add input actions or Autoloads when the task asks.
4. **Don't add third-party assets** (models, sounds, fonts, images, plugins). Use Godot's built-in nodes and default font.
5. Don't create commits, change `.gitignore` or touch `.idea/`.
6. Keep changes small and focused on the task.
7. When finished, list every file you created or changed, and explain in a few sentences how the new code works and how to test it.