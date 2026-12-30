// Draws the pictures described by a scene file.
//   render <scene.json> --fonts <folder> [--assets <folder>]
//   render --metrics <fonts.json> --fonts <folder>
#include <cstdio>
#include <fstream>
#include <sstream>

#include "scene.h"
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "vendor/stb_image_write.h"
#define STB_IMAGE_IMPLEMENTATION
#include "vendor/stb_image.h"

static void readMeshes(const Json& list, Assets& assets) {
	for (const Json& j : list.items) {
		auto mesh = std::make_unique<Triangles>();
		auto read = [](const Json& from, std::vector<Vec3>& to) {
			for (size_t i = 0; i + 2 < from.size(); i += 3) to.push_back(Vec3(from[i].num(), from[i + 1].num(), from[i + 2].num()));
		};
		read(j["p"], mesh->points), read(j["n"], mesh->normals), read(j["c"], mesh->colors);
		for (const Json& i : j["i"].items) mesh->index.push_back((int)i.number);
		mesh->build();
		assets.meshes[j["name"].str()] = std::move(mesh);
	}
}

static void save(const Canvas& c, const std::string& path) {
	std::vector<unsigned char> bytes((size_t)c.w * c.h * 3);
	for (size_t i = 0; i < (size_t)c.w * c.h; i++)
		for (int k = 0; k < 3; k++) {
			// A little ordered noise hides banding in skies and fades.
			static const float DITHER[4] = {-0.25f, 0.25f, 0.375f, -0.125f};
			float d = DITHER[(i % c.w % 2) + (i / c.w % 2) * 2];
			bytes[i * 3 + k] = (unsigned char)std::clamp(c.rgba[i * 4 + k] * 255 + 0.5f + d, 0.0f, 255.0f);
		}
	stbi_write_png_compression_level = 6;
	if (!stbi_write_png(path.c_str(), c.w, c.h, 3, bytes.data(), c.w * 3)) throw std::runtime_error("cannot write " + path);
}

// Doubles a half-size picture, for quick strips: the interface is still drawn at full size on top.
static Canvas doubled(const Canvas& from, int w, int h) {
	Canvas to;
	to.w = w, to.h = h;
	to.rgba.resize((size_t)w * h * 4), to.depth.resize((size_t)w * h);
	parallel(h, [&](int y) {
		float fy = std::clamp((y + 0.5f) * from.h / h - 0.5f, 0.0f, from.h - 1.0f);
		int y0 = (int)fy, y1 = std::min(y0 + 1, from.h - 1);
		for (int x = 0; x < w; x++) {
			float fx = std::clamp((x + 0.5f) * from.w / w - 0.5f, 0.0f, from.w - 1.0f);
			int x0 = (int)fx, x1 = std::min(x0 + 1, from.w - 1);
			for (int k = 0; k < 4; k++) {
				auto at = [&](int px, int py) { return from.rgba[((size_t)py * from.w + px) * 4 + k]; };
				to.rgba[((size_t)y * w + x) * 4 + k] = mix(mix(at(x0, y0), at(x1, y0), fx - x0), mix(at(x0, y1), at(x1, y1), fx - x0), fy - y0);
			}
			to.depth[(size_t)y * w + x] = from.depth[(size_t)std::lround(fy) * from.w + std::lround(fx)];
		}
	});
	return to;
}

int main(int argc, char** argv) try {
	std::string scene, fonts, metrics, assetFolder;
	for (int i = 1; i < argc; i++) {
		std::string a = argv[i];
		if (a == "--fonts" && i + 1 < argc) fonts = argv[++i];
		else if (a == "--metrics" && i + 1 < argc) metrics = argv[++i];
		else if (a == "--assets" && i + 1 < argc) assetFolder = argv[++i];
		else scene = a;
	}
	loadFonts(fonts);
	if (!metrics.empty()) {
		writeMetrics(metrics);
		return 0;
	}
	std::ifstream file(scene, std::ios::binary);
	std::stringstream all;
	all << file.rdbuf();
	Json root = Json::parse(all.str());
	Assets assets;
	assets.assetFolder = assetFolder;
	readMeshes(root["meshes"], assets);
	std::vector<Canvas> done;
	for (const Json& j : root["frames"].items) {
		if (j["flat"].flag()) { // interface only, on a plain colour
			Canvas c;
			c.w = (int)j["w"].num(), c.h = (int)j["h"].num();
			c.rgba.resize((size_t)c.w * c.h * 4);
			for (size_t i = 0; i < c.rgba.size(); i++) c.rgba[i] = i % 4 == 3 ? 1 : j["flat"].kind == Json::Bool ? 0 : 0.2f;
			drawGui(j["gui"], c, assets, done);
			done.push_back(std::move(c));
			continue;
		}
		auto picture = readPicture(j, assets, done);
		int w = picture->w, h = picture->h;
		bool quick = j["quick"].flag();
		if (quick) picture->w = (w + 1) / 2, picture->h = (h + 1) / 2;
		Canvas c = renderPicture(*picture);
		if (quick) c = doubled(c, w, h);
		if (picture->gui) drawGui(*picture->gui, c, assets, done);
		std::vector<float>().swap(c.depth);
		done.push_back(std::move(c));
	}
	for (const Json& image : root["images"].items) {
		Canvas sheet;
		sheet.w = (int)image["w"].num(), sheet.h = (int)image["h"].num();
		sheet.rgba.assign((size_t)sheet.w * sheet.h * 4, 1);
		const Json& bg = image["bg"];
		for (size_t i = 0; i < sheet.rgba.size(); i++)
			if (i % 4 < 3) sheet.rgba[i] = bg[i % 4].num(0.09f);
		for (const Json& cell : image["cells"].items) {
			const Canvas& from = done.at((size_t)cell["frame"].num());
			int x0 = (int)cell["x"].num(), y0 = (int)cell["y"].num(), w = (int)cell["w"].num(from.w), h = (int)cell["h"].num(from.h);
			for (int y = 0; y < h; y++)
				for (int x = 0; x < w; x++) {
					int px = x + x0, py = y + y0;
					if (px < 0 || py < 0 || px >= sheet.w || py >= sheet.h) continue;
					// Shrinking averages every source pixel under the target one.
					int sx0 = x * from.w / w, sx1 = std::max(sx0 + 1, (x + 1) * from.w / w), sy0 = y * from.h / h, sy1 = std::max(sy0 + 1, (y + 1) * from.h / h);
					float sum[3] = {};
					for (int sy = sy0; sy < sy1; sy++)
						for (int sx = sx0; sx < sx1; sx++)
							for (int k = 0; k < 3; k++) sum[k] += from.rgba[(size_t)(sy * from.w + sx) * 4 + k];
					for (int k = 0; k < 3; k++) sheet.rgba[(size_t)(py * sheet.w + px) * 4 + k] = sum[k] / ((sx1 - sx0) * (sy1 - sy0));
				}
		}
		for (const Json& l : image["labels"].items)
			drawLabel(sheet, l["x"].num(), l["y"].num(), l["size"].num(16), l["text"].str(), l["c"].size() ? Vec3(l["c"][0].num(), l["c"][1].num(), l["c"][2].num()) : Vec3(0.92f));
		save(sheet, image["out"].str());
	}
	return 0;
} catch (const std::exception& e) {
	fprintf(stderr, "render: %s\n", e.what());
	return 1;
}
