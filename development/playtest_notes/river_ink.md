## 2026-12-17 · Comic court and stepback

The vertical solo scene uses five illustrated atlases with 80 whole poses, a flat rotating ball drawing and an inked rim. Per-frame palm offsets drive the visible ball during possession. The physics ball takes over at release. RS down now steps back on flick or hold while dribbling. RS left or right crosses over and up hesitates. Keyboard equivalents are V, Q and C.

Godot 4.7.2 passed river_test, context_pad, routes, under_rim, layups, finishes, chains, drive_exit, check and input. Inspected rendered gameplay including beat_cross, beat_shot and beat_Dunk. The low bounce needed more separation from the feet and the Split Euro needed its original first plant for torso clearance. Tests use synthetic input. Continuous contact across every transition still needs human playtesting.

## 2026-12-17 · Chimp #20 on the vertical court

Play.cmd opens scenes/prototype/river.tscn. The chimp uses whole illustrated frames on the waterfall court with a 40-degree camera. The four ink_*.png atlases are generated adaptations of the approved comic reference in development/screenshots/approved_ink.png. No articulated limbs or 3D character mesh are loaded in this scene. The 64 source drawings share poses across actions and directions. Hand contact, pose transitions and foot sliding need further visual review. The side-view build below is historical.

Move with WASD or LS. Shift or RT sprints. Q, E, C or right-stick flicks trigger handles. Space or X shoots, F requests a layup, G or Y requests a dunk, and P or LT posts up. R resets. The new scene is solo only.

Godot 4.7.2 passed startup and tests/gameplay/river_test.gd. That script checks crop bounds, eight movement directions and finite ball positions during six moves. It also exports gameplay samples when run with graphics. No hardware controller playtest was performed.
