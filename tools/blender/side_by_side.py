"""
Draws two actions one above the other, frame by frame: from the player's camera and from the side. One PNG, nothing is saved
in the .blend file.

    blender -b assets/blender/crown_taker_rig.blend -P tools/blender/side_by_side.py -- M1_1_Old M1_1
    ... -- M1_1_Old M1_1 --frames 0,4,8,9,10,11,13,18,24 --views player,side,front --size 240 --out out/m1.png
    ... -- M1_1 --black                     only the outline: can the pose be read?
    ... -- M1_1_Old --outfit OutfitNew      with the other clothes
    ... -- M1_1 --engine cycles             without a graphics card (slower, with soft shadows)

Uses Workbench, which any graphics card draws in a fraction of a second. On a machine without a screen it takes Cycles.
"""

import argparse
import math
import os
import sys
import tempfile
import time

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402
from pictures import Sheet, blacken, prepare, wear  # noqa: E402

CAMERAS = {"player": "PlayerCamera", "side": "SideCamera", "front": "FrontCamera"}
# The middle of the player's picture is enough: the same camera, cut out around the two fighters.
CUT, CUT_DOWN = 2.3, 0.1  # how many times larger; how far below the middle, as a slope


def cut_out(camera):
    lens = camera.data
    slope = math.tan(lens.angle_y / 2) / CUT
    lens.angle_y = 2 * math.atan(slope)
    lens.shift_y = -CUT_DOWN / (2 * slope)


def chosen_frames(text, action):
    last, contact = gamerig.frames_of(action), gamerig.contact_of(action)
    if text:
        return [int(f) for f in text.split(",")]
    frames = {round(last * i / 9) for i in range(10)}
    return sorted(frames | {contact} if contact is not None else frames)


def main():
    parser = argparse.ArgumentParser(prog="side_by_side.py")
    parser.add_argument("actions", nargs="+", help="rows, from top to bottom")
    parser.add_argument("--frames", help="0,4,8,10; otherwise ten of them and the contact")
    parser.add_argument("--views", default="player,side")
    parser.add_argument("--size", type=int, default=240)
    parser.add_argument("--samples", type=int, default=8, help="for Cycles")
    parser.add_argument("--engine", choices=("workbench", "cycles"))
    parser.add_argument("--outfit", help="one for all rows, or one for each: OutfitToday,OutfitNew")
    parser.add_argument("--black", action="store_true")
    parser.add_argument("--whole", action="store_true", help="the player's whole picture, not only its middle")
    parser.add_argument("--no-opponent", action="store_true")
    parser.add_argument("--out", default="out/side_by_side.png")
    given = parser.parse_args(gamerig.script_arguments())

    started = time.time()
    scene, body = bpy.context.scene, gamerig.rig()
    engine = prepare(given)
    actions = []
    for name in given.actions:
        if name not in bpy.data.actions:
            sys.exit("no action called %s" % name)
        actions.append(bpy.data.actions[name])
    outfits = (given.outfit or "OutfitToday").split(",")
    outfits += outfits[-1:] * (len(actions) - len(outfits))
    bpy.data.collections["Opponent"].hide_render = given.no_opponent
    if given.black:
        blacken()
    if not given.whole:
        cut_out(bpy.data.objects[CAMERAS["player"]])
    frames = chosen_frames(given.frames, actions[0])
    rows = [(view, i) for view in given.views.split(",") for i in range(len(actions))]
    sheet = Sheet(len(frames), len(rows), given.size)
    with tempfile.TemporaryDirectory() as folder:
        for row, (view, i) in enumerate(rows):
            action = actions[i]
            wear(outfits[i])
            scene.camera = bpy.data.objects[CAMERAS[view]]
            gamerig.assign(body, action)
            contact = gamerig.contact_of(action)
            for column, frame in enumerate(frames):
                scene.frame_set(frame)
                hit = "  HIT" if frame == contact else ""
                scene.render.stamp_note_text = "%s  %d%s" % (action.name, frame, hit)
                path = os.path.join(folder, "tile.png")
                scene.render.filepath = path
                bpy.ops.render.render(write_still=True)
                sheet.paste(path, column, row)
    out = os.path.abspath(given.out)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    sheet.save(out)
    count = len(rows) * len(frames)
    print("wrote %s: %d pictures with %s in %.0f s" % (out, count, engine, time.time() - started))


main()
