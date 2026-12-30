// A small JSON reader: just what the scene files need.
#pragma once
#include <cstdlib>
#include <cstring>
#include <stdexcept>
#include <string>
#include <map>
#include <vector>

struct Json {
	enum Kind { Null, Bool, Number, String, Array, Object } kind = Null;
	double number = 0;
	std::string text;
	std::vector<Json> items;
	std::map<std::string, Json> fields;

	static Json parse(const std::string& source) {
		const char* p = source.c_str();
		return value(p);
	}

	const Json& operator[](const char* key) const {
		static const Json none;
		auto it = fields.find(key);
		return it == fields.end() ? none : it->second;
	}
	const Json& operator[](size_t i) const {
		static const Json none;
		return i < items.size() ? items[i] : none;
	}
	const Json& operator[](int i) const { return (*this)[(size_t)i]; }
	size_t size() const { return items.size(); }
	bool present() const { return kind != Null; }
	float num(float fallback = 0) const { return kind == Number ? (float)number : fallback; }
	bool flag(bool fallback = false) const { return kind == Bool || kind == Number ? number != 0 : fallback; }
	std::string str(const char* fallback = "") const { return kind == String ? text : fallback; }

private:
	static void space(const char*& p) {
		while (*p == ' ' || *p == '\n' || *p == '\t' || *p == '\r' || *p == ',' || *p == ':') p++;
	}
	static void utf8(std::string& out, unsigned c) {
		if (c < 0x80) {
			out += (char)c;
		} else if (c < 0x800) {
			out += (char)(0xC0 | c >> 6);
			out += (char)(0x80 | (c & 63));
		} else if (c < 0x10000) {
			out += (char)(0xE0 | c >> 12);
			out += (char)(0x80 | (c >> 6 & 63));
			out += (char)(0x80 | (c & 63));
		} else {
			out += (char)(0xF0 | c >> 18);
			out += (char)(0x80 | (c >> 12 & 63));
			out += (char)(0x80 | (c >> 6 & 63));
			out += (char)(0x80 | (c & 63));
		}
	}
	static std::string quoted(const char*& p) {
		std::string out;
		p++;
		while (*p && *p != '"') {
			if (*p != '\\') {
				out += *p++;
				continue;
			}
			p++;
			char e = *p++;
			if (e == 'n') out += '\n';
			else if (e == 't') out += '\t';
			else if (e == 'r') out += '\r';
			else if (e == 'b' || e == 'f') out += ' ';
			else if (e == 'u') {
				unsigned c = strtoul(std::string(p, 4).c_str(), nullptr, 16);
				p += 4;
				if (c >= 0xD800 && c < 0xDC00 && p[0] == '\\' && p[1] == 'u') {
					unsigned low = strtoul(std::string(p + 2, 4).c_str(), nullptr, 16);
					p += 6;
					c = 0x10000 + ((c - 0xD800) << 10) + (low - 0xDC00);
				}
				utf8(out, c);
			} else out += e;
		}
		if (*p) p++;
		return out;
	}
	static Json value(const char*& p) {
		space(p);
		Json j;
		if (*p == '{') {
			j.kind = Object;
			p++;
			for (space(p); *p && *p != '}'; space(p)) {
				std::string key = quoted(p);
				j.fields[key] = value(p);
			}
			if (*p) p++;
		} else if (*p == '[') {
			j.kind = Array;
			p++;
			for (space(p); *p && *p != ']'; space(p)) j.items.push_back(value(p));
			if (*p) p++;
		} else if (*p == '"') {
			j.kind = String;
			j.text = quoted(p);
		} else if (!strncmp(p, "true", 4)) {
			j.kind = Bool, j.number = 1, p += 4;
		} else if (!strncmp(p, "false", 5)) {
			j.kind = Bool, p += 5;
		} else if (!strncmp(p, "null", 4)) {
			p += 4;
		} else {
			char* end;
			j.kind = Number;
			j.number = strtod(p, &end);
			if (end == p) throw std::runtime_error("bad scene file near: " + std::string(p, strnlen(p, 40)));
			p = end;
		}
		return j;
	}
};
