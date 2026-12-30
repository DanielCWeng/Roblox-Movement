// Vectors, frames and small helpers.
#pragma once
#include <algorithm>
#include <cmath>
#include <cstdint>

struct Vec3 {
	float x = 0, y = 0, z = 0;
	Vec3() = default;
	Vec3(float a, float b, float c) : x(a), y(b), z(c) {}
	explicit Vec3(float a) : x(a), y(a), z(a) {}
	Vec3 operator+(Vec3 o) const { return {x + o.x, y + o.y, z + o.z}; }
	Vec3 operator-(Vec3 o) const { return {x - o.x, y - o.y, z - o.z}; }
	Vec3 operator*(Vec3 o) const { return {x * o.x, y * o.y, z * o.z}; }
	Vec3 operator*(float s) const { return {x * s, y * s, z * s}; }
	Vec3 operator/(float s) const { return *this * (1 / s); }
	Vec3 operator-() const { return {-x, -y, -z}; }
	Vec3& operator+=(Vec3 o) { return *this = *this + o; }
	Vec3& operator*=(Vec3 o) { return *this = *this * o; }
	Vec3& operator*=(float s) { return *this = *this * s; }
	float operator[](int i) const { return i == 0 ? x : i == 1 ? y : z; }
	float& operator[](int i) { return i == 0 ? x : i == 1 ? y : z; }
};
inline Vec3 operator*(float s, Vec3 v) { return v * s; }
inline float dot(Vec3 a, Vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
inline Vec3 cross(Vec3 a, Vec3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
inline float length(Vec3 v) { return std::sqrt(dot(v, v)); }
inline Vec3 normalize(Vec3 v) {
	float l = length(v);
	return l > 1e-12f ? v / l : Vec3(0, 1, 0);
}
inline Vec3 vmin(Vec3 a, Vec3 b) { return {std::min(a.x, b.x), std::min(a.y, b.y), std::min(a.z, b.z)}; }
inline Vec3 vmax(Vec3 a, Vec3 b) { return {std::max(a.x, b.x), std::max(a.y, b.y), std::max(a.z, b.z)}; }
inline Vec3 vabs(Vec3 a) { return {std::fabs(a.x), std::fabs(a.y), std::fabs(a.z)}; }
inline Vec3 mix(Vec3 a, Vec3 b, float t) { return a + (b - a) * t; }
inline float mix(float a, float b, float t) { return a + (b - a) * t; }
inline float clamp01(float x) { return x < 0 ? 0 : x > 1 ? 1 : x; }
inline Vec3 clamp01(Vec3 v) { return {clamp01(v.x), clamp01(v.y), clamp01(v.z)}; }
inline float smooth(float a, float b, float x) {
	float t = clamp01((x - a) / (b - a));
	return t * t * (3 - 2 * t);
}
inline float luma(Vec3 c) { return 0.2126f * c.x + 0.7152f * c.y + 0.0722f * c.z; }
inline float toLinear(float c) { return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f); }
inline Vec3 toLinear(Vec3 c) { return {toLinear(c.x), toLinear(c.y), toLinear(c.z)}; }
inline float toDisplay(float c) { return c <= 0.0031308f ? c * 12.92f : 1.055f * std::pow(c, 1 / 2.4f) - 0.055f; }
inline Vec3 toDisplay(Vec3 c) { return {toDisplay(c.x), toDisplay(c.y), toDisplay(c.z)}; }

// Position plus rotation, like a CFrame. `r` holds the rows of the rotation matrix.
struct Frame {
	Vec3 p, r0{1, 0, 0}, r1{0, 1, 0}, r2{0, 0, 1};
	Vec3 dirToWorld(Vec3 v) const { return {dot(r0, v), dot(r1, v), dot(r2, v)}; }
	Vec3 dirToLocal(Vec3 v) const { return r0 * v.x + r1 * v.y + r2 * v.z; }
	Vec3 toWorld(Vec3 v) const { return dirToWorld(v) + p; }
	Vec3 toLocal(Vec3 v) const { return dirToLocal(v - p); }
	Vec3 right() const { return {r0.x, r1.x, r2.x}; }
	Vec3 up() const { return {r0.y, r1.y, r2.y}; }
	Vec3 back() const { return {r0.z, r1.z, r2.z}; }
};

// Cheap repeatable noise.
inline uint32_t hash(uint32_t x) {
	x ^= x >> 16, x *= 0x7feb352d, x ^= x >> 15, x *= 0x846ca68b, x ^= x >> 16;
	return x;
}
inline float hashf(int x, int y, int z) { return (hash((uint32_t)x * 73856093u ^ (uint32_t)y * 19349663u ^ (uint32_t)z * 83492791u) & 0xffffff) / 16777216.0f; }
inline float noise(Vec3 p) {
	int x = (int)std::floor(p.x), y = (int)std::floor(p.y), z = (int)std::floor(p.z);
	float fx = p.x - x, fy = p.y - y, fz = p.z - z;
	fx = fx * fx * (3 - 2 * fx), fy = fy * fy * (3 - 2 * fy), fz = fz * fz * (3 - 2 * fz);
	auto h = [&](int a, int b, int c) { return hashf(x + a, y + b, z + c); };
	return mix(mix(mix(h(0, 0, 0), h(1, 0, 0), fx), mix(h(0, 1, 0), h(1, 1, 0), fx), fy),
			   mix(mix(h(0, 0, 1), h(1, 0, 1), fx), mix(h(0, 1, 1), h(1, 1, 1), fx), fy), fz);
}
inline float fbm(Vec3 p, int octaves) {
	float sum = 0, amp = 0.5f;
	for (int i = 0; i < octaves; i++) {
		sum += noise(p) * amp;
		p = p * 2.03f + Vec3(17.1f, 3.7f, 9.2f);
		amp *= 0.5f;
	}
	return sum / (1 - std::pow(0.5f, (float)octaves));
}

struct Random {
	uint32_t state;
	explicit Random(uint32_t seed) : state(hash(seed) | 1) {}
	float next() {
		state ^= state << 13, state ^= state >> 17, state ^= state << 5;
		return (state & 0xffffff) / 16777216.0f;
	}
};
