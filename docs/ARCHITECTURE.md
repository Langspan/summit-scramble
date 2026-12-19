# Architecture & Verification

## Verification pyramid

Adapted from Lauren Tan's (@poteto) "All Code Is Slop (Except Mine)" talk. The
most trusted, deterministic layers sit at the bottom, and prose rules are the
smallest layer at the top:

| Layer | What we use | Where |
|---|---|---|
| Codebase shape | Layered folders, one save path, tunables in one Resource | `scripts/`, `tools/check_project.py` |
| Static analysis | Strict GDScript (untyped code is a compile error), `gdlint`, `gdformat` | `project.godot [debug]`, `gdlintrc` |
| Tests | Headless integration and property-style tests | `tests/`, `tests/run_tests.gd` |
| Feedback loop | One gate everywhere: Claude Stop hook, git pre-commit, GitHub Actions | `tools/check.sh`, `.claude/settings.json`, `.githooks/`, `.github/workflows/` |
| Runtime | In-game debug menu with live tuning (to build early), the Godot MCP server | `scripts/ui/`, `.mcp.json` |
| Prose (smallest) | 8 core rules in CLAUDE.md, each tagged `[check]` or `[judgment]` | `CLAUDE.md` |

Godot exits with code 0 even when scripts fail to parse, so `tools/check.sh`
scans Godot's output for errors and doesn't trust the exit code alone.

## Layers

```
scripts/core      plain data + rules (RefCounted/Resource, no nodes)
   ↑
scripts/gameplay  vehicle, terrain, pickups (nodes, physics)
   ↑
scripts/ui        HUD, debug menu
   ↑
scenes/           .tscn wiring everything together
prototypes/       throwaway experiments, never imported by the above
tests/            may use anything
```

A file may use its own layer or lower ones. To talk "up" a layer, emit a signal.
`tools/check_project.py` enforces this through both `res://` paths and `class_name` references.

## Saving

There's one pattern, and the check script enforces it.

- `SaveData` (`scripts/core/save_data.gd`) holds every saved field, along with
  `to_dict()`, `from_dict()` and `migrate()`. `from_dict` never trusts its input.
  Wrong types, negative numbers or NaN all fall back to safe defaults.
- `SaveStore` (`scripts/core/save_store.gd`) is the only code that touches
  `user://` or file I/O. It stores readable JSON at `user://save.json` and writes
  atomically (write a temp file, then rename it over the real one).

```gdscript
var save := SaveStore.load_data()
save.best_distance_m = maxf(save.best_distance_m, run_distance)
SaveStore.save_data(save)
```

To add a field:
1. Add a typed var to `SaveData`.
2. Write it in `to_dict()` and read it defensively in `from_dict()`.
3. If old saves need converting, bump `VERSION` and add an `if v < N:` step in `migrate()`.
4. Extend `tests/test_save.gd`.

Why JSON and not SQLite or a Resource? Progress here is a few numbers. JSON is
human-readable, diffable and safe to load. Godot `.tres` resources can run
embedded scripts when loaded, so they're unsafe for save files.

## CI

`.github/workflows/checks.yml` installs the pinned `gdtoolkit` and Godot
4.8-stable for Linux, then runs `tools/check.sh` on every push and PR.

## Gotchas we hit (each is now covered by a test or a check)

- **Fast tests:** run Godot with `--fixed-fps 60`. It simulates exact 1/60 s
  physics steps as fast as the CPU allows. Don't use `Engine.time_scale` for
  this: it makes each physics step bigger, so the simulation changes.
- **VehicleBody3D:** don't write `angular_velocity` every physics tick. It fights
  the wheel simulation and halves acceleration. Change it only when it's actually
  over a limit (see `PickupTruck.MAX_SPIN`, guarded by the first-hill test).
- **Teleporting a body:** set its state through `PhysicsServer3D.body_set_state`
  (see `PickupTruck.teleport`), so it works mid-crash or while the body sleeps.
- **Thin ground:** CSG/trimesh ground is a hollow skin, and something that gets
  inside falls forever. Cap spin speed and keep a rescue that pops the truck back
  on top (`RunController.RESCUE_DEPTH`).
- **Screenshots and scratch scripts** must set `SaveStore.default_path` to a
  scratch file, or they overwrite the player's real save.
