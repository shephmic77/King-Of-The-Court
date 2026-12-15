# Run It Back — half-court practice

Double-click Play.cmd on this PC, or import project.godot into Godot 4.7.2 and press F5. The launcher expects the current Godot download location. The project itself needs no add-ons.

Move with WASD and hold Shift to sprint. Hold Space and release as the white marker enters green. Try it inside 2.2 court units for a close finish. Approach a low descending ball to recover it. R restores possession at the start and preserves the session tally. Esc pauses or resumes. Restart to clear the tally.

Select Practice in scenes/prototype/court.tscn to tune running, sprinting, acceleration, braking, turning, release time, timing tolerance, close range and gravity. Edit bindings under Project Settings → Input Map. scripts/practice.gd contains the controller and ball simulation. scripts/visuals.gd builds the court, camera and pose targets at runtime. The editor view is empty until play.

Run from the project root with the Godot console executable in place of godot.

    godot --headless --path . --script tests/gameplay/check.gd
    godot --path . --script tests/gameplay/capture.gd

The second command replaces development/screenshots/practice.png. Check output for script errors even on a successful exit.
Run the automated sprint, shot and reset sequence with the following command.

    godot --headless --path . --script tests/gameplay/input.gd

## Movement and finishing experiments

Q crosses to the other hand. E wraps behind the back. C hesitates and bursts in your movement direction. Queue one move during another. Space gathers immediately out of a dribble. Hold and release in green. Begin while moving away for a fadeaway, sideways for a leaning jumper or toward the hoop for a pull-up, floater or driving layup as distance decreases. Start inside 4.65 units with forward momentum for the layup.

F or Y/Triangle requests an assisted finish. Drive inside 4.65 units. A clean sprint through the center lane can produce a modest one-handed finish between 0.94 and 2.08 units from the rim. The speed threshold is 6.65 and the lane is 0.68 units either side of center. Standing and slower attempts use layups. Timed shots still use the meter.

Try a crossover immediately before finishing from 1.55–4.65 units for the Eurostep. A recent hesitation cues the wrong-foot takeoff. Approach across the baseline for a reverse, from a diagonal for a high arc or inside hand, slowly for a scoop. The angle and pace also select off-balance, long-stride and reaching finishes. Inside 1.23 units the chimp steps out from below the cylinder before releasing. You can still miss with poor timing.

Additional checks use the same --script command with tests/gameplay/finishes.gd, combo.gd and moves.gd. Run moves.gd with graphics to refresh the pose sheet.

## Controller practice

Move with the left stick. RT/R2 sprints. Hold LT/L2 to post and release it to square up. Hold the left stick button to keep facing the rim as you shuffle.

Tap X/Square to fake. Hold and release in green to shoot. Hold RT/R2 and shoot on a drive for a dunk when in range. Pressing up to 280 ms before reaching takeoff range queues the dunk if you keep driving. Farther away the same input starts a jumper. Y/Triangle requests the assisted finish.

Flick the right stick sideways to cross, diagonally down to wrap behind the back, up to hesitate or down to step back. Hold straight down for 150 ms to start a shot instead, then center the stick in green. Recenter between moves. A/Cross, B/Circle, LB/L1 and RB/R1 remain shortcuts for crossovers, wraps, hesitations and step-backs respectively. View/Create resets. Menu/Options pauses and shows stick tips.

Tune stick_deadzone on Practice. scripts/controller.gd adds bindings at runtime. Run tests/gameplay/controller.gd headlessly for synthetic input checks. Z and V are keyboard face-up and step-back.

## Post practice

Hold LT/L2 or toggle P on keyboard while dribbling. Move toward the rim to back down and lean sideways to choose the turning shoulder. In this stance Q/A/Cross pivots, E/B/Circle drop-steps and C/LB/L1 shimmies. A pivot or drop step returns you to facing up. Hold Shoot during the move to queue a finish and release in green when the meter appears. Tap Finish during a drop step near the basket to finish at the rim.

Shoot from the post for a jump hook inside 3.7 units or a turnaround farther away. Pull away while starting the shot to fade. Tap Shoot to fake, then hold Shoot again within 0.95 seconds in hook range to go up and under. Tune backdown_speed and hook_range on Practice. Run tests/gameplay/post.gd headlessly or with rendering to refresh the post screenshot.
Practice exports camera_angle (25.5 degrees), deep_multiplier and moving_multiplier. Lower multipliers narrow the release window. Distance, speed and shot type are sampled at gather. Run tests/gameplay/difficulty.gd headlessly to compare identical release schedules.

## Character assets and review

Open source_assets/blender/number20.blend for the editable rig and meshes. The runtime export is assets/characters/chimpanzee/number20.glb. Back up manual edits before running build.py because it regenerates the blend and GLB. After a fresh checkout import project.godot in Godot 4.7.2 before using Play.cmd. Uncheck Use Blender Model on the Practice node to use the original procedural fallback.

See development/screenshots/character/review.png for the comparison sheet and development/CHARACTER_REVIEW.md for notes. Run tests/gameplay/rig.gd, under_rim.gd and chains.gd headlessly. Run review.gd and layups.gd with graphics. Use --fixed-fps 60 for reproducible captures.

## Right-stick combinations

Return the stick to center between flicks. Repeat a side or up flick while the first move is still playing. The repeat window is about 0.31 seconds for a cross and 0.42 seconds for a hesitation.

| Right stick | Handle | Linked finish | Keyboard |
| --- | --- | --- | --- |
| Up-left | In and out | Cradle | X |
| Up-right | Scissor cross | Stride stop | B |
| Up twice | Stutter drive | Delayed scoop | C twice |
| Side twice | Double crossover | Split Euro | Q twice |

Within 4.65 court units, hold RS straight down during the move or just after it, then center in green. Start the hold within about 0.45 seconds of the move ending to allow for the 150 ms shot threshold. Space also works. A single side flick sets up the standard Eurostep beyond 1.55 units and a single up flick sets up a wrong-foot finish. Inside 1.23 units the under-rim safety step takes priority. Hold sprint on a controller while starting the linked shot to assist its release.

Run tests/gameplay/handles.gd with the Godot --script option to check the four chains at 60 and 120 simulation steps per second. With rendering enabled it produces development/screenshots/handles.png in the table order.

## Chaining and finishing

Flick RS and return to center, then flick again during the move. One follow-up can wait for the receiving hand. Hold RS down to gather directly out of a dribble and release in green. For the automatic one-handed dunk, sprint straight up the middle with RT/R2, hold RS down as you approach the free throw line and keep driving. Recent signature moves favor their linked layups.

Run tests/gameplay/routes.gd and tests/gameplay/plants.gd headlessly to check controller routes and planted-foot drift at 60 and 120 Hz.

## Choose a finish with the right stick

Within 5.45 units of the hoop, flick and recenter in under 150 ms to dribble. Hold a direction for 150 ms to select an assisted finish. Hold RT/R2 during selection to dunk. Straight down retains the existing timed shot and contextual finish controls.

| RS hold | Layup | With RT/R2 |
| --- | --- | --- |
| ↑ | Long stride | Two hands |
| ← | Scoop | Left hand |
| → | Inside hand | Right hand |
| ↖ | Eurostep | Windmill left |
| ↗ | Split Euro | Windmill right |
| ↙ | Reverse | Clutch |
| ↘ | Delayed scoop | Clutch |

Inside 1.23 units the under-rim layup takes priority. Dunks use a setup step if the approach is too close or too wide. These selections assist release timing. For a manually timed shot, hold straight down and center in green. The high-arc layup replaces the bank shot.

Run tests/gameplay/selection.gd headlessly to check the direction mapping, clean makes and ball clearance at 60 and 120 Hz. In graphical mode the same script renders development/screenshots/dunks.png.
