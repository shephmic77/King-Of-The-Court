# Manu half-court practice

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
