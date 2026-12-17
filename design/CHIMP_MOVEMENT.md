## 2026-12-17 · Chimp #20 on the vertical court

Play.cmd opens scenes/prototype/river.tscn. The chimp uses whole illustrated frames on the waterfall court with a 40-degree camera. The four ink_*.png atlases are generated adaptations of the approved comic reference in development/screenshots/approved_ink.png. No articulated limbs or 3D character mesh are loaded in this scene. The 64 source drawings share poses across actions and directions. Hand contact, pose transitions and foot sliding need further visual review. The side-view build below is historical.

Move with WASD or LS. Shift or RT sprints. Q, E, C or right-stick flicks trigger handles. Space or X shoots, F requests a layup, G or Y requests a dunk, and P or LT posts up. R resets. The new scene is solo only.

Godot 4.7.2 passed startup and tests/gameplay/river_test.gd. That script checks crop bounds, eight movement directions and finite ball positions during six moves. It also exports gameplay samples when run with graphics. No hardware controller playtest was performed.

## Side-view cel practice · December 16

The default scene uses assets/characters/guard_cels.svg. Each cell is one complete vector pose with a common sole line. The game displays the entire drawing in one call. No runtime limb assembly. There are eight standing dribble drawings, eight stride drawings and eight additional action drawings. Several poses share outlines and details. These are code-authored vector drawings, not scanned traditional art. The 772 preview samples include repeated drawings, ball travel and jumps.

Compare [the atlas](../development/screenshots/cels.png) and [the motion reel](../development/screenshots/chimp.html) with [the supplied sheet](../development/screenshots/animation_target.png). Run tests/gameplay/cels.gd to check the alpha contours and shoe baseline, flat.gd for assisted finishes, flat_reel.gd to export the viewer and silhouette.gd for disconnected shapes. Review foot slip, reversed lettering on left movement and hand contact manually. Wrap, post and finishes still reuse poses.

## 2026-12-16 · Native 2D chimp

Play opens guard.tscn. Keep the focus on #20 only. The previous court remains separate. The chimp uses layered original drawings and 60 Hz pose sampling. Animate a low, long-armed animal with a left-hand bias, hesitation, split gather and delayed scoop. Use the 2004–08 Ginóbili basketball style as a movement cue. Always compare the silhouette, shorts, elbows, planted soles and ball release against development/screenshots/animation_target.png. Inspect flat.png, flat_Shot.png, flat_Dunk.png and the scrubbable chimp.html.

Limitations include segmented joint art, assisted shots, a fixed side view and scripted ball return. Review hand swaps, foot sliding at stops and the transition from gather to flight manually.

# Run It Back — Revised Chimp Animation Direction

## Primary Reference: Young Manu Ginóbili

The primary basketball animation reference for the chimpanzee should be Manu Ginóbili during approximately 2004–2008, particularly his long-haired years with the San Antonio Spurs.

Study footage of his actual basketball movements before designing the character's animations.

Pay particular attention to:

- Left-handed ball handling.
- Long, exaggerated driving strides.
- Deceptive changes of pace.
- Unconventional dribble rhythm.
- Extended-arm layups.
- Eurosteps.
- Awkward but effective gathers.
- Athletic body contortions.
- Unusual finishing angles.
- Left-handed shooting mechanics.
- Sudden acceleration.
- Creative improvisation.

Do not simply create a generic crafty basketball player. I want the character's movement to strongly resemble young Manu's distinctive way of playing basketball, adapted to the chimpanzee's anatomy.

## 1. Athletic Identity

The chimp should be athletic, agile, flexible and coordinated, but not particularly strong or vertically explosive.

His athleticism should primarily come from:

- Acceleration.
- Long strides.
- Lateral agility.
- Body control.
- Flexibility.
- Coordination.
- Deceleration.
- Changes of direction.
- Ability to maintain balance through awkward movements.

He should appear considerably more athletic and energetic than an older, veteran version of Manu.

His movements should occasionally look awkward, but intentionally and effectively so.

He is not a physically dominant athlete. He creates advantages through unusual movement, timing, skill and deception.

## 2. Running and Driving

Young Manu's long, unconventional driving strides should be a defining characteristic.

The chimp should have:

- Long, reaching steps when attacking the basket.
- A slightly forward-leaning torso.
- Loose shoulder movement.
- Flexible upper-body rotation.
- Sudden changes in stride length.
- Distinctive changes of pace.
- Occasional asymmetrical arm swings.
- Strong lateral weight transfers.

His running should not resemble a generic sprint animation.

During drives, his torso, shoulders, hips and feet should sometimes appear to move in different directions before naturally reconnecting into a coordinated movement.

This should communicate his ability to deceive defenders with his entire body, rather than just his dribbling hand.

## 3. Dribbling Package

The chimp's dribbling should be highly distinctive and heavily inspired by young Manu.

His dribbling should feel loose, extended, athletic and creative.

### Base dribbling

- Primarily left-handed.
- Slightly forward and hunched posture.
- Basketball positioned somewhat farther from his torso.
- Long, sweeping arm movements.
- Flexible wrist action.
- Natural variations in dribble height.
- Asymmetrical shoulder positioning.
- Relaxed but alert upper body.

His long arms should allow him to manipulate the basketball across a wider area than a conventional guard.

Avoid generic stationary dribble animations with stiff elbows and repetitive vertical hand movement.

### Moving dribble

While running, he should use long, reaching dribbles that complement his driving strides.

The basketball may travel slightly farther forward or laterally during aggressive drives.

His dribbling animation should naturally change depending on his speed and direction.

### Signature crossover

Use a loose, sweeping crossover rather than an excessively fast, tight, technical crossover associated with players like Kyrie Irving.

Emphasize:

- Shoulder deception.
- Long arm movement.
- Changes in stride length.
- Sudden lateral cuts.
- Unexpected acceleration.

### Hesitation

Use the entire body to create deception.

The chimp should briefly rise out of his driving stance, slow his feet and suggest a possible shot or pass before dropping his shoulders and accelerating.

The hesitation should feel spontaneous rather than scripted.

### Behind-the-back dribble

Use exaggerated shoulder rotation and a long, sweeping arm motion.

His feet should remain active, allowing the move to transition naturally into another drive or direction change.

## 4. Shooting Package

The chimp's jump shot should be closely influenced by Manu Ginóbili's actual left-handed shooting form.

Study reference footage rather than using a generic basketball shooting animation.

Pay attention to:

- Foot placement.
- Knee bend.
- Shooting pocket.
- Left elbow positioning.
- Guide-hand placement.
- Shoulder alignment.
- Release height.
- Wrist follow-through.
- Body drift.
- Landing posture.

His shooting should feel fluid, compact and slightly asymmetrical.

It should not resemble Curry's exceptionally quick release, Durant's towering release or Klay Thompson's more textbook shooting mechanics.

Create a consistent, recognizable shooting identity across:

- Stationary jump shots.
- Catch-and-shoot attempts.
- Pull-up jump shots.
- Slightly off-balance shots.
- Stepback shots.
- Pump fakes.

The character's long arms should influence the shooting motion naturally, without making it look mechanically unnatural.

## 5. Layup and Finishing Package — Highest Priority

Layups should be the chimp's defining offensive animation package.

He should possess a particularly rich, expressive and athletic collection of finishing animations.

His layups should emphasize:

- Long gathers.
- Extended strides.
- Lateral movement.
- Body rotation.
- Long arm extensions.
- Deceptive ball positioning.
- Creative release angles.
- Midair body control.
- Unconventional footwork.

The chimp should frequently appear to be finishing from positions where a conventional player would struggle to release the basketball.

His animations should communicate that he is manipulating his body around defenders rather than jumping over them.

### Signature left-handed extended layup

Use a long driving stride followed by an exaggerated extension of the left arm.

The basketball should travel outward and away from the body before being released softly toward the basket.

The torso may rotate or lean to create additional separation.

### Long-stride layup

Emphasize unusually long gather steps and a reaching finish.

The character should cover considerable ground through his legal gather and two-step sequence, rather than relying on exceptional vertical elevation.

### Scoop layup

Use a low gather followed by a long, sweeping upward release.

Emphasize wrist control, arm extension and unconventional body angles.

### Eurostep layup

This is the primary signature move.

Create a particularly expressive eurostep animation featuring:

- A long first step.
- Convincing shoulder deception.
- An exaggerated lateral weight transfer.
- A sudden second step in the opposite direction.
- Extended ball protection.
- A creative left-handed finish.

The contrast between the two steps should be highly readable.

### Reverse layup

Use a long approach beneath the basket, torso rotation and an extended release from the opposite side.

### Wrong-foot layup

Introduce a finishing animation with unconventional takeoff timing.

The unexpected jumping foot should make the finish harder to anticipate while remaining physically believable.

### Inside-hand layup

Finish with the hand closest to the defender when the driving angle makes it advantageous.

### Off-balance layup

Allow the character to lean, rotate or extend his body at unusual angles while maintaining believable control of the basketball.

### High-glass finish

Use an extended release toward the upper portion of the backboard to finish around taller defenders.

These layup variations should be more developed and expressive than his dunking package.

## 6. Dunking — Significant Limitation

The chimp can barely dunk.

Although young Manu was capable of impressive dunks in real life, this character should have deliberately limited dunking ability for gameplay identity and roster balance.

Dunking should be an occasional opportunity, not a reliable offensive option.

He should only dunk comfortably when:

- He has an unobstructed approach.
- He has sufficient momentum.
- He is close enough to the basket.
- His takeoff is well positioned.
- There is little or no defensive pressure.

His basic dunk should be:

- A modest one-handed dunk.
- Primarily left-handed.
- Near his maximum vertical reach.
- Slightly stretched.
- Quick and functional.
- Relatively understated.

He should appear to only just get the basketball above the rim.

Avoid:

- Powerful contact dunks.
- Windmills.
- Tomahawks.
- Posterizing defenders.
- Excessive rim hanging.
- Unrealistically high jumping.
- Elaborate aerial tricks.

When a dunk is unavailable, he should naturally attempt a layup instead.

His finishing advantage should come from craft, not vertical dominance.

## 7. Body Control and Stylization

Exaggerate the character's movement patterns selectively.

Prioritize:

- Long-reaching gestures.
- Loose shoulders.
- Flexible torso movement.
- Uneven stride rhythm.
- Sudden changes of pace.
- Asymmetrical key poses.
- Awkward but effective body positioning.
- Extended finishing motions.
- Expressive anticipation and follow-through.

The stylization should feel like a fighting game character whose moves have been individually designed around his identity.

Do not make every animation perfectly clean or symmetrical.

Part of his charm should come from movement that looks unconventional but remains coordinated and effective.

## 8. Reference Study

Use basketball footage from Manu Ginóbili's mid-2000s career as visual reference.

Useful reference categories include:

- 2004 Olympic basketball.
- 2005 NBA Finals.
- 2005–2007 Spurs highlights.
- Young Manu driving compilations.
- Eurostep compilations.
- Left-handed finishing compilations.
- Shooting footage.
- Pick-and-roll ball handling.
- Creative passing sequences.

Analyze the movement rather than simply watching highlights for entertainment.

Identify the anticipation, footwork, gather, body positioning, release and recovery phases of each action.

Translate those observations into original character animations adapted to the chimp's skeleton and proportions.

Do not directly copy copyrighted game animation files or external assets.

## 9. Prototype Implementation Priorities

Prioritize the following animations in this order:

1. Natural chimp-like idle.
2. Distinctive long-stride running.
3. Left-handed stationary dribble.
4. Left-handed moving dribble.
5. Driving and acceleration.
6. Directional cuts and hesitation.
7. Manu-inspired left-handed jump shot.
8. Extended left-handed layup.
9. Long-stride layup.
10. Signature eurostep.
11. Scoop layup.
12. Limited one-handed dunk.

Do not implement dozens of generic basketball animations before establishing a strong individual movement identity.

Test all animations from the actual gameplay camera.

The chimp should be immediately distinguishable from future characters by the way he moves, handles the basketball and finishes at the rim.

## Final Direction

The character should feel like young, long-haired Manu Ginóbili translated into an animalistic, stylized fighting-game basketball character.

He should be creative, athletic, unpredictable, deceptive, agile and technically gifted.

His strongest visual identity should come from long, expressive dribbles, unusual footwork, extended layups, creative body control and his distinctive left-handed shooting form.

He should barely be able to dunk, but possess one of the most creative layup packages in the entire game.

I want his basketball style to be recognizable through movement alone.