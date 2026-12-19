# Summit Scramble

A bright, bouncy, kid-friendly 3D hill-climbing game in Godot 4 (typed GDScript),
built by a dad and his young son, mostly by voice. Public repo:
https://github.com/Langspan/summit-scramble. Everything here is visible to the world.

@docs/GAME_BIBLE.md

## Core rules

Rules are checks first. Prose is only for what no tool can enforce, and each
`[judgment]` rule is a candidate to become a check (see "Corrections").

1. **Done means `tools/check.sh` passes.** It runs format, lint, strict types, project rules and headless tests. A Stop hook blocks finishing while it fails. Never weaken a check to get green; fix the root cause. [check: tools/check.sh, Stop hook, pre-commit, CI]
2. **Prove it works.** Write or extend a test in `tests/` first where practical (integration and property-style over tiny unit tests). For feel changes, run the game and describe what you saw. [check: tests/, judgment for feel]
3. **Respect the layers.** `scripts/core` (plain data/logic, no nodes) ← `scripts/gameplay` ← `scripts/ui` ← `scenes`. `prototypes/` is never imported by game code. [check: tools/check_project.py]
4. **Saves only through `SaveData` + `SaveStore`.** No other file I/O for progress. [check: tools/check_project.py]
5. **No plain comments.** Names and tests explain code. Use `##` doc comments for APIs, or `# WHY: <reason>` for truly non-obvious intent. A comment that excuses a hack means fix the hack. [check: tools/check_project.py]
6. **Small, focused changes.** One idea per change, no drive-by refactors or renames, keep the game playable after every change. [judgment]
7. **Fun first.** The core climbing loop and physics feel come before art, menus, or polish. When exploring a mechanic, build 3–5 scrappy variants in `prototypes/` rather than one polished version. Ask "is this fun?" [judgment]
8. **Kid-friendly, always.** No violence, scary content, ads, chat, links out, or data collection. Short, encouraging text; failing is funny, never punishing. [judgment]

## Commands

```sh
tools/check.sh                                     # the gate (run before saying done)
godot --path .                                     # play the game
godot --headless --fixed-fps 60 --path . -s res://tests/run_tests.gd   # tests only (fast: exact 1/60 s steps, not real time)
gdformat scripts tests prototypes                  # auto-format (also runs after edits)
tools/setup.sh                                     # one-time: dev tools + git hooks
```

The `godot` MCP server can also run the game (`run_project`, `get_debug_output`, `stop_project`).

## Where things go

- `scripts/core/` data and rules: `SaveData`, `SaveStore`, `VehicleTuning`.
- `scripts/gameplay/` vehicle, terrain, pickups. `scripts/ui/` HUD, debug menu.
- `scenes/` .tscn files. Main scene: `scenes/main.tscn`.
- `prototypes/<mechanic>_<letter>/` throwaway experiments, each with its own scene.
- `tests/test_*.gd` extend `TestCase`, and methods named `test_*` run automatically.
- Tunable feel numbers live in `VehicleTuning` (`@export_range`) so the debug menu can change them live.
- Details: `docs/ARCHITECTURE.md` (layers, saving, verification pyramid).

## Working with us

- You'll often be talking to a young kid via voice. Prompts can be short or silly
  ("make it go BOING"). Work out the intent, make the change, then explain in
  plain words what changed and how to try it. Ask only when a choice really matters.
- Load skills from `.claude/skills/`, starting with `router`. The usual ones are
  `godot-physics`, `physics-tuning`, `game-feel`, `camera-systems`,
  `procedural-gen`, `godot-ui-control`, and `godot-gdscript-headless-testing`.
- If a Godot term comes up (VehicleBody3D, suspension, grip, torque), teach it in
  one kid-friendly sentence.
- Use parallel agents only for truly independent tasks.
- Commit messages say what changed in the game ("Make the buggy bouncier").
  Third-party assets must be CC0/free-licensed and recorded in `assets/CREDITS.md`.
  Ask before pushing unless told to push.

## Corrections

When we correct you, make it stick, preferring options in this order:
1. A check (lint rule, `check_project.py` rule, or test) so it can't happen again.
2. An update to `docs/GAME_BIBLE.md` (feel targets, fun/not-fun notes).
3. A project skill in `.claude/skills/` for a repeatable workflow.
4. Only then, a new line here. Keep the core rules at 8 or fewer, with any extra
   checked by `tools/check_project.py`.
