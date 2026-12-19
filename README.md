# Fredericia: Last Light

A Roblox survival prototype in a compact, stylised Fredericia. Keep the shared fire at Axeltorv burning for five nights. Huge moatwardens patrol outside the moat; they cannot enter the protected town.

## Play in Roblox Studio

1. Download `Fredericia_Last_Light.rbxl` and open it in [Roblox Studio](https://create.roblox.com/) using its Open from File command, or double-click the downloaded file.
2. Select **Test / Play (F5)** to spawn your avatar. **Run (F8)** does not spawn a player.
3. Close the brief help panel. The first day begins after an 18-second warmup.

All game logic and geometry are embedded in the place. No plugin, external model pack, asset IDs, API keys or HTTP access are required. The source ZIP is optional and includes the equivalent XML place file. You do not need to paste any scripts into Studio.

## Controls and rules

| Action | How |
| --- | --- |
| Move and look | Normal Roblox controls, mobile thumbstick or gamepad |
| Collect timber | Approach a golden marker. Hold E, gamepad X, or the on-screen prompt |
| Feed the fire | Use the prompt at Axeltorv. Each wood restores up to 12 fuel |
| Recover health | Stand beside the burning campfire |
| Escape a moatwarden | Retreat across a bridge into the protected town |
| Show instructions | Use the ? button |

- Carry up to **18 wood**. Each player has **3 lives** per expedition. A death loses carried wood; exhausted players become ghosts until the next round.
- Six town caches contain 2 wood each. They do not replenish during a normal round. Five outside caches contain 6 wood each and replenish after 48 seconds.
- Monsters are present outside by day. They become more numerous and faster at night. Their attacks deal 34 damage; running back into town is the intended response.
- Days last 90 seconds; nights last 60 seconds. Later nights burn fuel faster.
- When the fire goes out, there are **12 seconds** to relight it. Survive five complete nights to win.
- Win or lose, another round starts after the results screen.
- The fire and caches are shared. Solo and cooperative play use the same rules. Session leaderboards show wood gathered, nights and wins. No persistent saves or purchases are included.

## The town

The map includes Danish street names, red-roofed townhouses, green bastions, the moat, five playable crossings, Axeltorv, Landsoldaten, the white water tower, two church silhouettes and the eastern shore toward Lillebælt.

This is a hand-authored interpretation for gameplay, **not a 1:1 reconstruction**. Street spacing, buildings, landmark proportions and bridge details are simplified. Monsters, supply yards and the campfire are fictional. No third-party map imagery or imported map database is embedded.

The separately supplied map preview is rendered from the game's geometry using Blender. It is not a screenshot from Roblox; engine lighting, signs, water and effects will differ.

## Editing

| Explorer location | Purpose |
| --- | --- |
| ReplicatedStorage → LastLight → Config | Timings, fuel, capacity, lives and monster strength |
| ReplicatedStorage → LastLight → Rules | Resource rules and protected-boundary geometry |
| ReplicatedStorage → LastLight → MapData | Boundary, gates, caches and minimap data |
| ServerScriptService → SurvivalServer | Rounds, resources, monsters, damage and healing |
| StarterPlayer → StarterPlayerScripts → SurvivalHUD | Interface, help and minimap |
| Workspace → LastLightWorld | Editable town and scenery |

The server validates interaction distance, life state, prompt availability and cooldowns. The client cannot award itself timber or fuel via a remote event.

For a quick Studio test, temporarily change WarmupSeconds to 3, DaySeconds to 15 and NightSeconds to 15. Restore the original values before balancing the game. A player limit of 6 is a reasonable starting point for testing this prototype.

## Verification

Completed outside Roblox Studio:

- Luau compilation and analysis with Roblox globals declared.
- 61 resource, interaction, round, gate and cache checks.
- 15,000 random monster movement steps plus explicit crossing and boundary-grazing tests.
- XML deserialization, binary serialization, and binary readback using Lune's Roblox serializer.
- Inspection of a render made from the same geometry.

**Roblox Studio has not been run in this environment.** Complete `STUDIO_PLAYTEST.md` before publishing, particularly actual engine collisions, avatar spawning, multiplayer and mobile controls.

## Source and rebuild

The ZIP contains both place formats, the `src/` Luau files, tests, and generation tools. The source code is already embedded in both places.

From the folder containing `Fredericia_Last_Light/`:

```sh
python3 -m pip install 'shapely>=2.1'
python3 Fredericia_Last_Light/tools/build_place.py
luau Fredericia_Last_Light/tests/rules_test.luau
lune run Fredericia_Last_Light/tools/validate_place.luau
```

The optional renderer requires Blender 4.x. The builder writes `scene.json` for it. Rebuilding overwrites generated place files and MapData. It does not import changes made directly in Studio; keep your edited Studio version separately.

## Publishing

After testing, use Studio's **File → Publish to Roblox** flow under your own account. Set the title, devices and player limit there. Publishing and making a game publicly available are separate account actions. This project has not been uploaded or published to Roblox for you.

## References

- [Fredericia Ramparts — VisitFredericia](https://www.visitfredericia.com/tourist/plan-your-stay/fredericia-ramparts-gdk631902)
- [The Gates of Fredericia — VisitDenmark](https://www.visitdenmark.com/denmark/plan-your-trip/the-gates-of-fredericia-gdk1093915)
- [Fredericia visitor map — Cruise Baltic](https://www.cruisebaltic.com/destinations/denmark/fredericia)
- [Roblox place files](https://create.roblox.com/docs/projects/place-files)
- [Roblox Studio testing modes](https://create.roblox.com/docs/studio/testing-modes)
- [Roblox proximity prompts](https://create.roblox.com/docs/ui/proximity-prompts)
- [Roblox client/server security](https://create.roblox.com/docs/scripting/security/client-server-boundary)

Geographical references informed the layout. Their photographs, logos and map images are not included.
