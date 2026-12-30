// Effects drawn over the solid scene, and the steps that turn light into the final picture.
#include "scene.h"

struct Screen {
	float x, y, depth; // pixel position, distance along the view axis
	float u, v, along; // `along`: 0 at the start of the quad, 1 at its end
};

// Particles, beams and trails: flat quads, far ones first, hidden by nearer solids.
void drawQuads(const Picture& pic, Canvas& hdr) {
	if (pic.quads.empty()) return;
	int w = hdr.w, h = hdr.h;
	float pixel = 2 * std::tan(pic.fov * 3.14159265f / 360) / h;
	std::vector<const Quad*> order;
	std::vector<float> depth(pic.quads.size());
	for (const Quad& q : pic.quads) {
		Vec3 middle = (q.corner[0] + q.corner[1] + q.corner[2] + q.corner[3]) * 0.25f;
		depth[&q - &pic.quads[0]] = -pic.camera.toLocal(middle).z - q.zOffset;
		order.push_back(&q);
	}
	std::stable_sort(order.begin(), order.end(), [&](const Quad* a, const Quad* b) { return depth[a - &pic.quads[0]] > depth[b - &pic.quads[0]]; });
	Vec3 ambient = toLinear(pic.env.outdoor) + Vec3(pic.env.brightness * 0.15f);

	const int BANDS = 16;
	parallel(BANDS, [&](int band) {
		int top = h * band / BANDS, bottom = h * (band + 1) / BANDS;
		for (const Quad* q : order) {
			const int triangle[2][3] = {{0, 1, 2}, {0, 2, 3}};
			for (auto& t : triangle) {
				// Clip against the near plane, giving up to four points.
				struct Point {
					Vec3 p;
					float u, v, along;
				};
				Point in[3], cut[4];
				int count = 0;
				for (int i = 0; i < 3; i++) in[i] = {pic.camera.toLocal(q->corner[t[i]]), q->u[t[i]], q->v[t[i]], t[i] >= 2 ? 1.0f : 0.0f};
				const float NEAR = -0.1f;
				for (int i = 0; i < 3; i++) {
					const Point &a = in[i], &b = in[(i + 1) % 3];
					if (a.p.z < NEAR) cut[count++] = a;
					if ((a.p.z < NEAR) != (b.p.z < NEAR)) {
						float s = (NEAR - a.p.z) / (b.p.z - a.p.z);
						cut[count++] = {mix(a.p, b.p, s), mix(a.u, b.u, s), mix(a.v, b.v, s), mix(a.along, b.along, s)};
					}
				}
				for (int k = 2; k < count; k++) {
					Screen s[3];
					const Point* from[3] = {&cut[0], &cut[k - 1], &cut[k]};
					for (int i = 0; i < 3; i++) {
						float z = -from[i]->p.z;
						s[i] = {from[i]->p.x / z / pixel + w * 0.5f, h * 0.5f - from[i]->p.y / z / pixel, z, from[i]->u, from[i]->v, from[i]->along};
					}
					float area = (s[1].x - s[0].x) * (s[2].y - s[0].y) - (s[2].x - s[0].x) * (s[1].y - s[0].y);
					if (std::fabs(area) < 1e-4f) continue;
					int x0 = std::max(0.0f, std::floor(std::min({s[0].x, s[1].x, s[2].x}))), x1 = std::min(w - 1.0f, std::ceil(std::max({s[0].x, s[1].x, s[2].x})));
					int y0 = std::max((float)top, std::floor(std::min({s[0].y, s[1].y, s[2].y}))), y1 = std::min(bottom - 1.0f, std::ceil(std::max({s[0].y, s[1].y, s[2].y})));
					for (int y = y0; y <= y1; y++)
						for (int x = x0; x <= x1; x++) {
							float px = x + 0.5f, py = y + 0.5f;
							float b1 = ((px - s[0].x) * (s[2].y - s[0].y) - (s[2].x - s[0].x) * (py - s[0].y)) / area;
							float b2 = ((s[1].x - s[0].x) * (py - s[0].y) - (px - s[0].x) * (s[1].y - s[0].y)) / area;
							float b0 = 1 - b1 - b2;
							// Shared edges belong to one triangle only.
							if (b0 < 0 || b1 < 0 || b2 < 0 || (k > 2 && b2 == 0)) continue;
							float inv = b0 / s[0].depth + b1 / s[1].depth + b2 / s[2].depth, z = 1 / inv;
							auto along = [&](float a, float b, float c) { return (b0 * a / s[0].depth + b1 * b / s[1].depth + b2 * c / s[2].depth) * z; };
							size_t i = (size_t)y * w + x;
							// Solid distances run along the ray, quad depths along the view axis.
							float nx = (px - w * 0.5f) * pixel, ny = (py - h * 0.5f) * pixel;
							if (z * std::sqrt(1 + nx * nx + ny * ny) - q->zOffset > hdr.depth[i]) continue;
							float share = along(s[0].along, s[1].along, s[2].along);
							Vec3 c = toLinear(mix(q->color[0], q->color[1], share));
							float a = mix(q->alpha[0], q->alpha[1], share);
							if (q->image) {
								float u = along(s[0].u, s[1].u, s[2].u), v = along(s[0].v, s[1].v, s[2].v), texel[4];
								u -= std::floor(u), v -= std::floor(v);
								float spread = std::sqrt(std::fabs(area));
								q->image->sample(u, v, q->image->w / std::max(1.0f, spread), texel);
								c = c * toLinear(Vec3(texel[0], texel[1], texel[2])), a *= texel[3];
							}
							if (a <= 0) continue;
							c = mix(c, c * ambient, q->influence);
							float* out = &hdr.rgba[i * 4];
							float keep = 1 - a * (1 - q->emission);
							for (int n = 0; n < 3; n++) out[n] = out[n] * keep + c[n] * a;
							out[3] = std::max(out[3], a + out[3] * (1 - a));
						}
				}
			}
		}
	});
}

// ---------------------------------------------------------------------------------------------------- blurs

static void gaussian(std::vector<float>& image, int w, int h, float sigma) {
	int reach = std::max(1, (int)std::ceil(sigma * 2.6f));
	std::vector<float> weight(reach + 1), other(image.size());
	float total = 0;
	for (int i = 0; i <= reach; i++) weight[i] = std::exp(-i * i / (2 * sigma * sigma)), total += i ? weight[i] * 2 : weight[i];
	for (float& x : weight) x /= total;
	for (int pass = 0; pass < 2; pass++) {
		int dx = pass ? 0 : 1, dy = pass ? 1 : 0;
		parallel(h, [&](int y) {
			for (int x = 0; x < w; x++)
				for (int c = 0; c < 3; c++) {
					float sum = 0;
					for (int k = -reach; k <= reach; k++) {
						int px = std::clamp(x + k * dx, 0, w - 1), py = std::clamp(y + k * dy, 0, h - 1);
						sum += image[(size_t)(py * w + px) * 3 + c] * weight[std::abs(k)];
					}
					other[(size_t)(y * w + x) * 3 + c] = sum;
				}
		});
		image.swap(other);
	}
}

// A wide blur worked out on a smaller copy. Returns a full-size image.
static std::vector<float> wideBlur(const std::vector<float>& image, int w, int h, float sigma) {
	int f = std::max(1, (int)(sigma / 2.5f));
	int sw = (w + f - 1) / f, sh = (h + f - 1) / f;
	std::vector<float> small((size_t)sw * sh * 3, 0);
	parallel(sh, [&](int y) {
		for (int x = 0; x < sw; x++) {
			float sum[3] = {};
			int n = 0;
			for (int py = y * f; py < std::min(h, y * f + f); py++)
				for (int px = x * f; px < std::min(w, x * f + f); px++, n++)
					for (int c = 0; c < 3; c++) sum[c] += image[(size_t)(py * w + px) * 3 + c];
			for (int c = 0; c < 3; c++) small[(size_t)(y * sw + x) * 3 + c] = sum[c] / n;
		}
	});
	gaussian(small, sw, sh, std::max(0.6f, sigma / f));
	if (f == 1) return small;
	std::vector<float> out(image.size());
	parallel(h, [&](int y) {
		float fy = (y + 0.5f) / f - 0.5f;
		int y0 = (int)std::floor(fy);
		fy -= y0;
		for (int x = 0; x < w; x++) {
			float fx = (x + 0.5f) / f - 0.5f;
			int x0 = (int)std::floor(fx);
			fx -= x0;
			for (int c = 0; c < 3; c++) {
				auto at = [&](int a, int b) { return small[(size_t)(std::clamp(b, 0, sh - 1) * sw + std::clamp(a, 0, sw - 1)) * 3 + c]; };
				out[(size_t)(y * w + x) * 3 + c] = mix(mix(at(x0, y0), at(x0 + 1, y0), fx), mix(at(x0, y0 + 1), at(x0 + 1, y0 + 1), fx), fy);
			}
		}
	});
	return out;
}

// ---------------------------------------------------------------------------------------------------- finishing

// Bright light rolls off towards white instead of clipping.
static float toneCurve(float x) {
	const float KNEE = 0.62f;
	return x < KNEE ? std::max(x, 0.0f) : KNEE + (1 - KNEE) * (1 - std::exp(-(x - KNEE) / (1 - KNEE)));
}

void finish(const Picture& pic, Canvas& hdr, const std::vector<float>& glow) {
	int w = hdr.w, h = hdr.h;
	size_t count = (size_t)w * h;
	const Post& post = pic.post;
	if (!pic.viewport) {
		auto colors = [&] {
			std::vector<float> c(count * 3);
			for (size_t i = 0; i < count; i++)
				for (int k = 0; k < 3; k++) c[i * 3 + k] = hdr.rgba[i * 4 + k];
			return c;
		};
		// Effect sizes are pixels on a 1080-line screen.
		float unit = h / 1080.0f;
		if (post.focus) {
			std::vector<float> soft = wideBlur(colors(), w, h, 9 * unit);
			for (size_t i = 0; i < count; i++) {
				float d = std::min(hdr.depth[i], 5000.0f), off = std::fabs(d - post.focusDistance) - post.focusRange;
				float a = clamp01(off / 40) * (d < post.focusDistance ? post.nearBlur : post.farBlur);
				for (int k = 0; k < 3; k++) hdr.rgba[i * 4 + k] = mix(hdr.rgba[i * 4 + k], soft[i * 3 + k], a);
			}
		}
		if (post.blur > 0) {
			std::vector<float> soft = wideBlur(colors(), w, h, std::max(0.4f, post.blur * 0.5f * unit));
			for (size_t i = 0; i < count; i++)
				for (int k = 0; k < 3; k++) hdr.rgba[i * 4 + k] = soft[i * 3 + k];
		}
		// Neon always carries a small halo.
		bool lit = false;
		for (float g : glow)
			if (g > 0) {
				lit = true;
				break;
			}
		if (lit) {
			std::vector<float> near = wideBlur(glow, w, h, 5 * unit), far = wideBlur(glow, w, h, 18 * unit);
			for (size_t i = 0; i < count; i++)
				for (int k = 0; k < 3; k++) hdr.rgba[i * 4 + k] += near[i * 3 + k] * 0.16f + far[i * 3 + k] * 0.12f;
		}
		if (post.bloomIntensity > 0) {
			std::vector<float> bright(count * 3);
			for (size_t i = 0; i < count; i++) {
				Vec3 c(hdr.rgba[i * 4], hdr.rgba[i * 4 + 1], hdr.rgba[i * 4 + 2]);
				c += Vec3(glow[i * 3], glow[i * 3 + 1], glow[i * 3 + 2]) * 1.5f;
				float level = std::max(c.x, std::max(c.y, c.z)), over = std::max(0.0f, level - post.bloomThreshold);
				c = c * (level > 0 ? over / level : 0);
				for (int k = 0; k < 3; k++) bright[i * 3 + k] = c[k];
			}
			std::vector<float> soft = wideBlur(bright, w, h, std::max(1.0f, post.bloomSize * 0.6f * unit));
			for (size_t i = 0; i < count; i++)
				for (int k = 0; k < 3; k++) hdr.rgba[i * 4 + k] += soft[i * 3 + k] * post.bloomIntensity * 0.6f;
		}
	}
	float exposure = pic.viewport ? 1 : std::pow(2.0f, pic.env.exposure);
	parallel(h, [&](int y) {
		for (int x = 0; x < w; x++) {
			float* px = &hdr.rgba[((size_t)y * w + x) * 4];
			Vec3 c(px[0], px[1], px[2]);
			float a = clamp01(px[3]);
			if (pic.viewport) {
				if (a > 0) c = clamp01(toDisplay(vmax(c / a, Vec3(0.0f)))) * a;
			} else {
				c = c * exposure;
				c = toDisplay(Vec3(toneCurve(c.x), toneCurve(c.y), toneCurve(c.z)));
				for (const Post::Grade& g : post.grades) {
					c = (c - Vec3(0.5f)) * (1 + g.contrast) + Vec3(0.5f + g.brightness);
					float grey = luma(c);
					c = clamp01((Vec3(grey) + (c - Vec3(grey)) * (1 + g.saturation)) * g.tint);
				}
				a = 1;
			}
			px[0] = c.x, px[1] = c.y, px[2] = c.z, px[3] = a;
		}
	});
}
