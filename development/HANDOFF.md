# Run It Back handoff

Godot 4.7.2 solo practice. Play.cmd launches locally. README documents keyboard and controller inputs. Stage 1 remains one chimp and one half-court. Keep the BBRouge folder. No remote publishing.

The default player uses the editable number20.blend and its skinned GLB. Toggle Use Blender Model off to restore the original character. Review the renders in development/screenshots/character and read CHARACTER_REVIEW.md before refining the model. scripts/chimp_rig.gd applies pose targets. scripts/visuals.gd builds the court and fallback. scripts/practice.gd owns movement, input, possession and collision. scripts/finishing.gd defines paths. design/CHIMP_MOVEMENT.md holds the requested direction. See design/CHARACTER_PIPELINE.md for tooling tradeoffs.

The signature Eurostep follows a recent crossover. A hesitation can trigger the wrong-foot finish. F or Y/Triangle assists finishes. Only a fast centered drive enables a dunk. Directly under the hoop, the protected gather moves clear before release. All scoring still requires downward clearance. Automated coverage includes 138 clean under-rim attempts. Next playtest controller timing, gather readability and hand contacts. No defender, physical pressure model, articulated fingers, face rig or live human evaluation in this pass.
Run tests/gameplay/motion.gd headless for 60 and 120 Hz pose checks. These sample sole geometry, ball distance to shoe centers and palm targets, and dunk clearance. Finger intersections, sliding on sharp turns and physical controller feel still need human review.
