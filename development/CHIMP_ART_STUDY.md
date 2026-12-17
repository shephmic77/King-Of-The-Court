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

The 2D practice drawings use generated transparent artwork based on the supplied chimp references. No outside player assets or captured player footage are included. The background reuses the existing gorge illustration.

## Historical rendering tests

# Chimp #20 • Visual pipeline study

Open [the comparison](screenshots/pipeline.html) locally. Front, profile, rear, three-quarter, crossover, run, shot, rear run and layup are separate samples. The illustrated poses are concept frames. The two rendered sheets use matching gameplay poses. [The replay](screenshots/motion.html) captures the live rig over 80 frames, at 20 samples per second, with no edits to ball motion. [Before](screenshots/before_ink.png) and [current](screenshots/lookdev.png) use the practice camera.

## Decision

Keep the court, hands, ball, footwear, limb depth and camera in 3D. Use the hybrid chimp as the playable experiment. Keep the other two players in 3D. A 15-player rollout needs additional expression and direction tests.

| Treatment | Evidence | Tradeoffs |
| --- | --- | --- |
| Full illustration | Nine transparent poses plus [a sprite on court](screenshots/sprite_court.png) | Strongest designed anatomy in stills. Ball and hand are already together in the drawing. Every hand, angle, action and interruption requires redraws or an articulated puppet. The layup drawing uses the wrong hand for his default. |
| Pre-rendered 3D | [Baked pose on court](screenshots/baked_court.png) and classic sheet | Easy to batch views once the mesh is good. Freezes depth and reproduces the original silhouette. At 8 views × 20 frames × 10 moves × 15 athletes this means 24,000 frames before variants. |
| Skinned 3D | Classic sheet and optional --classic | Full rotations and contact. The older segmented muzzle and narrow hair locks stray far from the drawing. More rig development will not by itself fix the facial design. |
| Hybrid | Hybrid sheet and replay | Eight independent head drawings follow the head joint. Continuous body rotation, painted fur UVs, light bands and ink retain recognizable details at gameplay distance. Requires angle cleanup. |
| Entirely flat game | Deferred | All three approaches can run on the existing court. Replacing the camera and physics would undo depth cues for rebounds, passes and jumping without solving character design. |

## Source and iteration

The original chimp had 513 mesh parts, zero UV layers and 23 bones. The original exporter recreated the mesh and skipped animation export. The earlier editable files remain available. The new court masters originated as one-time scripted edits to those models, including explicit weighted clumps and a first-pass smart unwrap. They still have segmented construction, overlapping parts and rigid fingers. They are editable intermediates. Production sculpting, connected joint retopology, cleanup of UV islands and dedicated finger controls are unfinished.

1. Edit source_assets/blender/chimp_court.blend directly. Keep the rest skeleton and material names. Preserve the other *_court.blend files. No production export should call build.py.
2. From project root, run Blender 5.3 with -b --python-exit-code 1 -P source_assets/blender/export_player.py -- chimp for the classic version, then -- hybrid for the illustrated body. Use -- leopard and -- gorilla for their existing rigs. The exporter validates skin groups and UV presence, batches in memory and leaves the source untouched. Hybrid omits rigid Head objects, adjusts the neck and maps fur to the atlas.
3. assets/characters/turn.png and poses.png are transparent raster sources created from the supplied artwork with built-in image generation. No external marketplace assets or paid generation service was used. Edit the four-column, two-row head atlas clockwise from front, right three-quarter, right profile and right rear. Row two continues from back to left three-quarter. Keep alpha padding. Do not mirror numbers, sleeves or hands. The nine-pose sheet doubles as the source of the painted arm and leg samples. Adjust their coordinates in the exporter after repainting. The PNGs are flattened, not layered paintings.
4. scripts/ink_portrait.gd reads the actual head orientation and camera axes, with a deadband between sectors. The first test exposed the muzzle intersecting the neck. The second shortened the neck and advanced the drawing toward camera. The normal-expanded contour stayed clearer on bent limbs than the clip-space trial. A four-band world-space key avoids camera-dependent highlights. Its lighting is intentionally independent of actual sun shadows.
5. The *_poses.tres libraries contain editable upper-body keys for crossovers, jumpers and dunks. The existing foot solver, movement tracks and ball simulation still drive most motion. In Godot, reimport, then run tests/gameplay/art_study.gd, lookdev.gd, capture.gd and motion_compare.gd with --fixed-fps 60. Use -- --classic to restore the 3D head.

## Review using the same criteria for each pose

The outlined three-quarter pose is closest in expression, ear shape, muzzle and color. The painted arms have better surface rhythm than the earlier plain dark forms. The short-looking legs, tubular upper arms, tight waist, stiff fingers and pointy projections beside the shorts remain visible in profile. The waist and ankles need a stronger athletic taper. Shoes and jersey lack the illustrated folds and cream panel width. The face holds one expression, snaps between eight views and can intersect raised hands. The silhouette is readable over the paint but loses contrast against foliage. The left hand and live ball still separate between bounces. Check the replay around release and landing before approving a production rig.

Next, repaint intermediate head angles and eyes, build continuous shoulders and hands, and review a complete sprint-to-gather sequence at game scale. Sixteen angles may reduce jumps but need consistency across the additional drawings. Keep this experiment chimp-only until it passes that review.

## Tools and measurements

The installed Blender and Godot console were sufficient. No exposed Blender or Godot connector was required. The Blender addon reported registration locally. No external service endpoint was enabled. [Godot Sprite3D](https://docs.godotengine.org/en/latest/classes/class_sprite3d.html) covers the atlas approach. [Krita](https://krita.org/en/) is a GPL painting option for a layered repaint. [Grease Pencil SVG export](https://docs.blender.org/UATEST/manual/en/dev/files/import_export/grease_pencil_svg.html) offers another view-specific illustration workflow. Neither was installed for this pass. External mesh generation and auto-rigging were not used. They would require a separate review of artwork upload permissions, commercial terms, mesh topology and rig compatibility.

RTX 3060, Godot 4.7.2 Compatibility, 1280×800, fixed simulation. Chimp baseline and final median frame waits were 6.94 ms and 6.94 ms. Whole-view draw calls went from 611 to 583, reported primitives from 682,177 to 816,180. These are display-paced samples of one court view, not maximum throughput or a six-player benchmark. The camera and backdrop also changed.
