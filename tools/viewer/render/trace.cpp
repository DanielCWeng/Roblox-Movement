// Ray tracing of the solid scene: shapes, acceleration tree, lights, sky and air.
#include <atomic>
#include <thread>

#include "materials.h"
#include "scene.h"

static const float FAR = 1e9f, PI = 3.14159265f;
// Scales Lighting.Brightness and light Brightness to the renderer's units, so that a white part in full sun at the
// default settings lands just under white on screen.
static const float SUN_SCALE = 0.36f, LIGHT_SCALE = 0.55f;
static const float NEON_GAIN = 1.25f;

void parallel(int count, const std::function<void(int)>& fn) {
	int n = std::max(1u, std::min(4u, std::thread::hardware_concurrency()));
	std::atomic<int> next{0};
	std::vector<std::thread> pool;
	for (int i = 0; i < n; i++)
		pool.emplace_back([&] {
			for (int k; (k = next++) < count;) fn(k);
		});
	for (auto& t : pool) t.join();
}

// ---------------------------------------------------------------------------------------------------- shapes
// Every test works in the part's own space and reports only rays that enter the solid: like the engine, the inside
// of a part is invisible.

static bool hitBox(Vec3 o, Vec3 d, Vec3 h, float tmin, float& t, Vec3& n) {
	float near = -FAR, far = FAR;
	int axis = 0;
	for (int i = 0; i < 3; i++) {
		float inv = 1 / (std::fabs(d[i]) < 1e-12f ? (d[i] < 0 ? -1e-12f : 1e-12f) : d[i]);
		float a = (-h[i] - o[i]) * inv, b = (h[i] - o[i]) * inv;
		if (a > b) std::swap(a, b);
		if (a > near) near = a, axis = i;
		far = std::min(far, b);
	}
	if (near > far || near <= tmin || near >= t) return false;
	t = near;
	n = Vec3(0, 0, 0);
	n[axis] = d[axis] > 0 ? -1.0f : 1.0f;
	return true;
}

static bool hitEllipsoid(Vec3 o, Vec3 d, Vec3 h, float tmin, float& t, Vec3& n) {
	Vec3 inv(1 / h.x, 1 / h.y, 1 / h.z), p = o * inv, q = d * inv;
	float a = dot(q, q), b = dot(p, q), c = dot(p, p) - 1, disc = b * b - a * c;
	if (disc < 0) return false;
	float at = (-b - std::sqrt(disc)) / a;
	if (at <= tmin || at >= t) return false;
	t = at;
	n = normalize((p + q * at) * inv);
	return true;
}

static bool hitCylinder(Vec3 o, Vec3 d, Vec3 h, float tmin, float& t, Vec3& n) {
	// Along X; the cross-section may be an ellipse.
	float iy = 1 / h.y, iz = 1 / h.z;
	float oy = o.y * iy, oz = o.z * iz, dy = d.y * iy, dz = d.z * iz;
	float a = dy * dy + dz * dz, b = oy * dy + oz * dz, c = oy * oy + oz * oz - 1;
	float near = -FAR, far = FAR;
	Vec3 normal;
	if (a > 1e-14f) {
		float disc = b * b - a * c;
		if (disc < 0) return false;
		float s = std::sqrt(disc);
		near = (-b - s) / a, far = (-b + s) / a;
		normal = Vec3(0, (oy + dy * near) * iy, (oz + dz * near) * iz);
	} else if (c > 0) {
		return false;
	}
	float ix = 1 / (std::fabs(d.x) < 1e-12f ? 1e-12f : d.x);
	float x0 = (-h.x - o.x) * ix, x1 = (h.x - o.x) * ix;
	if (x0 > x1) std::swap(x0, x1);
	if (x0 > near) near = x0, normal = Vec3(d.x > 0 ? -1.0f : 1.0f, 0, 0);
	far = std::min(far, x1);
	if (near > far || near <= tmin || near >= t) return false;
	t = near;
	n = normalize(normal);
	return true;
}

// Convex solids given as planes: wedges.
static bool hitPlanes(Vec3 o, Vec3 d, const Vec3* normals, const float* offsets, int count, float tmin, float& t, Vec3& n) {
	float near = -FAR, far = FAR;
	int best = -1;
	for (int i = 0; i < count; i++) {
		float denom = dot(normals[i], d), dist = offsets[i] - dot(normals[i], o);
		if (std::fabs(denom) < 1e-12f) {
			if (dist < 0) return false;
			continue;
		}
		float at = dist / denom;
		if (denom < 0) {
			if (at > near) near = at, best = i;
		} else {
			far = std::min(far, at);
		}
	}
	if (best < 0 || near > far || near <= tmin || near >= t) return false;
	t = near;
	n = normals[best];
	return true;
}

static bool hitWedge(Vec3 o, Vec3 d, Vec3 h, float tmin, float& t, Vec3& n) {
	Vec3 slope = normalize(Vec3(0, h.z, -h.y));
	Vec3 normals[5] = {{1, 0, 0}, {-1, 0, 0}, {0, -1, 0}, {0, 0, 1}, slope};
	float offsets[5] = {h.x, h.x, h.y, h.z, 0};
	return hitPlanes(o, d, normals, offsets, 5, tmin, t, n);
}

static bool hitCornerWedge(Vec3 o, Vec3 d, Vec3 h, float tmin, float& t, Vec3& n) {
	// The peak is above the +X, -Z corner.
	Vec3 a = normalize(Vec3(-h.y, h.x, 0)), b = normalize(Vec3(0, h.z, h.y));
	Vec3 normals[5] = {{1, 0, 0}, {0, 0, -1}, {0, -1, 0}, a, b};
	float offsets[5] = {h.x, h.z, h.y, 0, 0};
	return hitPlanes(o, d, normals, offsets, 5, tmin, t, n);
}

static float roundBox(Vec3 p, Vec3 h, float r) {
	Vec3 q = vabs(p) - h + Vec3(r);
	return length(vmax(q, Vec3(0.0f))) + std::min(std::max(q.x, std::max(q.y, q.z)), 0.0f) - r;
}
static float roundCylinder(Vec3 p, Vec3 h, float r) {
	float e = std::sqrt(p.x * p.x / (h.x * h.x) + p.z * p.z / (h.z * h.z));
	float dx = (e - 1) * std::min(h.x, h.z) + r, dy = std::fabs(p.y) - h.y + r;
	return std::min(std::max(dx, dy), 0.0f) + std::hypot(std::max(dx, 0.0f), std::max(dy, 0.0f)) - r;
}

// Rounded solids are walked with their distance function, starting where the ray meets the bounding box.
template <class F> static bool march(Vec3 o, Vec3 d, Vec3 h, float tmin, float& t, Vec3& n, F distance) {
	float at = FAR;
	Vec3 face;
	if (distance(o) < 0) return false;
	if (!hitBox(o, d, h + Vec3(1e-4f), -FAR, at, face)) return false;
	at = std::max(at, 0.0f);
	float limit = at + 2 * length(h) + 0.01f;
	for (int i = 0; i < 48 && at < limit; i++) {
		float dist = distance(o + d * at);
		if (dist < 0.0006f) {
			if (at <= tmin || at >= t) return false;
			Vec3 p = o + d * at;
			const float e = 0.002f;
			n = normalize(Vec3(distance(p + Vec3(e, 0, 0)) - distance(p - Vec3(e, 0, 0)), distance(p + Vec3(0, e, 0)) - distance(p - Vec3(0, e, 0)),
							   distance(p + Vec3(0, 0, e)) - distance(p - Vec3(0, 0, e))));
			if (dot(n, d) >= 0) return false;
			t = at;
			return true;
		}
		at += std::max(dist, 0.0004f);
	}
	return false;
}

void Triangles::build() {
	int count = (int)index.size() / 3;
	order.resize(count);
	for (int i = 0; i < count; i++) order[i] = i;
	nodes.clear();
	std::function<int(int, int)> split = [&](int first, int n) {
		Node node;
		node.lo = Vec3(FAR), node.hi = Vec3(-FAR);
		for (int i = first; i < first + n; i++)
			for (int k = 0; k < 3; k++) {
				Vec3 p = points[index[order[i] * 3 + k]];
				node.lo = vmin(node.lo, p), node.hi = vmax(node.hi, p);
			}
		int at = (int)nodes.size();
		nodes.push_back(node);
		if (n <= 4) {
			nodes[at].first = first, nodes[at].count = n;
			return at;
		}
		Vec3 e = node.hi - node.lo;
		int axis = e.x > e.y && e.x > e.z ? 0 : e.y > e.z ? 1 : 2;
		std::nth_element(order.begin() + first, order.begin() + first + n / 2, order.begin() + first + n, [&](int a, int b) {
			return points[index[a * 3]][axis] + points[index[a * 3 + 1]][axis] < points[index[b * 3]][axis] + points[index[b * 3 + 1]][axis];
		});
		split(first, n / 2);
		nodes[at].left = split(first + n / 2, n - n / 2);
		return at;
	};
	if (count) split(0, count);
}

static inline bool hitAabb(const Vec3& lo, const Vec3& hi, const Vec3& o, const Vec3& inv, float tmax) {
	float ax = (lo.x - o.x) * inv.x, bx = (hi.x - o.x) * inv.x;
	float ay = (lo.y - o.y) * inv.y, by = (hi.y - o.y) * inv.y;
	float az = (lo.z - o.z) * inv.z, bz = (hi.z - o.z) * inv.z;
	float near = std::max(std::max(std::min(ax, bx), std::min(ay, by)), std::max(std::min(az, bz), 0.0f));
	float far = std::min(std::min(std::max(ax, bx), std::max(ay, by)), std::min(std::max(az, bz), tmax));
	return near <= far * 1.00001f;
}

static bool hitMesh(const Triangles& m, Vec3 o, Vec3 d, Vec3 size, float tmin, float& t, Vec3& n, Vec3& tint) {
	// Mesh points are in unit space; scale the ray instead of the mesh.
	Vec3 is(1 / size.x, 1 / size.y, 1 / size.z), oo = o * is, dd = d * is;
	Vec3 inv(1 / dd.x, 1 / dd.y, 1 / dd.z);
	bool found = false;
	int stack[64], top = 0;
	if (m.nodes.empty()) return false;
	stack[top++] = 0;
	while (top) {
		int at = stack[--top];
		const auto& node = m.nodes[at];
		if (!hitAabb(node.lo, node.hi, oo, inv, t)) continue;
		if (!node.count) {
			stack[top++] = node.left, stack[top++] = at + 1;
			continue;
		}
		for (int i = node.first; i < node.first + node.count; i++) {
			const int* k = &m.index[m.order[i] * 3];
			Vec3 a = m.points[k[0]], e1 = m.points[k[1]] - a, e2 = m.points[k[2]] - a;
			Vec3 p = cross(dd, e2);
			float det = dot(e1, p);
			if (det < 1e-12f) continue; // back faces are not drawn
			Vec3 s = oo - a;
			float u = dot(s, p) / det;
			if (u < 0 || u > 1) continue;
			Vec3 q = cross(s, e1);
			float v = dot(dd, q) / det;
			if (v < 0 || u + v > 1) continue;
			float at2 = dot(e2, q) / det;
			if (at2 <= tmin || at2 >= t) continue;
			t = at2, found = true;
			Vec3 normal = m.normals.empty() ? cross(e1, e2) : m.normals[k[0]] * (1 - u - v) + m.normals[k[1]] * u + m.normals[k[2]] * v;
			n = normalize(normal * is);
			tint = m.colors.empty() ? Vec3(1.0f) : m.colors[k[0]] * (1 - u - v) + m.colors[k[1]] * u + m.colors[k[2]] * v;
		}
	}
	return found;
}

struct Hit {
	float t = FAR;
	Vec3 n;		// part space
	Vec3 tint{1, 1, 1};
	const Part* part = nullptr;
};

static bool hitPart(const Part& p, Vec3 origin, Vec3 direction, float tmin, Hit& hit) {
	Vec3 o = p.frame.toLocal(origin), d = p.frame.dirToLocal(direction);
	float t = hit.t;
	Vec3 n, tint(1.0f);
	bool ok = false;
	switch (p.shape) {
	case Shape::Box: ok = hitBox(o, d, p.half, tmin, t, n); break;
	case Shape::Ball:
	case Shape::Ellipsoid: ok = hitEllipsoid(o, d, p.half, tmin, t, n); break;
	case Shape::Cylinder: ok = hitCylinder(o, d, p.half, tmin, t, n); break;
	case Shape::Wedge: ok = hitWedge(o, d, p.half, tmin, t, n); break;
	case Shape::CornerWedge: ok = hitCornerWedge(o, d, p.half, tmin, t, n); break;
	case Shape::RoundedBox: ok = march(o, d, p.half, tmin, t, n, [&](Vec3 q) { return roundBox(q, p.half, p.rounding); }); break;
	case Shape::Head: ok = march(o, d, p.half, tmin, t, n, [&](Vec3 q) { return roundCylinder(q, p.half, p.rounding); }); break;
	case Shape::Mesh: ok = p.mesh && hitMesh(*p.mesh, o, d, p.half * 2, tmin, t, n, tint); break;
	}
	if (!ok) return false;
	hit.t = t, hit.n = n, hit.tint = tint, hit.part = &p;
	return true;
}

// ---------------------------------------------------------------------------------------------------- tree

struct Tree {
	struct Node {
		Vec3 lo, hi;
		int right = 0, first = 0, count = 0;
	};
	std::vector<Node> nodes;
	std::vector<const Part*> parts;

	explicit Tree(const std::vector<Part>& all) {
		for (auto& p : all) parts.push_back(&p);
		if (!parts.empty()) split(0, (int)parts.size());
	}
	int split(int first, int n) {
		Node node;
		node.lo = Vec3(FAR), node.hi = Vec3(-FAR);
		Vec3 clo(FAR), chi(-FAR);
		for (int i = first; i < first + n; i++) {
			node.lo = vmin(node.lo, parts[i]->lo), node.hi = vmax(node.hi, parts[i]->hi);
			Vec3 c = (parts[i]->lo + parts[i]->hi) * 0.5f;
			clo = vmin(clo, c), chi = vmax(chi, c);
		}
		int at = (int)nodes.size();
		nodes.push_back(node);
		if (n <= 2) {
			nodes[at].first = first, nodes[at].count = n;
			return at;
		}
		// Surface-area split over 12 bins on each axis.
		auto area = [](Vec3 lo, Vec3 hi) {
			Vec3 e = vmax(hi - lo, Vec3(0.0f));
			return e.x * e.y + e.y * e.z + e.z * e.x;
		};
		float bestCost = FAR * FAR;
		int bestAxis = -1, bestBin = 0;
		const int BINS = 12;
		for (int axis = 0; axis < 3; axis++) {
			float width = chi[axis] - clo[axis];
			if (width < 1e-5f) continue;
			Vec3 blo[BINS], bhi[BINS];
			int count[BINS] = {};
			for (int b = 0; b < BINS; b++) blo[b] = Vec3(FAR), bhi[b] = Vec3(-FAR);
			for (int i = first; i < first + n; i++) {
				float c = (parts[i]->lo[axis] + parts[i]->hi[axis]) * 0.5f;
				int b = std::min(BINS - 1, (int)((c - clo[axis]) / width * BINS));
				count[b]++, blo[b] = vmin(blo[b], parts[i]->lo), bhi[b] = vmax(bhi[b], parts[i]->hi);
			}
			for (int cut = 1; cut < BINS; cut++) {
				Vec3 l0(FAR), l1(-FAR), r0(FAR), r1(-FAR);
				int nl = 0, nr = 0;
				for (int b = 0; b < cut; b++) l0 = vmin(l0, blo[b]), l1 = vmax(l1, bhi[b]), nl += count[b];
				for (int b = cut; b < BINS; b++) r0 = vmin(r0, blo[b]), r1 = vmax(r1, bhi[b]), nr += count[b];
				if (!nl || !nr) continue;
				float cost = area(l0, l1) * nl + area(r0, r1) * nr;
				if (cost < bestCost) bestCost = cost, bestAxis = axis, bestBin = cut;
			}
		}
		int half = n / 2;
		if (bestAxis >= 0) {
			float width = chi[bestAxis] - clo[bestAxis];
			auto mid = std::partition(parts.begin() + first, parts.begin() + first + n, [&](const Part* p) {
				float c = (p->lo[bestAxis] + p->hi[bestAxis]) * 0.5f;
				return std::min(BINS - 1, (int)((c - clo[bestAxis]) / width * BINS)) < bestBin;
			});
			half = (int)(mid - parts.begin()) - first;
		}
		split(first, half);
		nodes[at].right = split(first + half, n - half);
		return at;
	}
	template <class F> void walk(Vec3 o, Vec3 d, float& limit, F visit) const {
		if (nodes.empty()) return;
		Vec3 inv(1 / d.x, 1 / d.y, 1 / d.z);
		int stack[96], top = 0;
		stack[top++] = 0;
		while (top) {
			int at = stack[--top];
			const Node& node = nodes[at];
			if (!hitAabb(node.lo, node.hi, o, inv, limit)) continue;
			if (node.count) {
				for (int i = node.first; i < node.first + node.count; i++)
					if (visit(*parts[i])) return;
			} else {
				// Nearer child last, so it is visited first.
				const Node& a = nodes[at + 1];
				const Node& b = nodes[node.right];
				bool leftFirst = dot((a.lo + a.hi) - (b.lo + b.hi), d) < 0;
				stack[top++] = leftFirst ? node.right : at + 1;
				stack[top++] = leftFirst ? at + 1 : node.right;
			}
		}
	}
	Hit nearest(Vec3 o, Vec3 d, float tmin) const {
		Hit hit;
		walk(o, d, hit.t, [&](const Part& p) {
			hitPart(p, o, d, tmin, hit);
			return false;
		});
		return hit;
	}
	// Share of light that gets through to `limit`.
	float open(Vec3 o, Vec3 d, float limit) const {
		float through = 1;
		walk(o, d, limit, [&](const Part& p) {
			if (!p.shadow) return false;
			Hit hit;
			hit.t = limit;
			if (hitPart(p, o, d, 1e-3f, hit)) through *= clamp01(p.transparency);
			return through < 0.02f;
		});
		return through;
	}
	// Distance to the nearest thing that blocks ambient light.
	float distance(Vec3 o, Vec3 d, float limit) const {
		Hit hit;
		hit.t = limit;
		walk(o, d, hit.t, [&](const Part& p) {
			if (p.transparency < 0.5f && p.shadow) hitPart(p, o, d, 1e-3f, hit);
			return false;
		});
		return hit.t;
	}
};

// ---------------------------------------------------------------------------------------------------- sky

struct Sky {
	const Environment& env;
	Vec3 sun;		// direction towards the light that casts shadows (sun, or moon at night)
	Vec3 sunColor;	// its strength
	float day, dusk;
	Vec3 trueSun;
	Vec3 air;

	explicit Sky(const Environment& e) : env(e) {
		float a = 2 * PI * e.clock / 24;
		Vec3 s(std::sin(a), -std::cos(a), 0);
		// The sun's path leans by the axial tilt less the latitude.
		float tilt = (23.44f - e.latitude) * PI / 180;
		trueSun = normalize(s * std::cos(tilt) - Vec3(0, 0, 1) * std::sin(tilt));
		if (e.studio) trueSun = e.sun;
		day = e.studio ? 1 : smooth(-0.12f, 0.18f, trueSun.y);
		dusk = e.studio ? 0 : std::exp(-trueSun.y * trueSun.y * 28);
		bool up = e.studio || trueSun.y > -0.03f;
		sun = up ? trueSun : -trueSun;
		Vec3 white(1.0f, 0.97f, 0.91f), orange(1.0f, 0.62f, 0.36f), moon(0.16f, 0.2f, 0.32f);
		sunColor = up ? mix(white, orange, dusk) * (e.studio ? 1 : smooth(-0.03f, 0.14f, trueSun.y)) : moon * smooth(0.03f, 0.2f, -trueSun.y);
		sunColor = sunColor * (e.brightness * SUN_SCALE);
		air = toLinear(e.airColor) * mix(0.12f, 1.0f, day);
	}
	Vec3 color(Vec3 d, bool disc) const {
		float up = std::max(d.y, 0.0f);
		Vec3 zenith = mix(Vec3(0.006f, 0.009f, 0.022f), Vec3(0.09f, 0.24f, 0.62f), day);
		Vec3 horizon = mix(Vec3(0.02f, 0.028f, 0.055f), Vec3(0.52f, 0.68f, 0.88f), day);
		float toSun = std::max(0.0f, dot(d, trueSun));
		horizon = mix(horizon, Vec3(1.0f, 0.48f, 0.2f) * (0.35f + 0.65f * toSun), dusk * 0.85f * smooth(-0.2f, 0.05f, trueSun.y));
		Vec3 c = mix(horizon, zenith, std::pow(up, 0.45f));
		if (d.y < 0) c = mix(c, horizon * 0.55f, smooth(0, -0.25f, d.y));
		if (env.skyBox && d.y > 0.02f) {
			Vec3 q(d.x / (d.y + 0.12f) * 1.6f, 0, d.z / (d.y + 0.12f) * 1.6f);
			float puff = smooth(0.62f - env.clouds * 0.45f, 0.86f - env.clouds * 0.3f, fbm(q + Vec3(4, 0, 9), 5));
			c = mix(c, mix(Vec3(0.03f), Vec3(0.92f, 0.94f, 0.97f), day), puff * smooth(0.02f, 0.25f, d.y) * 0.85f);
		}
		if (disc) {
			c += sunColor * (std::pow(toSun, 900.0f) * 6 + std::pow(toSun, 60.0f) * 0.12f) * day;
			if (day < 0.5f && d.y > 0) {
				Vec3 g = d * 260;
				float star = hashf((int)std::floor(g.x), (int)std::floor(g.y), (int)std::floor(g.z));
				if (star > 0.9985f) c += Vec3(0.7f) * (1 - day * 2) * env.stars;
			}
		}
		if (env.atmosphere) {
			float thick = clamp01(env.density * 1.6f + env.haze * 0.09f);
			float low = std::exp(-up * mix(9.0f, 2.2f, clamp01(env.haze / 6 + env.density * 0.6f)));
			Vec3 tint = mix(air, toLinear(env.airDecay) * mix(0.1f, 1.0f, day), (1 - toSun) * 0.35f * clamp01(env.haze / 4));
			tint += sunColor * std::pow(toSun, 8.0f) * env.glare * 0.05f;
			c = mix(c, tint, clamp01(thick * low * 1.5f));
		}
		return c;
	}
	// Light arriving from the whole sky on a surface facing `n`.
	Vec3 glow(Vec3 n) const {
		Vec3 top = mix(Vec3(0.008f, 0.012f, 0.025f), Vec3(0.3f, 0.42f, 0.62f), day), low = mix(Vec3(0.006f), Vec3(0.24f, 0.23f, 0.21f), day);
		return mix(low, top, 0.5f + 0.5f * n.y);
	}
	void haze(Vec3& c, float distance, Vec3 d) const {
		if (env.atmosphere && env.density > 0) {
			float amount = 1 - std::exp(-std::pow(std::max(0.0f, distance) * env.density * 0.0024f, 1.0f + env.offset * 0.8f));
			float toSun = std::max(0.0f, dot(d, trueSun));
			Vec3 tint = air + sunColor * std::pow(toSun, 8.0f) * env.glare * 0.05f;
			c = mix(c, tint, clamp01(amount));
		} else if (!env.atmosphere && env.fogEnd < 99999) {
			c = mix(c, toLinear(env.fogColor), clamp01((distance - env.fogStart) / std::max(1.0f, env.fogEnd - env.fogStart)));
		}
	}
};

// ---------------------------------------------------------------------------------------------------- shading

struct Shaded {
	Vec3 color;	  // everything except ambient light
	Vec3 reflect; // what ambient light is multiplied by
	Vec3 ambient; // ambient light arriving (noisy, smoothed later)
	float glow = 0;
	float alpha = 1;
};

static void faceOf(const Part& p, Vec3 local, Vec3 n, int& face, float& u, float& v, float& width, float& height) {
	Vec3 a = vabs(n), h = p.half;
	if (a.x >= a.y && a.x >= a.z) {
		face = n.x > 0 ? 0 : 1, width = h.z * 2, height = h.y * 2;
		u = n.x > 0 ? 0.5f - local.z / width : 0.5f + local.z / width, v = 0.5f - local.y / height;
	} else if (a.y >= a.z) {
		face = n.y > 0 ? 2 : 3, width = h.x * 2, height = h.z * 2;
		u = 0.5f + local.x / width, v = n.y > 0 ? 0.5f + local.z / height : 0.5f - local.z / height;
	} else {
		face = n.z > 0 ? 4 : 5, width = h.x * 2, height = h.y * 2;
		u = n.z > 0 ? 0.5f + local.x / width : 0.5f - local.x / width, v = 0.5f - local.y / height;
	}
}

static Vec3 fresnel(Vec3 f0, float c) { return f0 + (Vec3(1.0f) - f0) * std::pow(1 - clamp01(c), 5.0f); }

static Shaded shade(const Picture& pic, const Tree& tree, const Sky& sky, Vec3 origin, Vec3 d, const Hit& hit, float pixel, Random& rng) {
	const Part& p = *hit.part;
	Vec3 at = origin + d * hit.t, local = p.frame.toLocal(at);
	float footprint = pixel * hit.t;
	float detail = 1 - smooth(0.05f, 0.7f, footprint);
	Surface s = surfaceOf(p.materialId, toLinear(p.color * hit.tint), local, hit.n, detail);
	Shaded out;
	out.alpha = 1 - p.transparency;

	// Decals, textures and SurfaceGuis.
	Vec3 unlit;
	float unlitShare = 0;
	if (!p.decals.empty()) {
		int face;
		float u, v, w, h;
		faceOf(p, local, hit.n, face, u, v, w, h);
		for (const Decal& decal : p.decals) {
			if (decal.face != face || !decal.image) continue;
			float du = u, dv = v;
			if (decal.tileU > 0) {
				du = (u * w + decal.offsetU) / decal.tileU, dv = (v * h + decal.offsetV) / decal.tileV;
				du -= std::floor(du), dv -= std::floor(dv);
			}
			float c[4];
			decal.image->sample(du, dv, footprint / w * decal.image->w * (decal.tileU > 0 ? w / decal.tileU : 1), c);
			float a = c[3] * decal.alpha;
			if (a <= 0) continue;
			Vec3 ink = toLinear(Vec3(c[0], c[1], c[2]) * decal.color);
			s.albedo = mix(s.albedo, ink, a), s.metal *= 1 - a, s.emission *= 1 - a;
			unlit = mix(unlit, ink, a), unlitShare = mix(unlitShare, 1 - decal.lit, a);
			out.alpha = std::max(out.alpha, a);
		}
	}

	Vec3 n = normalize(p.frame.dirToWorld(hit.n + s.bump)), flat = p.frame.dirToWorld(hit.n);
	if (dot(n, d) > -0.02f) n = flat;
	Vec3 view = -d;
	float nv = std::max(0.03f, dot(n, view));

	if (pic.viewport) {
		float l = std::max(0.0f, dot(n, -pic.viewDirection));
		out.color = s.albedo * (toLinear(pic.viewAmbient) + toLinear(pic.viewLight) * (l * 0.9f)) + s.albedo * s.emission;
		return out;
	}
	if (s.emission > 0) {
		out.color = s.albedo * (NEON_GAIN * s.emission);
		out.glow = s.emission;
		if (p.material == "ForceField") {
			float rim = std::pow(1 - nv, 2.0f);
			out.alpha *= 0.12f + 0.88f * rim;
			out.color = s.albedo * (1.2f + rim);
			return out;
		}
		if (s.emission >= 1) return out;
	}

	const Environment& e = pic.env;
	Vec3 f0 = mix(Vec3(0.04f), s.albedo, s.metal), diffuse = s.albedo * (1 - s.metal * 0.8f);
	float a2 = std::pow(std::max(s.roughness, 0.08f), 4.0f);
	Vec3 start = at + flat * std::max(0.004f, hit.t * 2e-5f);
	auto highlight = [&](Vec3 l, float nl) {
		Vec3 half = normalize(l + view);
		float nh = std::max(0.0f, dot(n, half)), q = nh * nh * (a2 - 1) + 1;
		float k = (s.roughness + 1) * (s.roughness + 1) / 8;
		float g = 1 / ((nl * (1 - k) + k) * (nv * (1 - k) + k) * 4);
		return fresnel(f0, dot(half, view)) * std::min(a2 / (PI * q * q) * g * nl, 12.0f);
	};

	// Sun or moon.
	float nl = dot(n, sky.sun);
	if (nl > 0 && dot(flat, sky.sun) > 0) {
		float open = 1;
		if (e.shadows) {
			float r = std::sqrt(rng.next()) * 0.006f, a = rng.next() * 2 * PI;
			Vec3 side = normalize(cross(sky.sun, Vec3(0.3f, 0.1f, 0.9f)));
			Vec3 l = normalize(sky.sun + side * (r * std::cos(a)) + cross(sky.sun, side) * (r * std::sin(a)));
			open = tree.open(start, l, 2000);
		}
		out.color += (diffuse * nl + highlight(sky.sun, nl)) * sky.sunColor * open;
		out.color += diffuse * toLinear(e.shiftTop) * (nl * open);
	}

	// Lamps.
	for (const Light& lamp : pic.lights) {
		Vec3 to = lamp.position - at;
		float dist = length(to);
		if (dist >= lamp.range) continue;
		Vec3 l = to / std::max(dist, 1e-4f);
		float ln = dot(n, l);
		if (ln <= 0) continue;
		float fade = 1 - dist / lamp.range;
		fade *= fade;
		if (lamp.kind) {
			float c = dot(-l, lamp.direction);
			fade *= smooth(lamp.cosAngle, mix(lamp.cosAngle, 1.0f, 0.35f), c);
		}
		if (fade <= 0.001f) continue;
		if (lamp.shadows) fade *= tree.open(start, l, dist - 0.1f);
		out.color += (diffuse * ln + highlight(l, ln)) * toLinear(lamp.color) * (lamp.brightness * LIGHT_SCALE * fade);
	}

	// Ambient light: how much sky this point sees decides between Ambient and OutdoorAmbient.
	const float REACH = 40;
	float seen = 0;
	const int RAYS = 2;
	Vec3 side = normalize(cross(flat, std::fabs(flat.y) < 0.9f ? Vec3(0, 1, 0) : Vec3(1, 0, 0))), other = cross(flat, side);
	for (int i = 0; i < RAYS; i++) {
		float r2 = (i + rng.next()) / RAYS, r = std::sqrt(r2), a = rng.next() * 2 * PI;
		Vec3 l = side * (r * std::cos(a)) + other * (r * std::sin(a)) + flat * std::sqrt(1 - r2);
		float t = tree.distance(start, l, REACH);
		seen += t >= REACH ? 1 : 0.75f * std::sqrt(t / REACH);
	}
	seen /= RAYS;
	Vec3 indoor = toLinear(e.ambient), outdoor = toLinear(vmax(e.outdoor, e.ambient));
	out.ambient = mix(indoor * (0.45f + 0.55f * seen), outdoor, seen * seen) + sky.glow(n) * (e.envDiffuse * 0.55f * seen);
	out.ambient += toLinear(e.shiftBottom) * std::max(0.0f, -nl);
	out.reflect = diffuse;

	// Reflections of the sky.
	Vec3 mirror = d - n * (2 * dot(n, d));
	Vec3 f = fresnel(f0, nv) * ((1 - s.roughness) * (1 - s.roughness));
	Vec3 image = sky.color(mirror, false) * (0.35f + 0.65f * seen);
	float env = std::max(e.envSpecular, 0.25f);
	out.color += image * f * env;
	if (s.metal > 0) out.color += mix(indoor, image, 0.5f) * f0 * (s.metal * 0.5f * env);
	if (p.reflectance > 0) {
		out.color = mix(out.color, image, p.reflectance);
		out.reflect *= 1 - p.reflectance;
	}
	if (p.material == "Glass") {
		// Glass shows more of itself at grazing angles.
		out.alpha = clamp01(out.alpha * 0.75f + 0.55f * std::pow(1 - nv, 3.0f));
		out.color += image * (0.15f + 0.5f * std::pow(1 - nv, 3.0f));
	}
	if (unlitShare > 0) out.color = mix(out.color, unlit, unlitShare), out.reflect *= 1 - unlitShare;
	return out;
}

// ---------------------------------------------------------------------------------------------------- picture

// Smooths the ambient light across a surface without crossing edges.
static void smoothAmbient(int w, int h, std::vector<Vec3>& light, const std::vector<Vec3>& normal, const std::vector<float>& depth) {
	std::vector<Vec3> next(light.size());
	for (int step = 1; step <= 4; step *= 2) {
		parallel(h, [&](int y) {
			for (int x = 0; x < w; x++) {
				size_t i = (size_t)y * w + x;
				Vec3 sum = light[i];
				float total = 1;
				for (int dy = -2; dy <= 2; dy++)
					for (int dx = -2; dx <= 2; dx++) {
						int px = x + dx * step, py = y + dy * step;
						if ((!dx && !dy) || px < 0 || py < 0 || px >= w || py >= h) continue;
						size_t j = (size_t)py * w + px;
						float same = dot(normal[i], normal[j]);
						if (same < 0.9f) continue;
						float weight = std::exp(-std::fabs(depth[i] - depth[j]) / (0.02f * depth[i] + 0.05f) - (dx * dx + dy * dy) * 0.12f);
						sum += light[j] * weight, total += weight;
					}
				next[i] = sum / total;
			}
		});
		light.swap(next);
	}
}

// Studs: heads and hair are rounder than the boxes that are looked for here; what lies this close is the same body.
static const float SAME_BODY = 0.5f;

static void drawOverlays(const Picture& pic, const Tree&, Canvas& out, const std::function<Vec3(float, float)>& ray) {
	int w = pic.w, h = pic.h;
	for (const Overlay& o : pic.overlays) {
		if (o.parts.empty()) continue;
		Tree tree(o.parts);
		std::vector<float> mask((size_t)w * h, 0);
		parallel(h, [&](int y) {
			for (int x = 0; x < w; x++) {
				float cover = 0;
				for (int k = 0; k < 4; k++) {
					Vec3 d = ray(x + 0.25f + 0.5f * (k & 1), y + 0.25f + 0.5f * (k >> 1));
					Hit hit = tree.nearest(pic.camera.p, d, 0.05f);
					if (hit.part && (o.onTop || hit.t <= out.depth[(size_t)y * w + x] * 1.002f + SAME_BODY)) cover += 0.25f;
				}
				mask[(size_t)y * w + x] = cover;
			}
		});
		// Outline: pixels just outside the mask. In a small picture a line can't be thin enough, so it is paler there.
		int reach = std::max(1, (int)std::round(h / 360.0f));
		float pale = std::min(1.0f, h / 540.0f);
		Vec3 fill = o.fill, line = o.outline;
		parallel(h, [&](int y) {
			for (int x = 0; x < w; x++) {
				size_t i = (size_t)y * w + x;
				float m = mask[i], edge = 0;
				if (m < 1 && o.outlineAlpha > 0)
					for (int dy = -reach; dy <= reach; dy++)
						for (int dx = -reach; dx <= reach; dx++) {
							int px = x + dx, py = y + dy;
							if (px < 0 || py < 0 || px >= w || py >= h || dx * dx + dy * dy > reach * reach + 1) continue;
							edge = std::max(edge, mask[(size_t)py * w + px]);
						}
				float* c = &out.rgba[i * 4];
				auto blend = [&](Vec3 color, float a) {
					for (int k = 0; k < 3; k++) c[k] = mix(c[k], color[k], a);
				};
				if (m > 0) blend(toLinear(fill), m * o.fillAlpha);
				if (edge > m) blend(toLinear(line), (edge - m) * o.outlineAlpha * pale);
			}
		});
	}
}

Canvas renderPicture(const Picture& pic) {
	int w = pic.w, h = pic.h, ss = pic.samples;
	Canvas out;
	out.w = w, out.h = h;
	size_t count = (size_t)w * h;
	out.rgba.assign(count * 4, 0);
	out.depth.assign(count, FAR);
	std::vector<Vec3> ambient(count), reflect(count), normal(count);
	std::vector<float> glow(count * 3, 0);
	Tree tree(pic.parts);
	Sky sky(pic.env);
	float tall = std::tan(pic.fov * PI / 360), pixel = 2 * tall / h;
	auto ray = [&](float x, float y) {
		Vec3 d((x - w * 0.5f) * pixel, (h * 0.5f - y) * pixel, -1);
		return normalize(pic.camera.dirToWorld(d));
	};
	const int TILE = 16;
	int across = (w + TILE - 1) / TILE, down = (h + TILE - 1) / TILE;
	parallel(across * down, [&](int tile) {
		int x0 = tile % across * TILE, y0 = tile / across * TILE;
		for (int y = y0; y < std::min(h, y0 + TILE); y++)
			for (int x = x0; x < std::min(w, x0 + TILE); x++) {
				size_t i = (size_t)y * w + x;
				Vec3 color, light, share, facing;
				float cover = 0, nearest = FAR;
				Vec3 shine;
				for (int k = 0; k < ss * ss; k++) {
					Random rng((uint32_t)(i * 31 + k * 7919 + 17));
					Vec3 d = ray(x + (k % ss + 0.5f) / ss, y + (k / ss + 0.5f) / ss), o = pic.camera.p;
					float left = 1, travelled = 0.05f;
					Vec3 seen;
					// Walk through see-through surfaces until something solid.
					for (int layer = 0; layer < 24 && left > 0.01f; layer++) {
						Hit hit = tree.nearest(o, d, travelled);
						if (!hit.part) break;
						Shaded s = shade(pic, tree, sky, o, d, hit, pixel, rng);
						bool solid = s.alpha > 0.98f;
						Vec3 c = s.color, a = s.reflect * s.ambient;
						if (!pic.viewport) sky.haze(c, hit.t, d);
						float clear = pic.viewport ? 1 : std::exp(-hit.t * pic.env.density * 0.0024f * (pic.env.atmosphere ? 1 : 0));
						if (solid && left > 0.999f) {
							// Ambient on the first solid surface is kept apart so it can be smoothed.
							light += s.ambient, share += s.reflect * clear;
							facing += hit.part->frame.dirToWorld(hit.n);
							nearest = std::min(nearest, hit.t);
						} else {
							c += a * clear;
							if (solid) nearest = std::min(nearest, hit.t);
						}
						seen += c * (left * s.alpha);
						if (s.glow > 0) shine += c * (left * s.alpha * s.glow);
						left *= 1 - s.alpha;
						travelled = hit.t + 1e-3f;
						if (solid) left = 0;
					}
					if (left > 0.01f && !pic.viewport) {
						Vec3 back = pic.backdrop ? toLinear(pic.backdropColor) * (0.75f + 0.35f * clamp01(1 - length(Vec3((x - w * 0.5f) / w, (y - h * 0.45f) / h, 0)) * 1.5f)) : sky.color(d, true);
						seen += back * left;
						left = 0;
					}
					color += seen, cover += 1 - left;
				}
				float inv = 1.0f / (ss * ss);
				float* px = &out.rgba[i * 4];
				px[0] = color.x * inv, px[1] = color.y * inv, px[2] = color.z * inv, px[3] = cover * inv;
				ambient[i] = light * inv, reflect[i] = share * inv, normal[i] = length(facing) > 0 ? normalize(facing) : Vec3(0, 0, 0);
				out.depth[i] = nearest;
				glow[i * 3] = shine.x * inv, glow[i * 3 + 1] = shine.y * inv, glow[i * 3 + 2] = shine.z * inv;
			}
	});
	if (!pic.viewport) smoothAmbient(w, h, ambient, normal, out.depth);
	parallel(h, [&](int y) {
		for (int x = 0; x < w; x++) {
			size_t i = (size_t)y * w + x;
			// `light` and `share` were averaged separately; their product is right where the whole pixel is one surface.
			for (int k = 0; k < 3; k++) out.rgba[i * 4 + k] += ambient[i][k] * reflect[i][k];
		}
	});
	drawQuads(pic, out);
	drawOverlays(pic, tree, out, ray);
	finish(pic, out, glow);
	return out;
}
