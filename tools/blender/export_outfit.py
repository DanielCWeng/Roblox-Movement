"""
Takes the collection OutfitNew into the game, as two files:

    assets/blender/export/<Character>.fbx              for Studio's importer: every piece in its place on a standing body
    src/client/Characters/<Character>/Meshes.luau      what each piece is: its limb, its colour, its size and where it sits

    blender -b assets/blender/crown_taker_rig.blend -P tools/blender/export_outfit.py

The places and sizes are written down here, so nothing depends on what the importer makes of scale and pivots. Export both files together
and import the FBX again: an old model with a new list doesn't fit.
"""

import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402
import garment  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def stands(thing):
    """Where the piece is on a body at rest, in Blender's directions. What the wind moves hangs straight."""
    where = thing.matrix_world.copy()
    return Matrix.Translation(where.translation) @ gamerig.BASIS.to_3x3().to_4x4() if thing["Hangs"] else where


def box(mesh):
    low = Vector([min(v.co[k] for v in mesh.vertices) for k in range(3)])
    high = Vector([max(v.co[k] for v in mesh.vertices) for k in range(3)])
    return (low + high) / 2, high - low


def vector(v):
    return "{ %s }" % ", ".join(("%.3f" % c).rstrip("0").rstrip(".").replace("-0", "0", 1) if abs(c) < 5e-4 else
                                ("%.3f" % c).rstrip("0").rstrip(".") for c in v)


def line(thing):
    middle, size = box(thing.data)
    there = gamerig.BASIS.inverted() @ stands(thing) @ middle
    parts = ['Name = "%s"' % thing.name[4:], 'Limb = "%s"' % thing["Limb"], 'Color = "%s"' % thing["Color"]]
    if thing["Metal"]:
        parts.append("Metal = true")
    if thing["Hangs"]:
        parts.append("Hangs = true")
    parts += ["At = " + vector(middle), "Size = " + vector(size), "Stands = " + vector(there)]
    return "\t{ %s }," % ", ".join(parts)


def write_list(things, character):
    path = os.path.join(ROOT, "src/client/Characters", character, "Meshes.luau")
    lines = [
        "--!strict",
        "-- Written by tools/blender/export_outfit.py, together with assets/blender/export/%s.fbx." % character,
        "-- Studs. At: the middle of the piece, seen from its limb. Stands: where it is in the file, to see whether it was imported turned.",
        "",
        "-- stylua: ignore",
        "return {",
    ] + [line(t) for t in things] + ["}", ""]
    with open(path, "w", newline="\n") as file:
        file.write("\n".join(lines))
    return path


def write_fbx(things, character):
    path = os.path.join(ROOT, "assets/blender/export", character + ".fbx")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    copies = []
    for thing in things:
        mesh = thing.data.copy()
        mesh.transform(stands(thing))
        copy = bpy.data.objects.new(thing.name[4:], mesh)
        bpy.context.scene.collection.objects.link(copy)
        copy.select_set(True)
        copies.append(copy)
    bpy.ops.export_scene.fbx(
        filepath=path, use_selection=True, object_types={"MESH"}, axis_forward="-Z", axis_up="Y", bake_space_transform=True,
        apply_scale_options="FBX_SCALE_UNITS", mesh_smooth_type="FACE", use_mesh_modifiers=False, bake_anim=False,
        add_leaf_bones=False, path_mode="STRIP",
    )
    for copy in copies:
        bpy.data.objects.remove(copy)
    return path


def main():
    body = gamerig.rig()
    body.data.pose_position = "REST"
    bpy.context.view_layer.update()
    character = body["Character"]
    things = sorted(bpy.data.collections[garment.COLLECTION].objects, key=lambda t: t.name)
    print("wrote", write_list(things, character))
    print("wrote", write_fbx(things, character))
    print("%d pieces, %d triangles" % (len(things), sum(garment.triangles(t.data) for t in things)))


main()
