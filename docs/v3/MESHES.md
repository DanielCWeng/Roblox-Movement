# Outfits and animations from Blender

Both live in the repository as scripts and files; nothing is made by hand in Studio. How the scripts are used:
[tools/blender/README.md](../../tools/blender/README.md).

## Animations

Need no upload. `tools/blender/export_poses.py` writes one file per clip into `client/Characters/<Id>/Poses/Clips`. Such a clip replaces the
coded pose of the same name; delete the file and the coded one is back. Length and hit frame are those of the move: `clips.spec` checks it.

## Outfits

Roblox only shows a mesh that somebody has uploaded. Until then, and whenever something is wrong, the character wears the outfit built in code.

1. `tools/blender/export_outfit.py` writes `assets/blender/export/<Id>.fbx` and, with the same run, `client/Characters/<Id>/Meshes.luau`.
2. The FBX goes through Studio's importer once. In the importer, after the import: right-click the model, **Copy asset ID**.
3. The number goes into `shared/Config/Meshes.luau`, behind the name of the character. 0 means: none yet. This is the only place for ids.

What happens with it: `server/World/MeshOutfitsSystem` loads the model and keeps nothing of it but its meshes, `client/Model/MeshOutfit` looks whether
it is complete and the right way round and puts each piece on its limb, `Costume.luau` gives the colours. Size and place come from `Meshes.luau` and not
from the model, so scale and pivot settings of the importer don't matter. If the model doesn't fit, the output says why.

Rules:

- **The account or group that owns the experience must own the model**, or Roblox refuses to load it.
- **One colour per piece**, given by its name; the colour itself is in `Costume.luau`. That way bought colours go on working. Vertex colours only carry a
  soft shade near white: if they get lost on the way, nothing looks wrong.
- **Nothing bends.** A piece belongs to one limb. At the joints pieces overlap, as the parts do.
- **Names stay.** What moves and scenes ask for by name (blades, reels, ends of the scarf) has the same name in both outfits.
- The outline stays that of the outfit in code, and hit boxes have nothing to do with either.
- Fewer than 4,000 triangles for a whole outfit. Crown Taker's has 3,988 in 56 pieces.
- After every change in Blender: export, import, new number. An old model with a new list is refused if a piece is missing. If only a shape has changed,
  it isn't noticed: then the old shape is stretched to the new size.

See it without uploading: `tools/viewer/viewer model Polgar --meshes Polgar`; `--meshes` works with every command that plays the game.
