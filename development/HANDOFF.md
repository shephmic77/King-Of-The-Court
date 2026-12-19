## Continuous comic rig and flexible jersey

InkBones is a 15-bone camera-facing Skeleton3D on all six players. The existing kit and turn artwork is used with a subdivided shirt controlled at the waist, ribs and shoulders. Court anchors hold each support foot and the handling arm follows the live ball. The legacy sprite is hidden. Some pass, finish and rim targets still use its markers. The head and jersey retain directional art changes. Feet and hands can overlap on tight cuts.

The river_test now samples the actual support targets and checks the shoulder axis and projected collar height. Final tests found 90 locked samples with zero anchor drift and 72 high bounces with a maximum palm gap of 0.175. Cuts and reversal ball velocity variation measured 0.0440 and 0.0305. See BodyMotion.html in RIB for the previous build, first rigid rig and current flexible rig.

Before the last torso-only length correction, three full scripted games finished 3–11, 6–11 and 5–11. Crowded ticks rose to 10.4% from 7.8% across different possession sequences. Manual rendering logged a waterfall MultiMesh interpolation warning. The final visual revision passed the rendered scrimmage and both 300-tick cuts and reversal drills. No physical controller testing.

## Spacing and continuous movement

Both teams project the driving lane and assign a primary rebounder. Blue minimizes defensive travel with a switch penalty. Bot steering eases changes of intent, defenders have distinct speed thresholds for starting and stopping a shuffle, and control changes carry momentum. The camera follows the formation. Existing sprite artwork remains.

Compare f3e57b0 against this build using the current tests/gameplay/full_games.gd on both. Three scripted games ended 6–11, 9–11, 3–11. In ATTACK and DEFEND ticks with at least three other bodies within 2.5 units of the handler, Blue fell from 3458/13954 to 1345/15305, Red from 1555/11212 to 1126/16309. Sharp off-ball velocity changes over .22 radians with both speeds above 1 fell from 379/114618 samples to 311/141761. Includes slot reassignments and phase boundaries, not a measure of sprite quality.

Eleven headless scripts passed. Spacing.html in RIB contains ten seconds of 60 Hz Godot footage. The manual render test logged a waterfall MultiMesh interpolation warning. Some screen overlap remains. No controller balance or equal win-rate claim.

## Half-court plays and second chances

Red alternates high screens with wing entries. The ball handler weighs size, energy, balance and lane risk. Screen defenders show and recover. Rebounders look for an outlet and can pull back after repeated misses. Passes now show a release and a catch before the next bounce.

Run tests/gameplay/full_games.gd headless for three scripted matches. The drive-heavy test player lost 1–11, 7–11 and 1–11 with 9, 24 and 12 opposing passes. These tests use scripted movement and automatic scoops. They do not measure human difficulty. Render at 960x600 and fixed 60 FPS for a ten-second plays.html replay under development/screenshots. Some crowding remains on contact. Offense, scrimmage_test, half_rules and challenge passed.

## Reversals and half-court challenge

Three generated transparent sprite sheets based on ink_pivot contain 72 drawings. Selected poses carry the chimp through reversals independently of input. Run tests/gameplay/pace_drill.gd -- --reverse at 60 FPS. RMS ball velocity change dropped from 0.10494 to 0.07344 over 300 ticks. This measures ball movement only. Compare both captures in Reversals.html in the RIB workspace.

Repeated drives draw earlier help. Press A or RB before takeoff to pass out of a layup. A perimeter passer cuts for a return pass. Sustained square defense affects finishes. Opponents exploit open twos and need momentum or size to dunk. Game-point prompts and postgame stats reset on rematch. The rendered challenge.gd test stages the final score. All 19 headless tests and the reversal drill passed. Physical controller feel and human difficulty remain untested. Some poses still change abruptly.

## Pivot and pickup drawings

Two transparent sheets generated from the original ink_run chimp add 48 whole-body drawings with individual palm coordinates. The active guard turns through partial arcs and keeps the incoming wrist for moving gathers. The 300-tick pace drill now shows 68 poses, with ball velocity change RMS 0.0660. Peak lateral movement in river_test was 0.2204. The six paths in pickup.gd check both sides and cap the projected gather step at 0.35 units.

The 18-script suite passed. After final pivot damping, reran the rendered pace drill, river_test, pickup, scrimmage_test, check and input. Compared synchronized Godot recordings at normal and reduced speed. Quick reversals can still skip angles. No hardware controller test. The paired replay is Run-It-Back-compare.html in the RIB workspace.

## Contact, braking and landing pass

The chimp brakes across the old lane before changing direction. Diagonal swing frames keep moving between drawings. Short planted intervals, a lower scoop, a wider Eurostep and a wrist-led dunk now use the existing artwork. Blocks track the displayed ball during release.

Godot 4.7.2 passed the 17-script suite before final pose tuning. Rechecked pace_drill, river_test, dunk_clearance, scrimmage_test, check and input after tuning. The 300-tick drill used 61 poses with no ball jumps above 0.4 units. Ball velocity change RMS fell from 0.0980 in the first revision to 0.0698. The dunk test sampled 15 approach and rate combinations with minimum clearance 0.0824. Replay development/screenshots/pace.html and motion_review.html locally, regenerated by running their respective drills with graphics enabled at 60 fps. Some direction changes still switch silhouettes abruptly. No physical controller or commercial game parity verification.

## 2026-12-17 · In-between drawings and blocking

Eight new ink_seq sheets add 256 generated full-body drawings based on our ink_run chimp. The crop audit found 20 crops with stray fragments. Per-frame transparent masks preserve neighboring drawings. All 593 passed after isolation. Diagonal strides, drives, gathers, releases and landings follow travel and action phase. Jumpers and layups now have wider block windows.

Open development/screenshots/motion_review.html locally to compare five rendered sequences at normal or reduced speed. Regenerate with tests/gameplay/motion_review.gd. The off-ball sample increased from 7 to 21 distinct poses. Godot 4.7.2 passed motion_review, shot_angles, offense, scrimmage_test, half_rules, river_test, block_window, crop_audit, context_pad, pace_drill, input and check. Some proportions still vary. Simplified angles and shared drawings remain. Human controller playtesting and a like-for-like gameplay comparison are outstanding.

## 2026-12-17 · Off-ball movement and shooting

Court pace is 0.79 with another 0.89 multiplier during player shot gathers. Real possession clocks are unchanged. Teammates cut, plant screens and roll. Red evaluates room, pass risk and distance on each catch. Help defenders recover toward the lane. Contact weight stays independent of sprite scale.

The two new ink_run and ink_shot sheets contain 48 generated whole-body drawings based on ink_team. Run cycles use four directions and six poses each. Jumpers use center, wing and fade poses. Compare development/screenshots/shot_angles.png from gather through landing. Diagonal off-ball movement shares side views. Some pose proportions and shooting hand details still vary.

Godot 4.7.2 passed shot_angles, offense, scrimmage_test, half_rules, river_test, context_pad, pace_drill, input and check. Physical controller feel needs playtesting.

## Arcade half court · 2026-12-17

First to 11 with ones and twos. New possession gets 14 seconds. Offensive rebounds after rim contact reset to 10. Only a defensive rebound after rim contact requires clearing the glowing cyan arc. Airballs and steals can go straight back up. No three seconds, fouls, goaltending or out-of-bounds turnovers. Players are pushed in and loose balls bounce back. Late swats require a narrow window near peak jump.

Blue teammates switch onto open shooters. Reach on a low exposed dribble. A failed swipe costs mobility and balance for 0.71 simulation seconds. Direction changes punish overcommitment. Weight, post stance and screens affect contact. Heat and cold affect shooting and sprint fatigue affects pace. Stats stay with the individual on switches. SP shows energy.

Rendered scrimmage_test and half_rules cover an open shot, a teammate contest, rim clears, late blocks, steal recovery and soft boundaries. Headless check, input, river_test, pace_drill and context_pad passed. Bot balance and timing still need human controller playtesting.

## 2026-12-17 · Half-court rules and harder defense

First to 11. Inside the arc counts one and outside counts two. The 12-second clock runs in real time. A defensive board or steal requires clearing past the white arc before shooting. Offensive rebounds stay live. Three seconds applies to the ball handler in the key. The game calls boundary violations, high reach-ins and late defensive goaltending. There are no free throws, team foul bonuses, travel or double-dribble calls yet.

Call a pick with LB or L and wait for the screener to plant. B or H passes and sets a screen on offense and boxes out on defense. Time Y or J for a block or rebound. LT guards the lane. Red reads spacing, strips idle handlers, intercepts passes, helps on drives and challenges releases. Reset with View or R.

Godot 4.7.2 passed the rendered scrimmage, half_rules, check, input, river_test, pace_drill and context_pad. Test difficulty and close contact with a physical controller next.

## 2026-12-17 · Court pace and team animation

Solo and 3v3 run at 85% speed. Stick recognition stays on real time. The new ink_team sheet adds 24 pass, catch and shuffle drawings. Bots use ten running poses per cycle and track stride by distance. Jump shots and pump fakes have staged gathers.

Godot 4.7.2 passed the rendered scrimmage, eight-direction movement and 56 controller checks. The pace drill reported 58 poses and zero ball jumps. The scrimmage checks real elapsed time at 60 Hz. The pose regression samples fixed simulation intervals. Check left passes and crowded catches manually during playtesting.

## 3v3 chimp scrimmage

Play.cmd opens a continuous half-court scrimmage. Gold marks your current player, blue marks your two teammates and red marks the three opponents. Pass to take control of a teammate. Aim with the left stick or WASD. Each basket counts one point. R or View resets the score. T or a right-stick click toggles solo practice.

| Action | Xbox | Keyboard |
| --- | --- | --- |
| Pass or switch | A / RB | Tab / E |
| Call screen | LB | L |
| Pass and screen or box out | B | H |
| Shoot or steal | X | Space |
| Dunk or contest | Y | J |
| Sprint | RT | Shift |

This first playtest uses a scripted opposing drive, wing pass and shot. Guard the receiver and time the contest. Loose balls time out into a possession change. There is no game clock or win condition. Automated scrimmage_test covered roster, screen, directional pass, catch, scoring, defense, steal, and solo toggle. river_test, pace_drill and context_pad passed separately. Physical controller play remains unverified.

## Change of pace · 48 new brake and cut drawings

Two generated atlases based on ink_beat add low plants, shoulder dips, hesitation and exit frames. The active solo sprite selects transition poses from direction and the incoming hand. See development/screenshots/cuts.html for matched playback. Run tests/gameplay/pace_drill.gd with -- --live for a five-second drill repeated five times.

The 300-tick drill showed 68 distinct drawings, up from 56. Changes above 0.4 units per tick in the visible ball position relative to the player fell from 23 to zero. The largest step went from 1.340 to 0.360. Verified the desktop scene via graphical pace_drill and river_test. Eight held plant ticks and 72 high dribble samples passed. The tests sample annotated palm positions and repeated planted poses, so face changes, changing shoe silhouettes and brief overlaps still need visual judgment.

## 2026-12-17 · Running contact and comparison

Added 32 whole-body drawings generated from ink_beat, bringing the total to 217. The extra contact and push-off drawings run near the low bounce across eight sectors. A world-space correction fixes the old rotation-dependent slide. Compare identical 192-tick direction drills in development/screenshots/turns.html. Run tests/gameplay/live_stride.gd for live playback.

With the new art and timing, changing the foot correction from local to global space reduced maximum root drift during eight repeated planted ticks from 0.166667 to 0.000000134 court units. The 72 sampled high dribbles had at most 0.184 units between the palm marker and ball center. These checks cannot measure sole motion when the illustration changes, or guarantee every transition is clear.

## 2026-12-17 · Eight-direction run and dribble

The solo river scene uses a scoop through 3.55 court units and a Eurostep through 5.05. The previous floater situation now produces a pull-up. Three new generated atlases based on ink_beat add 64 whole drawings. The turn drill replay is development/screenshots/turns.html with turns.png alongside it.

Reviewed 30 fps viewport sequences from eight runs and the continuous turn drill. Fixed ball drift on turns. Peak lateral ball movement relative to the player was 0.2334 or less per 60 Hz tick in that drill. Ten automated suites passed. Some poses have similar lead legs. The drill does not guarantee perfect foot locking or contact in every transition.

## 2026-12-17 · Chimp transition drawings

Added 25 flow and 16 lift drawings generated from the existing ink_beat reference. The new cels primarily cover rear-view handles, braking, gathers, left-hand elevation and recovery. The seven atlases contain 121 drawings shared across moves. The previous visible ball position seeds the gather, with a two-hand transfer for opposite-side catches.

Godot 4.7.2 passed river_test and nine companion suites. Checked 90 idle ticks per hand, eight synthetic crossover chains, palm and rim distances, court limits and release continuity. Headless tests require a frame boundary after synthetic shot release. Reviewed selected rendered frames. Automated distances use annotated palms and cannot establish perfect pixel clearance for every angle or hardware input.

## 2026-12-17 · Comic court and stepback

The vertical solo scene uses five illustrated atlases with 80 whole poses, a flat rotating ball drawing and an inked rim. Per-frame palm offsets drive the visible ball during possession. The physics ball takes over at release. RS down now steps back on flick or hold while dribbling. RS left or right crosses over and up hesitates. Keyboard equivalents are V, Q and C.

Godot 4.7.2 passed river_test, context_pad, routes, under_rim, layups, finishes, chains, drive_exit, check and input. Inspected rendered gameplay including beat_cross, beat_shot and beat_Dunk. The low bounce needed more separation from the feet and the Split Euro needed its original first plant for torso clearance. Tests use synthetic input. Continuous contact across every transition still needs human playtesting.

## 2026-12-17 · Chimp #20 on the vertical court

Play.cmd opens scenes/prototype/river.tscn. The chimp uses whole illustrated frames on the waterfall court with a 40-degree camera. The four ink_*.png atlases are generated adaptations of the approved comic reference in development/screenshots/approved_ink.png. No articulated limbs or 3D character mesh are loaded in this scene. The 64 source drawings share poses across actions and directions. Hand contact, pose transitions and foot sliding need further visual review. The side-view build below is historical.

Move with WASD or LS. Shift or RT sprints. Q, E, C or right-stick flicks trigger handles. Space or X shoots, F requests a layup, G or Y requests a dunk, and P or LT posts up. R resets. The new scene is solo only.

Godot 4.7.2 passed startup and tests/gameplay/river_test.gd. That script checks crop bounds, eight movement directions and finite ball positions during six moves. It also exports gameplay samples when run with graphics. No hardware controller playtest was performed.

## Side-view cel practice · December 16

The default scene uses assets/characters/guard_cels.svg. Each cell is one complete vector pose with a common sole line. The game displays the entire drawing in one call. No runtime limb assembly. There are eight standing dribble drawings, eight stride drawings and eight additional action drawings. Several poses share outlines and details. These are code-authored vector drawings, not scanned traditional art. The 772 preview samples include repeated drawings, ball travel and jumps.

Compare [the atlas](screenshots/cels.png) and [the motion reel](screenshots/chimp.html) with [the supplied sheet](screenshots/animation_target.png). Run tests/gameplay/cels.gd to check the alpha contours and shoe baseline, flat.gd for assisted finishes, flat_reel.gd to export the viewer and silhouette.gd for disconnected shapes. Review foot slip, reversed lettering on left movement and hand contact manually. Wrap, post and finishes still reuse poses.

## 2026-12-16 · Native 2D chimp

Play opens guard.tscn. Keep the focus on #20 only. The previous court remains separate. The chimp uses layered original drawings and 60 Hz pose sampling. Animate a low, long-armed animal with a left-hand bias, hesitation, split gather and delayed scoop. Use the 2004–08 Ginóbili basketball style as a movement cue. Always compare the silhouette, shorts, elbows, planted soles and ball release against development/screenshots/animation_target.png. Inspect flat.png, flat_Shot.png, flat_Dunk.png and the scrubbable chimp.html.

Limitations include segmented joint art, assisted shots, a fixed side view and scripted ball return. Review hand swaps, foot sliding at stops and the transition from gather to flight manually.

# Run It Back handoff

Godot 4.7.2 solo practice. Play.cmd launches locally. README documents keyboard and controller inputs. Stage 1 remains one chimp and one half-court. Keep the BBRouge folder. No remote publishing.

The default player uses the editable number20.blend and its skinned GLB. Toggle Use Blender Model off to restore the original character. Review the renders in development/screenshots/character and read CHARACTER_REVIEW.md before refining the model. scripts/chimp_rig.gd applies pose targets. scripts/visuals.gd builds the court and fallback. scripts/practice.gd owns movement, input, possession and collision. scripts/finishing.gd defines paths. design/CHIMP_MOVEMENT.md holds the requested direction. See design/CHARACTER_PIPELINE.md for tooling tradeoffs.

The signature Eurostep follows a recent crossover. A hesitation can trigger the wrong-foot finish. F or Y/Triangle assists finishes. Only a fast centered drive enables a dunk. Directly under the hoop, the protected gather moves clear before release. All scoring still requires downward clearance. Automated coverage includes 138 clean under-rim attempts. Next playtest controller timing, gather readability and hand contacts. No defender, physical pressure model, articulated fingers, face rig or live human evaluation in this pass.
Run tests/gameplay/motion.gd headless for 60 and 120 Hz pose checks. These sample sole geometry, ball distance to shoe centers and palm targets, and dunk clearance. Finger intersections, sliding on sharp turns and physical controller feel still need human review.
See README for right-stick chains. The 15-bone model now has 25 skinned meshes and 59,878 triangles. The handles test passed at 60 and 120 simulation steps per second, along with 2,592 motion samples and 138 clean finishes under the rim. Playtest diagonal recognition, double flick timing and meter readability with a physical controller. The distant landscape remains a painted plane.
The player bounds now span 15.3 by 10.95 units. The 46 simulated controller sequences cover eight handles, 14 layup variants, the single dunk and chained jump shots. The plants test checks steady movement and the routes test uses a torso proxy. Inspect fast turnarounds and mesh contact manually.
The playable bounds now span 18.3 by 12.85 units. The painted key is 6.4 by 6.75. Run selection.gd headlessly for 252 assisted finish checks. Test the 150 ms flick versus hold cutoff with a physical gamepad. See README for RS mappings.
Sprint no longer triggers a dunk. Selection tests sprint through the layups and use R3 without sprint for dunks.
Layup range now reaches the free-throw line. The selection suite covers 266 attempts, including longer RS layups. Intentional dunk range stays unchanged.
Current build uses a 23-bone rig and a perspective camera. Sprint plus a directional RS hold and R3 plus direction dunk only in the front semicircle of radius 1.5. The zone lights up when available. Outside it both inputs select layups. The framing test checks 1,398 samples and moving sprint attempts. The selection test covers 322 assisted attempts. Physical pad feel and rapid changes of direction remain playtest targets.

## Chimp finish zones

The player ring matches the active band. Start moving and hold RS down for 150 ms. A quick downward flick still steps back. Sprint alone never requests a dunk.

- Green semicircle within 1.5 units in front of the hoop. Sprint with RT/R2 at speed and hold RS down for a left-hand dunk. Existing directional dunk choices remain available.
- Light blue through 3.55 units. Use the full moving layup package, with a safety step under the rim.
- Dark blue through 5.05 units. Moving finishes use Eurostep, split Euro, scoop or delayed scoop. The starting band governs a straight-down hold even when the player crosses a line.

Radii are estimates from the court sketch. The chimp brakes into the plant and looks up toward the hoop. See development/screenshots/zones.png for rendered sequences.

## Chimp sculpt and finish transitions

The finish bands now stay hidden and the locator remains gold. The original number20.blend is preserved. The editable revision is source_assets/blender/number20_sculpt.blend. The new mesh has 183,130 triangles. Check performance on lower-end hardware before expanding the roster.

The chimp rolls the wrist on scoops, follows the ball across the body on Euros and blends the incoming hand into dunk gathers. The ankle solver now lifts a shoe before changing its contact point. The 20 headless checks passed, including 64 transition sequences at 60 and 120 Hz. The graphical transition test also passed after moving its stepback setup closer to the rim. Physical controller feel remains untested.

## Chimp guard model and riverside court

The current source is source_assets/blender/number20_guard.blend. Prior revisions remain intact. The head is smaller, the eyelids lower, and the cheek, hairline and arm fur use additional tapered strands. The revised mesh has 205,234 triangles. Profile before using multiple players.

Movement carries more speed through dribble exits, with shoulder rotation and off-hand protection following the ball. The court has a closer perspective camera and a layered 3D riverbank. The distant waterfall remains painted. Both wings are captured with tests/gameplay/sideline.gd. All 20 headless checks passed. The transition check covered 64 sequences. Human controller feel and low-end performance remain unverified.

## River court and pickup motion

The painted backdrop has been retired from gameplay. The 3D gorge uses a two-level cascade, animated water surfaces and instanced spray driven by the practice clock. Open development/screenshots/river.html for a 3.6-second gameplay capture. The new chimp source is source_assets/blender/number20_river.blend with revised jaw, hair, cheek and calf detail. The 215,178-triangle export should be profiled before adding more players.

The ball carries its local velocity into moves. A speed limit softens abrupt gathers and a forward offset protects the chest during the split Euro. All 20 headless tests passed. The 64 transition cases recorded a peak early pickup speed of 15.65 units per second. The fixed-camera render measured 5,360 changed pixels out of 7,420 sampled in the falls. Physical controller feel is unverified.

## Practice roster

Press 1 for Chimp, 2 for Snow Leopard or 3 for Gorilla. D-pad left and right cycle players. Switching resets possession and preserves separate session shooting tallies. These characters share a base motion rig. The following overrides apply to the two new players.

- Snow Leopard #15 has a faster first step, longer gather, animated tail and a 3.18-unit dunk range. Sprint and hold RS down for the tomahawk. Sprint and hold RS diagonally up for a windmill.
- Gorilla #36 has a heavier stance, stronger backdowns, shorter cuts, a 2.05-unit dunk range and reduced outside accuracy. Sprint and hold RS down for a two-foot power slam. Use the assisted finish in close post position to power up.
- G requests either player's signature dunk in range. A straight-down controller dunk requires sprint speed.
- Gorilla drills start with possession. Press J or D-pad up, move toward the rebound and press again near the peak to catch. Press K or D-pad down to launch a shot and press again just after release to block. R or Back resets the drill. These are solo practice sequences without an opposing player.

To regenerate either addition, run Blender in background mode with --python source_assets/blender/build.py -- leopard or -- gorilla. Back up manual changes to the corresponding blend and GLB first. The default build still produces the chimp.
All 21 headless checks passed. Rendered roster and signature poses are in development/screenshots. Physical gamepad feel remains unverified.

## Individual finish profiles

Dunk ranges are 1.50, 4.25 and 2.65 for chimp, leopard and gorilla. Only the chimp has the outer layup band. The leopard has a right-handed high release and one-foot extension. The gorilla has a compact right-hand shot, uses either hand near the rim and loads both feet for power finishes.

The leopard and gorilla use 1.045 and 1.095 rig scale relative to the chimp plus different torso, shorts and limb proportions. These are visual proportions. Hand and foot targets compensate for scale. See tests/gameplay/finish_ranges.gd and styles.gd for boundary and handedness checks. All 23 automated tests passed. Physical gamepad feel is unverified.

## 2026-12-16 • Athlete motion
The roster has expanded to three playable animals. Run build.py in Blender with -- chimp, -- leopard and -- gorilla separately, then reimport all exports. Expected skeleton counts are 23, 38 and 26 respectively. scripts/visuals.gd owns the off-hand, chest and foot cycles. scripts/signature_motion.gd stores local ball keyframes. The rig solver, collision logic, transition handling and several secondary moves remain shared. Inspect development/screenshots/motion.html and roster.png. Distant ridges are sky shading. Check the physical controller and moving hand contact in a live playtest.

Reference notes for the original animal performances
- [Spurs Euro Steps collection](https://www.nba.com/spurs/ginobilihof) informed the chimp’s changes of direction and low gather.
- [NBA dunk contest retrospective](https://www.nba.com/news/looking-back-5-memorable-dunk-contests) informed the leopard’s large aerial sweep.
- [Wallace player profile](https://www.nba.com/player/1112/ben-wallace) provided context for the gorilla’s rebounding role. The compact stance and two-foot slam are design choices.
- [ProPLAY system overview](https://developer.microsoft.com/en-us/games/articles/2024/09/closer-look-at-nba-2k25-proplay-system/) covers distinct dribble and signature shot systems. The game uses original procedural poses and keyframes.
