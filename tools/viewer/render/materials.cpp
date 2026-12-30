#include "materials.h"

#include <unordered_map>

enum Id {
	SmoothPlastic, Plastic, Neon, Metal, DiamondPlate, CorrodedMetal, Foil, Wood, WoodPlanks, Marble, Granite, Slate, Concrete,
	Brick, Cobblestone, Pebble, Grass, LeafyGrass, Sand, Fabric, Ice, Glass, ForceField, Snow, Ground, Mud, Rock, Basalt, Limestone,
	Pavement, Asphalt, Salt, Sandstone, Glacier, CrackedLava, Cardboard, Carpet, CeramicTiles, ClayRoofTiles, RoofShingles, Leather,
	Plaster, Rubber
};

int materialId(const std::string& name) {
	static const std::unordered_map<std::string, int> ids = {
		{"SmoothPlastic", SmoothPlastic}, {"Plastic", Plastic}, {"Neon", Neon}, {"Metal", Metal}, {"DiamondPlate", DiamondPlate},
		{"CorrodedMetal", CorrodedMetal}, {"Foil", Foil}, {"Wood", Wood}, {"WoodPlanks", WoodPlanks}, {"Marble", Marble},
		{"Granite", Granite}, {"Slate", Slate}, {"Concrete", Concrete}, {"Brick", Brick}, {"Cobblestone", Cobblestone},
		{"Pebble", Pebble}, {"Grass", Grass}, {"LeafyGrass", LeafyGrass}, {"Sand", Sand}, {"Fabric", Fabric}, {"Ice", Ice},
		{"Glass", Glass}, {"ForceField", ForceField}, {"Snow", Snow}, {"Ground", Ground}, {"Mud", Mud}, {"Rock", Rock},
		{"Basalt", Basalt}, {"Limestone", Limestone}, {"Pavement", Pavement}, {"Asphalt", Asphalt}, {"Salt", Salt},
		{"Sandstone", Sandstone}, {"Glacier", Glacier}, {"CrackedLava", CrackedLava}, {"Cardboard", Cardboard}, {"Carpet", Carpet},
		{"CeramicTiles", CeramicTiles}, {"ClayRoofTiles", ClayRoofTiles}, {"RoofShingles", RoofShingles}, {"Leather", Leather},
		{"Plaster", Plaster}, {"Rubber", Rubber}};
	auto it = ids.find(name);
	return it == ids.end() ? SmoothPlastic : it->second;
}

// The two coordinates that run along a face, picked from the dominant axis of the normal.
static void faceUv(Vec3 p, Vec3 n, float& u, float& v) {
	Vec3 a = vabs(n);
	if (a.y >= a.x && a.y >= a.z) u = p.x, v = p.z;
	else if (a.x >= a.z) u = p.z, v = p.y;
	else u = p.x, v = p.y;
}

static Vec3 noiseBump(Vec3 p, float scale, float strength) {
	Vec3 q = p * scale;
	float c = noise(q);
	return Vec3(noise(q + Vec3(0.35f, 0, 0)) - c, noise(q + Vec3(0, 0.35f, 0)) - c, noise(q + Vec3(0, 0, 0.35f)) - c) * -strength;
}

// Rows of blocks: returns 0 in the joint, 1 inside, and a random value per block.
static float blocks(float u, float v, float w, float h, float joint, float& tone, bool stagger) {
	int row = (int)std::floor(v / h);
	if (stagger && (row & 1)) u += w / 2;
	int col = (int)std::floor(u / w);
	float fu = u - col * w, fv = v - row * h;
	float edge = std::min(std::min(fu, w - fu), std::min(fv, h - fv));
	tone = hashf(col, row, 7);
	return smooth(joint * 0.5f, joint, edge);
}

// Distance-based cells for stones.
static float cells(float u, float v, float& tone) {
	int x = (int)std::floor(u), y = (int)std::floor(v);
	float best = 9, second = 9;
	for (int i = -1; i <= 1; i++)
		for (int j = -1; j <= 1; j++) {
			float px = x + i + 0.15f + 0.7f * hashf(x + i, y + j, 1), py = y + j + 0.15f + 0.7f * hashf(x + i, y + j, 2);
			float d = std::hypot(u - px, v - py);
			if (d < best) second = best, best = d, tone = hashf(x + i, y + j, 3);
			else second = std::min(second, d);
		}
	return second - best;
}

Surface surfaceOf(int material, Vec3 color, Vec3 p, Vec3 n, float detail) {
	Surface s;
	s.albedo = color;
	float u, v, tone = 0;
	faceUv(p, n, u, v);
	auto shade = [&](float amount) { s.albedo = color * mix(1.0f, amount, detail); };
	switch (material) {
	case SmoothPlastic:
		s.roughness = 0.45f;
		break;
	case Plastic:
		s.roughness = 0.6f;
		s.bump = noiseBump(p, 9, 0.12f * detail);
		break;
	case Neon:
		s.emission = 1;
		break;
	case Metal:
		s.metal = 0.75f, s.roughness = 0.38f;
		shade(0.9f + 0.2f * noise(Vec3(u * 0.7f, v * 14, 3)));
		s.bump = noiseBump(Vec3(u * 0.5f, v * 12, 0), 1, 0.05f * detail);
		break;
	case DiamondPlate: {
		s.metal = 0.8f, s.roughness = 0.35f;
		float a = u * 2 + v * 2, b = u * 2 - v * 2;
		float fa = std::fabs(a - std::round(a)), fb = std::fabs(b - std::round(b));
		bool flip = (((int)std::round(a) + (int)std::round(b)) & 1) != 0;
		float ridge = flip ? smooth(0.16f, 0.1f, fa) * smooth(0.42f, 0.36f, fb) : smooth(0.16f, 0.1f, fb) * smooth(0.42f, 0.36f, fa);
		shade(0.85f + 0.3f * ridge);
		s.bump = Vec3(ridge, 0, ridge) * (0.25f * detail);
		break;
	}
	case CorrodedMetal: {
		float rust = smooth(0.45f, 0.62f, fbm(p * 0.9f, 4));
		s.metal = 0.6f * (1 - rust), s.roughness = mix(0.45f, 0.9f, rust);
		s.albedo = mix(color, color * Vec3(0.75f, 0.42f, 0.25f), rust * detail);
		s.bump = noiseBump(p, 5, 0.25f * rust * detail);
		break;
	}
	case Foil:
		s.metal = 1, s.roughness = 0.22f;
		s.bump = noiseBump(p, 3.5f, 0.35f * detail) + noiseBump(p, 9, 0.15f * detail);
		break;
	case Wood: {
		float ring = noise(Vec3(u * 0.5f, v * 4, 1)) * 4 + v * 1.2f;
		shade(0.82f + 0.3f * (0.5f + 0.5f * std::sin(ring * 6.28f)) * noise(Vec3(u * 2, v * 20, 5)));
		s.roughness = 0.7f;
		break;
	}
	case WoodPlanks: {
		float in = blocks(u, v, 6, 1, 0.06f, tone, true);
		shade((0.45f + 0.55f * in) * (0.82f + 0.28f * tone) * (0.9f + 0.2f * noise(Vec3(u * 1.5f, v * 18, tone * 40))));
		s.roughness = 0.72f;
		break;
	}
	case Marble: {
		float vein = std::fabs(std::sin((p.x + p.y * 0.7f + p.z) * 0.5f + fbm(p * 0.55f, 4) * 8));
		shade(mix(0.72f, 1.04f, smooth(0.02f, 0.3f, vein)));
		s.roughness = 0.2f;
		break;
	}
	case Granite: {
		float g = noise(p * 14);
		shade(0.75f + 0.5f * g * noise(p * 5));
		s.roughness = 0.5f;
		break;
	}
	case Slate: {
		float layer = fbm(Vec3(u * 0.6f, v * 2.4f, 2), 4);
		shade(0.72f + 0.45f * layer);
		s.bump = noiseBump(Vec3(p.x * 0.7f, p.y * 2, p.z * 0.7f), 2.2f, 0.4f * detail);
		s.roughness = 0.75f;
		break;
	}
	case Concrete: case Plaster: case Pavement: case Asphalt: case Limestone: {
		float rough = material == Asphalt ? 0.45f : material == Plaster ? 0.1f : 0.25f;
		shade(1 - rough * 0.5f + rough * fbm(p * 1.6f, 4) + 0.06f * (noise(p * 12) - 0.5f));
		s.bump = noiseBump(p, 8, 0.12f * detail);
		s.roughness = 0.9f;
		if (material == Pavement) {
			float in = blocks(u, v, 4, 4, 0.08f, tone, false);
			s.albedo = s.albedo * mix(1.0f, (0.6f + 0.4f * in) * (0.92f + 0.12f * tone), detail);
		}
		break;
	}
	case Brick: {
		float in = blocks(u, v, 2, 0.8f, 0.09f, tone, true);
		s.albedo = mix(mix(color, Vec3(0.55f), 0.55f) * 0.9f, color * (0.78f + 0.4f * tone) * (0.9f + 0.2f * noise(p * 6)), in);
		s.albedo = mix(color, s.albedo, detail);
		s.bump = noiseBump(p, 7, 0.15f * detail);
		s.roughness = 0.88f;
		break;
	}
	case Cobblestone: case Pebble: case Rock: case Basalt: {
		float size = material == Cobblestone ? 0.75f : material == Pebble ? 1.6f : 0.35f;
		float gap = cells(u * size, v * size, tone);
		float in = smooth(0.02f, 0.16f, gap);
		shade((0.5f + 0.5f * in) * (0.8f + 0.35f * tone) * (0.88f + 0.24f * noise(p * 4)));
		s.bump = noiseBump(p, 3, 0.3f * detail);
		s.roughness = 0.85f;
		break;
	}
	case Grass: case LeafyGrass: case Ground: case Mud: {
		float g = fbm(p * 1.2f, 3), blade = noise(Vec3(p.x * 22, p.y * 6, p.z * 22));
		shade(0.66f + 0.4f * g + 0.28f * (blade - 0.4f));
		s.bump = noiseBump(p, 12, 0.45f * detail);
		s.roughness = 0.95f;
		break;
	}
	case Sand: case Sandstone: case Salt: case Snow:
		shade(0.86f + 0.16f * fbm(p * 1.1f, 3) + 0.08f * (noise(p * 30) - 0.5f));
		s.bump = noiseBump(p, 4, 0.12f * detail);
		s.roughness = 0.95f;
		break;
	case Fabric: case Carpet: {
		float weave = 0.5f + 0.25f * std::sin(u * 60) + 0.25f * std::sin(v * 60);
		shade(0.82f + 0.24f * mix(0.5f, weave, detail));
		s.roughness = 1;
		break;
	}
	case Leather: case Rubber: case Cardboard:
		shade(0.9f + 0.18f * fbm(p * 3, 3));
		s.bump = noiseBump(p, 10, 0.12f * detail);
		s.roughness = material == Leather ? 0.5f : 0.85f;
		break;
	case CeramicTiles: {
		float in = blocks(u, v, 1, 1, 0.05f, tone, false);
		shade((0.6f + 0.4f * in) * (0.96f + 0.06f * tone));
		s.roughness = 0.18f;
		break;
	}
	case ClayRoofTiles: case RoofShingles: {
		float in = blocks(u, v, 1, 0.9f, 0.08f, tone, true);
		float row = v / 0.9f - std::floor(v / 0.9f);
		shade((0.55f + 0.45f * in) * (0.8f + 0.3f * tone) * (0.75f + 0.35f * row));
		s.roughness = 0.85f;
		break;
	}
	case Ice: case Glacier:
		shade(0.92f + 0.12f * fbm(p * 0.8f, 4));
		s.roughness = 0.12f;
		s.bump = noiseBump(p, 1.6f, 0.08f * detail);
		break;
	case CrackedLava: {
		float gap = cells(u * 0.4f, v * 0.4f, tone);
		float glow = 1 - smooth(0.0f, 0.12f, gap);
		s.albedo = color * (0.25f + 0.2f * noise(p * 3));
		s.emission = glow;
		if (glow > 0.01f) s.albedo = mix(s.albedo, color * Vec3(1.6f, 0.8f, 0.4f), glow);
		break;
	}
	case Glass:
		s.roughness = 0.08f;
		break;
	case ForceField:
		s.emission = 0.6f;
		break;
	}
	return s;
}
