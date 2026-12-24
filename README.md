# King of the Court

**An original basketball roguelike with anthropomorphic animal athletes, built in Godot. The current prototype is a 3v3 half-court chimp scrimmage played to 11.**

[Portfolio project card](https://michael-shepherd.vercel.app/?project=kotc)

Status: early prototype, in development. Built with Godot 4.7, GDScript and Blender.

## Contents

- [3v3 chimp scrimmage](#3v3-chimp-scrimmage): current build and controls
- [Arcade half court](#arcade-half-court--2026-12-17): rules and checks
- [Chimp #20 on the vertical court](#2026-12-17--chimp-20-on-the-vertical-court)
- [Run It Back: half-court practice](#run-it-back--half-court-practice): how to launch, plus the native 2D chimp build
- [Archived court experiments](#archived-court-experiments): earlier controls, rigs and test scripts

## 3v3 chimp scrimmage

Play.cmd opens a continuous half-court scrimmage. Gold marks your current player, blue marks your two teammates and red marks the three opponents. Pass to take control of a teammate. Aim with the left stick or WASD. R or View resets the score. T or a right-stick click toggles solo practice.

| Action | Xbox | Keyboard |
| --- | --- | --- |
| Pass or switch | A / RB | Tab / E |
| Call screen | LB | L |
| Pass and screen or box out | B | H |
| Shoot or steal | X | Space |
| Dunk, block or rebound | Y | J |
| Sprint | RT | Shift |

## Arcade half court · 2026-12-17

First to 11 with ones and twos. New possession gets 14 seconds. Offensive rebounds after rim contact reset to 10. Only a defensive rebound after rim contact requires clearing the glowing cyan arc. Airballs and steals can go straight back up. No three seconds, fouls, goaltending or out-of-bounds turnovers. Players are pushed in and loose balls bounce back. Late swats require a narrow window near peak jump.

Blue teammates switch onto open shooters. Reach on a low exposed dribble. A failed swipe costs mobility and balance for 0.71 simulation seconds. Direction changes punish overcommitment. Weight, post stance and screens affect contact. Heat and cold affect shooting and sprint fatigue affects pace. Stats stay with the individual on switches. SP shows energy.

Rendered scrimmage_test and half_rules cover an open shot, a teammate contest, rim clears, late blocks, steal recovery and soft boundaries. Headless check, input, river_test, pace_drill and context_pad passed. Bot balance and timing still need human controller playtesting.

## 2026-12-17 · Chimp #20 on the vertical court

Play.cmd opens scenes/prototype/river.tscn. The chimp uses whole illustrated frames on the waterfall court with a 40-degree camera. The thirteen ink_*.png atlases are generated adaptations of the approved comic reference in development/screenshots/approved_ink.png. No articulated limbs or 3D character mesh are loaded in this scene. The 265 source drawings share poses across actions and directions. Hand contact, pose transitions and foot sliding need further visual review. The side-view build below is historical.

Move with WASD or LS. Shift or RT sprints. Q or RS left/right crosses over. C or RS up hesitates. V or RS down steps back. Space or X shoots, F requests a layup, G or Y requests a dunk, and P or LT posts up. R resets. Inner layups use a scoop and outer layups use a Eurostep. Open development/screenshots/cuts.html for the running and dribbling comparison or development/screenshots/turns.html for the turn replay. The new scene is solo only.

Godot 4.7.2 passed startup and tests/gameplay/river_test.gd. That script checks crop bounds, eight movement directions and six moves plus shot release, rim contact, stepback inputs and court limits. It also exports gameplay samples when run with graphics. No hardware controller playtest was performed.

# Run It Back — half-court practice

Double-click Play.cmd on this PC, or import project.godot into Godot 4.7.2 and press F5. The launcher expects the current Godot download location. The project itself needs no add-ons.

## Chimp only · native 2D

The 24 full-body cels are in assets/characters/guard_cels.svg. Playback samples repeat poses. Play.cmd or Godot F5 opens scenes/prototype/guard.tscn. Stay on this side-view court for current work. [View 13 motion strips](development/screenshots/chimp.html) and step through them with the arrow keys. [Compare the reference](development/screenshots/animation_target.png).

Move with A/D or LS, sprint with Shift or RT and hold P or LT to post. Use Q/E/C/V for crossover, wrap, hesitation and stepback. Flick RS sideways for cross, down for wrap or up for hesitation. Tap Space or X at rest for a fake, hold for a shot or drive right near the hoop for a layup. F requests a finish. G or Y requests a close dunk. R or Back resets. Esc or Start pauses.

This is a solo animation practice build. The assisted trajectories always score. Team play, defense, free court navigation and shot accuracy remain in the older prototype. Tab opens that prototype. Restart to return to the 2D court.

Run Godot with --headless --path . --script tests/gameplay/flat.gd for the contact and scoring smoke test. Render with --path . --fixed-fps 60 --script tests/gameplay/flat_reel.gd before running tests/gameplay/silhouette.gd. The latter checks exported alpha shapes and cannot detect every overlap.

---

# Archived court experiments

The following controls and asset notes apply to earlier versions. The current chimp uses scripts/guard_2d.gd, [the 24-pose vector atlas](development/screenshots/cels.png).

## Practice roster

Press 1 for Chimp, 2 for Snow Leopard or 3 for Gorilla. D-pad left and right cycle players. Switching resets possession and preserves separate session shooting tallies. The shared skeleton uses separate movement and finish profiles. The chimp leads left and keeps the outer layup band through 5.05 units. The leopard and gorilla both stop at 3.55 units for layups. Their hidden dunk ranges are independent.

- Snow Leopard #15 has a right-hand jumper and tomahawk, faster first step, extended one-foot flight, animated tail and a 4.25-unit dunk range. Sprint and hold RS down for the tomahawk. Sprint and hold RS diagonally up for a windmill.
- Gorilla #36 has a right-hand set shot, side-dependent layups, two-foot gathers, stronger backdowns, shorter cuts, a 2.65-unit dunk range and reduced outside accuracy. Sprint and hold RS down for a two-foot power slam. Use the assisted finish in close post position to power up.
- G requests either player's signature dunk in range. A straight-down controller dunk requires sprint speed.
- Gorilla drills start with possession. Press J or D-pad up, move toward the rebound and press again near the peak to catch. Press K or D-pad down to launch a shot and press again just after release to block. R or Back resets the drill. These are solo practice sequences without an opposing player.

To regenerate either addition, run Blender in background mode with --python source_assets/blender/build.py -- leopard or -- gorilla. Back up manual changes to the corresponding blend and GLB first. The default build still produces the chimp.

Move with WASD and hold Shift to sprint. Hold Space and release as the white marker enters green. Try it inside 2.2 court units for a close finish. Approach a low descending ball to recover it. R restores possession at the start and preserves the session tally. Esc pauses or resumes. Restart to clear the tally.

Select Practice in scenes/prototype/court.tscn to tune running, sprinting, acceleration, braking, turning, release time, timing tolerance, close range and gravity. Edit bindings under Project Settings → Input Map. scripts/practice.gd contains the controller and ball simulation. scripts/visuals.gd builds the court, camera and pose targets at runtime. The editor view is empty until play.

Run from the project root with the Godot console executable in place of godot.

    godot --headless --path . --script tests/gameplay/check.gd
    godot --path . --script tests/gameplay/capture.gd

The second command replaces development/screenshots/practice.png. Check output for script errors even on a successful exit.

Run the automated sprint, shot and reset sequence with the following command.

    godot --headless --path . --script tests/gameplay/input.gd

## Movement and finishing experiments

Q crosses to the other hand. E wraps behind the back. C hesitates and bursts in your movement direction. Queue one move during another. Space gathers immediately out of a dribble. Hold and release in green. Begin while moving away for a fadeaway, sideways for a leaning jumper or toward the hoop for a pull-up, floater or driving layup as distance decreases. Start inside your layup range with forward momentum.

F or Y/Triangle requests an assisted layup inside the selected player range, even at full sprint. Press G inside the small semicircle for an intentional keyboard dunk.

Try a crossover immediately before finishing from 1.55–5.05 units for the Eurostep. A recent hesitation cues the wrong-foot takeoff. Approach across the baseline for a reverse, from a diagonal for a high arc or inside hand, slowly for a scoop. The angle and pace also select off-balance, long-stride and reaching finishes. Inside 1.23 units the chimp steps out from below the cylinder before releasing. You can still miss with poor timing.

Additional checks use the same --script command with tests/gameplay/finishes.gd, combo.gd and moves.gd. Run moves.gd with graphics to refresh the pose sheet.

## Controller practice

Move with the left stick. RT/R2 sprints. Hold LT/L2 to post and release it to square up. Hold the left stick button to keep facing the rim as you shuffle.

Tap X/Square to fake. Hold and release in green to shoot. RT/R2 plus Shoot assists a layup in range. Sprint alone leaves the finish as a layup.

Flick the right stick sideways to cross, diagonally down to wrap behind the back, up to hesitate or down to step back. Hold straight down for 150 ms to start a shot instead, then center the stick in green. Recenter between moves. A/Cross, B/Circle, LB/L1 and RB/R1 remain shortcuts for crossovers, wraps, hesitations and step-backs respectively. View/Create resets. Menu/Options pauses and shows stick tips.

Tune stick_deadzone on Practice. scripts/controller.gd adds bindings at runtime. Run tests/gameplay/controller.gd headlessly for synthetic input checks. Z and V are keyboard face-up and step-back.

## Post practice

Hold LT/L2 or toggle P on keyboard while dribbling. Move toward the rim to back down and lean sideways to choose the turning shoulder. In this stance Q/A/Cross pivots, E/B/Circle drop-steps and C/LB/L1 shimmies. A pivot or drop step returns you to facing up. Hold Shoot during the move to queue a finish and release in green when the meter appears. Tap Finish during a drop step near the basket to finish at the rim.

Shoot from the post for a jump hook inside 3.7 units or a turnaround farther away. Pull away while starting the shot to fade. Tap Shoot to fake, then hold Shoot again within 0.95 seconds in hook range to go up and under. Tune backdown_speed and hook_range on Practice. Run tests/gameplay/post.gd headlessly or with rendering to refresh the post screenshot.

Practice exports camera_angle (25.5 degrees), deep_multiplier and moving_multiplier. Lower multipliers narrow the release window. Distance, speed and shot type are sampled at gather. Run tests/gameplay/difficulty.gd headlessly to compare identical release schedules.

## Character assets and review

Open source_assets/blender/number20_river.blend for the editable rig and meshes. The runtime export is assets/characters/chimpanzee/number20.glb. Back up manual edits before running build.py because it regenerates the blend and GLB. After a fresh checkout import project.godot in Godot 4.7.2 before using Play.cmd. Uncheck Use Blender Model on the Practice node to use the original procedural fallback.

See development/screenshots/character/review.png for the comparison sheet and development/CHARACTER_REVIEW.md for notes. Run tests/gameplay/rig.gd, under_rim.gd and chains.gd headlessly. Run review.gd and layups.gd with graphics. Use --fixed-fps 60 for reproducible captures.

## Right-stick combinations

Return the stick to center between flicks. Repeat a side or up flick while the first move is still playing. The repeat window is about 0.31 seconds for a cross and 0.42 seconds for a hesitation.

| Right stick | Handle | Linked finish | Keyboard |
| --- | --- | --- | --- |
| Up-left | In and out | Cradle | X |
| Up-right | Scissor cross | Stride stop | B |
| Up twice | Stutter drive | Delayed scoop | C twice |
| Side twice | Double crossover | Split Euro | Q twice |

Within your layup range, hold RS straight down during the move or just after it, for an assisted moving finish. Start the hold within about 0.45 seconds of the move ending to allow for the 150 ms shot threshold. Space also works. A single side flick sets up the standard Eurostep beyond 1.55 units and a single up flick sets up a wrong-foot finish. Inside 1.23 units the under-rim safety step takes priority. Hold sprint on a controller while starting the linked shot to assist its release.

Run tests/gameplay/handles.gd with the Godot --script option to check the four chains at 60 and 120 simulation steps per second. With rendering enabled it produces development/screenshots/handles.png in the table order.

## Chaining and finishing

Flick RS and return to center, then flick again during the move. One follow-up can wait for the receiving hand. Hold RS down while moving in range for an assisted finish. For a left-hand dunk, hold sprint and RS left inside the semicircle. Recent signature moves favor their linked layups.

Run tests/gameplay/routes.gd and tests/gameplay/plants.gd headlessly to check controller routes and planted-foot drift at 60 and 120 Hz.

## Choose a finish with the right stick

For the chimp within 5.05 units of the hoop, flick and recenter in under 150 ms to dribble. Hold a direction for 150 ms to select an assisted finish. Dunks require the semicircle in front of the rim, within 1.5 units. Hold sprint (RT/R2) or click and hold R3 with the direction. The game checks the player’s center when the hold registers. Outside the semicircle the same input selects a layup. Straight down uses the chimp zone rules below.

| RS hold | Layup | Inside arc with sprint or R3 |
| --- | --- | --- |
| ↑ | Long stride | Two hands |
| ← | Scoop | Left hand |
| → | Inside hand | Right hand |
| ↖ | Eurostep | Windmill left |
| ↗ | Split Euro | Windmill right |
| ↙ | Reverse | Clutch |
| ↘ | Delayed scoop | Clutch |

For layups inside 1.23 units, the under-rim step takes priority. Dunks use a setup step if the approach is too close or too wide. These selections assist release timing. Use X/Square for manual release timing. The high-arc layup replaces the bank shot.

Run tests/gameplay/selection.gd headlessly to check the direction mapping, clean makes and ball clearance at 60 and 120 Hz. In graphical mode the same script renders development/screenshots/dunks.png.

## Chimp finish zones

The finish ranges are hidden. The ring stays gold. Start moving and hold RS down for 150 ms. A quick downward flick still steps back. Sprint alone never requests a dunk.

- Green semicircle within 1.5 units in front of the hoop. Sprint with RT/R2 at speed and hold RS down for a left-hand dunk. Existing directional dunk choices remain available.
- Light blue through 3.55 units. Use the full moving layup package, with a safety step under the rim.
- Dark blue through 5.05 units. Moving finishes use Eurostep, split Euro, scoop or delayed scoop. The starting band governs a straight-down hold even when the player crosses a line.

Radii are estimates from the court sketch. The chimp brakes into the plant and looks up toward the hoop. See development/screenshots/transitions.png for rendered sequences.

## Comparing the athletes

Open [Motion study](development/screenshots/motion.html) locally. Select Run, Cross, Shot or Dunk, then pause and drag the slider to compare poses. Each panel uses the same camera offset and simulation time. Regenerate with Godot --path . --fixed-fps 60 --script tests/gameplay/motion_compare.gd.
