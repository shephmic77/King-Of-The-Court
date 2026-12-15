## 3. Basketball Gameplay

### 3.1 Match format

The current preferred gameplay direction is half-court 3v3 basketball.

I originally considered full-court basketball similar to Hoop Land, but half-court 3v3 appears better suited to the roguelike format.

Advantages include:

- Shorter, more concentrated encounters.
- Greater importance of individual characters.
- More meaningful team composition.
- Stronger duo and trio synergies.
- Simpler court positioning.
- Reduced AI complexity.
- Fewer simultaneous character models and animations.
- More readable gameplay.
- Greater emphasis on individual abilities and mechanics.

Three-player teams should encourage experimentation rather than require traditional basketball lineups.

For example, a player could construct:

- Three shooters.
- Three defensive specialists.
- Three interior players.
- Three playmakers.
- A traditional balanced lineup.
- An unconventional lineup built around specific synergies.

Traditional basketball positions may still be useful for categorizing characters, but they should not necessarily restrict team construction.

### 3.2 Gameplay perspective

I am interested in gameplay similar to 3on3 FreeStyle, potentially using stylized 3D characters and an angled camera overlooking a half-court.

This is not yet a final decision.

Potential approaches include:

- Fully stylized 3D.
- Simplified low-poly 3D.
- Orthographic 3D.
- A fixed isometric-style perspective.
- A 2.5D presentation.

Prioritize gameplay readability, responsiveness, development feasibility, and character expression.

Do not commit to an expensive or complicated graphical approach before testing it.

### 3.3 Fundamental basketball mechanics

Eventually, the basketball system may include:

- Walking.
- Running.
- Sprinting.
- Acceleration and deceleration.
- Directional changes.
- Dribbling.
- Crossovers.
- Behind-the-back moves.
- Spin moves.
- Hesitations.
- Jump shots.
- Pull-up shots.
- Catch-and-shoot opportunities.
- Layups.
- Floaters.
- Dunks.
- Post scoring.
- Passing.
- Alley-oops.
- Screening.
- Rebounding.
- Blocking.
- Stealing.
- Shot contests.
- Defensive positioning.
- Boxing out.
- Off-ball movement.
- Stamina.
- Physical contact.
- Player switching.

These are long-term gameplay possibilities, not requirements for the initial prototype.

### 3.4 Game feel

Game feel is one of the highest priorities.

Movement should feel responsive without feeling weightless. Characters should possess momentum and physical identity without controls becoming sluggish.

Shooting should feel satisfying and understandable.

Dribbling should feel connected to character movement rather than resembling a disconnected visual effect.

The ball should feel tangible.

Animations, sound, camera feedback, timing, and player input should work together.

Avoid excessive animation locking that prevents players from responding naturally to situations.

The game should reward basketball fundamentals while allowing characters to express their unique skills.

---


## Practice experiment

See README for bindings. A controlled dribble gives way to a gathered ball, then a ballistic shot. Four collision steps per physics tick handle a spherical ball against the floor, boundaries, board and circular rim. Only a descending center crossing inside the rim clearance can score. A floor bounce ends eligibility. Collect low descending balls automatically by approaching. Timing changes lateral aim. Close shots use a shorter, more forgiving arc. All parameters are experiments.
