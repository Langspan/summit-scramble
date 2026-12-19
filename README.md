# Summit Scramble 🏔️

A bright, bouncy 3D hill-climbing game, built in the open by a dad and his son
with [Godot 4](https://godotengine.org) and AI coding agents (mostly by voice!).

Drive up wild hills, try not to flip, collect goodies, and get a little farther
every run.

## Play / develop

1. Install [Godot 4.8+](https://godotengine.org/download) (standard, not .NET).
2. Clone this repo and open `project.godot` in Godot, or run it from a terminal:
   ```sh
   godot --path .
   ```

## How we build it

- `CLAUDE.md` holds the project instructions for AI agents.
- `.claude/skills/` holds Godot game-dev skills from
  [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills).
- `.mcp.json` sets up the [Godot MCP server](https://github.com/Coding-Solo/godot-mcp)
  so agents can run the game and read its output.

## Status

Playable! Drive a little red pickup up an endless, ever-bumpier mountain.
Grab chiming coins and fuel cans, catch big air, try for flips, and beat the
flag at your best distance. Press F1 (or Tune) to change how the truck drives.

Controls: → gas, ← brake, R start over. In the air, → and ← tip the truck.
