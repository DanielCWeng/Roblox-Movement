"""
What the scripts that draw have in common: the renderer, the clothes she wears, and one large picture made of small ones.
"""

import os
import sys
from array import array

import bpy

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
