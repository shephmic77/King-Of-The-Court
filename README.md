# Run It Back — half-court practice

Double-click Play.cmd on this PC, or import project.godot into Godot 4.7.2 and press F5. The launcher expects the current Godot download location. The project itself needs no add-ons.

Move with WASD and hold Shift to sprint. Hold Space and release as the white marker enters green. Try it inside 2.2 court units for a close finish. Approach a low descending ball to recover it. R restores possession at the start and preserves the session tally. Esc pauses or resumes. Restart to clear the tally.

Select Practice in scenes/prototype/court.tscn to tune running, sprinting, acceleration, braking, turning, release time, timing tolerance, close range and gravity. Edit bindings under Project Settings → Input Map. scripts/practice.gd contains the controller and ball simulation. scripts/visuals.gd builds the court, camera and placeholder at runtime. The editor view is empty until play.

Run from the project root with the Godot console executable in place of godot.

    godot --headless --path . --script tests/gameplay/check.gd
    godot --path . --script tests/gameplay/capture.gd

The second command replaces development/screenshots/practice.png. Check output for script errors even on a successful exit.
Run the automated sprint, shot and reset sequence with the following command.

    godot --headless --path . --script tests/gameplay/input.gd

## Movement and finishing experiments

Q crosses to the other hand. E wraps behind the back. C hesitates and bursts in your movement direction. Queue one move during another. Space gathers immediately out of a dribble. Hold and release in green. Begin while moving away for a fadeaway, sideways for a leaning jumper or toward the hoop for a pull-up, floater or driving layup as distance decreases. Start inside 3.2 units with forward momentum for the layup.

F requests a dunk for 0.35 seconds. Drive from the front within 2.85 units for a one-handed finish, or stand within 1.35 for two hands. Shift helps build speed. The extra actions are registered in scripts/practice.gd using MOVE_KEYS. Practice exports cut speed, dunk and layup ranges, fade speed and jump gravity.

Additional checks use the same --script command with tests/gameplay/finishes.gd, combo.gd and moves.gd. Run moves.gd with graphics to refresh the pose sheet.

## Controller practice

Move with the left stick. RT/R2 sprints. Hold LT/L2 to post and release it to square up. Hold the left stick button to keep facing the rim as you shuffle.

Tap X/Square to fake. Hold and release in green to shoot. Hold RT/R2 and shoot on a drive for a dunk when in range. Pressing up to 140 ms before reaching takeoff range queues the dunk if you keep driving. Farther away the same input starts a jumper. Y/Triangle remains a dedicated dunk shortcut.

Flick the right stick sideways to cross, diagonally down to wrap behind the back, up to hesitate or down to step back. Hold straight down for 150 ms to start a shot instead, then center the stick in green. Recenter between moves. A/Cross, B/Circle, LB/L1 and RB/R1 remain shortcuts for crossovers, wraps, hesitations and step-backs respectively. View/Create resets. Menu/Options pauses and shows stick tips.

Tune stick_deadzone on Practice. scripts/controller.gd adds bindings at runtime. Run tests/gameplay/controller.gd headlessly for synthetic input checks. Z and V are keyboard face-up and step-back.

## Post practice

Hold LT/L2 or toggle P on keyboard while dribbling. Move toward the rim to back down and lean sideways to choose the turning shoulder. In this stance Q/A/Cross pivots, E/B/Circle drop-steps and C/LB/L1 shimmies. A pivot or drop step returns you to facing up. Hold Shoot during the move to queue a finish and release in green when the meter appears. Tap Dunk during a drop step near the basket to finish at the rim.

Shoot from the post for a jump hook inside 3.7 units or a turnaround farther away. Pull away while starting the shot to fade. Tap Shoot to fake, then hold Shoot again within 0.95 seconds in hook range to go up and under. Tune backdown_speed and hook_range on Practice. Run tests/gameplay/post.gd headlessly or with rendering to refresh the post screenshot.
Practice exports camera_angle (25.5 degrees), deep_multiplier and moving_multiplier. Lower multipliers narrow the release window. Distance, speed and shot type are sampled at gather. Run tests/gameplay/difficulty.gd headlessly to compare identical release schedules.
