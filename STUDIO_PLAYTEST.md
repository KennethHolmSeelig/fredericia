# Studio playtest checklist

These are engine checks to run in Roblox Studio, not checks already passed by the headless tests.

- [ ] Open the binary place without import errors. Confirm that the town and scripts are present.
- [ ] Press F5. Spawn at Axeltorv with 0 wood and 3 lives. Check Output for errors.
- [ ] After warmup, gather a town cache: inventory increases by 2 and its prompt disappears.
- [ ] Feed one log: wood drops by 1, fuel rises by up to 12, never exceeding 100.
- [ ] Cross all five routes in both directions. Check ramps, bridge entrances, gate openings and railings.
- [ ] Confirm that buildings and signs do not block timber prompts or trap avatars.
- [ ] Gather an outer cache (+6). Retreat and confirm that the pursuing monster stops outside town.
- [ ] Check the protected border at multiple bastion corners and gates.
- [ ] Take damage, escape, and recover beside the lit campfire.
- [ ] Die once: lose carried wood and one life, then respawn. Lose all lives: become a ghost and lose interaction permission.
- [ ] Relight the fire during its grace period. Then allow it to stay out long enough to trigger defeat.
- [ ] With shortened timings, finish five nights and verify victory, score update and round reset.
- [ ] Run Server & Clients with two players. Check shared fuel and caches, concurrent harvests, joining, leaving, deaths and restart.
- [ ] Use phone and tablet emulation. Check help dismissal, readability, prompts and Roblox movement controls.
- [ ] Check gamepad prompts and UI navigation if enabling gamepad support.
- [ ] Restore normal timings and play one complete solo round before tuning difficulty.

Persistent storage and purchases are absent; Studio API access can remain disabled.
