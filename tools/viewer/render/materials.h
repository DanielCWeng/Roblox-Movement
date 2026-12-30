// Believable stand-ins for Roblox's built-in materials, computed from the position on the part (no textures).
#pragma once
#include <string>

#include "vmath.h"

struct Surface {
	Vec3 albedo; // linear
	Vec3 bump;	 // added to the normal, in part space
	float roughness = 0.6f, metal = 0;
	float emission = 0;
	float transparency = 0;
};

int materialId(const std::string& name);
// `p` is the point in part space, `n` the geometric normal in part space, `detail` 0..1 fades fine patterns far away.
Surface surfaceOf(int material, Vec3 color, Vec3 p, Vec3 n, float detail);
