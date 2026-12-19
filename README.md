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

🚧 Just getting started: a sunny field and a placeholder car. The climbing comes next!
