"""
Crown Taker's clothes as meshes: jacket, collar, scarf, hair, boots, gloves, belt with two reels, and her blades. Writes them into the
.blend file, collection OutfitNew; export_outfit.py takes them from there.

    blender -b assets/blender/crown_taker_rig.blend -P tools/blender/crown_taker_outfit.py

The outline is that of the outfit in Characters/Polgar/Costume.luau. A piece keeps the name it has there, because moves and scenes ask for it.
"""

import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import garment  # noqa: E402
from garment import Piece, across, ahead, circle, level, rounded, turned  # noqa: E402

# For the pictures here. In the game Costume.luau has the last word, and the scarf and the brass can be bought in other colours.
PALETTE = {
    "Leather": (110, 74, 48), "Dark": (85, 65, 57), "Shirt": (246, 242, 232), "Boots": (74, 45, 33), "BootCuff": (98, 71, 58),
    "Sole": (58, 46, 51), "Hair": (142, 56, 32), "HairLight": (152, 74, 50), "Scarf": (200, 48, 66), "ScarfDark": (177, 48, 67),
    "Brass": (226, 168, 104), "Steel": (214, 218, 226), "Ink": (44, 24, 30),
}
SCARF_PLATES = {"ScarfLeft": 6, "ScarfRight": 5}
PLATE_LONG = 0.52  # as in Cloth: each one begins a little before the one above it ends
HAIR_PLATES = ((0.72, 0.24), (1.0, 0.28), (0.84, 0.22), (0.66, 0.17), (0.34, 0.08))  # width and thickness, above and below each plate
HAIR_LONG = 0.5


# --------------------------------------------------------------------------------------------------------------------- trunk


def open_ring(y, wide, front, back, gap, corner=0.16):
    """Round the chest from one edge of the opening to the other, with the edge folded in."""
    right = [(gap + 0.02, front + 0.13), (gap, front), (wide - corner, front)]
    for cz, turns in ((front + corner, (45, 90)), (back - corner, (90, 135, 180))):
        for a in turns:
            a = math.radians(a)
            right.append((wide - corner + corner * math.sin(a), cz - corner * math.cos(a)))
    points = right + [(0, back)] + [(-x, z) for x, z in reversed(right)]
    return level(points, y)


HEM_LINE = (1.03, -0.565, 0.565, 0.40, 0.12)


def jacket():
    return Piece("Jacket", "UpperTorso", "Leather").loft([
        open_ring(-0.46, *HEM_LINE),
        open_ring(-0.28, 1.05, -0.605, 0.600, 0.39),
        open_ring(0.10, 1.045, -0.610, 0.600, 0.37),
        open_ring(0.50, 1.055, -0.600, 0.585, 0.35),
        open_ring(0.72, 1.035, -0.555, 0.560, 0.33),
        open_ring(0.83, 0.94, -0.470, 0.485, 0.31, 0.2),
        open_ring(0.89, 0.66, -0.330, 0.380, 0.28, 0.2),
    ], closed=False)


def along(line, count, out):
    """Points at equal distances on a line of (x, z), moved outwards by out(i)."""
    line = [Vector(p) for p in line]
    lengths = [(b - a).length for a, b in zip(line, line[1:])]
    points = []
    for i in range(count):
        left = sum(lengths) * i / (count - 1)
        k = 0
        while k < len(lengths) - 1 and left > lengths[k]:
            left -= lengths[k]
            k += 1
        step = (line[k + 1] - line[k]) / lengths[k]
        points.append(tuple(line[k] + step * left + Vector((-step.y, step.x)) * -out(i)))
    return points


def hem():
    """Knitted: every second rib stands out."""
    line = [(x, z) for x, _, z in open_ring(0, *HEM_LINE)[1:-1]]
    rows = []
    for y, out in ((-0.58, -0.03), (-0.56, 0.03), (-0.42, 0.045), (-0.40, 0.0)):
        rows.append(level(along(line, 27, lambda i: out + (0.012 if i % 2 else -0.012)), y))
    return Piece("Hem", "UpperTorso", "Dark").loft(rows, closed=False)


def collar():
    inner = [(0.33, 0.78, -0.50), (0.52, 0.85, -0.36), (0.64, 0.90, -0.10), (0.64, 0.92, 0.16), (0.48, 0.94, 0.38), (0.22, 0.95, 0.44)]
    outer = [(0.56, 0.50, -0.70), (0.84, 0.70, -0.58), (0.97, 0.82, -0.26), (0.98, 0.84, 0.20), (0.80, 0.85, 0.50), (0.40, 0.84, 0.60)]

    def both(half, middle):
        return half + [middle] + [(-x, y, z) for x, y, z in reversed(half)]

    def lower(ring, by):
        return [(x * 0.97, y - by, z * 0.97) for x, y, z in ring]

    top, rim = both(inner, (0, 0.95, 0.46)), both(outer, (0, 0.84, 0.62))
    bulge = [tuple((a + b) / 2 + (0.05 if k == 1 else 0) for k, (a, b) in enumerate(zip(p, q))) for p, q in zip(top, rim)]
    made = Piece("Collar", "UpperTorso", "Dark").loft([top, bulge, rim, lower(rim, 0.08)], closed=False)
    lapel = [(0.33, 0.60), (0.55, 0.52), (0.50, 0.42), (0.70, 0.40), (0.64, 0.16), (0.42, -0.26), (0.36, -0.26)]
    for side in (1, -1):
        outline = [(x * side, y) for x, y in lapel]
        made.slab(outline, lambda x, y: -0.60, lambda x, y: -0.665 + 0.06 * max(0, 0.1 - y), 0.03)
    return made


def shirt():
    """The strip with the buttons, and the shirt that hangs a little over the belt."""
    front = Piece("Shirt", "UpperTorso", "Shirt")
    front.slab([(-0.1, 0.5), (0.1, 0.5), (0.1, -0.74), (-0.1, -0.74)], lambda x, y: -0.49, lambda x, y: -0.545, 0.03)
    buttons = Piece("Buttons", "UpperTorso", "Brass")
    for y in (0.02, -0.24, -0.50):
        buttons.slab([(0.045 * x, y + 0.045 * z) for x, z in circle(1, 6)], lambda x, y: -0.53, lambda x, y: -0.572, 0.015)
    tail = Piece("ShirtTail", "LowerTorso", "Shirt").loft([
        level(rounded(1.72, 0.96, 0.2, 3), 0.02),
        level(rounded(1.86, 1.08, 0.24, 3), 0.07),
        level(rounded(1.88, 1.08, 0.24, 3), 0.20),
        level(rounded(1.76, 0.98, 0.2, 3), 0.28),
    ], start=False, end=False)
    return [front, buttons, tail]


def belt():
    strap = Piece("Belt", "LowerTorso", "Dark").loft([
        level(rounded(wide, deep, 0.18, 3), y)
        for wide, deep, y in ((1.76, 0.96, -0.13), (1.86, 1.06, -0.115), (1.86, 1.06, 0.03), (1.76, 0.96, 0.045))
    ], start=False, end=False)
    buckle = Piece("Buckle", "LowerTorso", "Brass", metal=True)
    frame = [buckle.ring([(x * w, -0.04 + y * h, z) for x, y in ((1, 1), (1, -1), (-1, -1), (-1, 1))])
             for w, h, z in ((0.165, 0.13, -0.5), (0.15, 0.115, -0.585), (0.085, 0.05, -0.585), (0.085, 0.05, -0.535))]
    for a, b in zip(frame, frame[1:]):
        for i in range(4):
            buckle.faces.append((a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i]))
    buckle.slab([(0.1, -0.02), (0.1, -0.06), (-0.02, -0.06), (-0.02, -0.02)], lambda x, y: -0.53, lambda x, y: -0.6, 0.005)
    return [strap, buckle]


def reels():
    """A rook of ivory on its side, and round its waist the red thread."""
    made = []
    y, z = -0.16, 0.08

    def at(radius, x, every=None):
        return [(px, py + y, pz + z) for px, py, pz in across(circle(radius, 10, every), x)]

    rook = Piece("SpoolRight", "LowerTorso", "Shirt")
    rook.loft([at(0.25, 0.93), at(0.275, 0.95), at(0.25, 1.0), at(0.17, 1.02)], start=False, end=False)
    # The outer side has the battlements.
    rook.loft([at(0.17, 1.13), at(0.25, 1.15), at(0.275, 1.19), at(0.265, 1.26, (1, 0.82)), at(0.17, 1.24)], start=False)
    thread = Piece("ReelRight", "LowerTorso", "Scarf")
    thread.loft([at(0.19, 1.0), at(0.225, 1.045), at(0.205, 1.075), at(0.225, 1.105), at(0.19, 1.15)], start=False, end=False)
    for piece in (rook, thread):
        made += [piece, piece.mirrored(piece.name.replace("Right", "Left"), piece.limb)]
    return made


# --------------------------------------------------------------------------------------------------------------------- scarf


def scarf():
    """Twice round: two rolls with a crease between them that wanders up and down. Behind they run under the jacket to the knot."""
    rings = []
    count = 18
    for i in range(count):
        a = 2 * math.pi * i / count
        s, c = math.sin(a), math.cos(a)
        crease, full = 0.045 * math.sin(a * 2 + 0.6), 1 + 0.16 * math.sin(a * 3 + 1)
        section = [(-0.09, -0.15), (0.03, -0.17), (0.12, -0.09), (0.055, 0.02 + crease), (0.085, 0.08 + crease), (0.03, 0.17), (-0.09, 0.15)]
        rings.append([(s * (0.74 + o * full), 0.58 + v, -0.03 - c * ((0.70 if c > -0.1 else 0.52) + o * full)) for o, v in section])
    rings = turned(rings, 5, "X", (0, 0.58, 0))
    around = Piece("ScarfRing", "UpperTorso", "Scarf").loft(rings + rings[:1], start=False, end=False)

    fold = Piece("ScarfFold", "UpperTorso", "Scarf")
    rows = []
    for y, left, right, z in ((0.52, -0.52, 0.22, -0.74), (0.30, -0.44, 0.15, -0.79), (0.10, -0.31, 0.02, -0.76)):
        steps = [left + (right - left) * k / 4 for k in range(5)]
        front = [(x, y, z - (0.045 if k % 2 else 0)) for k, x in enumerate(steps)]
        rows.append(front + [(right - 0.04, y, z + 0.1), (left + 0.04, y, z + 0.1)])
    fold.loft(rows, end=(-0.14, -0.07, -0.70))

    knot = Piece("ScarfKnot", "UpperTorso", "ScarfDark")
    rings = [level(rounded(w, d, 0.05, 2, -0.06, 0.79), y) for w, d, y in (
        (0.34, 0.14, 0.46), (0.42, 0.26, 0.51), (0.38, 0.28, 0.70), (0.30, 0.16, 0.77))]
    knot.loft(turned(rings, 14, "Z", (-0.06, 0.62, 0.79)))
    return [around, fold, knot]


def plate_ring(wide, y, pleats, tilt=0.0):
    half = wide / 2
    front = [(-half, 0), (-half * 0.5, -0.045), (0, 0.005), (half * 0.5, -0.045), (half, 0)]
    back = [(half * 0.5, 0.045), (0, 0.055), (-half * 0.5, 0.045)]
    return [(x, y + tilt * x, z * pleats) for x, z in front + back]


def scarf_plates():
    """What hangs from the knot. Cloth moves the plates, so each is a piece of its own, as wide above as the last one is below."""
    made = []
    for name, count in SCARF_PLATES.items():
        for i in range(1, count + 1):
            last = i == count
            wide, half = 0.5 + i * 0.03, PLATE_LONG / 2
            piece = Piece("%s%d" % (name, i), "UpperTorso", "ScarfDark" if last else "Scarf", hangs=True)
            rings = [plate_ring(wide - 0.03, half, 1), plate_ring(wide, -half, 1)]
            if last:  # cut at a slant
                rings = [plate_ring(wide - 0.03, half, 1), plate_ring(wide, -half * 0.72, 1.1, 0.28 * half / wide * 2)]
            made.append(piece.loft(rings))
    return made


# --------------------------------------------------------------------------------------------------------------- arms and legs


def arms():
    sleeve = Piece("SleeveRight", "RightUpperArm", "Leather").loft([
        level(rounded(0.50, 0.50, 0.2, 2), 0.63),
        level(rounded(0.78, 0.80, 0.24, 2), 0.55),
        level(rounded(0.87, 0.88, 0.22, 2), 0.36),
        level(rounded(0.82, 0.83, 0.20, 2), -0.14),
        level(rounded(0.88, 0.89, 0.22, 2), -0.27),
        level(rounded(0.84, 0.85, 0.22, 2), -0.42),
        level(rounded(0.60, 0.60, 0.2, 2), -0.52),
    ], end=False)
    cuff = Piece("CuffRight", "RightLowerArm", "Dark").loft([
        level(rounded(0.74, 0.74, 0.11, 2), -0.10),
        level(rounded(0.86, 0.86, 0.11, 2), -0.13),
        level(rounded(0.89, 0.89, 0.11, 2), -0.32),
        level(rounded(0.78, 0.78, 0.11, 2), -0.35),
    ], start=False)
    linen = Piece("LinenRight", "RightLowerArm", "Shirt").loft([
        level(rounded(0.77, 0.77, 0.11, 2), -0.33),
        level(rounded(0.80, 0.80, 0.11, 2), -0.45),
        level(rounded(0.66, 0.66, 0.11, 2), -0.475),
    ], start=False)
    # A fist around something that points ahead: four fingers one behind the other.
    rows = [(0.44, 0.24, -0.36), (0.68, 0.36, -0.31), (0.72, 0.38, -0.22), (0.66, 0.34, -0.145), (0.73, 0.39, -0.06),
            (0.67, 0.345, 0.015), (0.73, 0.39, 0.10), (0.67, 0.345, 0.175), (0.48, 0.24, 0.31)]
    glove = Piece("GloveRight", "RightHand", "Dark").loft([ahead(rounded(w, h, 0.13, 2), z, -0.045) for w, h, z in rows])
    return [sleeve, cuff, linen, glove]


def legs():
    shaft = Piece("BootRight", "RightLowerLeg", "Boots").loft([
        level(rounded(0.86, 0.86, 0.2, 2), 0.28),
        level(rounded(0.84, 0.85, 0.2, 2), 0.02),
        level(rounded(0.77, 0.79, 0.2, 2), -0.34),
        level(rounded(0.82, 0.86, 0.2, 2), -0.50),
        level(rounded(0.76, 0.80, 0.2, 2), -0.60),
    ], start=False)
    cuff = Piece("BootCuffRight", "RightLowerLeg", "BootCuff").loft([
        level(rounded(0.76, 0.76, 0.11, 2), 0.44),
        level(rounded(0.88, 0.88, 0.11, 2), 0.465),
        level(rounded(0.92, 0.92, 0.11, 2), 0.42),
        level(rounded(0.95, 0.95, 0.11, 2), 0.24),
        level(rounded(0.86, 0.86, 0.11, 2), 0.20),
    ], start=False, end=False)
    shoe = Piece("ShoeRight", "RightFoot", "Boots")
    rows = [(0.50, 0.14, 0.46), (0.70, 0.30, 0.40), (0.78, 0.34, 0.10), (0.78, 0.30, -0.24), (0.76, 0.24, -0.50), (0.60, 0.17, -0.68), (0.34, 0.08, -0.745)]
    shoe.loft([ahead(rounded(w, h, min(0.12, h / 2 - 0.01), 2), z, -0.11 + h / 2) for w, h, z in rows])
    sole = Piece("SoleRight", "RightFoot", "Sole")
    outline = [(0.22, 0.47), (0.38, 0.40), (0.37, 0.12), (0.41, -0.26), (0.38, -0.54), (0.22, -0.75)]
    outline = outline + [(-x, z) for x, z in reversed(outline)]
    sole.loft([level(outline, -0.10), level(outline, -0.17)])
    return [shaft, cuff, shoe, sole]


def blade():
    """Long and thin, and its end is a bishop's hat: a little wider, pointed, with the slit."""
    steel = Piece("BladeRight", "RightHand", "Steel", metal=True)
    rows = [(0.07, 0.022, -0.22), (0.11, 0.034, -0.36), (0.10, 0.032, -1.90), (0.085, 0.030, -1.98), (0.135, 0.036, -2.20), (0.115, 0.034, -2.38)]
    steel.loft([[(0, h - 0.06, z), (w, -0.06, z), (0, -h - 0.06, z), (-w, -0.06, z)] for h, w, z in rows], end=(0, -0.06, -2.64))
    guard = Piece("BladeRightGuard", "RightHand", "Brass", metal=True)
    guard.loft([ahead(circle(r, 8), z, -0.06) for r, z in ((0.10, -0.33), (0.19, -0.36), (0.19, -0.41), (0.09, -0.47))], start=False)
    grip = Piece("BladeRightGrip", "RightHand", "Dark")
    grip.loft([ahead(circle(r, 6), z, -0.06) for r, z in ((0.075, 0.30), (0.075, 0.43), (0.11, 0.48), (0.07, 0.55))], start=False)
    slit = Piece("BladeRightSlit", "RightHand", "Ink")
    box = [[(x, y, z) for x, y in ((0.041, 0.026), (0.041, -0.026), (-0.041, -0.026), (-0.041, 0.026))] for z in (-0.13, 0.13)]
    slit.loft([[(x, y + 0.01, z - 2.21) for x, y, z in ring] for ring in turned(box, 38, "X")])
    return [steel, guard, grip, slit]


# ---------------------------------------------------------------------------------------------------------------------- hair


def hair_edge(angle):
    """How far down the hair goes: a fringe over the face, from the temples on down to the neck."""
    share = min(1, max(0, (angle - 48) / 14))
    return 0.36 * (1 - share) - 0.60 * share


def hair_out(y):
    """How far out it is at a height: to the side, ahead, behind."""
    if y > 0.4:
        t = max(0, 1 - ((y - 0.4) / 0.46) ** 3) ** (1 / 3)  # fuller than a ball: the head under it is a cylinder
        return 0.675 * t, 0.69 * t, 0.82 * t
    t = (0.4 - y) / 1.0
    return 0.675 - 0.01 * t, 0.69, 0.82 - 0.07 * t


def on_hair(angle, y, out=0.0):
    """A place on the cap. angle: 0 is ahead, 90 her right."""
    side, front, back = hair_out(y)
    s, c = math.sin(math.radians(angle)), math.cos(math.radians(angle))
    return (side + out) * s, y, -((front if c > 0 else back) + out) * c


def hair():
    """A cap of strands from the parting down, and over it the locks that one sees one by one."""
    count = 24
    rows = []
    for t in (0.0, 0.22, 0.56, 1.0, 1.0):
        rows.append([])
        for i in range(count):
            a = 360 * i / count
            turn = min(a, 360 - a)
            edge = hair_edge(turn) - (0.07 if i % 2 and turn > 60 else 0)
            y = 0.83 + (edge - 0.83) * t ** 1.4
            out = (0.03 if i % 2 else -0.035) * min(1, t * 2)
            if len(rows) == 5:  # turned in at the edge
                out, y = out - 0.1, y + 0.02
            # The strands run a little round the head on their way down; over the face they don't.
            rows[-1].append(on_hair(a + (12 * (1 - t) if turn > 60 else 0), y, out))
    cap = Piece("HairCap", "Head", "Hair").loft(rows, start=(0.0, 0.875, 0.05), end=False)
    light = Piece("HairLight", "Head", "HairLight")

    def lock(piece, way, widths, thick):
        piece.lock([on_hair(*step) for step in way], widths, thick, (0, 0.1, 0.05))

    # The fringe: a large lock to one side of the parting and a small one to the other.
    lock(cap, ((-22, 0.80, 0), (10, 0.66, 0.01), (36, 0.48, 0.01), (58, 0.26, 0.0), (74, 0.0, -0.03)), (0.28, 0.40, 0.36, 0.22), 0.09)
    lock(light, ((-20, 0.81, 0), (-36, 0.64, 0.01), (-54, 0.42, 0.0), (-74, 0.12, -0.03)), (0.26, 0.36, 0.26), 0.09)
    # Behind they lie side by side like tiles, every second one lighter, and end at different heights.
    for piece, angle, lean, low, wide in (
        (cap, 112, 8, -0.66, 0.40), (light, 142, 6, -0.60, 0.42), (cap, 172, 4, -0.80, 0.44),
        (light, 202, -4, -0.70, 0.44), (cap, 232, -8, -0.74, 0.42), (light, 256, -8, -0.56, 0.36),
    ):
        way = ((angle + lean, 0.79, -0.02), (angle + lean * 0.5, 0.58, 0.0), (angle, 0.14, 0.01), (angle - lean, low, 0.01))
        lock(piece, way, (wide * 0.6, wide, wide * 0.95), 0.12)
    for side in (1, -1):  # before the ears, thinner further down and turned in
        light.lock([(0.58 * side, 0.34, -0.36), (0.63 * side, 0.02, -0.38), (0.63 * side, -0.36, -0.40), (0.56 * side, -0.78, -0.44)],
                   (0.20, 0.24, 0.18), 0.10, (0, 0, 0))
    return [cap, light]


def hair_plates():
    """Down her back, moved by Cloth: three strands side by side, and the last plate runs out in their tips."""
    made = []
    for i, (above, below) in enumerate(zip(HAIR_PLATES, HAIR_PLATES[1:])):
        rings = []
        for (w, d), y in ((above, HAIR_LONG / 2), (below, -HAIR_LONG / 2)):
            h = w / 2
            back = [(h, 0), (h * 0.7, d * 0.36), (h * 0.34, d * 0.27), (0, d * 0.5), (-h * 0.34, d * 0.27), (-h * 0.7, d * 0.36), (-h, 0)]
            rings.append(level(back + [(-h * 0.5, -d * 0.4), (h * 0.5, -d * 0.4)], y))
        made.append(Piece("Hair%d" % (i + 1), "Head", "HairLight" if i == 1 else "Hair", hangs=True).loft(rings))
    return made


def outfit():
    right = arms() + legs() + blade()
    left = [p.mirrored(p.name.replace("Right", "Left"), p.limb.replace("Right", "Left")) for p in right]
    return ([jacket(), hem(), collar()] + shirt() + belt() + reels() + scarf() + scarf_plates() + right + left + hair() + hair_plates())


def keep_face():
    """The lines over her eyes and the corners of her smile are drawn in code whatever she wears: they belong to the body."""
    face = {"#2c181e", "#964a46"}
    today, body = bpy.data.collections["OutfitToday"], bpy.data.collections["Body"]
    for thing in list(today.objects):
        if thing.name.startswith("Head ") and thing.active_material.name in face:
            body.objects.link(thing)
            today.objects.unlink(thing)


def main():
    keep_face()
    home = garment.sew(outfit(), PALETTE)
    bpy.ops.wm.save_mainfile()
    counts = {thing.name[4:]: garment.triangles(thing.data) for thing in home.objects}
    print(", ".join("%s %d" % pair for pair in sorted(counts.items(), key=lambda p: -p[1])))
    print("%d pieces, %d triangles" % (len(counts), sum(counts.values())))


main()
