"""How well characters stand out: reads what `viewer contrast` has drawn.

For each character: the median distance in colour (CIE Lab) of their pixels from the picture without them around the same place, and
the share of their pixels that are at least CLEAR away from it. Below WEAK of that share somebody is hard to see.
"""
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np
from PIL import Image

CLEAR = 18
WEAK = 0.55


def lab(path):
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(np.float64) / 255
    rgb = np.where(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055) ** 2.4)
    xyz = rgb @ np.array([[0.4124, 0.2126, 0.0193], [0.3576, 0.7152, 0.1192], [0.1805, 0.0722, 0.9505]])
    xyz /= np.array([0.9505, 1.0, 1.089])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], axis=-1)


def main(folder):
    share, by_surface, floors = defaultdict(list), defaultdict(list), {}
    rows = []
    for path in sorted(Path(folder).glob("*.txt")):
        name, spots = path.stem, path.read_text().split()
        full, empty = lab(f"{folder}/{name}.png"), lab(f"{folder}/{name}_empty.png")
        spots = [(who, int(x)) for who, x in (s.split(":") for s in spots)]
        apart = abs(spots[1][1] - spots[0][1])
        mask = np.linalg.norm(full - empty, axis=-1) > 2
        cells = []
        for who, x in spots:
            left, right = max(0, x - apart // 2), x + apart // 2
            own = mask[:, left:right].copy()
            columns = np.arange(own.shape[1])
            own &= np.abs(columns - apart / 2) < apart * 0.36  # without most of the shadow
            if not own.any():
                cells.append("   -")
                continue
            ys = np.where(own.any(axis=1))[0]
            behind = empty[ys.min() : ys.max() + 1, left:right].reshape(-1, 3)
            middle = np.median(behind, axis=0)
            away = np.linalg.norm(full[:, left:right][own] - middle, axis=-1)
            clear = float((away > CLEAR).mean())
            share[who].append(clear)
            by_surface[name].append(clear)
            cells.append(f"{clear * 100:4.0f}")
        flat = empty[empty.shape[0] // 2 :].reshape(-1, 3)
        floors[name] = (np.median(flat[:, 0]), np.hypot(np.median(flat[:, 1]), np.median(flat[:, 2])), flat[:, 0].std())
        rows.append((name, cells))
    names = list(share)
    print("share of a body that is clearly apart from what is behind it, %")
    print(" " * 22 + " ".join(f"{n[:4]:>4}" for n in names) + "   all  light colour pattern")
    for name, cells in rows:
        light, chroma, pattern = floors[name]
        print(f"{name:22}" + " ".join(cells) + f"  {np.mean(by_surface[name]) * 100:4.0f}  {light:5.0f} {chroma:6.0f} {pattern:7.1f}")
    print(f"{'all':22}" + " ".join(f"{np.mean(share[n]) * 100:4.0f}" for n in names))
    every = [v for n in names for v in share[n]]
    print(f"all together {np.mean(every) * 100:.0f} %, hard to see (under {WEAK * 100:.0f} %): {np.mean(np.array(every) < WEAK) * 100:.1f} % of {len(every)}")


main(sys.argv[1])
