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
from array import array

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402

CAMERAS = {"player": "PlayerCamera", "side": "SideCamera", "front": "FrontCamera"}
# The middle of the player's picture is enough: the same camera, cut out around the two fighters.
CUT, CUT_DOWN = 2.3, 0.1  # how many times larger; how far below the middle, as a slope
OUTFITS = ("OutfitToday", "OutfitNew")
GAP = 4  # pixels between two pictures
SPACE = (0.07, 0.07, 0.08, 1.0)


def can_open_window():
    return os.name == "nt" or sys.platform == "darwin" or bool(os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY"))


def prepare(given):
    scene = bpy.context.scene
    render = scene.render
    render.resolution_x = render.resolution_y = given.size
    render.resolution_percentage = 100
    render.image_settings.file_format = "PNG"
    render.image_settings.color_mode = "RGB"
    render.use_persistent_data = True
    engine = given.engine or ("workbench" if can_open_window() else "cycles")
    if engine == "workbench":
        render.engine = "BLENDER_WORKBENCH"
        shading = scene.display.shading
        shading.light = "FLAT" if given.black else "STUDIO"
        shading.color_type = "SINGLE" if given.black else "MATERIAL"
        shading.single_color = (0, 0, 0)
        shading.show_cavity = shading.show_shadows = not given.black
        shading.shadow_intensity = 0.3
        scene.display.render_aa = "8"
        scene.view_settings.exposure = 0.7  # its lamps are darker than the sun of the file
    else:
        render.engine = "CYCLES"
        scene.cycles.samples = given.samples
        scene.cycles.use_denoising = False
        scene.cycles.max_bounces = 2
    # The number of the frame goes into the picture.
    render.use_stamp = True
    for entry in dir(render):
        if entry.startswith("use_stamp_") and entry not in ("use_stamp_note", "use_stamp_labels"):
            setattr(render, entry, False)
    render.use_stamp_note, render.use_stamp_labels = True, False
    render.stamp_font_size = max(10, given.size // 18)
    render.stamp_background = (0, 0, 0, 0.6)
    return engine


def cut_out(camera):
    lens = camera.data
    slope = math.tan(lens.angle_y / 2) / CUT
    lens.angle_y = 2 * math.atan(slope)
    lens.shift_y = -CUT_DOWN / (2 * slope)


def wear(name):
    if name not in bpy.data.collections:
        sys.exit("no outfit called %s in this file" % name)
    for outfit in OUTFITS:
        if outfit in bpy.data.collections:
            bpy.data.collections[outfit].hide_render = outfit != name


def blacken():
    """Everything of her black, and nothing else in the picture."""
    for name in ("Floor", "Opponent"):
        bpy.data.collections[name].hide_render = True
    black = bpy.data.materials.new("Black")
    black.diffuse_color = (0, 0, 0, 1)
    black.use_nodes = True
    shader = black.node_tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = (0, 0, 0, 1)
    shader.inputs["Roughness"].default_value = 1
    for thing in bpy.data.objects:
        if thing.type == "MESH":
            for slot in thing.material_slots:
                slot.material = black


class Sheet:
    """One large picture made of small ones. Without numpy, which not every Blender brings along."""

    def __init__(self, columns, rows, size):
        self.size, self.step = size, size + GAP
        self.wide, self.high = self.step * columns - GAP, self.step * rows - GAP
        self.pixels = array("f", SPACE) * (self.wide * self.high)

    def paste(self, path, column, row):
        image = bpy.data.images.load(path, check_existing=False)
        tile = array("f", [0]) * len(image.pixels)
        image.pixels.foreach_get(tile)
        bpy.data.images.remove(image)
        line = self.size * 4
        # Blender counts the lines of a picture from the bottom.
        bottom = self.high - self.size - self.step * row
        for y in range(self.size):
            to = ((bottom + y) * self.wide + self.step * column) * 4
            self.pixels[to : to + line] = tile[y * line : (y + 1) * line]

    def save(self, path):
        image = bpy.data.images.new("Strip", self.wide, self.high, alpha=False)
        image.pixels.foreach_set(self.pixels)
        image.filepath_raw, image.file_format = path, "PNG"
        image.save()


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
