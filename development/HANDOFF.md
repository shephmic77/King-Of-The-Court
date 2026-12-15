# Handoff

Stage 1 solo practice is ready for human testing. Open Play.cmd or run project.godot in Godot 4.7.2. WASD moves, Shift sprints, Space gathers and releases, R resets possession, Esc pauses. Walk to a low rebound to collect it.

See scripts/practice.gd for tuning, dribble states, close shots, scoring and rebound physics. scripts/visuals.gd creates all graphics. README lists verification commands. Godot 4.7.2 passed 26 simulation checks and an automated sprint, gather, score and reset sequence. A rendered preview is in screenshots/practice.png. No human feel verdict yet.

The fixed orthographic view, timing window and short-range arc are experiments. The chimp uses procedural primitives. The close finish uses a simplified jump. Aiming is automatic, with lateral timing error. The ball rebounds from invisible sidelines to keep drills moving. No net simulation or body contacts. The board can obscure the ball behind it. No other players or progression.

Next, try stopping from a sprint, shooting at three distances and following misses. Decide whether the meter distracts from Manu and whether to adjust camera framing before considering another character. Consult design/ROADMAP.md for open decisions.

## Movement revision

The user found the original motion rough. Q crossover, E behind back, C hesitation and F dunk now complement movement-based Space shots. See README for ranges. Input Map defaults for these four are registered at runtime. Camera now tracks gently and pulls back on shots. Art uses procedural two-segment limbs. Jump drift is locked at takeoff and compensated at ideal timing. Dunks use assisted paths and hand poses, then physical ball release. Timing and animation still need human evaluation, especially early releases, sharp cuts and contact near the rim.

Godot 4.7.2 passed check, input, finishes, combo and moves runners. Rendered practice and moves screenshots were refreshed. Next try Q then E, a sprinting F finish and a backpedaling Space shot. Stay in solo practice.

## Controller and footwork revision

See README for Xbox and PlayStation layouts. scripts/controller.gd registers pad actions and recognizes right-stick flicks. The controller and keyboard share gameplay logic. Added a face-up stance, pump fake, step-back, lateral foot placement, separate recovery and planting phases, shooting follow-through, airborne knee lift and landing compression. These remain procedural. The 20 synthetic controller checks and earlier gameplay suites passed. Inspected rendered poses. No physical controller was detected. Verify real stick response, prompts and shot timing on hardware next. The prototype is still solo.
Post practice now uses P or left-stick click. See README for contextual bindings. A planted pivot, shimmy and drop step feed hooks, turnarounds, fades, up-and-unders and dunks. Solo footwork only. No defender or contact model. Post tests passed 30 checks with rendering and headlessly. Existing controller, movement, shooting and input tests passed. Next evaluate post entry, pivot direction and timing on hardware.
Lowered camera from 38.4 to 32.5 degrees. Release tolerance now locks at gather based on speed, distance and balance. The difficulty test sampled 19 release frames from 0.5 to 0.8 seconds per setup. Midrange set made 17, moving midrange 14, deep set 9 and sprinting deep 7. These are controlled comparisons, not player percentages. All prior headless tests passed.
Controller revision replaces stick-click post toggle with hold LT/L2, release to face up. RT/R2 plus Shoot finishes drives. RS down flick steps back, held down shoots, diagonal down wraps. See README for shortcuts. 28 synthetic controller checks passed. Physical stick gesture timing and device prompts still need hardware evaluation.
Working title Run It Back. The BBRouge folder remains unchanged. Camera lowered to 25.5 degrees with a slightly tighter view. Headless suites passed. A transient failure during rendered pose capture cleared on retry. The capture now isolates live input.
