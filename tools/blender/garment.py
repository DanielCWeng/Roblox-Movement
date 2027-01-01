"""
Sews clothes: pieces made of rings of points that are joined up, each on one limb and in one colour. Points are in studs, seen from the
middle of the limb, in the game's directions: x to her right, y up, -z ahead. crown_taker_outfit.py shows how it is used.
"""

import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402

COLLECTION = "OutfitNew"
SHADE = "Shade"  # the vertex colours: white, and darker where little light gets to
SHARP = math.radians(48)  # edges that turn more than this stay edges
RAYS, REACH, DARKEST = 40, 0.45, 0.42  # how the shade is measured: how far a neighbour counts, how much it takes away


# ------------------------------------------------------------------------------------------------------------ cross-sections


def rounded(wide, deep, corner, points=2, x=0.0, z=0.0):
    """A rectangle with round corners, (x, z). Starts ahead on her right."""
    ring = []
    for turn, (sx, sz) in enumerate(((1, -1), (1, 1), (-1, 1), (-1, -1))):
        for i in range(points):
            a = math.radians(90 * (turn + (i + 0.5) / points) if points == 1 else 90 * (turn + i / (points - 1)))
            # From ahead over the right to the back.
            ring.append((
                x + sx * (wide / 2 - corner) + corner * math.sin(a),
                z + sz * (deep / 2 - corner) - corner * math.cos(a),
            ))
    return ring


def circle(radius, points, every=None):
    """every: a list of factors that goes round, for ribs and battlements."""
    ring = []
    for i in range(points):
        a = 2 * math.pi * i / points
        r = radius * (every[i % len(every)] if every else 1)
        ring.append((r * math.sin(a), -r * math.cos(a)))
    return ring


def level(ring, y):
    return [(x, y, z) for x, z in ring]


def across(ring, x):
    """The same lying on its side, for what turns around x."""
    return [(x, b, a) for a, b in ring]


def ahead(ring, z, y=0.0):
    return [(a, b + y, z) for a, b in ring]


def turned(rings, degrees, axis, around=(0, 0, 0)):
    m = Matrix.Translation(around) @ Matrix.Rotation(math.radians(degrees), 4, axis) @ Matrix.Translation(-Vector(around))
    return [[tuple(m @ Vector(p)) for p in ring] for ring in rings]


# -------------------------------------------------------------------------------------------------------------------- pieces


class Piece:
    def __init__(self, name, limb, color, metal=False, hangs=False):
        """hangs: the game moves it about, so its own middle counts and not that of the limb."""
        self.name, self.limb, self.color, self.metal, self.hangs = name, limb, color, metal, hangs
        self.points, self.faces = [], []

    def ring(self, points):
        first = len(self.points)
        self.points += [tuple(p) for p in points]
        return list(range(first, first + len(points)))

    def loft(self, rings, closed=True, start=True, end=True):
        """Joins rings with the same number of points. start, end: close the first and the last one, or a point to run out in."""
        made = [self.ring(r) for r in rings]
        count = len(made[0])
        for a, b in zip(made, made[1:]):
            for i in range(count if closed else count - 1):
                j = (i + 1) % count
                self.faces.append((a[i], a[j], b[j], b[i]))
        for ring, close in ((made[0], start), (made[-1], end)):
            if isinstance(close, tuple):
                tip = self.ring([close])[0]
                for i in range(count):
                    self.faces.append((ring[i], ring[(i + 1) % count], tip))
            elif close and closed:
                self.faces.append(tuple(ring))
        return self

    def slab(self, outline, back, front, inset):
        """A flat thing that lies on something: outline of (x, y), the upper side a little smaller. It has no underside."""
        middle = Vector((sum(x for x, _ in outline), sum(y for _, y in outline))) / len(outline)
        small = [p + (middle - p).normalized() * inset for p in map(Vector, outline)]
        low = self.ring([(x, y, back(x, y)) for x, y in outline])
        high = self.ring([(p.x, p.y, front(p.x, p.y)) for p in small])
        for i in range(len(outline)):
            j = (i + 1) % len(outline)
            self.faces.append((low[i], low[j], high[j], high[i]))
        self.faces.append(tuple(high))
        return self

    def lock(self, path, widths, thick, middle):
        """Hair: a bent strand, round outside and flat inside, that runs out in a point. middle: what it lies around."""
        path = [Vector(p) for p in path]
        rings = []
        for i, at in enumerate(path[:-1]):
            along = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
            out = at - Vector(middle)
            out = (out - along * out.dot(along)).normalized()
            side = along.cross(out)
            w = widths[i]
            h = thick * (0.6 + 0.4 * w / max(widths))
            rings.append([
                tuple(at + side * (w * s) + out * (h * o))
                for s, o in ((-0.5, 0), (-0.22, 0.85), (0.2, 1), (0.5, 0.1), (0, -0.6))
            ])
        return self.loft(rings, end=tuple(path[-1]))

    def mirrored(self, name, limb):
        other = Piece(name, limb, self.color, self.metal)
        other.points = [(-x, y, z) for x, y, z in self.points]
        other.faces = list(self.faces)
        return other


# ------------------------------------------------------------------------------------------------------------------ to Blender


def linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def material(name, color, metal):
    made = bpy.data.materials.get("New " + name) or bpy.data.materials.new("New " + name)
    rgba = [linear(c / 255) for c in color] + [1]
    made.diffuse_color = rgba
    made.use_nodes = True
    made.use_backface_culling = True  # the game doesn't draw backs either
    nodes, links = made.node_tree.nodes, made.node_tree.links
    shader = nodes["Principled BSDF"]
    shader.inputs["Roughness"].default_value = made.roughness = 0.35 if metal else 0.75
    shader.inputs["Metallic"].default_value = made.metallic = 0.6 if metal else 0
    shade = nodes.new("ShaderNodeVertexColor")
    shade.layer_name = SHADE
    both = nodes.new("ShaderNodeMixRGB")
    both.blend_type, both.inputs["Fac"].default_value = "MULTIPLY", 1
    both.inputs["Color1"].default_value = rgba
    links.new(shade.outputs["Color"], both.inputs["Color2"])
    links.new(both.outputs["Color"], shader.inputs["Base Color"])
    return made


def islands(form):
    left = set(form.faces)
    while left:
        island, edge = set(), [left.pop()]
        while edge:
            face = edge.pop()
            island.add(face)
            near = {f for e in face.edges for f in e.link_faces} & left
            left -= near
            edge += near
        yield island


def face_outwards(island):
    """Blender guesses the outer side of what isn't closed, and the game draws nothing seen from the inner one."""
    points = {v for f in island for v in f.verts}
    middle = sum((v.co for v in points), Vector()) / len(points)
    if sum((f.calc_center_median() - middle).dot(f.normal) * f.calc_area() for f in island) < 0:
        for face in island:
            face.normal_flip()


def to_mesh(piece):
    form = bmesh.new()
    points = [form.verts.new(p) for p in piece.points]
    for face in piece.faces:
        form.faces.new([points[i] for i in face])
    bmesh.ops.remove_doubles(form, verts=form.verts, dist=1e-4)
    bmesh.ops.recalc_face_normals(form, faces=form.faces)
    for island in islands(form):
        face_outwards(island)
    bmesh.ops.triangulate(form, faces=[f for f in form.faces if len(f.verts) > 4])
    for face in form.faces:
        face.smooth = True
    for edge in form.edges:
        edge.smooth = len(edge.link_faces) == 2 and edge.calc_face_angle(0) < SHARP
    mesh = bpy.data.meshes.new(piece.name)
    form.to_mesh(mesh)
    form.free()
    if hasattr(mesh, "use_auto_smooth"):  # until Blender 4.0 sharp edges only count with this
        mesh.use_auto_smooth, mesh.auto_smooth_angle = True, math.pi
    return mesh


def triangles(mesh):
    return sum(len(p.vertices) - 2 for p in mesh.polygons)


def directions():
    """The same ones each time, so that the same outfit always gives the same file."""
    dice = random.Random(1)
    found = []
    while len(found) < RAYS:
        v = Vector([dice.uniform(-1, 1) for _ in range(3)])
        if 0.1 < v.length < 1:
            found.append(v.normalized())
    return found


def add_shade(meshes, others):
    """Darker in folds and under edges. Only neighbours on the same limb count: the others move."""
    points, faces = [], []
    for mesh in meshes + others:
        first = len(points)
        points += [v.co.copy() for v in mesh.vertices]
        faces += [[first + i for i in p.vertices] for p in mesh.polygons]
    tree = BVHTree.FromPolygons(points, faces)
    rays = directions()
    for mesh in meshes:
        light = []
        for v in mesh.vertices:
            blocked = total = 0.0
            for ray in rays:
                facing = ray.dot(v.normal)
                if facing > 0.1:
                    total += facing
                    hit = tree.ray_cast(v.co + v.normal * 0.012, ray, REACH)
                    if hit[0]:
                        blocked += facing * (1 - hit[3] / REACH)
            light.append(1 - DARKEST * min(1, 1.5 * blocked / total) if total else 1)
        layer = mesh.vertex_colors.new(name=SHADE)
        for loop in mesh.loops:
            c = light[loop.vertex_index]
            layer.data[loop.index].color = (c, c, c, 1)


def holder(limb):
    """Of something at rest: the bone of a limb and where its middle is. Found at the limb itself."""
    thing = bpy.data.objects[limb]
    return thing.parent_bone, thing.matrix_basis.copy(), thing.data


def sew(pieces, palette):
    """Into the collection OutfitNew, hung on the bones. What was there before is gone."""
    body = gamerig.rig()
    home = bpy.data.collections.get(COLLECTION)
    if home:
        for thing in list(home.objects):
            mesh = thing.data
            bpy.data.objects.remove(thing)
            bpy.data.meshes.remove(mesh)
    else:
        home = bpy.data.collections.new(COLLECTION)
        bpy.context.scene.collection.children.link(home)
    for old in [m for m in bpy.data.materials if m.name.startswith("New ")]:
        bpy.data.materials.remove(old)
    worn = {}
    for piece in pieces:
        mesh = to_mesh(piece)
        mesh.materials.append(material(piece.color, palette[piece.color], piece.metal))
        thing = bpy.data.objects.new("New " + piece.name, mesh)
        home.objects.link(thing)
        bone, where, _ = holder(piece.limb)
        if piece.hangs:
            where = bpy.data.objects[piece.limb + " " + piece.name].matrix_basis.copy()  # as it hangs today
        thing.parent, thing.parent_type, thing.parent_bone = body, "BONE", bone
        thing.matrix_basis = where
        thing["Limb"], thing["Color"], thing["Metal"], thing["Hangs"] = piece.limb, piece.color, piece.metal, piece.hangs
        if piece.hangs:
            add_shade([mesh], [])
        else:
            worn.setdefault(piece.limb, []).append(mesh)
    for limb, meshes in worn.items():
        add_shade(meshes, [holder(limb)[2]])
    return home
