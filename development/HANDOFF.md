# Handoff

Stage 1 solo practice is ready for human testing. Open Play.cmd or run project.godot in Godot 4.7.2. WASD moves, Shift sprints, Space gathers and releases, R resets possession, Esc pauses. Walk to a low rebound to collect it.

See scripts/practice.gd for tuning, dribble states, close shots, scoring and rebound physics. scripts/visuals.gd creates all graphics. README lists verification commands. Godot 4.7.2 passed 26 simulation checks and an automated sprint, gather, score and reset sequence. A rendered preview is in screenshots/practice.png. No human feel verdict yet.

The fixed orthographic view, timing window and short-range arc are experiments. The chimp uses procedural primitives. The close finish uses a simplified jump. Aiming is automatic, with lateral timing error. The ball rebounds from invisible sidelines to keep drills moving. No net simulation or body contacts. The board can obscure the ball behind it. No other players or progression.

Next, try stopping from a sprint, shooting at three distances and following misses. Decide whether the meter distracts from Manu and whether to adjust camera framing before considering another character. Consult design/ROADMAP.md for open decisions.
