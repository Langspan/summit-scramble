# Game Bible: Summit Scramble

The living source of truth for what the game *is* and how it should *feel*.
Every session reads this. Update it whenever we learn something about the fun.

## Core fantasy

You're driving a tiny, bouncy buggy up a ridiculous mountain. It wobbles,
bounces, nearly flips... and you *just* make it over the next hill. One more try
and you'll go farther.

## Core loop (build this first, nothing else until it's fun)

1. Drive up and over bumpy hills.
2. Manage momentum: too fast means flipping, too slow means rolling back.
3. The run ends when you flip onto your head or run out of fuel.
4. See how far you got, then restart instantly (under 1 second) and try again.

Once the loop was fun we added: chiming coins, fuel cans with a gauge (fuel
only burns while pressing gas), a best-distance flag, cheers with bonus coins
for big air and flips, scenery, engine sound, dust and landing shake.
Still to come: upgrades (engine, grip, suspension) bought with saved coins,
new vehicles, and new worlds (e.g. snow with less grip, the moon with low gravity).

## Controls

| Action | Keyboard | Later |
|---|---|---|
| Gas | → or D | right side of touch screen / gamepad RT |
| Brake (stops, never reverses) | ← or A | left side / gamepad LT |
| Tilt in the air | the same keys while airborne | the same |
| Restart | R | button |

Two buttons are enough to play. A young kid must be able to play without instructions.

## Feel targets

Each of these should eventually become a test or a debug-menu readout.

- **Bouncy, not floaty.** Landing from a jump makes the buggy squish and bounce 1–2 times, then settle.
- **Wheelies are possible** on a steep hill with full gas, and they're the main way you flip.
- **Air control:** gas or brake while airborne gently spins the buggy forward or back.
- **Rolling back down** a hill that's too steep should feel funny, not frustrating.
- **Camera:** follows smoothly from the side and slightly above, and zooms out a little at speed.
- **First hill:** gentle enough to always succeed on run 1, so the first moment is a win.

## Look rules

- **Cars always look realistic.** Whatever we ask for, a vehicle keeps believable
  real-car proportions, parts (doors, glass, wheel wells, lights) and materials
  (painted metal, glass, rubber). Silly ideas become a realistic version of the idea.
  Checked by `tests/test_vehicle_looks.gd` for every scene in `scenes/vehicles/`.

## Red pickup (our first car design)

A small red pickup truck: a closed cab with a roof, 2 doors with a side window in
each, a windshield and a rear window, an open bed behind the cab (no cover), and
small wheels.

## Current priorities

1. [x] Drivable truck (VehicleBody3D, 4 wheels) on a hill with a follow camera
2. [x] Debug menu (F1 or a ⚙️ button) with live sliders for every `VehicleTuning` value
3. [x] Distance counter + flip detection + instant restart
4. [x] Endless bumpy terrain (seeded, so tests are repeatable)

## Fun / not-fun log

Write down what you noticed while playing. Be specific: what happened, where, and what you expected.

| Date | Fun 😀 or not 😕 | What happened | What we changed |
|---|---|---|---|
| 2026-12-19 | 😀 | Tried 3 driving prototypes on the same hill: A real-ish (steady, grippy), B bouncy (soft springs, big wheelies), C arcade (homemade ray springs, snappy). We liked A best. | Kept A; its numbers are now the `VehicleTuning` defaults. Deleted B and C. |
| 2026-12-19 | 😕 | Pressing brake made the truck back up, so it kept reversing; and it was a bit too easy. | Brake only stops now (checked by a test). Bumps grow faster and get bigger. |
| 2026-12-19 | 😕 | After a crash the truck could turn off the side of the mountain and fall, or get stuck tipped over; pressing R reset the distance but not the truck. | Truck is held to the road (it can only tip nose up/down), R teleports it straight through the physics engine, and being tipped over and stuck for 1.5 s starts a new run. All covered by tests/test_reset.gd. |
| 2026-12-19 | 🛠️ | Red-team testing: random button mashing (12 min, 3 mountains), every slider at both ends, big drops onto chunk seams. Found: max air spin wedged the truck through the ground; some slider ends made the truck undrivable; an out-of-gas truck could rock in a dip forever. | Spin capped at ~1 flip/s, under-ground rescue, 10 s coasting limit, slider ranges narrowed. All kept as tests in tests/test_red_team.gd and tests/test_reset.gd. |

## Words we've learned

Ask Claude to teach any of these whenever they come up.

- **VehicleBody3D**: Godot's ready-made car body. It has wheels with springs.
- **VehicleWheel3D**: one wheel. It sets grip (friction slip), suspension, and steering.
- **Suspension**: the springs between the wheels and the body. Stiffer is less bouncy.
- **Damping**: how fast the bouncing stops.
- **Grip (friction slip)**: how much the tires stick before they spin.
- **Torque / engine force**: the push that turns the wheels.
- **Center of mass**: the buggy's balance point. Lower means harder to flip.
- **Physics tick**: Godot updates physics 60 times a second.

## How we build (voice workflow)

- **Fun first.** Ask "is this fun?" after every change. If not, say exactly why.
- **Prototypes, not perfection.** For a new mechanic, say "make 3 quick prototypes
  of ___" and play them all. Keep the winner and delete the rest.
- **Show, don't tell.** Play, then describe the exact moment: "when I land the
  second jump, it bounces 4 times and that's annoying." Screenshots, screen
  recordings, or a reference video help ("make it bounce like this").
- **Detailed feedback beats vague feedback.** "Make it better" is weak.
  "The front wheels lift too easily on the first hill" is great.
- **Keep going until it feels right.** Iterate on one thing at a time with
  the debug menu sliders, then save the good numbers.
- **One agent at a time** unless the tasks really don't touch each other (e.g. a
  sound effect and a new hill shape).
