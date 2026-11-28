# Context: level skeletons + room camera (branch `uwu`)

## Rules for agents (from AGENTS.md)
Teach first; edit code only when the user asks. The user is writing the room camera scripts **themselves**.

## Files
- `components/levels/room_template/room_level.tscn` (uid `c7rmlvl0tmpl1`): inherits `base/base_level.tscn`.
  Adds empty `background` (z0), `blocks` (z1), `Holds` (z2) TileMapLayers (scale 0.4, tileset
  `resources/tilesets/main_tileset.tres`), a `Rooms` Node2D (unique_id 731204555) and a placeholder
  `RoomCamera` Camera2D (`enabled = false`, no script yet).
- `components/levels/examples/*.tscn`: inherit the template. Each adds `Mother` + `Child` (unique names, needed by
  `base/character_swapper.gd`) and room `Area2D`s under `Rooms` (collision_layer 0, mask 8 = "Torso" layer,
  RectangleShape2D = room bounds, pink debug color). **No tiles painted** — the user paints them.
- Rooms are plain Area2D for now; the user will attach `common/rooms/camera_room.gd` when written.

## Tiles
128px tiles × 0.4 = 51.2px in world. Atlas column 15 (rows 0–2) = hold tiles (custom_data_0 grabbable,
custom_data_4 energy). Atlas rows 6–7 = solid blocks with collision.

## Skeleton layouts (world coords, rooms given by center + size; screen = 1920×1080)
```
shaft            canopy_traverse                 overhang                    hub
[Top    0,-2160] [Start 0,0][Gap 1920,0][End 3840,0]   [Exit 1920,-1080]      [North 0,-1080]
[Middle 0,-1080]   vines hang in Gap at x=1700/2300 [Cave 960,0 — 3840 wide]  [Secret][Hub 0,0][East 1920,0]
[Bottom 0,0]                                                                  Secret: -1440,0, 960 wide
```
Spawns near the bottom of the first room. Painting suggestions: shaft = walls on both sides with holds going up;
canopy = floor with a pit in Gap, cross using the vines; overhang = ceiling holds across the Cave, exit hole up on
the right; hub = branches, Secret reached through a hidden wall gap.

## Planned room camera design (user implements)
- `CameraRoom extends Area2D` (`common/rooms/camera_room.gd`): `get_rect()`, reacts to the active torso entering.
- `RoomCamera extends Camera2D` (`common/rooms/room_camera.gd`): follows the active character's torso; tweens
  `limit_*` to the new room rect (~0.5 s) on room change; optional tree pause during the slide.
- Per-character cameras (`%Camera` in mother/child, `player.gd::_check_camera()`) to be retired; CharacterSwapper
  should update the RoomCamera target on swap.

## Status / TODO
- [x] Template + 4 skeletons (never opened in the editor by the agent — no Godot CLI available; open/resave them in
      the editor once so Godot validates them and fixes uids).
- [x] camera_room.gd written (agent wrote it on request): group "camera_rooms", signal player_entered(room, body), get_rect(), contains_body().
- [ ] room_camera.gd (Lesson 2). [ ] Retire per-character cameras. [ ] Paint tiles.
- [ ] Optionally add the examples to `components/menus/map_selector/`.
- Verified headless (Godot 4.7.2 flatpak `org.godotengine.Godot`): all 4 examples load, rects correct, signal fires.
  Gotchas: **Head and Torso are both on layer 8**, so each crossing emits twice → RoomCamera must filter
  `body == target torso`. Running `room_level.tscn` directly errors (no %Mother/%Child) — it's a template only.
  A Rapier "ConvexPolygon could not be created" error appears when main_tileset.tres loads (source not yet found).
- Note: an untracked old `components/characters/player/player.tscn` exists on `uwu`; it's leftover, ignore it.
