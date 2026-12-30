// Reads a scene file into a Picture, and draws the few textures that ship with the engine.
#include "scene.h"

#include <cstdio>

#include "materials.h"
#include "vendor/stb_image.h"

static Vec3 vec(const Json& j, Vec3 fallback = Vec3()) { return j.size() >= 3 ? Vec3(j[0].num(), j[1].num(), j[2].num()) : fallback; }

static Frame frame(const Json& j) {
	Frame f;
	if (j.size() < 12) return f;
	f.p = vec(j);
	f.r0 = Vec3(j[3].num(), j[4].num(), j[5].num());
	f.r1 = Vec3(j[6].num(), j[7].num(), j[8].num());
	f.r2 = Vec3(j[9].num(), j[10].num(), j[11].num());
	return f;
}

// ---------------------------------------------------------------------------------------------------- bitmaps

void Bitmap::buildSmaller() {
	smaller.clear();
	const Bitmap* from = this;
	std::vector<Bitmap> levels;
	while (from->w > 1 || from->h > 1) {
		Bitmap next;
		next.resize(std::max(1, from->w / 2), std::max(1, from->h / 2));
		for (int y = 0; y < next.h; y++)
			for (int x = 0; x < next.w; x++) {
				float sum[4] = {}, *out = &next.rgba[(size_t)(y * next.w + x) * 4];
				for (int k = 0; k < 4; k++) {
					const float* c = &from->rgba[(size_t)(std::min(from->h - 1, y * 2 + (k >> 1)) * from->w + std::min(from->w - 1, x * 2 + (k & 1))) * 4];
					for (int i = 0; i < 3; i++) sum[i] += c[i] * c[3];
					sum[3] += c[3];
				}
				for (int i = 0; i < 3; i++) out[i] = sum[3] > 0 ? sum[i] / sum[3] : 0;
				out[3] = sum[3] / 4;
			}
		levels.push_back(std::move(next));
		from = &levels.back();
	}
	smaller = std::move(levels);
}

void Bitmap::sample(float u, float v, float footprint, float out[4]) const {
	const Bitmap* b = this;
	int level = footprint > 1 ? (int)std::lround(std::log2(footprint)) : 0;
	if (level > 0 && !smaller.empty()) b = &smaller[std::min((size_t)level, smaller.size()) - 1];
	float x = clamp01(u) * b->w - 0.5f, y = clamp01(v) * b->h - 0.5f;
	int x0 = (int)std::floor(x), y0 = (int)std::floor(y);
	float fx = x - x0, fy = y - y0, sum[4] = {};
	for (int k = 0; k < 4; k++) {
		int px = std::clamp(x0 + (k & 1), 0, b->w - 1), py = std::clamp(y0 + (k >> 1), 0, b->h - 1);
		const float* c = &b->rgba[(size_t)(py * b->w + px) * 4];
		float weight = ((k & 1) ? fx : 1 - fx) * ((k >> 1) ? fy : 1 - fy);
		for (int i = 0; i < 3; i++) sum[i] += c[i] * c[3] * weight;
		sum[3] += c[3] * weight;
	}
	for (int i = 0; i < 3; i++) out[i] = sum[3] > 1e-6f ? sum[i] / sum[3] : 0;
	out[3] = sum[3];
}

template <class F> static std::unique_ptr<Bitmap> paint(int size, F at) {
	auto b = std::make_unique<Bitmap>();
	b->resize(size, size);
	for (int y = 0; y < size; y++)
		for (int x = 0; x < size; x++) {
			float c[4] = {1, 1, 1, 0};
			at((x + 0.5f) / size * 2 - 1, (y + 0.5f) / size * 2 - 1, c);
			for (int i = 0; i < 4; i++) b->rgba[(size_t)(y * size + x) * 4 + i] = clamp01(c[i]);
		}
	b->buildSmaller();
	return b;
}

// Our own drawings of the textures every Roblox client has on disk; shapes only, no engine files.
static std::unique_ptr<Bitmap> builtIn(const std::string& name) {
	auto has = [&](const char* part) { return name.find(part) != std::string::npos; };
	if (has("sparkles") || has("fire_sparks"))
		return paint(64, [](float x, float y, float* c) {
			// A soft dot with a four-pointed glint.
			float r = std::sqrt(x * x + y * y), ray = std::exp(-std::fabs(x) * 26) * (1 - std::fabs(y)) + std::exp(-std::fabs(y) * 26) * (1 - std::fabs(x));
			c[3] = (std::exp(-r * r * 26) * 1.3f + ray * 0.8f) * smooth(1, 0.7f, r);
		});
	if (has("smoke"))
		return paint(128, [](float x, float y, float* c) {
			float r = std::sqrt(x * x + y * y), n = fbm(Vec3(x * 2.4f + 7, y * 2.4f + 3, 1.5f), 5);
			c[3] = smooth(0.95f, 0.1f, r + (n - 0.5f) * 0.9f) * 0.75f;
			c[0] = c[1] = c[2] = 0.8f + 0.2f * n;
		});
	if (has("fire"))
		return paint(128, [](float x, float y, float* c) {
			float r = std::sqrt(x * x + y * y), n = fbm(Vec3(x * 3 + 2, y * 3 + 5, 4), 5);
			float heat = smooth(0.95f, 0, r + (n - 0.5f) * 0.8f);
			c[3] = heat, c[1] = 0.35f + 0.6f * heat, c[2] = 0.1f + 0.5f * heat * heat;
		});
	if (has("face"))
		return paint(128, [](float x, float y, float* c) {
			// The default smile: two tall eyes and a thin grin.
			float ink = 0;
			for (float side : {-1.0f, 1.0f}) {
				float ex = (x - side * 0.26f) / 0.075f, ey = (y + 0.2f) / 0.16f;
				ink = std::max(ink, smooth(1.12f, 0.9f, std::sqrt(ex * ex + ey * ey)));
			}
			float r = std::hypot(x, y - 0.02f), low = smooth(0.16f, 0.24f, y);
			ink = std::max(ink, smooth(0.055f, 0.03f, std::fabs(r - 0.43f)) * low);
			c[0] = c[1] = c[2] = 0.07f, c[3] = ink;
		});
	if (has("whiteGlow") || has("glow") || has("Glow") || has("shadow"))
		return paint(64, [](float x, float y, float* c) { c[3] = std::exp(-(x * x + y * y) * 4) * smooth(1, 0.8f, std::hypot(x, y)); });
	return nullptr;
}

const Bitmap* Assets::image(const std::string& name) {
	if (name.empty()) return nullptr;
	auto it = images.find(name);
	if (it != images.end()) return it->second.get();
	std::unique_ptr<Bitmap> b;
	if (!assetFolder.empty()) {
		// <assets>/<id>.png stands in for rbxassetid://<id>.
		std::string id = name.substr(name.find_last_of("/=") + 1);
		for (const char* end : {"", ".png", ".jpg"}) {
			int w, h, n;
			unsigned char* data = stbi_load((assetFolder + "/" + id + end).c_str(), &w, &h, &n, 4);
			if (!data) continue;
			b = std::make_unique<Bitmap>();
			b->resize(w, h);
			for (size_t i = 0; i < b->rgba.size(); i++) b->rgba[i] = data[i] / 255.0f;
			b->buildSmaller();
			stbi_image_free(data);
			break;
		}
	}
	if (!b) b = builtIn(name);
	return (images[name] = std::move(b)).get();
}

// ---------------------------------------------------------------------------------------------------- picture

static Shape shapeNamed(const std::string& s) {
	static const std::unordered_map<std::string, Shape> names = {
		{"Box", Shape::Box}, {"Ball", Shape::Ball}, {"Cylinder", Shape::Cylinder}, {"Wedge", Shape::Wedge}, {"CornerWedge", Shape::CornerWedge},
		{"RoundedBox", Shape::RoundedBox}, {"Ellipsoid", Shape::Ellipsoid}, {"Head", Shape::Head}, {"Mesh", Shape::Mesh}};
	auto it = names.find(s);
	return it == names.end() ? Shape::Box : it->second;
}

static Part readPart(const Json& j, Assets& assets, const std::vector<std::unique_ptr<Bitmap>>& screens) {
	Part p;
	p.shape = shapeNamed(j["s"].str("Box"));
	p.material = j["m"].str("Plastic");
	p.materialId = materialId(p.material);
	p.color = vec(j["c"], Vec3(0.64f));
	p.half = vmax(vec(j["z"], Vec3(1.0f)) * 0.5f, Vec3(0.0005f));
	p.transparency = j["t"].num();
	p.reflectance = j["r"].num();
	p.shadow = j["cs"].flag(true);
	p.frame = frame(j["f"]);
	p.id = 0;
	float thin = std::min(p.half.x, std::min(p.half.y, p.half.z));
	p.rounding = std::min(j["rd"].num(0.12f), thin * 0.95f);
	if (p.shape == Shape::Mesh) {
		auto it = assets.meshes.find(j["mesh"].str());
		if (it == assets.meshes.end()) p.shape = Shape::Box;
		else p.mesh = it->second.get();
	}
	for (const Json& d : j["decals"].items) {
		Decal decal;
		decal.face = (int)d["face"].num();
		decal.image = d["screen"].present() ? screens.at((size_t)d["screen"].num()).get() : assets.image(d["img"].str());
		decal.color = vec(d["c"], Vec3(1.0f));
		decal.alpha = d["a"].num(1);
		const Json& tile = d["tile"];
		decal.tileU = tile[0].num(), decal.tileV = tile[1].num(), decal.offsetU = tile[2].num(), decal.offsetV = tile[3].num();
		decal.lit = d["lit"].num(1);
		p.decals.push_back(decal);
	}
	Vec3 e(dot(vabs(p.frame.r0), p.half), dot(vabs(p.frame.r1), p.half), dot(vabs(p.frame.r2), p.half));
	p.lo = p.frame.p - e - Vec3(1e-3f), p.hi = p.frame.p + e + Vec3(1e-3f);
	return p;
}

static Environment readEnvironment(const Json& j) {
	Environment e;
	e.clock = j["clock"].num(14), e.latitude = j["latitude"].num(0), e.brightness = j["brightness"].num(3), e.exposure = j["exposure"].num(0);
	e.envDiffuse = j["envDiffuse"].num(1), e.envSpecular = j["envSpecular"].num(1);
	e.ambient = vec(j["ambient"], e.ambient), e.outdoor = vec(j["outdoor"], e.outdoor);
	e.shiftTop = vec(j["shiftTop"]), e.shiftBottom = vec(j["shiftBottom"]);
	e.shadows = j["shadows"].flag(true);
	const Json& air = j["atmosphere"];
	if (air.present()) {
		e.atmosphere = true;
		e.density = air["density"].num(), e.offset = air["offset"].num(), e.glare = air["glare"].num(), e.haze = air["haze"].num();
		e.airColor = vec(air["color"], Vec3(0.78f)), e.airDecay = vec(air["decay"], Vec3(0.42f, 0.44f, 0.49f));
	}
	e.fogStart = j["fogStart"].num(0), e.fogEnd = j["fogEnd"].num(100000), e.fogColor = vec(j["fogColor"], Vec3(0.75f));
	if (j["sun"].present()) e.studio = true, e.sun = normalize(vec(j["sun"]));
	e.stars = j["stars"].num(1), e.clouds = j["clouds"].num(0.35f);
	return e;
}

static Post readPost(const Json& j) {
	Post p;
	for (const Json& g : j["grades"].items) p.grades.push_back({g[0].num(), g[1].num(), g[2].num(), Vec3(g[3].num(1), g[4].num(1), g[5].num(1))});
	const Json& bloom = j["bloom"];
	if (bloom.present()) p.bloomIntensity = bloom[0].num(), p.bloomSize = bloom[1].num(), p.bloomThreshold = bloom[2].num();
	p.blur = j["blur"].num();
	const Json& focus = j["focus"];
	if (focus.present()) p.focus = true, p.focusDistance = focus[0].num(), p.focusRange = focus[1].num(), p.nearBlur = focus[2].num(), p.farBlur = focus[3].num();
	return p;
}

std::unique_ptr<Picture> readPicture(const Json& j, Assets& assets, const std::vector<Canvas>& done) {
	auto pic = std::make_unique<Picture>();
	pic->w = std::max(1, (int)j["w"].num(1280)), pic->h = std::max(1, (int)j["h"].num(720));
	pic->samples = std::clamp((int)j["ss"].num(2), 1, 4);
	pic->camera = frame(j["camera"]["cf"]);
	pic->fov = j["camera"]["fov"].num(70);
	const Json& view = j["viewport"];
	if (view.present()) {
		pic->viewport = true;
		pic->viewAmbient = vec(view["ambient"], Vec3(0.78f)), pic->viewLight = vec(view["light"], Vec3(0.55f));
		pic->viewDirection = normalize(vec(view["direction"], Vec3(-1, -1, -1)));
	}
	if (j["backdrop"].present()) pic->backdrop = true, pic->backdropColor = vec(j["backdrop"]);
	pic->env = readEnvironment(j["env"]);
	pic->post = readPost(j["post"]);
	for (const Json& s : j["screens"].items) {
		// A SurfaceGui is drawn flat first and then shown on its part.
		Canvas c;
		c.w = std::max(1, (int)s["w"].num()), c.h = std::max(1, (int)s["h"].num());
		c.rgba.assign((size_t)c.w * c.h * 4, 0);
		drawGui(s["ops"], c, assets, done);
		auto b = std::make_unique<Bitmap>();
		b->resize(c.w, c.h);
		for (size_t i = 0; i < b->rgba.size(); i += 4) {
			float a = c.rgba[i + 3];
			for (int k = 0; k < 3; k++) b->rgba[i + k] = a > 1e-5f ? c.rgba[i + k] / a : 0;
			b->rgba[i + 3] = a;
		}
		b->buildSmaller();
		pic->screens.push_back(std::move(b));
	}
	for (const Json& p : j["parts"].items) pic->parts.push_back(readPart(p, assets, pic->screens));
	for (const Json& l : j["lights"].items) {
		Light light;
		light.kind = (int)l["k"].num();
		light.position = vec(l["p"]), light.direction = normalize(vec(l["d"], Vec3(0, -1, 0))), light.color = vec(l["c"], Vec3(1.0f));
		light.range = l["r"].num(8), light.brightness = l["b"].num(1), light.shadows = l["sh"].flag();
		light.cosAngle = std::cos(l["a"].num(90) * 3.14159265f / 360);
		pic->lights.push_back(light);
	}
	for (const Json& q : j["quads"].items) {
		Quad quad;
		for (int i = 0; i < 4; i++) {
			quad.corner[i] = Vec3(q["p"][i * 3].num(), q["p"][i * 3 + 1].num(), q["p"][i * 3 + 2].num());
			quad.u[i] = q["uv"][i * 2].num(), quad.v[i] = q["uv"][i * 2 + 1].num();
		}
		for (int i = 0; i < 2; i++) quad.color[i] = Vec3(q["c"][i * 3].num(1), q["c"][i * 3 + 1].num(1), q["c"][i * 3 + 2].num(1)), quad.alpha[i] = q["a"][i].num(1);
		std::string image = q["img"].str();
		quad.image = assets.image(image);
		if (!image.empty() && !quad.image) continue; // a picture that is not on this machine draws nothing
		quad.emission = q["e"].num(), quad.influence = q["inf"].num(), quad.zOffset = q["z"].num();
		pic->quads.push_back(quad);
	}
	for (const Json& o : j["overlays"].items) {
		Overlay overlay;
		for (const Json& p : o["parts"].items) overlay.parts.push_back(readPart(p, assets, pic->screens));
		overlay.fill = vec(o["fill"], Vec3(1, 0, 0)), overlay.outline = vec(o["outline"], Vec3(1.0f));
		overlay.fillAlpha = o["fa"].num(0.5f), overlay.outlineAlpha = o["oa"].num(1), overlay.onTop = o["top"].flag(true);
		pic->overlays.push_back(std::move(overlay));
	}
	if (j["gui"].present()) pic->gui = &j["gui"];
	return pic;
}
