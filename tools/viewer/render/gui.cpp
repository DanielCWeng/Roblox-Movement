// The 2D interface: rounded boxes, strokes, gradients, pictures and text, blended the way the engine blends UI.
#include <cstdio>
#include <dirent.h>
#include <fstream>
#include <map>
#include <set>
#include <sstream>

#include "scene.h"
#define STB_TRUETYPE_IMPLEMENTATION
#include "vendor/stb_truetype.h"

// ---------------------------------------------------------------------------------------------------- fonts

struct Font {
	std::string data;
	stbtt_fontinfo info;
	float ascent, em; // both as shares of the line height
};
static std::map<std::string, Font> fonts;
static std::vector<const Font*> fallbacks;

void loadFonts(const std::string& folder) {
	std::vector<std::string> names;
	if (DIR* dir = opendir(folder.c_str())) {
		while (dirent* e = readdir(dir)) names.push_back(e->d_name);
		closedir(dir);
	}
	for (const std::string& name : names) {
		if (name.size() < 5 || name.substr(name.size() - 4) != ".ttf") continue;
		std::ifstream file(folder + "/" + name, std::ios::binary);
		std::stringstream all;
		all << file.rdbuf();
		Font& font = fonts[name.substr(0, name.size() - 4)];
		font.data = all.str();
		stbtt_InitFont(&font.info, (const unsigned char*)font.data.data(), 0);
		int up, down, gap;
		stbtt_GetFontVMetrics(&font.info, &up, &down, &gap);
		font.ascent = (float)up / (up - down);
		font.em = stbtt_ScaleForPixelHeight(&font.info, 1);
	}
	for (const char* name : {"NotoSansSymbols2-Subset", "NotoSansSymbols-Subset", "NotoSansMath-Subset", "Arimo-Regular"})
		if (fonts.count(name)) fallbacks.push_back(&fonts[name]);
}

static float advance(const Font& f, int glyph) {
	int wide, left;
	stbtt_GetGlyphHMetrics(&f.info, glyph, &wide, &left);
	return wide * f.em;
}

void writeMetrics(const std::string& path) {
	std::ofstream out(path);
	auto list = [&](const Font& f, const std::vector<int>& codes) {
		out << "{";
		bool first = true;
		for (int code : codes) {
			int glyph = stbtt_FindGlyphIndex(&f.info, code);
			if (!glyph) continue;
			out << (first ? "" : ",") << "\"" << code << "\":" << advance(f, glyph);
			first = false;
		}
		out << "}";
	};
	std::vector<int> plain;
	for (int c = 32; c < 0x250; c++) plain.push_back(c);
	for (int c = 0x2010; c < 0x2050; c++) plain.push_back(c);
	for (int c : {0x20AC, 0x2122, 0x2190, 0x2191, 0x2192, 0x2193, 0x2212, 0x221E, 0x2248, 0x2260, 0x2264, 0x2265}) plain.push_back(c);
	out << "{\"fonts\":{";
	bool first = true;
	for (auto& [name, font] : fonts) {
		out << (first ? "" : ",") << "\"" << name << "\":{\"ascent\":" << font.ascent << ",\"advance\":";
		list(font, plain);
		out << "}";
		first = false;
	}
	out << "},\"fallback\":{";
	std::set<int> seen;
	first = true;
	for (const Font* f : fallbacks)
		for (int c = 32; c < 0x1FAFF; c++) {
			if (c > 0x3000 && c < 0x1F000) continue;
			int glyph = stbtt_FindGlyphIndex(&f->info, c);
			if (!glyph || !seen.insert(c).second) continue;
			out << (first ? "" : ",") << "\"" << c << "\":" << advance(*f, glyph);
			first = false;
		}
	out << "}}";
}

// ---------------------------------------------------------------------------------------------------- painting

struct Matrix { // local -> pixels
	float a = 1, b = 0, c = 0, d = 1, e = 0, f = 0; // x' = a x + c y + e, y' = b x + d y + f
	bool plain() const { return a == 1 && b == 0 && c == 0 && d == 1; }
	void apply(float x, float y, float& ox, float& oy) const { ox = a * x + c * y + e, oy = b * x + d * y + f; }
	Matrix inverse() const {
		float det = a * d - b * c;
		Matrix m;
		m.a = d / det, m.b = -b / det, m.c = -c / det, m.d = a / det;
		m.e = -(m.a * e + m.c * f), m.f = -(m.b * e + m.d * f);
		return m;
	}
};

struct Ink {
	float r = 0, g = 0, b = 0, a = 1;
};
static Ink ink(const Json& j) { return j.size() >= 3 ? Ink{j[0].num(), j[1].num(), j[2].num(), j[3].num(1)} : Ink{1, 1, 1, 1}; }

struct Gradient {
	bool on = false;
	float x, y, w, h, cosine, sine, reach, ox, oy;
	std::vector<std::pair<float, Ink>> stops;
	Ink at(float px, float py) const {
		// Runs along the rotated direction, stretched so that it always covers the whole box.
		float dx = (px - x) / w - 0.5f - ox, dy = (py - y) / h - 0.5f - oy;
		float t = clamp01(((dx * w) * cosine + (dy * h) * sine) / reach + 0.5f);
		size_t i = 1;
		while (i + 1 < stops.size() && stops[i].first < t) i++;
		if (stops.size() < 2) return stops[0].second;
		const auto &p = stops[i - 1], &q = stops[i];
		float s = q.first > p.first ? clamp01((t - p.first) / (q.first - p.first)) : 1;
		return {mix(p.second.r, q.second.r, s), mix(p.second.g, q.second.g, s), mix(p.second.b, q.second.b, s), mix(p.second.a, q.second.a, s)};
	}
};
static Gradient gradient(const Json& j) {
	Gradient g;
	if (!j.present() || !j["s"].size()) return g;
	g.on = true;
	g.x = j["x"].num(), g.y = j["y"].num(), g.w = std::max(1e-3f, j["w"].num()), g.h = std::max(1e-3f, j["h"].num());
	float turn = j["rot"].num() * 3.14159265f / 180;
	g.cosine = std::cos(turn), g.sine = std::sin(turn);
	g.reach = std::fabs(g.cosine) * g.w + std::fabs(g.sine) * g.h;
	g.ox = j["ox"].num(), g.oy = j["oy"].num();
	for (const Json& s : j["s"].items) g.stops.push_back({s[0].num(), {s[1].num(), s[2].num(), s[3].num(), s[4].num(1)}});
	return g;
}

struct Brush {
	Canvas* canvas;
	const std::vector<float>* depth; // solid scene, for billboards behind walls
	float z = 0;
	int x0, y0, x1, y1; // clip
	Matrix m, back;
	Gradient tint;
	bool turned = false;

	void put(int x, int y, Ink c, float cover) const {
		float a = c.a * cover;
		if (a <= 0) return;
		size_t i = (size_t)y * canvas->w + x;
		if (z > 0 && depth && (*depth)[i] < z) return;
		float* p = &canvas->rgba[i * 4];
		p[0] = p[0] * (1 - a) + c.r * a, p[1] = p[1] * (1 - a) + c.g * a, p[2] = p[2] * (1 - a) + c.b * a, p[3] = p[3] * (1 - a) + a;
	}
	// Calls fn(pixel x, pixel y, local x, local y) for the pixels a local box can touch.
	template <class F> void cover(float bx, float by, float bw, float bh, F fn) const {
		float lx = 1e9f, ly = 1e9f, hx = -1e9f, hy = -1e9f;
		for (int i = 0; i < 4; i++) {
			float px, py;
			m.apply(bx + (i & 1) * bw, by + (i >> 1) * bh, px, py);
			lx = std::min(lx, px), ly = std::min(ly, py), hx = std::max(hx, px), hy = std::max(hy, py);
		}
		int ax = std::max((float)x0, std::floor(lx) - 1), ay = std::max((float)y0, std::floor(ly) - 1);
		int zx = std::min((float)x1, std::ceil(hx) + 1), zy = std::min((float)y1, std::ceil(hy) + 1);
		for (int y = ay; y < zy; y++)
			for (int x = ax; x < zx; x++) {
				float px, py;
				back.apply(x + 0.5f, y + 0.5f, px, py);
				fn(x, y, px, py);
			}
	}
	Ink colored(Ink c, float lx, float ly) const {
		if (!tint.on) return c;
		Ink g = tint.at(lx, ly);
		return {c.r * g.r, c.g * g.g, c.b * g.b, c.a * g.a};
	}
};

// Signed distance to a box with four corner radii (top-left, top-right, bottom-right, bottom-left).
static float boxDistance(float px, float py, float x, float y, float w, float h, const float r[4]) {
	float cx = px - (x + w / 2), cy = py - (y + h / 2);
	float radius = cx < 0 ? (cy < 0 ? r[0] : r[3]) : (cy < 0 ? r[1] : r[2]);
	float qx = std::fabs(cx) - w / 2 + radius, qy = std::fabs(cy) - h / 2 + radius;
	return std::min(std::max(qx, qy), 0.0f) + std::hypot(std::max(qx, 0.0f), std::max(qy, 0.0f)) - radius;
}

static void radii(const Json& op, float w, float h, float r[4]) {
	float most = std::min(w, h) / 2;
	for (int i = 0; i < 4; i++) r[i] = std::min(most, op["r"][i].num());
}

static void drawRect(const Json& op, const Brush& brush) {
	float x = op["x"].num(), y = op["y"].num(), w = op["w"].num(), h = op["h"].num(), r[4];
	if (w <= 0 || h <= 0) return;
	radii(op, w, h, r);
	Ink c = ink(op["c"]);
	brush.cover(x, y, w, h, [&](int px, int py, float lx, float ly) {
		// The unrotated case with sharp corners is an exact pixel overlap.
		float cover = r[0] + r[1] + r[2] + r[3] == 0 && !brush.turned
						  ? clamp01(std::min(lx + 0.5f, x + w) - std::max(lx - 0.5f, x)) * clamp01(std::min(ly + 0.5f, y + h) - std::max(ly - 0.5f, y))
						  : clamp01(0.5f - boxDistance(lx, ly, x, y, w, h, r));
		if (cover > 0) brush.put(px, py, brush.colored(c, lx, ly), cover);
	});
}

static void drawStroke(const Json& op, const Brush& brush) {
	float x = op["x"].num(), y = op["y"].num(), w = op["w"].num(), h = op["h"].num(), r[4], thick = op["thick"].num(1);
	if (w <= 0 || h <= 0 || thick <= 0) return;
	radii(op, w, h, r);
	Ink c = ink(op["c"]);
	float outer[4];
	bool sharp = op["join"].str() == "Miter";
	for (int i = 0; i < 4; i++) outer[i] = r[i] > 0 || !sharp ? r[i] + thick : 0;
	brush.cover(x - thick, y - thick, w + thick * 2, h + thick * 2, [&](int px, int py, float lx, float ly) {
		float inside = clamp01(0.5f - boxDistance(lx, ly, x, y, w, h, r));
		float whole = clamp01(0.5f - boxDistance(lx, ly, x - thick, y - thick, w + thick * 2, h + thick * 2, outer));
		if (whole > inside) brush.put(px, py, brush.colored(c, lx, ly), whole - inside);
	});
}

// One rectangle of a picture stretched over one box.
static void drawPiece(const Brush& brush, const Bitmap* image, Ink c, float x, float y, float w, float h, const float r[4], const float uv[4], const float* tile) {
	if (w <= 0 || h <= 0) return;
	float spanU = tile ? tile[0] : w, spanV = tile ? tile[1] : h;
	float footprint = std::fabs(uv[2] - uv[0]) * image->w / std::max(1.0f, spanU);
	brush.cover(x, y, w, h, [&](int px, int py, float lx, float ly) {
		float cover = clamp01(0.5f - boxDistance(lx, ly, x, y, w, h, r));
		if (cover <= 0) return;
		float u = (lx - x) / spanU, v = (ly - y) / spanV, texel[4];
		if (tile) u -= std::floor(u), v -= std::floor(v);
		image->sample(mix(uv[0], uv[2], u), mix(uv[1], uv[3], v), footprint, texel);
		Ink t = brush.colored(c, lx, ly);
		brush.put(px, py, {t.r * texel[0], t.g * texel[1], t.b * texel[2], t.a * texel[3]}, cover);
	});
}

static void drawImage(const Json& op, const Brush& brush, const Bitmap* image) {
	float x = op["x"].num(), y = op["y"].num(), w = op["w"].num(), h = op["h"].num(), r[4];
	if (w <= 0 || h <= 0 || !image) return;
	radii(op, w, h, r);
	Ink c = ink(op["c"]);
	const Json &rect = op["rect"], &slice = op["slice"];
	float rx = rect[0].num(0), ry = rect[1].num(0), rw = rect[2].num(image->w), rh = rect[3].num(image->h);
	auto uv = [&](float px, float py) { return std::pair<float, float>((rx + px) / image->w, (ry + py) / image->h); };
	std::string fit = op["fit"].str();
	if (slice.present()) {
		float s = op["sliceScale"].num(1), none[4] = {};
		float us[4] = {0, slice[0].num(), slice[2].num(), rw}, vs[4] = {0, slice[1].num(), slice[3].num(), rh};
		float xs[4] = {x, x + us[1] * s, x + w - (rw - us[2]) * s, x + w}, ys[4] = {y, y + vs[1] * s, y + h - (rh - vs[2]) * s, y + h};
		for (int j = 0; j < 3; j++)
			for (int i = 0; i < 3; i++) {
				auto a = uv(us[i], vs[j]), b = uv(us[i + 1], vs[j + 1]);
				float piece[4] = {a.first, a.second, b.first, b.second};
				drawPiece(brush, image, c, xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j], none, piece, nullptr);
			}
		return;
	}
	float u0 = 0, v0 = 0, u1 = rw, v1 = rh;
	if (fit == "Fit") {
		float s = std::min(w / rw, h / rh);
		x += (w - rw * s) / 2, y += (h - rh * s) / 2, w = rw * s, h = rh * s;
	} else if (fit == "Crop") {
		float s = std::max(w / rw, h / rh), cw = w / s, ch = h / s;
		u0 = (rw - cw) / 2, u1 = u0 + cw, v0 = (rh - ch) / 2, v1 = v0 + ch;
	}
	auto a = uv(u0, v0), b = uv(u1, v1);
	float piece[4] = {a.first, a.second, b.first, b.second}, tile[2] = {op["tile"][0].num(), op["tile"][1].num()};
	drawPiece(brush, image, c, x, y, w, h, r, piece, op["tile"].present() ? tile : nullptr);
}

static void drawView(const Json& op, const Brush& brush, const std::vector<Canvas>& done) {
	size_t index = (size_t)op["frame"].num();
	if (index >= done.size()) return;
	const Canvas& from = done[index];
	float x = op["x"].num(), y = op["y"].num(), w = op["w"].num(), h = op["h"].num(), r[4];
	radii(op, w, h, r);
	Ink c = ink(op["c"]);
	brush.cover(x, y, w, h, [&](int px, int py, float lx, float ly) {
		float cover = clamp01(0.5f - boxDistance(lx, ly, x, y, w, h, r));
		int sx = (int)((lx - x) / w * from.w), sy = (int)((ly - y) / h * from.h);
		if (cover <= 0 || sx < 0 || sy < 0 || sx >= from.w || sy >= from.h) return;
		const float* p = &from.rgba[(size_t)(sy * from.w + sx) * 4];
		if (p[3] <= 0) return;
		brush.put(px, py, {p[0] / p[3] * c.r, p[1] / p[3] * c.g, p[2] / p[3] * c.b, p[3] * c.a}, cover);
	});
}

// ---------------------------------------------------------------------------------------------------- text

struct Glyph {
	int w = 0, h = 0, x = 0, y = 0; // offset of the bitmap from the pen position
	std::vector<unsigned char> cover;
	std::vector<unsigned char> field; // distance field for strokes
	int fw = 0, fh = 0, fx = 0, fy = 0;
};
static const int FIELD_PAD = 14;
static const float FIELD_STEP = 8; // field levels per pixel

static Glyph& glyphOf(const Font* font, int index, float size, int shift, bool field) {
	static std::map<std::tuple<const Font*, int, int, int>, Glyph> cache;
	auto [it, fresh] = cache.try_emplace({font, index, (int)std::lround(size * 16), shift});
	Glyph& g = it->second;
	float scale = font->em * size;
	if (fresh) {
		int x1, y1;
		stbtt_GetGlyphBitmapBoxSubpixel(&font->info, index, scale, scale, shift / 4.0f, 0, &g.x, &g.y, &x1, &y1);
		g.w = x1 - g.x, g.h = y1 - g.y;
		if (g.w > 0 && g.h > 0) {
			g.cover.resize((size_t)g.w * g.h);
			stbtt_MakeGlyphBitmapSubpixel(&font->info, g.cover.data(), g.w, g.h, g.w, scale, scale, shift / 4.0f, 0, index);
		}
	}
	if (field && g.field.empty() && g.w > 0) {
		unsigned char* f = stbtt_GetGlyphSDF(&font->info, scale, index, FIELD_PAD, 128, FIELD_STEP, &g.fw, &g.fh, &g.fx, &g.fy);
		if (f) g.field.assign(f, f + g.fw * g.fh), stbtt_FreeSDF(f, nullptr);
	}
	return g;
}

static std::vector<int> decode(const std::string& s) {
	std::vector<int> out;
	for (size_t i = 0; i < s.size();) {
		unsigned char c = s[i];
		int n = c < 0x80 ? 1 : c < 0xE0 ? 2 : c < 0xF0 ? 3 : 4, code = n == 1 ? c : c & (0xFF >> (n + 1));
		for (int k = 1; k < n && i + k < s.size(); k++) code = code << 6 | (s[i + k] & 0x3F);
		out.push_back(code), i += n;
	}
	return out;
}

static float at(const std::vector<unsigned char>& map, int w, int h, float x, float y) {
	int x0 = (int)std::floor(x), y0 = (int)std::floor(y);
	float fx = x - x0, fy = y - y0;
	auto p = [&](int a, int b) { return a < 0 || b < 0 || a >= w || b >= h ? 0.0f : (float)map[(size_t)b * w + a]; };
	return mix(mix(p(x0, y0), p(x0 + 1, y0), fx), mix(p(x0, y0 + 1), p(x0 + 1, y0 + 1), fx), fy);
}

static void drawRun(const Brush& brush, const std::string& fontName, float size, float x, float y, const std::string& text, Ink c, float stroke) {
	auto named = fonts.find(fontName);
	if (named == fonts.end() || size < 1) return;
	const Font* main = &named->second;
	bool straight = !brush.turned && brush.m.plain();
	for (int code : decode(text)) {
		const Font* font = main;
		int index = stbtt_FindGlyphIndex(&font->info, code);
		for (size_t i = 0; !index && i < fallbacks.size(); i++)
			if ((index = stbtt_FindGlyphIndex(&fallbacks[i]->info, code))) font = fallbacks[i];
		if (!index) {
			// Nothing here can draw this character (emoji, for example): show a box, as wide as the layout assumed.
			float edge = std::max(1.0f, size * 0.05f);
			float r[4] = {};
			brush.cover(x + size * 0.06f, y - size * 0.62f, size * 0.5f, size * 0.62f, [&](int px, int py, float lx, float ly) {
				float d = boxDistance(lx, ly, x + size * 0.06f, y - size * 0.62f, size * 0.5f, size * 0.62f, r);
				if (d < 0 && d > -edge) brush.put(px, py, c, 1);
			});
			x += size * 0.62f;
			continue;
		}
		// Straight text keeps a quarter-pixel pen position; turned text is sampled from the plain bitmap.
		float penX = x + (straight ? brush.m.e : 0), penY = y + (straight ? brush.m.f : 0);
		int shift = straight && !stroke ? (int)std::floor((penX - std::floor(penX)) * 4) : 0;
		Glyph& g = glyphOf(font, index, size, shift, stroke > 0);
		if (g.w > 0 && !stroke) {
			if (straight) {
				int gx = (int)std::floor(penX) + g.x, gy = (int)std::lround(penY) + g.y;
				for (int py = std::max(brush.y0, gy); py < std::min(brush.y1, gy + g.h); py++)
					for (int px = std::max(brush.x0, gx); px < std::min(brush.x1, gx + g.w); px++)
						brush.put(px, py, brush.colored(c, px + 0.5f - brush.m.e, py + 0.5f - brush.m.f), g.cover[(size_t)(py - gy) * g.w + px - gx] / 255.0f);
			} else {
				brush.cover(x + g.x, y + g.y, g.w, g.h, [&](int px, int py, float lx, float ly) {
					brush.put(px, py, brush.colored(c, lx, ly), at(g.cover, g.w, g.h, lx - x - g.x - 0.5f, ly - y - g.y - 0.5f) / 255.0f);
				});
			}
		} else if (g.w > 0 && !g.field.empty()) {
			float reach = std::min(stroke, FIELD_PAD - 1.5f), baseline = straight ? std::round(penY) - brush.m.f : y;
			brush.cover(x + g.fx, baseline + g.fy, g.fw, g.fh, [&](int px, int py, float lx, float ly) {
				float level = at(g.field, g.fw, g.fh, lx - x - g.fx - 0.5f, ly - baseline - g.fy - 0.5f);
				if (level <= 0) return;
				float cover = clamp01((level - 128) / FIELD_STEP + reach + 0.5f);
				brush.put(px, py, brush.colored(c, lx, ly), cover);
			});
		}
		x += advance(*font, index) * size;
	}
}

static void drawText(const Json& op, const Brush& brush) {
	const Json& outline = op["st"];
	if (outline.present())
		for (const Json& run : op["runs"].items) {
			// Strokes of neighbouring letters overlap, so a see-through stroke is drawn on its own layer.
			Ink c = ink(outline["c"]);
			Canvas layer;
			layer.w = brush.canvas->w, layer.h = brush.canvas->h;
			Brush own = brush;
			bool faint = c.a < 0.995f;
			if (faint) layer.rgba.assign(brush.canvas->rgba.size(), 0), own.canvas = &layer;
			drawRun(own, run["f"].str(), run["s"].num(), run["x"].num(), run["y"].num(), run["t"].str(), {c.r, c.g, c.b, 1}, outline["w"].num(1));
			if (faint)
				for (int y = brush.y0; y < brush.y1; y++)
					for (int x = brush.x0; x < brush.x1; x++) {
						const float* p = &layer.rgba[((size_t)y * layer.w + x) * 4];
						if (p[3] > 0) brush.put(x, y, {p[0] / p[3], p[1] / p[3], p[2] / p[3], c.a}, p[3]);
					}
		}
	if (op["only"].flag()) return;
	for (const Json& run : op["runs"].items) {
		Ink c = ink(run["c"]);
		float x = run["x"].num(), y = run["y"].num(), size = run["s"].num(), w = run["w"].num();
		drawRun(brush, run["f"].str(), size, x, y, run["t"].str(), c, 0);
		for (float at : {run["u"].flag() ? 0.12f : -9.0f, run["strike"].flag() ? -0.24f : -9.0f})
			if (at > -9)
				brush.cover(x, y + size * at, w, std::max(1.0f, size * 0.05f), [&](int px, int py, float lx, float ly) {
					float t = std::max(1.0f, size * 0.05f);
					if (lx >= x && lx <= x + w && ly >= y + size * at && ly <= y + size * at + t) brush.put(px, py, c, 1);
				});
	}
}

// ---------------------------------------------------------------------------------------------------- list of operations

void drawGui(const Json& ops, Canvas& canvas, Assets& assets, const std::vector<Canvas>& done) {
	std::vector<Canvas> groups; // open CanvasGroups; each is drawn apart and then laid over what is below
	groups.reserve(64);
	Canvas* target = &canvas;
	for (const Json& op : ops.items) {
		std::string kind = op["k"].str();
		if (kind == "push") {
			Canvas layer;
			layer.w = canvas.w, layer.h = canvas.h;
			layer.rgba.assign((size_t)layer.w * layer.h * 4, 0);
			groups.push_back(std::move(layer));
			target = &groups.back();
			continue;
		}
		Brush brush;
		brush.canvas = target;
		brush.depth = canvas.depth.empty() ? nullptr : &canvas.depth;
		brush.z = op["z"].num(0);
		brush.x0 = 0, brush.y0 = 0, brush.x1 = canvas.w, brush.y1 = canvas.h;
		const Json& clip = op["clip"];
		if (clip.present()) {
			brush.x0 = std::max(0, (int)std::lround(clip[0].num())), brush.y0 = std::max(0, (int)std::lround(clip[1].num()));
			brush.x1 = std::min(canvas.w, (int)std::lround(clip[2].num())), brush.y1 = std::min(canvas.h, (int)std::lround(clip[3].num()));
		}
		const Json& m = op["m"];
		if (m.size() == 6) brush.m = {m[0].num(), m[1].num(), m[2].num(), m[3].num(), m[4].num(), m[5].num()}, brush.turned = !brush.m.plain();
		brush.back = brush.m.inverse();
		brush.tint = gradient(op["g"]);
		if (kind == "pop") {
			Canvas layer = std::move(groups.back());
			groups.pop_back();
			target = groups.empty() ? &canvas : &groups.back();
			brush.canvas = target;
			Ink c = ink(op["c"]);
			float r[4], x = op["x"].num(), y = op["y"].num(), w = op["w"].num(), h = op["h"].num();
			radii(op, w, h, r);
			brush.cover(x, y, w, h, [&](int px, int py, float lx, float ly) {
				const float* p = &layer.rgba[((size_t)py * layer.w + px) * 4];
				if (p[3] <= 0) return;
				float cover = clamp01(0.5f - boxDistance(lx, ly, x, y, w, h, r));
				Ink t = brush.colored(c, lx, ly);
				brush.put(px, py, {p[0] / p[3] * t.r, p[1] / p[3] * t.g, p[2] / p[3] * t.b, p[3] * t.a}, cover);
			});
		} else if (kind == "rect") drawRect(op, brush);
		else if (kind == "stroke") drawStroke(op, brush);
		else if (kind == "img") drawImage(op, brush, assets.image(op["img"].str()));
		else if (kind == "view") drawView(op, brush, done);
		else if (kind == "text") drawText(op, brush);
	}
}

void drawLabel(Canvas& canvas, float x, float y, float size, const std::string& text, Vec3 color) {
	Brush brush;
	brush.canvas = &canvas, brush.depth = nullptr;
	brush.x0 = brush.y0 = 0, brush.x1 = canvas.w, brush.y1 = canvas.h;
	drawRun(brush, "Montserrat-SemiBold", size, x, y, text, {color.x, color.y, color.z, 1}, 0);
}
