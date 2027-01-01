"""
Draws outfits one above the other, from all sides, in one PNG. Nothing is saved in the .blend file.

    blender -b assets/blender/crown_taker_rig.blend -P tools/blender/outfit_sheet.py -- OutfitToday OutfitNew --out out/outfits.png
    ... -- OutfitToday OutfitNew --turns 180,0 --size 800       only from the front and from behind, large
    ... -- OutfitToday OutfitNew --black                        only the outline: is it the same one?
    ... -- OutfitNew --pose M1_3:13 --near 1.5                  in the middle of a move, closer

It takes Cycles, because the shade in the folds is in the vertex colours and Workbench doesn't show those.
"""

import argparse
import math
import os
import sys
import tempfile

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402
from pictures import Sheet, blacken, prepare, wear  # noqa: E402

MIDDLE = Vector((0, 0.1, 2.75))
AWAY, LENS = 14, 25  # studs, degrees


def camera(turn, up, near, look_at):
    """turn: 0 is behind her, where the player is; 90 her right side, 180 her face."""
    lens = bpy.data.cameras.new("Sheet")
    lens.sensor_fit, lens.angle_y = "VERTICAL", math.radians(LENS / near)
    thing = bpy.data.objects.new("Sheet", lens)
    bpy.context.scene.collection.objects.link(thing)
    way = Matrix.Rotation(math.radians(turn), 3, "Z") @ Matrix.Rotation(math.radians(-up), 3, "X") @ Vector((0, -1, 0))
    at = look_at + way * AWAY
    thing.matrix_world = Matrix.Translation(at) @ (-way).to_track_quat("-Z", "Y").to_matrix().to_4x4()
    return thing


def main():
    parser = argparse.ArgumentParser(prog="outfit_sheet.py")
    parser.add_argument("outfits", nargs="+")
    parser.add_argument("--turns", default="180,145,90,35,0")
    parser.add_argument("--up", type=float, default=12, help="degrees the camera is above her")
    parser.add_argument("--near", type=float, default=1)
    parser.add_argument("--height", type=float, default=MIDDLE.z, help="what is in the middle of the picture, studs over the floor")
    parser.add_argument("--pose", default="Idle_Old:0", help="action:frame, or rest")
    parser.add_argument("--size", type=int, default=420)
    parser.add_argument("--samples", type=int, default=24)
    parser.add_argument("--engine", choices=("workbench", "cycles"), default="cycles")
    parser.add_argument("--black", action="store_true")
    parser.add_argument("--out", default="out/outfits.png")
    given = parser.parse_args(gamerig.script_arguments())

    prepare(given)
    scene = bpy.context.scene
    bpy.data.collections["Opponent"].hide_render = True
    if given.black:
        blacken()
    action, _, frame = given.pose.partition(":")
    if action == "rest":
        gamerig.rig().data.pose_position = "REST"
    else:
        gamerig.assign(gamerig.rig(), bpy.data.actions[action])
        scene.frame_set(int(frame or 0))
    turns = [float(t) for t in given.turns.split(",")]
    look_at = Vector((MIDDLE.x, MIDDLE.y, given.height))
    sheet = Sheet(len(turns), len(given.outfits), given.size)
    with tempfile.TemporaryDirectory() as folder:
        scene.render.filepath = path = os.path.join(folder, "tile.png")
        for column, turn in enumerate(turns):
            scene.camera = camera(turn, given.up, given.near, look_at)
            for row, outfit in enumerate(given.outfits):
                wear(outfit)
                scene.render.stamp_note_text = outfit
                bpy.ops.render.render(write_still=True)
                sheet.paste(path, column, row)
    out = os.path.abspath(given.out)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    sheet.save(out)
    print("wrote", out)


main()
