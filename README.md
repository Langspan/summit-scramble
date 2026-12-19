# Summit Scramble 🏔️

![A red pickup truck bouncing up a grassy mountain, past coins and a best-distance flag](docs/media/gameplay.gif)

A bright, bouncy 3D hill-climbing game, built in the open by a dad and his son
with [Godot 4](https://godotengine.org) and AI coding agents (mostly by voice!).

Drive a little red pickup up an endless mountain. Don't flip, don't run out of
gas, and get a bit farther every run.

## What's in the game

- 🛻 **A springy red pickup.** It wobbles, does wheelies, and can flip if you go too fast.
- ⛰️ **An endless mountain.** The first hill is easy, then the bumps get bigger the farther you go.
- 🪙 **Coins** that chime. Each row of coins plays a little tune.
- ⛽ **Fuel cans and a gas gauge.** Fuel only burns while you press gas, and the gauge blinks when you're low.
- 🎉 **Cheers** with bonus coins for **Big air!** and **Flip!**
- 🚩 **A best-distance flag** on the hill and a **New best!** cheer when you pass it. Your best and your coins are saved.
- 😄 **Funny, never punishing:** land on your head and you get a bonk, a silly message and an instant new run.
- 🎛️ **A Tune menu** (F1 or the Tune button) with live sliders for the engine, grip, springs and more.
- 🌲 Pine trees, snowy mountains, clouds, wheel dust, a landing thump and an engine that revs.

## Controls

| Action | Keys |
|---|---|
| Gas | → or D |
| Brake (it never reverses) | ← or A |
| Tip the truck in the air | → / ← while airborne |
| Start over | R |
| Tune menu | F1 |

## Play it

1. Install [Godot 4.8+](https://godotengine.org/download) (the standard version, not .NET).
2. Clone this repo and open `project.godot` in Godot.
3. Press **▶ Play**, or **⌘B** on a Mac (**F5** on Windows/Linux).

Or play from a terminal:

```sh
godot --path .
```

## How we build it

- **Fun first.** Each new mechanic starts as 3 quick prototypes. We play them all,
  keep the favorite and delete the rest. The driving feel came from that.
- **The Game Bible** (`docs/GAME_BIBLE.md`) is the source of truth for how the
  game should feel. It also has our fun / not-fun log from playtesting.
- **Checks over rules.** `tools/check.sh` runs formatting, lint, strict types,
  project rules and about 40 headless tests in about 15 seconds. Coding agents
  can't finish until it passes. See `docs/ARCHITECTURE.md`.
- **Red-team tests** mash random buttons for 12 minutes of game time across several
  mountains, and push every tuning slider to both ends. They check that the truck
  never leaves the road, never falls through the ground and never gets stuck.
- **No sound files:** every sound (coins, engine, bonk, ta-da) is made from math
  in `scripts/core/sound_synth.gd`.
- `CLAUDE.md` holds the instructions for AI agents, and `.claude/skills/` holds
  Godot game-dev skills from
  [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills).
  `.mcp.json` sets up the [Godot MCP server](https://github.com/Coding-Solo/godot-mcp).

```sh
tools/setup.sh   # one time: dev tools and git hooks
tools/check.sh   # the gate: run it before calling anything done
```

## Coming next

Upgrades bought with your saved coins (engine, grip, springs), more vehicles,
and new worlds (slippery snow, the floaty moon).
