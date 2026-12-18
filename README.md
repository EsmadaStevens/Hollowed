# Hollowed: Last Transmission

A short isometric stealth-horror game where the enemies share what they know.

You play as Pete, a research scientist trapped in a facility during a containment emergency. A detonation countdown has started. Pete must recover the research archive and reach extraction before the facility is destroyed, while avoiding the infected.

The infected are connected through the **Hive**. When one of them spots Pete, it reports his last known position, and the others come to investigate. They don't know where Pete *is*, only where he *was*.

Built as the first playable chapter of the larger *Hollowed* universe, for the Cloud9 × JetBrains Sky's The Limit Hackathon 2026 (Event Mini Game category).

> **Status:** in development. Playable so far: the facility, player movement, three infected that patrol, see, chase and search, and Hive communication between them.

## Controls

| Action | Keyboard |
|---|---|
| Move | WASD or arrow keys |
| Sprint | Shift |

Gamepad support is planned for booth play.

## How to run

### Play in the editor
1. Install **Godot 4.8 (stable)**, the standard version (not .NET): https://godotengine.org/download
2. Clone this repository.
3. Open Godot, click **Import**, and select `project.godot` in the cloned folder.
4. Press **F5** (or the ▶ button) to play.

### Export for the browser
1. In Godot, go to **Editor → Manage Export Templates** and install the **Web** templates for 4.8.
2. Go to **Project → Export**, select the **Web** preset, and click **Export Project**. The build goes to `build/web/`.
3. Serve the `build/web/` folder from a local web server (opening `index.html` directly from disk won't work), or click Godot's **Remote Deploy** browser icon to run it straight away.

The project uses the **Compatibility** renderer so that the editor matches the browser build.

## How it works

- **Infected AI**: a state machine with four states: Patrol, Chase, Search and Investigate. Vision uses a distance check, a 90° view cone and a raycast for line of sight, so walls block sight.
- **Pathfinding**: a baked navigation mesh lets the infected route around walls.
- **The Hive** (`Scripts/Hive/hive_manager.gd`): a global Autoload. Infected report sightings to it, and it broadcasts them as a signal. Other infected show a crimson pulse travelling from the reporter, then move to investigate the reported position.

## Project structure

```
Assets/     Models, textures, audio and UI art
Scenes/     Main scene, facility, Pete, infected
Scripts/
  AI/       Infected behaviour
  Core/     Camera and game-wide systems
  Hive/     Hive Manager (shared enemy knowledge)
  Player/   Pete's movement
```

## Built with

- **Godot 4.8** with **GDScript**
- **JetBrains Rider** for writing and editing all game scripts (see [AI_SHOWCASE.md](AI_SHOWCASE.md))
- **Git** and **GitHub** for version control

## Credits and license

Created by **Esmada Zimba** (GitHub: EsmadaStevens).

Code is released under the [MIT License](LICENSE). Third-party assets and their licenses are listed in [CREDITS.md](CREDITS.md).

All names, characters and artwork in this game are original.