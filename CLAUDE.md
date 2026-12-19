# Summit Scramble

A fun, simple 3D hill-climbing game made by a dad and his young son, built with
Godot 4 (GDScript). Think bouncy vehicles or characters climbing bright, bumpy
hills, collecting things, and getting a little farther every run.

**Who you're working with:** a parent and a young kid, often talking by voice.
Prompts may be short, playful or loosely worded ("make the car jump higher!").
Work out the intent, make the change, then explain in plain, non-programmer
language what changed and how to try it. Ask a quick question only when a
choice really matters.

## Priorities (in order)

1. **The core climbing loop first:** drive or climb up a hill, physics that
   feel fun and a bit silly, and a run that ends when you flip or run out of
   fuel. Then try again and go farther. Nothing else until this feels good.
2. **Fun physics and a satisfying climb:** bouncy suspension, weight, wheelies,
   near-flips. Tune for joy rather than realism.
3. **Simple controls:** gas and brake (arrow keys / A-D, later touch or
   gamepad). A young kid must be able to play without instructions.
4. **Bright, colorful art direction:** saturated colors, chunky shapes, simple
   low-poly or primitive meshes, a friendly sky. Readable over detailed.
5. **Frequent playable builds:** every change should leave the game runnable.

Later, once the loop is fun: coins and collectibles, fuel pickups, a distance
counter and best score, upgrades, new vehicles and new worlds.

## How to work

- **Always load the relevant skills** in `.claude/skills/` (installed from
  `gamedev-skills/awesome-gamedev-agent-skills`). Start with `router`, which
  points to the right ones. Common picks for this game: `godot-3d-essentials`,
  `godot-physics`, `physics-tuning`, `game-feel`, `camera-systems`,
  `input-systems`, `procedural-gen` (hill terrain), `godot-ui-control` and
  `game-ui-ux` (HUD), `godot-gdscript`, `godot-gdscript-headless-testing`.
- **Small, testable changes.** One idea per change. Keep the game runnable.
- **Validate after significant changes.** At minimum, confirm the project
  loads and runs without errors:
  ```sh
  godot --headless --path . --import          # re-import / catch load errors
  godot --headless --path . --quit-after 120  # run ~2s headless, check output
  ```
  For a real look, run `godot --path .`, or use the `godot` MCP server
  (`run_project`, `get_debug_output`, `stop_project`).
- **GDScript only** (no C#/.NET). Use typed GDScript and Godot 4 APIs.
- **Project layout:** `scenes/` (.tscn), `scripts/` (.gd), `assets/` (models,
  textures, audio). Main scene: `res://scenes/main.tscn`.
- Put tunable numbers (engine power, gravity feel, suspension) in `@export`
  variables so they can be tweaked live in the editor.

## Kid-friendly, always

No violence, scary content, ads, chat, or data collection. Keep text short and
encouraging. Failing is funny, never punishing: quick restarts, no long
fail screens.

## Building in public

This is a **public repo**: https://github.com/Langspan/summit-scramble (the
Langspan organization). Everything committed is visible to everyone.

- Keep history clean: small commits with clear messages that say what
  changed in the game ("Make the buggy's suspension bouncier").
- Never commit secrets, personal info, or `.godot/` (it's generated).
- Only use assets we made or that have a clear free license (CC0 preferred);
  record the source and license of any third-party asset in `assets/CREDITS.md`.
- Ask before pushing to `main` unless the user already said to push.
