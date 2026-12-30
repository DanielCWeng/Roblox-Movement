// The scene file: what lib/Export.luau writes and this program draws.
#pragma once
#include <functional>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

#include "json.h"
#include "vmath.h"

enum class Shape { Box, Ball, Cylinder, Wedge, CornerWedge, RoundedBox, Ellipsoid, Head, Mesh };

struct Bitmap {
	int w = 0, h = 0;
	std::vector<float> rgba;	 // colour not premultiplied, display space
	std::vector<Bitmap> smaller; // half, quarter, ...
	void resize(int width, int height) { w = width, h = height, rgba.assign((size_t)w * h * 4, 0.0f); }
	void buildSmaller();
	void sample(float u, float v, float footprint, float out[4]) const; // footprint in texels
};

struct Triangles {
	std::vector<Vec3> points, normals;
	std::vector<Vec3> colors; // per point, optional
	std::vector<int> index;
	struct Node {
		Vec3 lo, hi;
		int left = -1, first = 0, count = 0;
	};
	std::vector<Node> nodes;
	std::vector<int> order;
	void build();
};

struct Decal {
	int face; // 0 +X, 1 -X, 2 +Y, 3 -Y, 4 +Z (back), 5 -Z (front)
	const Bitmap* image;
	Vec3 color;
	float alpha;
	float tileU, tileV, offsetU, offsetV; // studs per tile; 0 = stretched over the face
	float lit;							  // 1 = shaded like the part, 0 = shown as is
};

struct Part {
	Shape shape;
	std::string material;
	int materialId = 0;
	Vec3 color, half;
	float transparency, reflectance;
	bool shadow;
	Frame frame;
	int id;
	float rounding;
	const Triangles* mesh = nullptr;
	std::vector<Decal> decals;
	Vec3 lo, hi;
};

struct Light {
	int kind; // 0 point, 1 spot, 2 surface
	Vec3 position, direction, color;
	float range, brightness, cosAngle;
	bool shadows;
};

struct Quad {
	Vec3 corner[4];
	float u[4], v[4];
	Vec3 color[2]; // start and end of the quad (corners 0,1 and 2,3)
	float alpha[2];
	const Bitmap* image;
	float emission; // LightEmission: 1 adds light, 0 covers
	float influence;
	float zOffset;
	float depth = 0;
};

struct Overlay { // highlights and handle adornments: flat colour over a set of solids
	std::vector<Part> parts;
	Vec3 fill, outline;
	float fillAlpha, outlineAlpha;
	bool onTop;
};

struct Environment {
	float clock = 14, latitude = 0, brightness = 3, exposure = 0, envDiffuse = 1, envSpecular = 1;
	Vec3 ambient{0.27f, 0.27f, 0.27f}, outdoor{0.5f, 0.5f, 0.5f}, shiftTop, shiftBottom;
	bool shadows = true;
	bool atmosphere = false;
	float density = 0, offset = 0, glare = 0, haze = 0;
	Vec3 airColor, airDecay;
	float fogStart = 0, fogEnd = 100000;
	Vec3 fogColor;
	bool skyBox = true;
	float stars = 1;
	float clouds = 0.35f;
	bool studio = false; // light from `sun` instead of the time of day
	Vec3 sun;
};

struct Post {
	struct Grade {
		float brightness, contrast, saturation;
		Vec3 tint;
	};
	std::vector<Grade> grades;
	float bloomIntensity = 0, bloomSize = 24, bloomThreshold = 1.5f;
	float blur = 0;
	bool focus = false;
	float focusDistance = 0, focusRange = 0, nearBlur = 0, farBlur = 0;
};

struct Picture {
	int w, h, samples;
	Frame camera;
	float fov;
	bool viewport = false; // a ViewportFrame: own light, transparent background, no post effects
	Vec3 viewAmbient, viewLight, viewDirection;
	Environment env;
	Post post;
	std::vector<Part> parts;
	std::vector<Light> lights;
	std::vector<Quad> quads;
	std::vector<Overlay> overlays;
	const Json* gui = nullptr;
	std::vector<std::unique_ptr<Bitmap>> screens; // drawn SurfaceGuis
	bool backdrop = false; // plain studio backdrop instead of the sky
	Vec3 backdropColor;
};

struct Canvas { // a finished picture in display space
	int w = 0, h = 0;
	std::vector<float> rgba; // premultiplied
	std::vector<float> depth;
};

struct Assets {
	std::unordered_map<std::string, std::unique_ptr<Bitmap>> images;
	std::unordered_map<std::string, std::unique_ptr<Triangles>> meshes;
	std::string assetFolder;
	const Bitmap* image(const std::string& name);
};

std::unique_ptr<Picture> readPicture(const Json& j, Assets& assets, const std::vector<Canvas>& done);
Canvas renderPicture(const Picture& p);

// post.cpp
void drawQuads(const Picture& p, Canvas& hdr);
void finish(const Picture& p, Canvas& hdr, const std::vector<float>& glow);

// gui.cpp
void loadFonts(const std::string& folder);
void writeMetrics(const std::string& path);
void drawGui(const Json& ops, Canvas& canvas, Assets& assets, const std::vector<Canvas>& done);
void drawLabel(Canvas& canvas, float x, float y, float size, const std::string& text, Vec3 color);
void parallel(int count, const std::function<void(int)>& fn);
