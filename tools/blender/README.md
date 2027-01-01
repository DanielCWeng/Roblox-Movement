# From Blender into the game

Animations made in Blender need no upload: a script turns an action into the pose format the game already plays. All commands
run from the root of the repository, without opening a window. On Windows `blender` is
`"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe"`.

| File | What it does |
|---|---|
| `assets/blender/crown_taker_rig.blend` | Her body with the game's joints, today's outfit and the new one, every animation of today and the new ones |
| `export_poses.py` | An action becomes `src/client/Characters/Polgar/Poses/Clips/<Name>.luau` |
| `side_by_side.py` | Old and new as one strip, from the player's camera and from the side |
| `crown_taker_outfit.py` | Her clothes as meshes, written as rings of points: run it and the collection `OutfitNew` is in the .blend file |
| `garment.py` | What that is written with: rings, slabs, locks of hair; shade in the folds |
| `export_outfit.py` | The clothes become an FBX for Studio, a list for the game and a file for the viewer |
| `outfit_sheet.py` | Outfits from all sides, one above the other |
| `crown_taker_moves.py` | Her new animations, written as poses and eases: run it and the actions are in the .blend file |
| `posing.py` | What that is written with: feet stay where they are put, each part of the body has its own timing |
| `measure.py` | Old and new in numbers: where the blades are at the hit, feet through the floor, feet that slide, joins in the string |
| `gamerig.py`, `pictures.py` | What the others share; also handy for your own scripts |
| `dump_character.luau`, `build_rig.py`, `round_trip.py` | Make and check the .blend file. Only needed for another character |

## A clip, step by step

1. **Start from today's pose.** Actions ending in `_Old` are the game's, with a key on every frame. Leave them alone: they are
   what everything is compared with. This makes an action to work on, with keys at a few frames only:

   ```python
   import sys; sys.path.insert(0, "tools/blender")
   import bpy, gamerig
   body = gamerig.rig()
   gamerig.start_from(body, bpy.data.actions["M1_1_Old"], "M1_1", [0, 6, 10, 13, 24])
   bpy.ops.wm.save_mainfile()
   ```
   (`blender -b assets/blender/crown_taker_rig.blend -P that_script.py`)
   Or write it as `crown_taker_moves.py` does, which is the quicker way for somebody who can't drag bones in a window.
2. **Animate.** 60 frames a second, frame 0 is the press of the button. Move `gamerig.CONTROLS` and nothing else, and key them
   with `gamerig.key(body, name, frame)`.
   - `Root`, `Waist`, `Neck`: turns around x (leaning forward is negative), y (left is positive), z (tilt); `Root` also moves. These
     are the same numbers as in the pose files. The head keeps its direction whatever the chest does.
   - `LeftShoulder`, `LeftElbow`, `LeftWrist` and the right ones turn. Elbows only bend, around x.
   - `LeftFootGoal`: where the foot is and how it lies. `LeftKneeGoal`: where the knee points. Feet on goals stay on the floor by
     themselves; don't turn hips and knees by hand.
3. **Look.**
   `blender -b assets/blender/crown_taker_rig.blend -P tools/blender/side_by_side.py -- M1_1_Old M1_1 --out out/m1_1.png`
   More: `--frames 0,4,8,9,10,11,13`, `--views player,side,front`, `--black` for the outline, `--size 320`. It never saves the .blend.
   Then the numbers: `blender -b assets/blender/crown_taker_rig.blend -P tools/blender/measure.py -- M1_1`
4. **Into the game.** `blender -b assets/blender/crown_taker_rig.blend -P tools/blender/export_poses.py -- M1_1`
   Whatever lies in `Clips` under the name of a pose is played instead of the coded one. Delete the file and the coded one is back.

## An outfit, step by step

1. **Sew.** `blender -b assets/blender/crown_taker_rig.blend -P tools/blender/crown_taker_outfit.py`
   Each piece has a name, one limb and one colour. Its points are in studs from the middle of the limb, in the game's directions. Another
   character gets a file like this one; `garment.py` stays as it is. Somebody who models by hand puts meshes into `OutfitNew` with the same
   properties (`Limb`, `Color`, `Metal`, `Hangs`), the limb as the origin and vertex colours called `Shade`.
2. **Look.** `blender -b assets/blender/crown_taker_rig.blend -P tools/blender/outfit_sheet.py -- OutfitToday OutfitNew --out out/outfits.png`
   Then closer (`--near 2 --height 4`), in the middle of moves (`--pose M1_3:13`) and only the outline (`--black`). What to look for: limbs that
   come through the cloth at corners, holes where a piece shows its inner side, two surfaces in one place.
3. **Into the game.** `blender -b assets/blender/crown_taker_rig.blend -P tools/blender/export_outfit.py`, then
   `tools/viewer/viewer model Polgar --meshes Polgar` and a few moves with `--meshes Polgar`. The upload: `docs/v3/MESHES.md`.

## Another character

Two commands, half a minute, here for Magnus:

```
tools/viewer/viewer run tools/blender/dump_character.luau --character Magnus --out out/magnus.json
blender -b -P tools/blender/build_rig.py -- out/magnus.json assets/blender/magnus_rig.blend
```

(The second one in Blender 3.0. The file it makes opens in newer ones.) It holds the body, today's outfit, every animation as `<Name>_Old`, the cameras
and somebody to hit. From then on everything above works with that file instead of hers. Three things are made once:

1. `Poses/Clips/init.luau`: copy Crown Taker's. In the character's `Poses/init.luau` the line `require("@self/Clips")` goes last.
2. `<name>_moves.py` like `crown_taker_moves.py`, `<name>_outfit.py` like `crown_taker_outfit.py`.
3. For an outfit: the character's `Costume.luau` asks `MeshOutfit` first and sews in code otherwise, as in `Characters/Polgar`, and the name gets a
   line with 0 in `shared/Config/Meshes.luau`.

Names with a colon (`M1_1:Elder`) keep it in Blender and in the game; only the file is called `M1_1_Elder.luau`.

## Rules

- The names of the actions are those of the game: `M1_1` to `M1_4`, `Sprint`, `NoQuietMoves` and so on.
- **Length** is the property `Frames` of the action, **the hit** is its marker `Contact`, **faces** are markers such as `Face Fierce`
  (Calm, Fierce, Shout, Hurt, Shock, Smug, Grin, Laugh, Shut), `Looped` and `Stride` are properties. `start_from` copies all of them.
  Length and contact stay as they are.
- The body stays on its spot: the game moves it forward. Each punch starts in the pose in which the one before it ends.
- Don't rename, move, scale or reparent bones. Ahead is +y, the floor is at 0, one unit is one stud.
- Clothes hang on bones by object parenting: collections `OutfitToday` and `OutfitNew`; `--outfit OutfitNew` shows the new ones in a strip.
- Hair and scarf blow about in the game. Here they hang still. Pieces that hang are as long as in `Cloth`, because it joins them up.

## What was tested

- **Blender 3.0.1 and Blender 5.3.1, both on Linux**, in the background: the .blend opens, animations go out and come back the same,
  also with the feet on goals (`round_trip.py`: all 762 of all twelve characters in 3.0.1, six of hers in 5.3.1), `export_poses.py` writes the same file in
  both, byte for byte, and `side_by_side.py` draws with Workbench and with Cycles in both.
- `crown_taker_moves.py` and `measure.py` run in both; the clips they lead to differ by 0.01 degrees here and there.
- `tests/specs/clips.spec.luau` holds every clip against the game: in order, full length, the punch's hit on the punch's frame.
- `crown_taker_outfit.py` and `export_outfit.py` give the same pieces, the same list and the same triangles in both.
- One of the exported clips was sampled by the game's own code: less than 1 degree apart, which is what `export_poses.py` allows
  itself between two keys.
- **Not tested: Windows, and a real graphics card.** `build_rig.py` only runs in 3.0.
