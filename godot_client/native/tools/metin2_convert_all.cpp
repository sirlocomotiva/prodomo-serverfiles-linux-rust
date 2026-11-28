// metin2_convert_all.cpp — Standalone C++20 parallel full-pack converter.
//
// Converts the entire Metin2 Prodomo 5.3 EterPack corpus (*.pd2/*.data in
// @@client/pack + loose client configs in @@client/) into 100% standard, open,
// human-editable modern formats under <out>/ with a manifest.json index:
//
//   MODERN LAYOUT CONTRACT (runtime cutover in AssetCache/VFS/DBs relies on this)
//   models/<rel>.glb        .gr2 (meshes+skins+animations, embedded PNG/JPG, glTF 2.0 CCW)
//                           .spt (branch+leaf surfaces, embedded PNG, alpha MASK 0.33 leaves)
//   textures/<rel>.png      .dds/.tga/.bmp (decoded RGBA8) and .png (byte passthrough)
//   textures/<rel>.jpg      .jpg/.jpeg (byte passthrough; no JPG decoder linked)
//   data/<rel>.json         .mde (frames), .mdatr (collisions), item_proto/mob_proto,
//                           .msm/.msa/.mse, item_scale.txt/aura_scale.txt, water.json
//   data/<rel>              generic text (.txt/.cfg/.sub/.mss/.msf/.msenv/.pr?/.py/...)
//                           normalized to UTF-8, original extension preserved
//   data/<map>/<chunkid>/   terrain chunks: height.png (131x131 gray16 BE),
//                           tile.png (258x258 gray8), attr.png (256x256 gray8),
//                           water.png (128x128 gray8) + water.json, shadow.png (RGB8)
//   audio/<rel>             .wav/.mp3/.ogg byte passthrough
//
// <rel> = lowercase VFS path with "d:/ymir work/" (or "ymir work/", drive-letter,
// leading-slash) prefix stripped. Name collisions (foo.dds vs foo.tga, case-only
// diffs) resolve deterministically to one winner; losers are recorded in the
// manifest as {"format":"alias","alias_of":<winner modern path>} so every VFS
// path resolves to identical bytes at runtime.
//
// Coordinate/parity rules (match GDScript runtime exactly):
// - All geometry already arrives in Godot RH Y-up meters from native parsers.
// - glTF front faces are CCW: per-mesh winding vote against vertex normals
//   (geometric CCW outward = (b-a)x(c-a)); swap when inward-majority.
// - GR2 materials: PBR metallic 0.08 / roughness 0.78, alpha MASK 0.30 when
//   is_blend/opacity/"blend*" name; diffuse basename (lower) as material name;
//   force double-sided under /hair/ /wing/ /pc/ /pc2/ (matches Gr2ModelLoader).
// - Opacity combine: RGB=diffuse, A=diffuse.a*(op.a<0.99?op.a:op.r), bilinear resize.
// - SPT branch: roughness 0.92 opaque BACK; leaf: roughness 0.9 MASK 0.33 DOUBLE.
// - inv_world (row-major Godot) transposed to column-major inverseBindMatrices.
// - Shadows: RGB555 .raw expanded <<3 exactly like terrain_chunk.gd; .dds wins.
// - Texts: BOM strip, else CP1250 decode (Romanian locale), UTF-8 out.
//
// Build: cmake target `metin2_convert_all` (see ../CMakeLists.txt).
// Usage: metin2_convert_all --pack-dir <dir> --out <dir> [--jobs N]
//                          [--prefix <vfs-prefix>]... [--limit N] [--dry-run]

#include "metin2_types.h"

#include <zlib.h>

#include <algorithm>
#include <atomic>
#include <cctype>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <ctime>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <map>
#include <mutex>
#include <set>
#include <sstream>
#include <string>
#include <thread>
#include <unordered_map>
#include <utility>
#include <vector>

namespace fs = std::filesystem;

// ============================================================================
// String / path / encoding helpers
// ============================================================================

static std::string to_lower_ascii(std::string s) {
    for (char& c : s) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return s;
}

static std::string trim_edges(const std::string& s) {
    size_t a = 0, b = s.size();
    while (a < b && std::isspace(static_cast<unsigned char>(s[a]))) ++a;
    while (b > a && std::isspace(static_cast<unsigned char>(s[b - 1]))) --b;
    return s.substr(a, b - a);
}

// Mirrors AssetCache.norm_path / TextFileLoader path normalization.
static std::string norm_vfs(const std::string& path) {
    std::string p = trim_edges(path);
    for (char& c : p) if (c == '\\') c = '/';
    p = to_lower_ascii(p);
    std::string o;
    o.reserve(p.size());
    for (size_t i = 0; i < p.size(); ++i) {
        if (p[i] == '/' && !o.empty() && o.back() == '/') continue;
        o.push_back(p[i]);
    }
    if (o.size() >= 2 && o[0] == '.' && o[1] == '/') o.erase(0, 2);
    return o;
}

// CP1250 byte -> lowercase ASCII fold for output paths (macOS APFS rejects raw
// CP1250 bytes in filenames; the manifest maps exact VFS names -> folded outputs).
static const char* kPathFold[128] = {
    "_", "_", "'", "_", "'", "_", "_", "_", // 80-87
    "_", "%", "s", "_", "s", "t", "z", "z", // 88-8F
    "_", "_", "_", "_", "_", "_", "-", "-", // 90-97
    "_", "_", "s", "_", "s", "t", "z", "z", // 98-9F
    "_", "_", "_", "l", "_", "a", "_", "_", // A0-A7
    "_", "_", "s", "_", "_", "_", "_", "z", // A8-AF
    "_", "_", "_", "l", "_", "_", "_", "_", // B0-B7
    "_", "a", "s", "_", "l", "_", "l", "z", // B8-BF
    "r", "a", "a", "a", "a", "l", "c", "c", // C0-C7
    "c", "e", "e", "e", "e", "i", "i", "d", // C8-CF
    "d", "n", "n", "o", "o", "o", "o", "x", // D0-D7
    "r", "u", "u", "u", "u", "y", "t", "ss", // D8-DF
    "r", "a", "a", "a", "a", "l", "c", "c", // E0-E7
    "c", "e", "e", "e", "e", "i", "i", "d", // E8-EF
    "d", "n", "n", "o", "o", "o", "o", "_", // F0-F7
    "r", "u", "u", "u", "u", "y", "t", "_", // F8-FF
};

// Mirrors AssetCache._vfs_to_modern_rel, plus CP1250->ASCII folding so every
// output path is portable UTF-8 (exact VFS name preserved in the manifest).
static std::string vfs_to_modern_rel(const std::string& norm) {
    std::string p = norm;
    if (p.compare(0, 13, "d:/ymir work/") == 0) p.erase(0, 13);
    else if (p.compare(0, 10, "ymir work/") == 0) p.erase(0, 10);
    else if (p.size() >= 3 && p[1] == ':' && p[2] == '/') p.erase(0, 3);
    while (!p.empty() && p.front() == '/') p.erase(p.begin());
    bool folded = false;
    for (unsigned char c : p)
        if (c >= 0x80) { folded = true; break; }
    if (folded) {
        std::string o;
        o.reserve(p.size());
        for (unsigned char c : p) {
            if (c < 0x80) o.push_back(static_cast<char>(c));
            else o.append(kPathFold[c - 0x80]);
        }
        p.swap(o);
    }
    return p;
}

static std::string strip_ext(const std::string& p) {
    size_t slash = p.find_last_of('/');
    size_t dot = p.find_last_of('.');
    if (dot != std::string::npos && (slash == std::string::npos || dot > slash)) return p.substr(0, dot);
    return p;
}

static std::string get_ext(const std::string& norm) {
    size_t slash = norm.find_last_of('/');
    size_t dot = norm.find_last_of('.');
    if (dot != std::string::npos && (slash == std::string::npos || dot > slash)) return norm.substr(dot + 1);
    return "";
}

static std::string get_dirname(const std::string& norm) {
    size_t slash = norm.find_last_of('/');
    if (slash == std::string::npos) return "";
    return norm.substr(0, slash);
}

static std::string get_basename(const std::string& norm) {
    size_t slash = norm.find_last_of('/');
    return (slash == std::string::npos) ? norm : norm.substr(slash + 1);
}

// Simplify a VFS path lexically (mirrors _simplify_vfs_path): resolves ./.. segments.
static std::string simplify_vfs_path(const std::string& path) {
    std::string p = norm_vfs(path);
    std::string prefix;
    if (p.size() >= 3 && p[1] == ':' && p[2] == '/') {
        prefix = p.substr(0, 3);
        p.erase(0, 3);
    }
    std::vector<std::string> stack;
    size_t i = 0;
    while (i < p.size()) {
        size_t j = p.find('/', i);
        if (j == std::string::npos) j = p.size();
        std::string seg = p.substr(i, j - i);
        if (!seg.empty() && seg != ".") {
            if (seg == "..") { if (!stack.empty()) stack.pop_back(); }
            else stack.push_back(seg);
        }
        i = j + 1;
    }
    std::string o = prefix;
    for (size_t k = 0; k < stack.size(); ++k) {
        if (k > 0) o.push_back('/');
        o += stack[k];
    }
    return o;
}

// Windows-1250 -> Unicode for bytes 0x80..0xFF (mirrors VFS.CP1250_HIGH).
static const uint32_t kCp1250High[128] = {
    0x20AC, 0x0081, 0x201A, 0x0083, 0x201E, 0x2026, 0x2020, 0x2021,
    0x0088, 0x2030, 0x0160, 0x2039, 0x015A, 0x0164, 0x017D, 0x0179,
    0x0090, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
    0x0098, 0x2122, 0x0161, 0x203A, 0x015B, 0x0165, 0x017E, 0x017A,
    0x00A0, 0x02C7, 0x02D8, 0x0141, 0x00A4, 0x0104, 0x00A6, 0x00A7,
    0x00A8, 0x00A9, 0x015E, 0x00AB, 0x00AC, 0x00AD, 0x00AE, 0x017B,
    0x00B0, 0x00B1, 0x02DB, 0x0142, 0x00B4, 0x00B5, 0x00B6, 0x00B7,
    0x00B8, 0x0105, 0x015F, 0x00BB, 0x013D, 0x02DD, 0x013E, 0x017C,
    0x0154, 0x00C1, 0x00C2, 0x0102, 0x00C4, 0x0139, 0x0106, 0x00C7,
    0x010C, 0x00C9, 0x0118, 0x00CB, 0x011A, 0x00CD, 0x00CE, 0x010E,
    0x0110, 0x0143, 0x0147, 0x00D3, 0x00D4, 0x0150, 0x00D6, 0x00D7,
    0x0158, 0x016E, 0x00DA, 0x0170, 0x00DC, 0x00DD, 0x0162, 0x00DF,
    0x0155, 0x00E1, 0x00E2, 0x0103, 0x00E4, 0x013A, 0x0107, 0x00E7,
    0x010D, 0x00E9, 0x0119, 0x00EB, 0x011B, 0x00ED, 0x00EE, 0x010F,
    0x0111, 0x0144, 0x0148, 0x00F3, 0x00F4, 0x0151, 0x00F6, 0x00F7,
    0x0159, 0x016F, 0x00FA, 0x0171, 0x00FC, 0x00FD, 0x0163, 0x02D9,
};

static void append_utf8_cp(std::string& o, uint32_t cp) {
    if (cp < 0x80) o.push_back(static_cast<char>(cp));
    else if (cp < 0x800) {
        o.push_back(static_cast<char>(0xC0 | (cp >> 6)));
        o.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
    } else if (cp < 0x10000) {
        o.push_back(static_cast<char>(0xE0 | (cp >> 12)));
        o.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
        o.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
    } else {
        o.push_back(static_cast<char>(0xF0 | (cp >> 18)));
        o.push_back(static_cast<char>(0x80 | ((cp >> 12) & 0x3F)));
        o.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
        o.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
    }
}

// Mirrors VFS.decode_cp1250 (BOM handled by caller via strip).
static std::string decode_cp1250(const std::vector<uint8_t>& raw) {
    bool high = false;
    for (uint8_t b : raw) if (b >= 0x80) { high = true; break; }
    if (!high) return std::string(raw.begin(), raw.end());
    std::string o;
    o.reserve(raw.size() * 2);
    for (uint8_t b : raw) {
        if (b < 0x80) o.push_back(static_cast<char>(b));
        else append_utf8_cp(o, kCp1250High[b - 0x80]);
    }
    return o;
}

// Mirrors VFS.read_text: BOM strip -> UTF-8, else CP1250.
static std::string vfs_bytes_to_text(const std::vector<uint8_t>& raw) {
    if (raw.size() >= 3 && raw[0] == 0xEF && raw[1] == 0xBB && raw[2] == 0xBF)
        return std::string(raw.begin() + 3, raw.end());
    return decode_cp1250(raw);
}

// Mirrors gd_bridge ensure_valid_utf8: valid UTF-8 passes, else Latin-1 up-encode.
static bool is_valid_utf8(const std::string& s) {
    size_t i = 0, n = s.size();
    while (i < n) {
        uint8_t c = static_cast<uint8_t>(s[i]);
        if (c < 0x80) { ++i; continue; }
        if ((c & 0xE0) == 0xC0 && c >= 0xC2 && i + 1 < n &&
            (static_cast<uint8_t>(s[i + 1]) & 0xC0) == 0x80) { i += 2; continue; }
        if ((c & 0xF0) == 0xE0 && i + 2 < n &&
            (static_cast<uint8_t>(s[i + 1]) & 0xC0) == 0x80 &&
            (static_cast<uint8_t>(s[i + 2]) & 0xC0) == 0x80) {
            uint32_t cp = ((c & 0x0F) << 12) | ((static_cast<uint8_t>(s[i + 1]) & 0x3F) << 6) |
                          (static_cast<uint8_t>(s[i + 2]) & 0x3F);
            if (cp >= 0x800 && !(cp >= 0xD800 && cp <= 0xDFFF)) { i += 3; continue; }
        }
        if ((c & 0xF8) == 0xF0 && c <= 0xF4 && i + 3 < n &&
            (static_cast<uint8_t>(s[i + 1]) & 0xC0) == 0x80 &&
            (static_cast<uint8_t>(s[i + 2]) & 0xC0) == 0x80 &&
            (static_cast<uint8_t>(s[i + 3]) & 0xC0) == 0x80) {
            uint32_t cp = ((c & 0x07) << 18) | ((static_cast<uint8_t>(s[i + 1]) & 0x3F) << 12) |
                          ((static_cast<uint8_t>(s[i + 2]) & 0x3F) << 6) | (static_cast<uint8_t>(s[i + 3]) & 0x3F);
            if (cp >= 0x10000 && cp <= 0x10FFFF) { i += 4; continue; }
        }
        return false;
    }
    return true;
}

static std::string ensure_valid_utf8(const std::string& s) {
    if (is_valid_utf8(s)) return s;
    std::string o;
    o.reserve(s.size() * 2);
    for (unsigned char b : s) {
        if (b < 0x80) o.push_back(static_cast<char>(b));
        else append_utf8_cp(o, kCp1250High[b - 0x80]);
    }
    return o;
}

// Heuristic: is this extensionless/small file plain text?
static bool looks_like_text(const std::vector<uint8_t>& raw) {
    if (raw.empty()) return true;
    size_t check = std::min<size_t>(raw.size(), 65536);
    size_t bad = 0;
    for (size_t i = 0; i < check; ++i) {
        uint8_t b = raw[i];
        if (b == 0) return false;
        if (b < 0x09) bad++;
        else if (b > 0x0D && b < 0x20) bad++;
    }
    return bad * 20 < check; // <5% control bytes
}

// ============================================================================
// Minimal JSON writer (deterministic key order = insertion order)
// ============================================================================

// JSON string escaping that guarantees valid UTF-8 output: valid UTF-8 passes
// through; otherwise high bytes are decoded as Windows-1250 (Metin2 RO locale).
static std::string json_escape(const std::string& s) {
    std::string o;
    o.reserve(s.size() + 8);
    bool as_utf8 = is_valid_utf8(s);
    for (size_t i = 0; i < s.size();) {
        unsigned char c = static_cast<unsigned char>(s[i]);
        if (c == '"') { o += "\\\""; ++i; continue; }
        if (c == '\\') { o += "\\\\"; ++i; continue; }
        if (c == '\n') { o += "\\n"; ++i; continue; }
        if (c == '\r') { o += "\\r"; ++i; continue; }
        if (c == '\t') { o += "\\t"; ++i; continue; }
        if (c == '\b') { o += "\\b"; ++i; continue; }
        if (c == '\f') { o += "\\f"; ++i; continue; }
        if (c < 0x20) {
            char buf[8];
            snprintf(buf, sizeof(buf), "\\u%04x", c);
            o += buf; ++i; continue;
        }
        if (c < 0x80) { o.push_back(static_cast<char>(c)); ++i; continue; }
        if (as_utf8) {
            // Copy the whole UTF-8 sequence verbatim.
            size_t len = 1;
            if ((c & 0xE0) == 0xC0) len = 2;
            else if ((c & 0xF0) == 0xE0) len = 3;
            else if ((c & 0xF8) == 0xF0) len = 4;
            o.append(s, i, len);
            i += len;
        } else {
            append_utf8_cp(o, kCp1250High[c - 0x80]);
            ++i;
        }
    }
    return o;
}

static std::string json_str(const std::string& s) { return "\"" + json_escape(s) + "\""; }

// Round-trip-safe float formatting.
static std::string f9(double v) {
    if (!std::isfinite(v)) return "0";
    char buf[32];
    snprintf(buf, sizeof(buf), "%.9g", v);
    return buf;
}

struct JsonObj {
    std::vector<std::pair<std::string, std::string>> kv; // key -> raw JSON value
    void set(const std::string& k, const std::string& raw_json) { kv.emplace_back(k, raw_json); }
    void set_str(const std::string& k, const std::string& v) { kv.emplace_back(k, json_str(v)); }
    void set_int(const std::string& k, long long v) { kv.emplace_back(k, std::to_string(v)); }
    void set_bool(const std::string& k, bool v) { kv.emplace_back(k, v ? "true" : "false"); }
    void set_float(const std::string& k, double v) { kv.emplace_back(k, f9(v)); }
    std::string dump() const {
        std::string o = "{";
        for (size_t i = 0; i < kv.size(); ++i) {
            if (i) o.push_back(',');
            o += json_str(kv[i].first);
            o.push_back(':');
            o += kv[i].second;
        }
        o.push_back('}');
        return o;
    }
};

struct JsonArr {
    std::vector<std::string> items; // raw JSON values
    void add(const std::string& raw_json) { items.push_back(raw_json); }
    void add_str(const std::string& v) { items.push_back(json_str(v)); }
    void add_int(long long v) { items.push_back(std::to_string(v)); }
    void add_float(double v) { items.push_back(f9(v)); }
    std::string dump() const {
        std::string o = "[";
        for (size_t i = 0; i < items.size(); ++i) {
            if (i) o.push_back(',');
            o += items[i];
        }
        o.push_back(']');
        return o;
    }
};

// ============================================================================
// PNG encoder (filter-0 rows + zlib; color types 0/2/6, 8/16-bit)
// ============================================================================

static void png_write_u32be(std::vector<uint8_t>& o, uint32_t v) {
    o.push_back(static_cast<uint8_t>((v >> 24) & 0xFF));
    o.push_back(static_cast<uint8_t>((v >> 16) & 0xFF));
    o.push_back(static_cast<uint8_t>((v >> 8) & 0xFF));
    o.push_back(static_cast<uint8_t>(v & 0xFF));
}

static void png_write_chunk(std::vector<uint8_t>& o, const char* type, const uint8_t* data, size_t len) {
    png_write_u32be(o, static_cast<uint32_t>(len));
    size_t hdr = o.size();
    o.insert(o.end(), type, type + 4);
    o.insert(o.end(), data, data + len);
    uint32_t crc = crc32(0L, Z_NULL, 0);
    crc = crc32(crc, o.data() + hdr, static_cast<uInt>(4 + len));
    png_write_u32be(o, crc);
}

static bool png_encode(int w, int h, int color_type, int bit_depth,
                       const std::vector<uint8_t>& pixels, std::vector<uint8_t>& out) {
    out.clear();
    if (w <= 0 || h <= 0 || w > 16384 || h > 16384) return false;
    size_t ch = (color_type == 0) ? 1 : (color_type == 2 ? 3 : 4);
    size_t row_bytes = static_cast<size_t>(w) * ch * static_cast<size_t>(bit_depth / 8);
    if (pixels.size() != row_bytes * static_cast<size_t>(h)) return false;

    std::vector<uint8_t> raw;
    raw.reserve(static_cast<size_t>(h) * (1 + row_bytes));
    for (int y = 0; y < h; ++y) {
        raw.push_back(0); // filter: None
        raw.insert(raw.end(), pixels.begin() + static_cast<size_t>(y) * row_bytes,
                   pixels.begin() + static_cast<size_t>(y + 1) * row_bytes);
    }
    uLong bound = compressBound(static_cast<uLong>(raw.size()));
    std::vector<uint8_t> comp(static_cast<size_t>(bound));
    uLong comp_len = bound;
    if (compress2(comp.data(), &comp_len, raw.data(), static_cast<uLong>(raw.size()), 6) != Z_OK)
        return false;
    comp.resize(static_cast<size_t>(comp_len));

    static const uint8_t kSig[8] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    out.insert(out.end(), kSig, kSig + 8);
    uint8_t ihdr[13];
    ihdr[0] = (w >> 24) & 0xFF; ihdr[1] = (w >> 16) & 0xFF; ihdr[2] = (w >> 8) & 0xFF; ihdr[3] = w & 0xFF;
    ihdr[4] = (h >> 24) & 0xFF; ihdr[5] = (h >> 16) & 0xFF; ihdr[6] = (h >> 8) & 0xFF; ihdr[7] = h & 0xFF;
    ihdr[8] = static_cast<uint8_t>(bit_depth);
    ihdr[9] = static_cast<uint8_t>(color_type);
    ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
    png_write_chunk(out, "IHDR", ihdr, 13);
    png_write_chunk(out, "IDAT", comp.data(), comp.size());
    png_write_chunk(out, "IEND", nullptr, 0);
    return true;
}

static bool is_png_bytes(const std::vector<uint8_t>& b) {
    static const uint8_t kSig[8] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    return b.size() >= 8 && std::memcmp(b.data(), kSig, 8) == 0;
}
static bool is_jpg_bytes(const std::vector<uint8_t>& b) {
    return b.size() >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF;
}
static bool is_dds_bytes(const std::vector<uint8_t>& b) {
    return b.size() >= 4 && std::memcmp(b.data(), "DDS ", 4) == 0;
}
static bool is_bmp_bytes(const std::vector<uint8_t>& b) {
    return b.size() >= 2 && b[0] == 'B' && b[1] == 'M';
}

// ============================================================================
// BMP decoder (BI_RGB 1/4/8-bit paletted + 24/32-bit; top-down or bottom-up) -> RGBA8
// ============================================================================

static uint16_t bmp_u16(const uint8_t* p) { return static_cast<uint16_t>(p[0] | (p[1] << 8)); }
static uint32_t bmp_u32(const uint8_t* p) {
    return static_cast<uint32_t>(p[0]) | (static_cast<uint32_t>(p[1]) << 8) |
           (static_cast<uint32_t>(p[2]) << 16) | (static_cast<uint32_t>(p[3]) << 24);
}
static int32_t bmp_i32(const uint8_t* p) { return static_cast<int32_t>(bmp_u32(p)); }

static bool decode_bmp_rgba(const uint8_t* data, size_t len, m2::DecodedImage& out) {
    out.width = 0; out.height = 0; out.rgba.clear();
    if (!data || len < 54) return false;
    if (data[0] != 'B' || data[1] != 'M') return false;
    uint32_t pix_off = bmp_u32(data + 10);
    uint32_t dib = bmp_u32(data + 14);
    if (dib != 40 && dib != 108 && dib != 124) return false;
    if (len < 14u + dib) return false;
    int32_t w = bmp_i32(data + 18), h = bmp_i32(data + 22);
    uint16_t planes = bmp_u16(data + 26), bpp = bmp_u16(data + 28);
    uint32_t comp = bmp_u32(data + 30);
    if (planes != 1 || comp != 0) return false;
    if (bpp != 1 && bpp != 4 && bpp != 8 && bpp != 24 && bpp != 32) return false;
    if (w <= 0 || h == 0 || w > 16384 || std::abs(h) > 16384) return false;
    int ah = std::abs(h);
    // Palette for <= 8bpp: up to 2^bpp BGRA quads right after the DIB header.
    uint8_t pal[256][4];
    if (bpp <= 8) {
        uint32_t clr_used = bmp_u32(data + 46);
        uint32_t ncolors = clr_used ? std::min<uint32_t>(clr_used, 256) : (1u << bpp);
        size_t pal_off = 14u + dib;
        if (pal_off + static_cast<size_t>(ncolors) * 4 > len) return false;
        if (pix_off < pal_off + static_cast<size_t>(ncolors) * 4)
            pix_off = static_cast<uint32_t>(pal_off + static_cast<size_t>(ncolors) * 4);
        for (uint32_t i = 0; i < 256; ++i) {
            const uint8_t* e = data + pal_off + (std::min<uint32_t>(i, ncolors - 1)) * 4;
            pal[i][0] = e[2]; pal[i][1] = e[1]; pal[i][2] = e[0]; pal[i][3] = 255;
        }
    }
    size_t stride = (static_cast<size_t>(w) * bpp + 31) / 32 * 4;
    if (pix_off + stride * static_cast<size_t>(ah) > len) return false;
    bool bottom_up = (h > 0);
    out.width = w; out.height = ah;
    out.rgba.resize(static_cast<size_t>(w) * ah * 4);
    size_t pxb = (bpp >= 8) ? bpp / 8 : 1;
    for (int y = 0; y < ah; ++y) {
        int sy = bottom_up ? (ah - 1 - y) : y;
        const uint8_t* row = data + pix_off + static_cast<size_t>(sy) * stride;
        for (int x = 0; x < w; ++x) {
            uint8_t* d = &out.rgba[(static_cast<size_t>(y) * w + x) * 4];
            if (bpp >= 24) {
                const uint8_t* px = row + static_cast<size_t>(x) * pxb;
                d[0] = px[2]; d[1] = px[1]; d[2] = px[0];
                d[3] = (bpp == 32) ? px[3] : 255;
            } else {
                uint32_t idx;
                if (bpp == 8) idx = row[x];
                else if (bpp == 4) idx = (row[x / 2] >> ((x & 1) ? 0 : 4)) & 0xF;
                else idx = (row[x / 8] >> (7 - (x & 7))) & 1;
                d[0] = pal[idx][0]; d[1] = pal[idx][1]; d[2] = pal[idx][2]; d[3] = 255;
            }
        }
    }
    return true;
}

// Bilinear RGBA rescale (for opacity-map size mismatch; mirrors GDScript resize).
static std::vector<uint8_t> rescale_rgba_bilinear(const std::vector<uint8_t>& src, int sw, int sh,
                                                   int dw, int dh) {
    std::vector<uint8_t> dst(static_cast<size_t>(dw) * dh * 4);
    if (sw <= 0 || sh <= 0 || dw <= 0 || dh <= 0) return dst;
    float x_ratio = static_cast<float>(sw) / dw, y_ratio = static_cast<float>(sh) / dh;
    for (int y = 0; y < dh; ++y) {
        float sy = (y + 0.5f) * y_ratio - 0.5f;
        int y0 = std::clamp(static_cast<int>(std::floor(sy)), 0, sh - 1);
        int y1 = std::min(y0 + 1, sh - 1);
        float fy = std::clamp(sy - std::floor(sy), 0.0f, 1.0f);
        for (int x = 0; x < dw; ++x) {
            float sx = (x + 0.5f) * x_ratio - 0.5f;
            int x0 = std::clamp(static_cast<int>(std::floor(sx)), 0, sw - 1);
            int x1 = std::min(x0 + 1, sw - 1);
            float fx = std::clamp(sx - std::floor(sx), 0.0f, 1.0f);
            for (int c = 0; c < 4; ++c) {
                float v00 = src[(static_cast<size_t>(y0) * sw + x0) * 4 + c];
                float v10 = src[(static_cast<size_t>(y0) * sw + x1) * 4 + c];
                float v01 = src[(static_cast<size_t>(y1) * sw + x0) * 4 + c];
                float v11 = src[(static_cast<size_t>(y1) * sw + x1) * 4 + c];
                float v = (v00 * (1 - fx) + v10 * fx) * (1 - fy) + (v01 * (1 - fx) + v11 * fx) * fy;
                dst[(static_cast<size_t>(y) * dw + x) * 4 + c] = static_cast<uint8_t>(std::lround(v));
            }
        }
    }
    return dst;
}
// ============================================================================
// glTF 2.0 binary (.glb) writer — CCW front faces, embedded PNG/JPEG images
// ============================================================================

struct GlbBuilder {
    std::vector<uint8_t> bin;
    std::vector<std::string> buffer_views; // raw JSON objects
    std::vector<std::string> accessors;    // raw JSON objects
    std::vector<std::string> images;
    std::vector<std::string> textures;
    std::vector<std::string> materials;
    std::vector<std::string> meshes;
    std::vector<std::string> nodes;
    std::vector<int> root_nodes;
    std::vector<std::string> skins;
    std::vector<std::string> animations;

    size_t push_data(const void* p, size_t n) {
        while (bin.size() % 4 != 0) bin.push_back(0);
        size_t off = bin.size();
        bin.insert(bin.end(), static_cast<const uint8_t*>(p), static_cast<const uint8_t*>(p) + n);
        return off;
    }

    int add_buffer_view(size_t byte_offset, size_t byte_length, int target = 0) {
        JsonObj o;
        o.set_int("buffer", 0);
        o.set_int("byteOffset", static_cast<long long>(byte_offset));
        o.set_int("byteLength", static_cast<long long>(byte_length));
        if (target != 0) o.set_int("target", target);
        buffer_views.push_back(o.dump());
        return static_cast<int>(buffer_views.size()) - 1;
    }

    // componentType: 5120 BYTE, 5121 UBYTE, 5123 USHORT, 5125 UINT, 5126 FLOAT
    int add_accessor(int bv, long long byte_offset, long long count, int comp, const std::string& type,
                     const std::string& min_json, const std::string& max_json) {
        JsonObj o;
        o.set_int("bufferView", bv);
        o.set_int("byteOffset", byte_offset);
        o.set_int("componentType", comp);
        o.set_int("count", count);
        o.set("type", json_str(type));
        if (!min_json.empty()) o.set("min", min_json);
        if (!max_json.empty()) o.set("max", max_json);
        accessors.push_back(o.dump());
        return static_cast<int>(accessors.size()) - 1;
    }

    static std::string farr(std::initializer_list<double> v) {
        JsonArr a;
        for (double x : v) a.add_float(x);
        return a.dump();
    }

    int add_vec3(const std::vector<m2::Vec3>& v) {
        size_t off = push_data(v.data(), v.size() * sizeof(m2::Vec3));
        int bv = add_buffer_view(off, v.size() * sizeof(m2::Vec3), 34962);
        m2::Vec3 mn{1e30f, 1e30f, 1e30f}, mx{-1e30f, -1e30f, -1e30f};
        for (auto& p : v) {
            mn.x = std::min(mn.x, p.x); mn.y = std::min(mn.y, p.y); mn.z = std::min(mn.z, p.z);
            mx.x = std::max(mx.x, p.x); mx.y = std::max(mx.y, p.y); mx.z = std::max(mx.z, p.z);
        }
        if (v.empty()) { mn = mx = m2::Vec3{}; }
        return add_accessor(bv, 0, static_cast<long long>(v.size()), 5126, "VEC3",
            farr({mn.x, mn.y, mn.z}), farr({mx.x, mx.y, mx.z}));
    }

    int add_vec2(const std::vector<m2::Vec2>& v) {
        size_t off = push_data(v.data(), v.size() * sizeof(m2::Vec2));
        int bv = add_buffer_view(off, v.size() * sizeof(m2::Vec2), 34962);
        m2::Vec2 mn{1e30f, 1e30f}, mx{-1e30f, -1e30f};
        for (auto& p : v) {
            mn.x = std::min(mn.x, p.x); mn.y = std::min(mn.y, p.y);
            mx.x = std::max(mx.x, p.x); mx.y = std::max(mx.y, p.y);
        }
        if (v.empty()) { mn = mx = m2::Vec2{}; }
        return add_accessor(bv, 0, static_cast<long long>(v.size()), 5126, "VEC2",
            farr({mn.x, mn.y}), farr({mx.x, mx.y}));
    }

    int add_scalar_f32(const std::vector<float>& v) {
        size_t off = push_data(v.data(), v.size() * sizeof(float));
        int bv = add_buffer_view(off, v.size() * sizeof(float), 34962);
        float mn = 1e30f, mx = -1e30f;
        for (float x : v) { mn = std::min(mn, x); mx = std::max(mx, x); }
        if (v.empty()) mn = mx = 0;
        return add_accessor(bv, 0, static_cast<long long>(v.size()), 5126, "SCALAR",
            farr({mn}), farr({mx}));
    }

    int add_vec4_f32(const std::vector<float>& v) { // v.size() % 4 == 0
        size_t off = push_data(v.data(), v.size() * sizeof(float));
        int bv = add_buffer_view(off, v.size() * sizeof(float), 34962);
        float mn[4] = {1e30f, 1e30f, 1e30f, 1e30f}, mx[4] = {-1e30f, -1e30f, -1e30f, -1e30f};
        for (size_t i = 0; i < v.size(); ++i) {
            mn[i % 4] = std::min(mn[i % 4], v[i]);
            mx[i % 4] = std::max(mx[i % 4], v[i]);
        }
        if (v.empty()) for (int k = 0; k < 4; ++k) mn[k] = mx[k] = 0;
        return add_accessor(bv, 0, static_cast<long long>(v.size() / 4), 5126, "VEC4",
            farr({mn[0], mn[1], mn[2], mn[3]}), farr({mx[0], mx[1], mx[2], mx[3]}));
    }

    int add_quats(const std::vector<m2::Quat>& v) {
        std::vector<float> f;
        f.reserve(v.size() * 4);
        for (auto& q : v) { f.push_back(q.x); f.push_back(q.y); f.push_back(q.z); f.push_back(q.w); }
        return add_vec4_f32(f);
    }

    int add_indices(const std::vector<int32_t>& idx) {
        int64_t mxv = 0;
        for (int32_t i : idx) mxv = std::max<int64_t>(mxv, i);
        if (mxv < 65536) {
            std::vector<uint16_t> u16(idx.size());
            for (size_t i = 0; i < idx.size(); ++i) u16[i] = static_cast<uint16_t>(idx[i]);
            size_t off = push_data(u16.data(), u16.size() * sizeof(uint16_t));
            int bv = add_buffer_view(off, u16.size() * sizeof(uint16_t), 34963);
            return add_accessor(bv, 0, static_cast<long long>(u16.size()), 5123, "SCALAR", "", "");
        }
        size_t off = push_data(idx.data(), idx.size() * sizeof(int32_t));
        int bv = add_buffer_view(off, idx.size() * sizeof(int32_t), 34963);
        return add_accessor(bv, 0, static_cast<long long>(idx.size()), 5125, "SCALAR", "", "");
    }

    int add_joints(const std::vector<int32_t>& j) { // 4 per vertex
        int64_t mxv = 0;
        for (int32_t i : j) mxv = std::max<int64_t>(mxv, i);
        if (mxv < 256) {
            std::vector<uint8_t> u8(j.size());
            for (size_t i = 0; i < j.size(); ++i) u8[i] = static_cast<uint8_t>(j[i]);
            size_t off = push_data(u8.data(), u8.size());
            int bv = add_buffer_view(off, u8.size(), 34962);
            return add_accessor(bv, 0, static_cast<long long>(j.size() / 4), 5121, "VEC4", "", "");
        }
        std::vector<uint16_t> u16(j.size());
        for (size_t i = 0; i < j.size(); ++i) u16[i] = static_cast<uint16_t>(j[i]);
        size_t off = push_data(u16.data(), u16.size() * sizeof(uint16_t));
        int bv = add_buffer_view(off, u16.size() * sizeof(uint16_t), 34962);
        return add_accessor(bv, 0, static_cast<long long>(j.size() / 4), 5123, "VEC4", "", "");
    }

    int add_mat4_col_major(const std::vector<float>& m16_colmajor) { // 16 floats per matrix
        size_t off = push_data(m16_colmajor.data(), m16_colmajor.size() * sizeof(float));
        int bv = add_buffer_view(off, m16_colmajor.size() * sizeof(float), 34962);
        return add_accessor(bv, 0, static_cast<long long>(m16_colmajor.size() / 16), 5126, "MAT4", "", "");
    }

    int add_image(const std::vector<uint8_t>& bytes, const std::string& mime) {
        size_t off = push_data(bytes.data(), bytes.size());
        int bv = add_buffer_view(off, bytes.size(), 0);
        JsonObj o;
        o.set_str("mimeType", mime);
        o.set_int("bufferView", bv);
        images.push_back(o.dump());
        return static_cast<int>(images.size()) - 1;
    }

    int add_texture(int image_idx) {
        JsonObj o;
        o.set_int("sampler", 0);
        o.set_int("source", image_idx);
        textures.push_back(o.dump());
        return static_cast<int>(textures.size()) - 1;
    }

    // PBR material mirroring _build_pbr_export_material / SpeedTree materials.
    int add_material(const std::string& name, int tex_idx, const float factor[4],
                     float metallic, float roughness, bool double_sided,
                     bool alpha_mask, float alpha_cutoff) {
        JsonObj pbr;
        {
            JsonArr f;
            f.add_float(factor[0]); f.add_float(factor[1]); f.add_float(factor[2]); f.add_float(factor[3]);
            pbr.set("baseColorFactor", f.dump());
        }
        if (tex_idx >= 0) {
            JsonObj t;
            t.set_int("index", tex_idx);
            pbr.set("baseColorTexture", t.dump());
        }
        pbr.set_float("metallicFactor", metallic);
        pbr.set_float("roughnessFactor", roughness);
        JsonObj o;
        o.set_str("name", name);
        o.set("pbrMetallicRoughness", pbr.dump());
        if (alpha_mask) {
            o.set("alphaMode", json_str("MASK"));
            o.set_float("alphaCutoff", alpha_cutoff);
        }
        if (double_sided) o.set_bool("doubleSided", true);
        materials.push_back(o.dump());
        return static_cast<int>(materials.size()) - 1;
    }

    int add_mesh(const std::string& name, const std::vector<std::string>& prim_json) {
        JsonObj o;
        o.set_str("name", name);
        JsonArr pa;
        for (auto& p : prim_json) pa.add(p);
        o.set("primitives", pa.dump());
        meshes.push_back(o.dump());
        return static_cast<int>(meshes.size()) - 1;
    }

    static std::string primitive_json(int idx_acc, int pos_acc, int nrm_acc, int uv_acc,
                                      int joints_acc, int weights_acc, int mat_idx) {
        JsonObj attrs;
        attrs.set_int("POSITION", pos_acc);
        if (nrm_acc >= 0) attrs.set_int("NORMAL", nrm_acc);
        if (uv_acc >= 0) attrs.set_int("TEXCOORD_0", uv_acc);
        if (joints_acc >= 0) attrs.set_int("JOINTS_0", joints_acc);
        if (weights_acc >= 0) attrs.set_int("WEIGHTS_0", weights_acc);
        JsonObj o;
        o.set("attributes", attrs.dump());
        o.set_int("indices", idx_acc);
        if (mat_idx >= 0) o.set_int("material", mat_idx);
        return o.dump();
    }

    int add_node(const std::string& name, const m2::Vec3* t, const m2::Quat* r, const m2::Vec3* s,
                 const std::vector<int>& children, int mesh_idx, int skin_idx) {
        JsonObj o;
        o.set_str("name", name);
        if (t) o.set("translation", farr({t->x, t->y, t->z}));
        if (r) o.set("rotation", farr({r->x, r->y, r->z, r->w}));
        if (s) o.set("scale", farr({s->x, s->y, s->z}));
        if (!children.empty()) {
            JsonArr c;
            for (int x : children) c.add_int(x);
            o.set("children", c.dump());
        }
        if (mesh_idx >= 0) o.set_int("mesh", mesh_idx);
        if (skin_idx >= 0) o.set_int("skin", skin_idx);
        nodes.push_back(o.dump());
        return static_cast<int>(nodes.size()) - 1;
    }

    int add_skin(const std::string& name, int ibm_acc, const std::vector<int>& joints, int skeleton_root) {
        JsonObj o;
        o.set_str("name", name);
        o.set_int("inverseBindMatrices", ibm_acc);
        JsonArr j;
        for (int x : joints) j.add_int(x);
        o.set("joints", j.dump());
        if (skeleton_root >= 0) o.set_int("skeleton", skeleton_root);
        skins.push_back(o.dump());
        return static_cast<int>(skins.size()) - 1;
    }

    int add_animation(const std::string& name, const std::vector<std::string>& samplers,
                      const std::vector<std::string>& channels) {
        JsonObj o;
        o.set_str("name", name);
        JsonArr s, c;
        for (auto& x : samplers) s.add(x);
        for (auto& x : channels) c.add(x);
        o.set("samplers", s.dump());
        o.set("channels", c.dump());
        animations.push_back(o.dump());
        return static_cast<int>(animations.size()) - 1;
    }

    static std::string anim_sampler(int input_acc, int output_acc) {
        JsonObj o;
        o.set_int("input", input_acc);
        o.set("interpolation", json_str("LINEAR"));
        o.set_int("output", output_acc);
        return o.dump();
    }
    static std::string anim_channel(int sampler_idx, int node_idx, const std::string& path) {
        JsonObj t;
        t.set_int("node", node_idx);
        t.set("path", json_str(path));
        JsonObj o;
        o.set_int("sampler", sampler_idx);
        o.set("target", t.dump());
        return o.dump();
    }

    bool write_glb(const std::string& path, std::string& err) const {
        JsonObj root;
        {
            JsonObj asset;
            asset.set("version", json_str("2.0"));
            asset.set("generator", json_str("metin2_convert_all/1.0"));
            root.set("asset", asset.dump());
        }
        root.set_int("scene", 0);
        {
            JsonArr scenes;
            JsonObj s;
            JsonArr n;
            for (int x : root_nodes) n.add_int(x);
            s.set("nodes", n.dump());
            scenes.add(s.dump());
            root.set("scenes", scenes.dump());
        }
        auto set_arr = [&](const char* k, const std::vector<std::string>& v) {
            if (v.empty()) return;
            JsonArr a;
            for (auto& x : v) a.add(x);
            root.set(k, a.dump());
        };
        set_arr("nodes", nodes);
        set_arr("meshes", meshes);
        set_arr("materials", materials);
        {
            JsonArr a;
            JsonObj smp;
            smp.set_int("magFilter", 9729);
            smp.set_int("minFilter", 9987);
            smp.set_int("wrapS", 10497);
            smp.set_int("wrapT", 10497);
            a.add(smp.dump());
            if (!textures.empty()) root.set("samplers", a.dump());
        }
        set_arr("textures", textures);
        set_arr("images", images);
        set_arr("skins", skins);
        set_arr("animations", animations);
        set_arr("bufferViews", buffer_views);
        set_arr("accessors", accessors);
        {
            JsonArr a;
            JsonObj b;
            b.set_int("byteLength", static_cast<long long>(bin.size()));
            a.add(b.dump());
            root.set("buffers", a.dump());
        }
        std::string json = root.dump();
        std::vector<uint8_t> glb;
        glb.reserve(12 + 8 + json.size() + 4 + 8 + bin.size() + 4);
        auto w32 = [&](uint32_t v) {
            glb.push_back(static_cast<uint8_t>(v & 0xFF));
            glb.push_back(static_cast<uint8_t>((v >> 8) & 0xFF));
            glb.push_back(static_cast<uint8_t>((v >> 16) & 0xFF));
            glb.push_back(static_cast<uint8_t>((v >> 24) & 0xFF));
        };
        size_t json_pad = (4 - (json.size() % 4)) % 4;
        size_t bin_pad = (4 - (bin.size() % 4)) % 4;
        w32(0x46546C67u);
        w32(2u);
        w32(static_cast<uint32_t>(12 + 8 + json.size() + json_pad + 8 + bin.size() + bin_pad));
        w32(static_cast<uint32_t>(json.size() + json_pad));
        w32(0x4E4F534Au);
        glb.insert(glb.end(), json.begin(), json.end());
        for (size_t i = 0; i < json_pad; ++i) glb.push_back(0x20);
        w32(static_cast<uint32_t>(bin.size() + bin_pad));
        w32(0x004E4942u);
        glb.insert(glb.end(), bin.begin(), bin.end());
        for (size_t i = 0; i < bin_pad; ++i) glb.push_back(0);

        std::error_code ec;
        fs::create_directories(fs::path(path).parent_path(), ec);
        std::ofstream f(path, std::ios::binary | std::ios::trunc);
        if (!f.is_open()) { err = "cannot open output file"; return false; }
        f.write(reinterpret_cast<const char*>(glb.data()), static_cast<std::streamsize>(glb.size()));
        f.close();
        if (!f.good()) { err = "write failed"; return false; }
        return true;
    }
};
// ============================================================================
// TextFileLoader port (EterLib/TextFileLoader; mirrors text_file_loader.gd)
// ============================================================================

static std::vector<std::string> tokenize_line(const std::string& line) {
    std::vector<std::string> tokens;
    size_t i = 0, n = line.size();
    while (i < n) {
        while (i < n && (line[i] == ' ' || line[i] == '\t' || line[i] == '\r')) ++i;
        if (i >= n) break;
        if (line[i] == '/' && i + 1 < n && line[i + 1] == '/') break;
        if (line[i] == '"') {
            ++i;
            size_t start = i;
            while (i < n && line[i] != '"') ++i;
            tokens.push_back(line.substr(start, i - start));
            if (i < n) ++i;
        } else {
            size_t start = i;
            while (i < n && line[i] != ' ' && line[i] != '\t' && line[i] != '\r') ++i;
            tokens.push_back(line.substr(start, i - start));
        }
    }
    return tokens;
}

struct TflNode {
    std::string name;
    // Insertion-ordered props: lowercased key -> token values (mirrors GDScript Dictionary).
    std::vector<std::pair<std::string, std::vector<std::string>>> props;
    std::vector<std::vector<std::string>> lines; // __lines__
    bool has_lines = false;
    std::vector<TflNode> children;

    const std::vector<std::string>* find_prop(const std::string& key) const {
        std::string low = to_lower_ascii(key);
        for (auto& kv : props) if (kv.first == low) return &kv.second;
        return nullptr;
    }
    std::vector<std::string>* find_prop_mut(const std::string& key) {
        std::string low = to_lower_ascii(key);
        for (auto& kv : props) if (kv.first == low) return &kv.second;
        return nullptr;
    }
    std::string get_string(const std::string& key, const std::string& dflt = "") const {
        auto* t = find_prop(key);
        return (t && !t->empty()) ? (*t)[0] : dflt;
    }
    long long get_int(const std::string& key, long long dflt = 0) const {
        auto* t = find_prop(key);
        if (!t || t->empty()) return dflt;
        try { return std::stoll(trim_edges((*t)[0])); } catch (...) { return 0; }
    }
    double get_float(const std::string& key, double dflt = 0.0) const {
        auto* t = find_prop(key);
        if (!t || t->empty()) return dflt;
        const char* s = (*t)[0].c_str();
        char* end = nullptr;
        double v = std::strtod(s, &end);
        return (end == s) ? 0.0 : v;
    }
    bool get_bool(const std::string& key, bool dflt = false) const {
        return get_int(key, dflt ? 1 : 0) != 0;
    }
    const TflNode* get_child(const std::string& name) const {
        std::string low = to_lower_ascii(name);
        for (auto& c : children) if (c.name == low) return &c;
        return nullptr;
    }
};

struct TflParser {
    TflNode root;
    // path of child indices from root to current node (empty = root)
    std::vector<size_t> cur_path;
    // stack of paths (root path always at bottom)
    std::vector<std::vector<size_t>> stack;
    bool has_pending = false;
    std::vector<size_t> pending_path;

    TflNode* at(const std::vector<size_t>& path) {
        TflNode* n = &root;
        for (size_t idx : path) n = &n->children[idx];
        return n;
    }

    TflNode parse(const std::string& txt) {
        root = TflNode{};
        root.name = "root";
        cur_path.clear();
        stack.clear();
        stack.push_back(cur_path);
        has_pending = false;
        size_t pos = 0;
        while (pos <= txt.size()) {
            size_t nl = txt.find('\n', pos);
            std::string raw = (nl == std::string::npos) ? txt.substr(pos) : txt.substr(pos, nl - pos);
            pos = (nl == std::string::npos) ? txt.size() + 1 : nl + 1;
            std::vector<std::string> tokens = tokenize_line(raw);
            if (tokens.empty()) continue;
            std::string first = to_lower_ascii(tokens[0]);
            if (first == "{") {
                if (has_pending) {
                    stack.push_back(pending_path);
                    cur_path = pending_path;
                    has_pending = false;
                }
                continue;
            }
            if (first == "}") {
                if (stack.size() > 1) { stack.pop_back(); cur_path = stack.back(); }
                has_pending = false;
                continue;
            }
            if (first == "group" || first == "list") {
                TflNode g;
                g.name = (tokens.size() >= 2) ? to_lower_ascii(tokens[1]) : "unnamed";
                TflNode* cur = at(cur_path);
                cur->children.push_back(std::move(g));
                pending_path = cur_path;
                pending_path.push_back(cur->children.size() - 1);
                has_pending = true;
                if (tokens.size() >= 3 && tokens[2] == "{") {
                    stack.push_back(pending_path);
                    cur_path = pending_path;
                    has_pending = false;
                }
                continue;
            }
            if (first == "start") {
                TflNode g;
                g.name = (tokens.size() >= 2) ? to_lower_ascii(tokens[1]) : "unnamed";
                TflNode* cur = at(cur_path);
                cur->children.push_back(std::move(g));
                cur_path.push_back(cur->children.size() - 1);
                stack.push_back(cur_path);
                continue;
            }
            if (first == "end") {
                if (stack.size() > 1) { stack.pop_back(); cur_path = stack.back(); }
                continue;
            }
            TflNode* cur = at(cur_path);
            if (cur->name == "list" || tokens.size() == 1) {
                cur->lines.push_back(tokens);
                cur->has_lines = true;
            } else {
                std::vector<std::string> vals(tokens.begin() + 1, tokens.end());
                auto* slot = cur->find_prop_mut(first);
                if (slot) *slot = vals;
                else cur->props.emplace_back(first, vals);
                cur->lines.push_back(tokens);
                cur->has_lines = true;
            }
        }
        return std::move(root);
    }
};

static std::string serialize_group_node(const TflNode& node) {
    JsonObj props_out;
    for (auto& kv : node.props) {
        if (kv.first == "__lines__") continue;
        if (kv.second.size() == 1) props_out.set_str(kv.first, kv.second[0]);
        else {
            JsonArr a;
            for (auto& v : kv.second) a.add_str(v);
            props_out.set(kv.first, a.dump());
        }
    }
    JsonObj o;
    o.set_str("name", node.name);
    o.set("props", props_out.dump());
    if (node.name == "list" || node.has_lines) {
        if (node.name == "list" || props_out.kv.empty()) {
            JsonArr lines;
            for (auto& toks : node.lines) {
                JsonArr row;
                for (auto& t : toks) row.add_str(t);
                lines.add(row.dump());
            }
            o.set("lines", lines.dump());
        }
    }
    if (!node.children.empty()) {
        JsonArr ch;
        for (auto& c : node.children) ch.add(serialize_group_node(c));
        o.set("children", ch.dump());
    }
    return o.dump();
}

static bool write_text_file(const std::string& path, const std::string& text, std::string& err) {
    std::error_code ec;
    fs::create_directories(fs::path(path).parent_path(), ec);
    std::ofstream f(path, std::ios::binary | std::ios::trunc);
    if (!f.is_open()) { err = "cannot open output file"; return false; }
    f.write(text.data(), static_cast<std::streamsize>(text.size()));
    f.close();
    if (!f.good()) { err = "write failed"; return false; }
    return true;
}

static bool write_bin_file(const std::string& path, const std::vector<uint8_t>& data, std::string& err) {
    std::error_code ec;
    fs::create_directories(fs::path(path).parent_path(), ec);
    std::ofstream f(path, std::ios::binary | std::ios::trunc);
    if (!f.is_open()) { err = "cannot open output file"; return false; }
    if (!data.empty())
        f.write(reinterpret_cast<const char*>(data.data()), static_cast<std::streamsize>(data.size()));
    f.close();
    if (!f.good()) { err = "write failed"; return false; }
    return true;
}

// --- .mse / .msa / .msm -> JSON (schemas mirror convert_metin2_assets.gd exactly) ---

static std::string convert_mse_json(const std::string& norm_vfs, const TflNode& root) {
    const TflNode* r = &root;
    auto* bsp = r->find_prop("boundingsphereposition");
    double bx = 0, by = 0, bz = 0;
    if (bsp && bsp->size() >= 3) {
        bx = r->get_float("boundingsphereposition", 0.0); // first component; parse all below
        try { bx = std::stod(trim_edges((*bsp)[0])); } catch (...) {}
        try { by = std::stod(trim_edges((*bsp)[1])); } catch (...) {}
        try { bz = std::stod(trim_edges((*bsp)[2])); } catch (...) {}
    }
    JsonObj o;
    o.set("format", json_str("metin2_mse"));
    o.set_str("source", norm_vfs);
    o.set_float("bounding_sphere_radius", r->get_float("boundingsphereradius", 0.0));
    {
        JsonArr a;
        a.add_float(bx); a.add_float(bz); a.add_float(-by); // Godot coords (mirror GDScript)
        o.set("bounding_sphere_position", a.dump());
    }
    o.set("tree", serialize_group_node(*r));
    return o.dump();
}

static std::string convert_msa_json(const std::string& norm_vfs, const TflNode& root) {
    const TflNode* r = &root;
    auto* acc = r->find_prop("accumulation");
    double ax = 0, ay = 0, az = 0;
    if (acc && acc->size() >= 3) {
        try { ax = std::stod(trim_edges((*acc)[0])); } catch (...) {}
        try { ay = std::stod(trim_edges((*acc)[1])); } catch (...) {}
        try { az = std::stod(trim_edges((*acc)[2])); } catch (...) {}
    }
    JsonArr events;
    if (const TflNode* ev = r->get_child("motioneventdata")) {
        for (auto& c : ev->children) events.add(serialize_group_node(c));
    }
    JsonObj o;
    o.set("format", json_str("metin2_msa"));
    o.set_str("source", norm_vfs);
    o.set_str("script_type", r->get_string("scripttype", "MotionData"));
    o.set_str("motion_file", r->get_string("motionfilename", ""));
    o.set_float("motion_duration", r->get_float("motionduration", 0.0));
    {
        JsonArr a;
        a.add_float(ax); a.add_float(ay); a.add_float(az); // raw, no swap (mirror GDScript)
        o.set("accumulation", a.dump());
    }
    o.set("events", events.dump());
    o.set("tree", serialize_group_node(*r));
    return o.dump();
}

static std::string slash_lower(std::string s) {
    for (char& c : s) if (c == '\\') c = '/';
    return to_lower_ascii(s);
}

static std::string extract_msm_skins(const TflNode& node) {
    JsonObj o;
    const char* pairs[3][2] = {{"sourceskin", "targetskin"}, {"sourceskin2", "targetskin2"},
                               {"sourceskin3", "targetskin3"}};
    for (int i = 0; i < 3; ++i) {
        std::string src = slash_lower(node.get_string(pairs[i][0], ""));
        std::string dst = slash_lower(node.get_string(pairs[i][1], ""));
        if (!src.empty() && !dst.empty()) {
            size_t sl = src.find_last_of('/');
            o.set_str(sl == std::string::npos ? src : src.substr(sl + 1), dst);
        }
    }
    return o.dump();
}

static std::string convert_msm_json(const std::string& norm_vfs, const TflNode& root) {
    const TflNode* r = &root;
    JsonArr shapes, hairs;
    if (const TflNode* sg = r->get_child("shapedata")) {
        std::string cur_dir = slash_lower(sg->get_string("pathname", ""));
        for (auto& c : sg->children) {
            std::string sp = slash_lower(c.get_string("specialpath", ""));
            if (!sp.empty()) cur_dir = sp;
            long long idx = c.get_int("shapeindex", -1);
            if (idx < 0) continue;
            JsonObj e;
            e.set_int("shape_index", idx);
            e.set_str("dir", cur_dir);
            e.set_str("model", slash_lower(c.get_string("model", "")));
            e.set("skins", extract_msm_skins(c));
            shapes.add(e.dump());
        }
    }
    if (const TflNode* hg = r->get_child("hairdata")) {
        std::string cur_dir = slash_lower(hg->get_string("pathname", ""));
        for (auto& c : hg->children) {
            std::string sp = slash_lower(c.get_string("specialpath", ""));
            if (!sp.empty()) cur_dir = sp;
            long long idx = c.get_int("hairindex", -1);
            if (idx < 0) continue;
            JsonObj e;
            e.set_int("hair_index", idx);
            e.set_str("dir", cur_dir);
            e.set_str("model", slash_lower(c.get_string("model", "")));
            e.set("skins", extract_msm_skins(c));
            hairs.add(e.dump());
        }
    }
    JsonObj o;
    o.set("format", json_str("metin2_msm"));
    o.set_str("source", norm_vfs);
    o.set_str("base_model", slash_lower(r->get_string("basemodelfilename", "")));
    o.set("shapes", shapes.dump());
    o.set("hairs", hairs.dump());
    o.set("tree", serialize_group_node(*r));
    return o.dump();
}

// --- item_scale.txt / aura_scale.txt -> JSON (schemas mirror convert_metin2_assets.gd) ---

static std::string convert_item_scale_json(const std::string& norm_vfs, const std::string& txt, size_t& n_entries) {
    JsonArr entries;
    n_entries = 0;
    size_t pos = 0;
    while (pos <= txt.size()) {
        size_t nl = txt.find('\n', pos);
        std::string raw = (nl == std::string::npos) ? txt.substr(pos) : txt.substr(pos, nl - pos);
        pos = (nl == std::string::npos) ? txt.size() + 1 : nl + 1;
        std::string stripped = trim_edges(raw);
        if (stripped.empty() || stripped.compare(0, 1, "#") == 0 || stripped.compare(0, 2, "//") == 0)
            continue;
        // Split on tabs first (GDScript: split("\t", false)), else tokenize.
        std::vector<std::string> cols;
        {
            size_t a = 0;
            bool has_tab = stripped.find('\t') != std::string::npos;
            if (has_tab) {
                while (a <= stripped.size()) {
                    size_t t = stripped.find('\t', a);
                    std::string cell = (t == std::string::npos) ? stripped.substr(a) : stripped.substr(a, t - a);
                    cell = trim_edges(cell);
                    if (!cell.empty()) cols.push_back(cell);
                    if (t == std::string::npos) break;
                    a = t + 1;
                }
            }
        }
        if (cols.size() < 9) cols = tokenize_line(stripped);
        if (cols.size() < 9) continue;
        long long vnum = 0;
        try { vnum = std::stoll(trim_edges(cols[0])); } catch (...) { continue; }
        if (vnum <= 0) continue;
        double sx = 0, sy = 0, sz = 0, px = 0, py = 0, pz = 0;
        try {
            sx = std::stod(trim_edges(cols[3])) * 0.01; sy = std::stod(trim_edges(cols[4])) * 0.01;
            sz = std::stod(trim_edges(cols[5])) * 0.01; px = std::stod(trim_edges(cols[6]));
            py = std::stod(trim_edges(cols[7])); pz = std::stod(trim_edges(cols[8]));
        } catch (...) { continue; }
        JsonObj e;
        e.set_int("vnum", vnum);
        e.set_str("job", to_lower_ascii(trim_edges(cols[1])) == trim_edges(cols[1]) ?
                  [&] { std::string s = trim_edges(cols[1]); for (char& c : s) c = std::toupper((unsigned char)c); return s; }() :
                  [&] { std::string s = trim_edges(cols[1]); for (char& c : s) c = std::toupper((unsigned char)c); return s; }());
        {
            std::string s = trim_edges(cols[2]);
            for (char& c : s) c = std::toupper((unsigned char)c);
            e.set_str("sex", s);
        }
        {
            JsonArr a;
            a.add_float(sx); a.add_float(sz); a.add_float(sy);
            e.set("scale", a.dump());
        }
        {
            JsonArr a;
            a.add_float(px); a.add_float(pz); a.add_float(-py);
            e.set("pos", a.dump());
        }
        e.set_int("replicate", 5);
        entries.add(e.dump());
        n_entries++;
    }
    JsonObj o;
    o.set("format", json_str("metin2_item_scale"));
    o.set_str("source", norm_vfs);
    o.set("entries", entries.dump());
    return o.dump();
}

static std::string convert_aura_scale_json(const std::string& norm_vfs, const std::string& txt, size_t& n_entries) {
    JsonArr entries;
    n_entries = 0;
    size_t pos = 0;
    while (pos <= txt.size()) {
        size_t nl = txt.find('\n', pos);
        std::string raw = (nl == std::string::npos) ? txt.substr(pos) : txt.substr(pos, nl - pos);
        pos = (nl == std::string::npos) ? txt.size() + 1 : nl + 1;
        std::string stripped = trim_edges(raw);
        if (stripped.empty() || stripped.compare(0, 1, "#") == 0 || stripped.compare(0, 2, "//") == 0)
            continue;
        std::vector<std::string> cols;
        if (stripped.find('\t') != std::string::npos) {
            size_t a = 0;
            while (a <= stripped.size()) {
                size_t t = stripped.find('\t', a);
                std::string cell = (t == std::string::npos) ? stripped.substr(a) : stripped.substr(a, t - a);
                cell = trim_edges(cell);
                if (!cell.empty()) cols.push_back(cell);
                if (t == std::string::npos) break;
                a = t + 1;
            }
        }
        if (cols.size() < 7) cols = tokenize_line(stripped);
        if (cols.size() < 7) continue;
        long long vnum = 0;
        try { vnum = std::stoll(trim_edges(cols[0])); } catch (...) { continue; }
        if (vnum <= 0) continue;
        double mx = 0, my = 0, mz = 0, pscale = 0;
        try {
            mx = std::stod(trim_edges(cols[3])) * 0.01; my = std::stod(trim_edges(cols[4])) * 0.01;
            mz = std::stod(trim_edges(cols[5])) * 0.01; pscale = std::stod(trim_edges(cols[6]));
        } catch (...) { continue; }
        JsonObj e;
        e.set_int("vnum", vnum);
        {
            std::string s = trim_edges(cols[1]);
            for (char& c : s) c = std::toupper((unsigned char)c);
            e.set_str("job", s);
        }
        {
            std::string s = trim_edges(cols[2]);
            for (char& c : s) c = std::toupper((unsigned char)c);
            e.set_str("sex", s);
        }
        {
            JsonArr a;
            a.add_float(mx); a.add_float(mz); a.add_float(my);
            e.set("mesh_scale", a.dump());
        }
        e.set_float("particle_scale", pscale);
        e.set_int("replicate", 7);
        entries.add(e.dump());
        n_entries++;
    }
    JsonObj o;
    o.set("format", json_str("metin2_aura_scale"));
    o.set_str("source", norm_vfs);
    o.set("entries", entries.dump());
    return o.dump();
}

// --- item_proto / mob_proto -> JSON (keys mirror gd_bridge exactly) ---

static std::string convert_item_proto_json(const std::string& norm_vfs,
                                            const std::vector<m2::ItemProtoEntry>& items) {
    JsonArr arr;
    for (auto& it : items) {
        JsonObj d;
        d.set_int("vnum", it.vnum);
        d.set_int("vnum_range", it.vnum_range);
        d.set_str("name", ensure_valid_utf8(it.name));
        d.set_str("locale_name", ensure_valid_utf8(it.locale_name));
        d.set_int("type", it.type);
        d.set_int("subtype", it.subtype);
        d.set_int("weight", it.weight);
        d.set_int("size", it.size);
        d.set_int("antiflags", it.antiflags);
        d.set_int("flags", it.flags);
        d.set_int("wearflags", it.wearflags);
        d.set_int("immuneflag", it.immuneflag);
        d.set_int("buy_price", it.buy_price);
        d.set_int("sell_price", it.sell_price);
        {
            JsonArr a;
            a.add_int(it.limit_types[0]); a.add_int(it.limit_values[0]);
            a.add_int(it.limit_types[1]); a.add_int(it.limit_values[1]);
            d.set("limits", a.dump());
        }
        {
            JsonArr a;
            for (int k = 0; k < 3; ++k) { a.add_int(it.apply_types[k]); a.add_int(it.apply_values[k]); }
            d.set("applies", a.dump());
        }
        {
            JsonArr a;
            for (int k = 0; k < 6; ++k) a.add_int(it.values[k]);
            d.set("values", a.dump());
        }
        {
            JsonArr a;
            for (int k = 0; k < 3; ++k) a.add_int(it.sockets[k]);
            d.set("sockets", a.dump());
        }
        d.set_int("refined_vnum", it.refined_vnum);
        d.set_int("refine_set", it.refine_set);
        d.set_int("magic_pct", it.magic_pct);
        d.set_int("specular", it.specular);
        d.set_int("gain_socket_pct", it.gain_socket_pct);
        arr.add(d.dump());
    }
    JsonObj o;
    o.set("format", json_str("metin2_item_proto"));
    o.set_str("source", norm_vfs);
    o.set_int("count", static_cast<long long>(items.size()));
    o.set("entries", arr.dump());
    return o.dump();
}

static std::string convert_mob_proto_json(const std::string& norm_vfs,
                                           const std::vector<m2::MobProtoEntry>& mobs) {
    JsonArr arr;
    for (auto& m : mobs) {
        JsonObj d;
        d.set_int("vnum", m.vnum);
        d.set_str("name", ensure_valid_utf8(m.name));
        d.set_str("locale_name", ensure_valid_utf8(m.locale_name));
        d.set_int("type", m.type);
        d.set_int("rank", m.rank);
        d.set_int("battle_type", m.battle_type);
        d.set_int("level", m.level);
        d.set_int("size", m.size);
        d.set_int("gold_min", m.gold_min);
        d.set_int("gold_max", m.gold_max);
        d.set_int("exp", m.exp);
        d.set_int("max_hp", m.max_hp);
        d.set_int("def", m.def);
        d.set_int("ai_flag", m.ai_flag);
        d.set_int("race_flag", m.race_flag);
        d.set_int("immune_flag", m.immune_flag);
        d.set_int("st", m.st);
        d.set_int("dx", m.dx);
        d.set_int("ht", m.ht);
        d.set_int("iq", m.iq);
        d.set_int("damage_min", m.damage_min);
        d.set_int("damage_max", m.damage_max);
        d.set_int("attack_speed", m.attack_speed);
        d.set_int("move_speed", m.move_speed);
        d.set_int("aggressive_hp_pct", m.aggressive_hp_pct);
        d.set_int("aggressive_sight", m.aggressive_sight);
        d.set_int("attack_range", m.attack_range);
        d.set_int("drop_item_vnum", m.drop_item_vnum);
        d.set_int("mount_capacity", m.mount_capacity);
        d.set_int("on_click", m.on_click);
        d.set_int("empire", m.empire);
        d.set_str("folder", ensure_valid_utf8(m.folder));
        d.set_float("dam_multiply", m.dam_multiply);
        arr.add(d.dump());
    }
    JsonObj o;
    o.set("format", json_str("metin2_mob_proto"));
    o.set_str("source", norm_vfs);
    o.set_int("count", static_cast<long long>(mobs.size()));
    o.set("entries", arr.dump());
    return o.dump();
}

// --- .mde / .mdatr -> JSON (keys mirror gd_bridge; Godot-space floats) ---

static std::string convert_mde_json(const std::string& norm_vfs, const m2::MdeData& mde) {
    JsonArr geoms;
    for (auto& g : mde.geoms) {
        JsonObj gd;
        gd.set_str("object_name", ensure_valid_utf8(g.object_name));
        gd.set_str("diffuse_map", g.diffuse_map);
        JsonArr frames;
        for (auto& fr : g.frames) {
            JsonObj fd;
            fd.set_float("visibility", fr.visibility);
            {
                JsonArr a;
                for (auto& p : fr.positions) {
                    JsonArr v;
                    v.add_float(p.x); v.add_float(p.y); v.add_float(p.z);
                    a.add(v.dump());
                }
                fd.set("positions", a.dump());
            }
            {
                JsonArr a;
                for (auto& u : fr.uvs) {
                    JsonArr v;
                    v.add_float(u.x); v.add_float(u.y);
                    a.add(v.dump());
                }
                fd.set("uvs", a.dump());
            }
            {
                JsonArr a;
                for (int32_t i : fr.indices) a.add_int(i);
                fd.set("indices", a.dump());
            }
            frames.add(fd.dump());
        }
        gd.set("frames", frames.dump());
        geoms.add(gd.dump());
    }
    JsonObj o;
    o.set("format", json_str("metin2_mde"));
    o.set_str("source", norm_vfs);
    o.set_int("frame_count", mde.frame_count);
    o.set("geoms", geoms.dump());
    return o.dump();
}

static std::string convert_mdatr_json(const std::string& norm_vfs, const m2::MdatrData& mdatr) {
    JsonArr cols;
    for (auto& c : mdatr.collisions) {
        JsonObj cd;
        cd.set_int("type", c.type);
        {
            JsonArr a;
            a.add_float(c.position.x); a.add_float(c.position.y); a.add_float(c.position.z);
            cd.set("position", a.dump());
        }
        {
            JsonArr a;
            a.add_float(c.dimensions.x); a.add_float(c.dimensions.y); a.add_float(c.dimensions.z);
            cd.set("dimensions", a.dump());
        }
        {
            JsonArr a;
            a.add_float(c.rotation.x); a.add_float(c.rotation.y);
            a.add_float(c.rotation.z); a.add_float(c.rotation.w);
            cd.set("rotation", a.dump());
        }
        cd.set_float("radius", c.radius);
        cols.add(cd.dump());
    }
    JsonArr hv;
    for (auto& p : mdatr.height_verts) {
        JsonArr v;
        v.add_float(p.x); v.add_float(p.y); v.add_float(p.z);
        hv.add(v.dump());
    }
    JsonObj o;
    o.set("format", json_str("metin2_mdatr"));
    o.set_str("source", norm_vfs);
    o.set("collisions", cols.dump());
    o.set("height_verts", hv.dump());
    return o.dump();
}
// ============================================================================
// Mesh math: winding vote (CCW-outward for glTF), smooth normals, matrices
// ============================================================================

static inline m2::Vec3 vsub(m2::Vec3 a, m2::Vec3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
static inline m2::Vec3 vcross(m2::Vec3 a, m2::Vec3 b) {
    return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x};
}
static inline float vdot(m2::Vec3 a, m2::Vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static inline float vlen2(m2::Vec3 v) { return vdot(v, v); }
static inline bool vfinite(m2::Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }
static inline bool qfinite(m2::Quat q) {
    return std::isfinite(q.x) && std::isfinite(q.y) && std::isfinite(q.z) && std::isfinite(q.w);
}
static inline m2::Quat qnormalized(m2::Quat q) {
    float l = std::sqrt(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w);
    if (l < 1e-6f) return {0, 0, 0, 1};
    return {q.x / l, q.y / l, q.z / l, q.w / l};
}

// Mirrors _check_normals_valid: sample ~32 verts, need half non-zero.
static bool check_normals_valid(const std::vector<m2::Vec3>& normals, size_t vcount) {
    if (normals.size() != vcount || vcount == 0) return false;
    size_t step = std::max<size_t>(1, vcount / 32);
    size_t nonzero = 0, sampled = 0;
    for (size_t i = 0; i < vcount; i += step) {
        if (vfinite(normals[i]) && vlen2(normals[i]) > 1e-4f) nonzero++;
        sampled++;
    }
    return nonzero * 2 >= sampled;
}

// Vote: should triangles be swapped (i1<->i2) so glTF CCW faces point outward?
// Geometric CCW outward normal = (b-a)x(c-a). Mirrors _should_flip_winding logic
// (which votes for Godot-CW; the geometric outward normal is identical).
static bool should_swap_for_gltf(const std::vector<m2::Vec3>& positions,
                                  const std::vector<m2::Vec3>& normals,
                                  const std::vector<int32_t>& indices, bool normals_valid) {
    if (!normals_valid) return false; // assume source already CCW (matches GDScript default)
    size_t vcount = positions.size();
    size_t tri_count = indices.size() / 3;
    if (tri_count == 0) return false;
    size_t step = std::max<size_t>(1, tri_count / 128);
    long keep = 0, swap = 0;
    for (size_t t = 0; t < tri_count; t += step) {
        int32_t i0 = indices[t * 3], i1 = indices[t * 3 + 1], i2 = indices[t * 3 + 2];
        if (i0 < 0 || i1 < 0 || i2 < 0 || (size_t)i0 >= vcount || (size_t)i1 >= vcount || (size_t)i2 >= vcount)
            continue;
        m2::Vec3 a = positions[i0], b = positions[i1], c = positions[i2];
        m2::Vec3 g = vcross(vsub(b, a), vsub(c, a)); // CCW outward
        if (vlen2(g) <= 1e-10f) continue;
        m2::Vec3 n{normals[i0].x + normals[i1].x + normals[i2].x,
             normals[i0].y + normals[i1].y + normals[i2].y,
             normals[i0].z + normals[i1].z + normals[i2].z};
        float d = vdot(g, n);
        if (d > 0) keep++;
        else if (d < 0) swap++;
    }
    if (keep == 0 && swap == 0) return false;
    return swap > keep;
}

// Area-weighted smooth normals over final (CCW) index order. Mirrors _compute_smooth_normals.
static std::vector<m2::Vec3> compute_smooth_normals_ccw(const std::vector<m2::Vec3>& positions,
                                                         const std::vector<int32_t>& indices) {
    size_t vcount = positions.size();
    std::vector<m2::Vec3> acc(vcount, {0, 0, 0});
    size_t tri_count = indices.size() / 3;
    for (size_t t = 0; t < tri_count; ++t) {
        int32_t i0 = indices[t * 3], i1 = indices[t * 3 + 1], i2 = indices[t * 3 + 2];
        if (i0 < 0 || i1 < 0 || i2 < 0 || (size_t)i0 >= vcount || (size_t)i1 >= vcount || (size_t)i2 >= vcount)
            continue;
        m2::Vec3 a = positions[i0], b = positions[i1], c = positions[i2];
        m2::Vec3 fn = vcross(vsub(b, a), vsub(c, a));
        if (vlen2(fn) > 1e-12f) {
            acc[i0] = {acc[i0].x + fn.x, acc[i0].y + fn.y, acc[i0].z + fn.z};
            acc[i1] = {acc[i1].x + fn.x, acc[i1].y + fn.y, acc[i1].z + fn.z};
            acc[i2] = {acc[i2].x + fn.x, acc[i2].y + fn.y, acc[i2].z + fn.z};
        }
    }
    for (size_t i = 0; i < vcount; ++i) {
        float l2 = vlen2(acc[i]);
        if (l2 > 1e-10f) {
            float l = std::sqrt(l2);
            acc[i] = {acc[i].x / l, acc[i].y / l, acc[i].z / l};
        } else acc[i] = {0, 1, 0};
    }
    return acc;
}

// --- 4x4 helpers (row-major) for inverse-bind fallback from rest chain ---
struct Mat4 {
    float m[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
};

static Mat4 mat4_from_trs(const m2::Vec3& t, const m2::Quat& q, const m2::Vec3& s) {
    float x = q.x, y = q.y, z = q.z, w = q.w;
    float xx = x * x, yy = y * y, zz = z * z, xy = x * y, xz = x * z, yz = y * z;
    float wx = w * x, wy = w * y, wz = w * z;
    Mat4 o;
    o.m[0] = (1 - 2 * (yy + zz)) * s.x; o.m[1] = 2 * (xy + wz) * s.x; o.m[2] = 2 * (xz - wy) * s.x; o.m[3] = t.x;
    o.m[4] = 2 * (xy - wz) * s.y; o.m[5] = (1 - 2 * (xx + zz)) * s.y; o.m[6] = 2 * (yz + wx) * s.y; o.m[7] = t.y;
    o.m[8] = 2 * (xz + wy) * s.z; o.m[9] = 2 * (yz - wx) * s.z; o.m[10] = (1 - 2 * (xx + yy)) * s.z; o.m[11] = t.z;
    o.m[12] = 0; o.m[13] = 0; o.m[14] = 0; o.m[15] = 1;
    return o;
}

static Mat4 mat4_mul(const Mat4& a, const Mat4& b) {
    Mat4 o;
    for (int r = 0; r < 4; ++r)
        for (int c = 0; c < 4; ++c)
            o.m[r * 4 + c] = a.m[r * 4 + 0] * b.m[0 * 4 + c] + a.m[r * 4 + 1] * b.m[1 * 4 + c] +
                             a.m[r * 4 + 2] * b.m[2 * 4 + c] + a.m[r * 4 + 3] * b.m[3 * 4 + c];
    return o;
}

// Affine inverse (assumes last row 0,0,0,1). Returns false if singular.
static bool mat4_affine_inverse(const Mat4& a, Mat4& out) {
    float a00 = a.m[0], a01 = a.m[1], a02 = a.m[2];
    float a10 = a.m[4], a11 = a.m[5], a12 = a.m[6];
    float a20 = a.m[8], a21 = a.m[9], a22 = a.m[10];
    float c00 = a11 * a22 - a12 * a21, c01 = a12 * a20 - a10 * a22, c02 = a10 * a21 - a11 * a20;
    float det = a00 * c00 + a01 * c01 + a02 * c02;
    if (std::fabs(det) < 1e-12f) return false;
    float inv = 1.0f / det;
    out.m[0] = c00 * inv; out.m[1] = (a02 * a21 - a01 * a22) * inv; out.m[2] = (a01 * a12 - a02 * a11) * inv;
    out.m[4] = c01 * inv; out.m[5] = (a00 * a22 - a02 * a20) * inv; out.m[6] = (a02 * a10 - a00 * a12) * inv;
    out.m[8] = c02 * inv; out.m[9] = (a01 * a20 - a00 * a21) * inv; out.m[10] = (a00 * a11 - a01 * a10) * inv;
    float tx = a.m[3], ty = a.m[7], tz = a.m[11];
    out.m[3] = -(out.m[0] * tx + out.m[1] * ty + out.m[2] * tz);
    out.m[7] = -(out.m[4] * tx + out.m[5] * ty + out.m[6] * tz);
    out.m[11] = -(out.m[8] * tx + out.m[9] * ty + out.m[10] * tz);
    out.m[12] = 0; out.m[13] = 0; out.m[14] = 0; out.m[15] = 1;
    return true;
}

// Validate file inv_world like inv_world_array_to_transform (finite + det != 0).
static bool inv_world_valid(const float m[16]) {
    for (int i = 0; i < 12; ++i) if (!std::isfinite(m[i])) return false;
    m2::Vec3 bx{m[0], m[4], m[8]}, by{m[1], m[5], m[9]}, bz{m[2], m[6], m[10]};
    return std::fabs(vdot(bx, vcross(by, bz))) >= 1e-8f;
}

// ============================================================================
// Shared converter context: VFS, texture basename index, decode cache
// ============================================================================

struct DecodedTex {
    bool ok = false;
    int w = 0, h = 0;
    std::vector<uint8_t> rgba;      // decoded pixels (DDS/TGA/BMP)
    std::vector<uint8_t> raw_bytes; // passthrough source bytes (PNG/JPG)
    std::string raw_mime;           // "image/png" | "image/jpeg" | ""
};

struct ConvCtx {
    m2::EterPackVFS* vfs = nullptr;
    std::unordered_map<std::string, std::string> tex_basename_index; // lower basename -> vfs path
    std::mutex tex_mutex;
    std::unordered_map<std::string, std::shared_ptr<DecodedTex>> tex_cache;
};

static std::shared_ptr<DecodedTex> load_decoded_texture(const std::string& resolved_vfs, ConvCtx& ctx) {
    {
        std::lock_guard<std::mutex> lk(ctx.tex_mutex);
        auto it = ctx.tex_cache.find(resolved_vfs);
        if (it != ctx.tex_cache.end()) return it->second;
    }
    auto out = std::make_shared<DecodedTex>();
    std::vector<uint8_t> bytes;
    if (!resolved_vfs.empty() && ctx.vfs->read_file(resolved_vfs, bytes) && !bytes.empty()) {
        // Sniff magic first: packs lie about extensions (PNG/JPG/DDS bytes as .tga).
        if (is_png_bytes(bytes)) {
            out->ok = true;
            out->raw_bytes = std::move(bytes);
            out->raw_mime = "image/png";
        } else if (is_jpg_bytes(bytes)) {
            out->ok = true;
            out->raw_bytes = std::move(bytes);
            out->raw_mime = "image/jpeg";
        } else {
            std::string ext = get_ext(resolved_vfs);
            m2::DecodedImage img;
            bool dec = false;
            if (is_dds_bytes(bytes) || ext == "dds") {
                dec = m2::decode_image_rgba(bytes.data(), bytes.size(), "dds", false, img);
            } else if (is_bmp_bytes(bytes) || ext == "bmp") {
                dec = decode_bmp_rgba(bytes.data(), bytes.size(), img);
            } else {
                dec = m2::decode_image_rgba(bytes.data(), bytes.size(), "tga", false, img);
                if (!dec) dec = m2::decode_image_rgba(bytes.data(), bytes.size(), "dds", false, img);
            }
            if (dec && img.width > 0 && img.height > 0 &&
                img.rgba.size() == static_cast<size_t>(img.width) * img.height * 4) {
                out->ok = true;
                out->w = img.width;
                out->h = img.height;
                out->rgba = std::move(img.rgba);
            }
        }
    }
    {
        std::lock_guard<std::mutex> lk(ctx.tex_mutex);
        ctx.tex_cache[resolved_vfs] = out;
    }
    return out;
}

// Probe one candidate with .tga<->.dds fallback (mirrors _probe_vfs_texture_with_ext_fallback).
static std::string probe_tex_candidate(const std::string& cand, ConvCtx& ctx) {
    if (cand.empty()) return "";
    if (ctx.vfs->file_exists(cand)) return cand;
    if (cand.size() > 4 && cand.compare(cand.size() - 4, 4, ".tga") == 0) {
        std::string alt = cand.substr(0, cand.size() - 4) + ".dds";
        if (ctx.vfs->file_exists(alt)) return alt;
    } else if (cand.size() > 4 && cand.compare(cand.size() - 4, 4, ".dds") == 0) {
        std::string alt = cand.substr(0, cand.size() - 4) + ".tga";
        if (ctx.vfs->file_exists(alt)) return alt;
    }
    return "";
}

// Full GR2 texture resolution (mirrors _resolve_texture_path/_resolve_vfs_texture_candidate).
static std::string resolve_gr2_texture(const std::string& raw_tex, const std::string& gr2_dir, ConvCtx& ctx) {
    std::string norm = norm_vfs(raw_tex);
    if (norm.empty()) return "";
    // Collapse redundant leading drive segment some materials embed (e.g. "d:/d:/ymir...").
    while (norm.size() > 3 && norm[1] == ':' && norm.compare(3, 3, "d:/") == 0) norm.erase(0, 3);
    std::string base = get_basename(norm);
    bool has_drive = norm.size() >= 2 && norm[1] == ':';
    std::vector<std::string> cands;
    if (!gr2_dir.empty()) {
        if (!has_drive) cands.push_back(simplify_vfs_path(gr2_dir + "/" + norm));
        if (!base.empty()) cands.push_back(simplify_vfs_path(gr2_dir + "/" + base));
    }
    cands.push_back(simplify_vfs_path(norm));
    if (!has_drive && norm.compare(0, 10, "ymir work/") == 0) cands.push_back("d:/" + norm);
    size_t yw = norm.find("ymir work/");
    if (yw != std::string::npos) cands.push_back("d:/" + norm.substr(yw));
    for (auto& c : cands) {
        std::string hit = probe_tex_candidate(c, ctx);
        if (!hit.empty()) return hit;
    }
    // Basename index fallback (DDS priority, built once at startup).
    if (!base.empty()) {
        auto it = ctx.tex_basename_index.find(base);
        if (it != ctx.tex_basename_index.end()) return it->second;
        if (base.size() > 4 && base.compare(base.size() - 4, 4, ".tga") == 0) {
            it = ctx.tex_basename_index.find(base.substr(0, base.size() - 4) + ".dds");
            if (it != ctx.tex_basename_index.end()) return it->second;
        } else if (base.size() > 4 && base.compare(base.size() - 4, 4, ".dds") == 0) {
            it = ctx.tex_basename_index.find(base.substr(0, base.size() - 4) + ".tga");
            if (it != ctx.tex_basename_index.end()) return it->second;
        }
    }
    return "";
}

// SPT texture probes (mirrors SpeedTreeBuilder._load_tree_texture).
static std::string resolve_spt_texture(const std::string& raw_tex, const std::string& spt_dir, ConvCtx& ctx) {
    std::string norm = norm_vfs(raw_tex);
    if (norm.empty()) return "";
    std::string hit = probe_tex_candidate(norm, ctx);
    if (!hit.empty()) return hit;
    std::string base = get_basename(norm);
    if (!spt_dir.empty() && !base.empty()) {
        std::string local = simplify_vfs_path(spt_dir + "/" + base);
        if (local != norm) {
            hit = probe_tex_candidate(local, ctx);
            if (!hit.empty()) return hit;
        }
    }
    if (norm.compare(0, 3, "d:/") != 0 && norm.compare(0, 10, "ymir work/") == 0) {
        hit = probe_tex_candidate("d:/" + norm, ctx);
        if (!hit.empty()) return hit;
    }
    return "";
}

// Species/regional leaf fallback chain (mirrors _load_leaf_texture exactly).
static std::string resolve_spt_leaf(const std::string& composite, const std::string& spt_dir,
                                     const std::string& spt_file_lower, ConvCtx& ctx) {
    std::string hit = resolve_spt_texture(composite, spt_dir, ctx);
    if (!hit.empty()) return hit;
    const std::string& fn = spt_file_lower;
    std::vector<std::string> cands;
    auto has = [&](const char* s) { return fn.find(s) != std::string::npos; };
    if (has("pine") || has("spruce") || has("cypress") || has("cedar") || has("fir")) {
        cands.push_back("d:/ymir work/tree/shye/asian/pinebigleaves.dds");
        cands.push_back("d:/ymir work/tree/shye/asian/spruceleaves.dds");
    } else if (has("palm") || has("coconut") || has("banana")) {
        cands.push_back("d:/ymir work/tree/shye/asian/palmleaves.dds");
    } else if (has("snow") || has("winter")) {
        cands.push_back("d:/ymir work/tree/shye/asian/2/snowleaves.dds");
    } else if (has("beech")) {
        cands.push_back("d:/ymir work/tree/shye/asian/beechleaves.dds");
    } else if (has("olive")) {
        cands.push_back("d:/ymir work/tree/shye/asian/oliveleaves.dds");
    } else if (has("willow")) {
        cands.push_back("d:/ymir work/tree/shye/asian/weepingleaves.dds");
    } else if (has("maple")) {
        cands.push_back("d:/ymir work/tree/wom/ot/treejapanesemapleleaves.dds");
    } else if (has("oak")) {
        cands.push_back("d:/ymir work/tree/wom/ot/treeenglishoakleavessu.dds");
    }
    if (fn.compare(0, 3, "b1_") == 0) {
        cands.push_back("d:/ymir work/tree/shye/asian/leaves.dds");
        cands.push_back("d:/ymir work/tree/compositemapb1.dds");
    } else if (fn.compare(0, 3, "b2_") == 0) {
        cands.push_back("d:/ymir work/tree/shye/asian/greenleaves.dds");
        cands.push_back("d:/ymir work/tree/compositemapb2.dds");
    } else if (fn.compare(0, 3, "b3_") == 0) {
        cands.push_back("d:/ymir work/tree/shye/asian/leaves.dds");
        cands.push_back("d:/ymir work/tree/compositemapb3.dds");
    } else if (fn.compare(0, 3, "n1_") == 0) {
        cands.push_back("d:/ymir work/tree/shye/asian/pinebigleaves.dds");
        cands.push_back("d:/ymir work/tree/compositemapn1.dds");
    } else if (fn.compare(0, 3, "n2_") == 0) {
        cands.push_back("d:/ymir work/tree/shye/asian/oliveleaves.dds");
        cands.push_back("d:/ymir work/tree/compositemapn2.dds");
    }
    cands.push_back("d:/ymir work/tree/shye/asian/leaves.dds");
    cands.push_back("d:/ymir work/tree/shye/asian/greenleaves.dds");
    cands.push_back("d:/ymir work/tree/compositemapb1.dds");
    for (auto& c : cands) {
        hit = probe_tex_candidate(c, ctx);
        if (!hit.empty()) return hit;
    }
    return "";
}

// Combine diffuse + opacity into final RGBA (mirrors _build_pbr_export_material).
// Returns false when neither resolves; out_rgba always w*h*4 on success.
static bool combine_material_rgba(const std::string& diff_vfs, const std::string& op_vfs, ConvCtx& ctx,
                                   std::vector<uint8_t>& out_rgba, int& w, int& h,
                                   const std::vector<uint8_t>** passthrough_bytes, std::string* passthrough_mime) {
    *passthrough_bytes = nullptr;
    std::shared_ptr<DecodedTex> diff, op;
    if (!diff_vfs.empty()) diff = load_decoded_texture(diff_vfs, ctx);
    if (!op_vfs.empty() && op_vfs != diff_vfs) op = load_decoded_texture(op_vfs, ctx);
    bool diff_ok = diff && diff->ok;
    bool op_ok = op && op->ok;
    if (!diff_ok && !op_ok) return false;

    // Fast path: single PNG/JPEG source, no combine -> embed raw bytes.
    if (diff_ok && !op_ok && !diff->raw_bytes.empty()) {
        *passthrough_bytes = &diff->raw_bytes;
        if (passthrough_mime) *passthrough_mime = diff->raw_mime;
        w = 0; h = 0;
        return true;
    }
    if (!diff_ok && op_ok && !op->raw_bytes.empty()) {
        *passthrough_bytes = &op->raw_bytes;
        if (passthrough_mime) *passthrough_mime = op->raw_mime;
        w = 0; h = 0;
        return true;
    }
    // Decoded path: need RGBA for both sides (passthrough sources embed directly only
    // when uncombined; combined sources that are PNG/JPG have no RGBA -> decode fails
    // gracefully here by treating missing RGBA as opaque white of unknown size: skip op).
    const DecodedTex* d = diff_ok ? diff.get() : nullptr;
    const DecodedTex* o = op_ok ? op.get() : nullptr;
    if (d && d->rgba.empty()) d = nullptr; // PNG/JPG passthrough can't combine -> drop
    if (o && o->rgba.empty()) o = nullptr;
    if (!d && !o) {
        // Both were passthrough-only: prefer diffuse raw bytes.
        if (diff_ok && !diff->raw_bytes.empty()) {
            *passthrough_bytes = &diff->raw_bytes;
            if (passthrough_mime) *passthrough_mime = diff->raw_mime;
            return true;
        }
        if (op_ok && !op->raw_bytes.empty()) {
            *passthrough_bytes = &op->raw_bytes;
            if (passthrough_mime) *passthrough_mime = op->raw_mime;
            return true;
        }
        return false;
    }
    if (d) {
        w = d->w; h = d->h;
        out_rgba = d->rgba;
        if (o) {
            std::vector<uint8_t> op_rgba = o->rgba;
            if (o->w != w || o->h != h) op_rgba = rescale_rgba_bilinear(o->rgba, o->w, o->h, w, h);
            for (int i = 0; i < w * h; ++i) {
                uint8_t dc_a = out_rgba[i * 4 + 3];
                uint8_t oc_a = op_rgba[i * 4 + 3], oc_r = op_rgba[i * 4 + 0];
                uint8_t alpha_mul = (oc_a < 253) ? oc_a : oc_r; // oc.a<0.99 ? oc.a : oc.r
                out_rgba[i * 4 + 3] = static_cast<uint8_t>((dc_a * alpha_mul + 127) / 255);
            }
        }
    } else {
        w = o->w; h = o->h;
        out_rgba = o->rgba;
    }
    return true;
}

static bool all_opaque(const std::vector<uint8_t>& rgba) {
    for (size_t i = 3; i < rgba.size(); i += 4) if (rgba[i] != 255) return false;
    return true;
}

// Encode final RGBA to PNG bytes (RGB8 when fully opaque to save space).
static bool rgba_to_png_bytes(const std::vector<uint8_t>& rgba, int w, int h, std::vector<uint8_t>& png) {
    if (all_opaque(rgba)) {
        std::vector<uint8_t> rgb(static_cast<size_t>(w) * h * 3);
        for (int i = 0; i < w * h; ++i) {
            rgb[i * 3 + 0] = rgba[i * 4 + 0];
            rgb[i * 3 + 1] = rgba[i * 4 + 1];
            rgb[i * 3 + 2] = rgba[i * 4 + 2];
        }
        return png_encode(w, h, 2, 8, rgb, png);
    }
    return png_encode(w, h, 6, 8, rgba, png);
}
// ============================================================================
// Skeleton assembly (mirrors _build_skeleton topo order + rest sanitization)
// ============================================================================

struct SkelBone {
    std::string name;
    int parent_orig = -1; // index in original bone array
    m2::Vec3 pos{0, 0, 0};
    m2::Quat rot{0, 0, 0, 1};
    m2::Vec3 scale{1, 1, 1};
    float inv_world[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
    bool file_inv = false; // inv_world came from the .gr2 (vs computed rest-inverse)
};

static void collect_bone_topo(int idx, const std::vector<SkelBone>& bones,
                               std::vector<char>& visited, std::vector<int>& order) {
    // Iterative ancestor-chain walk (mirrors _collect_bone_topo).
    std::vector<int> chain;
    int cur = idx;
    int n = static_cast<int>(bones.size());
    while (cur >= 0 && cur < n && visited[cur] == 0) {
        visited[cur] = 1;
        chain.push_back(cur);
        int p = bones[cur].parent_orig;
        if (p < 0 || p >= n || p == cur) break;
        if (visited[p] != 0) break;
        cur = p;
    }
    for (int k = static_cast<int>(chain.size()) - 1; k >= 0; --k) {
        visited[chain[k]] = 2;
        order.push_back(chain[k]);
    }
}

struct Skeleton {
    std::vector<SkelBone> bones;   // original order
    std::vector<int> topo;         // joint order: topo[joint] = orig index
    std::vector<int> orig_to_joint;
    std::unordered_map<std::string, int> by_name;  // exact -> joint
    std::unordered_map<std::string, int> by_lower; // lower -> joint
    bool from_file = false;

    void build(const std::vector<SkelBone>& src, bool is_file) {
        bones = src;
        from_file = is_file;
        int n = static_cast<int>(bones.size());
        std::vector<char> visited(n, 0);
        topo.clear();
        for (int i = 0; i < n; ++i) if (visited[i] == 0) collect_bone_topo(i, bones, visited, topo);
        orig_to_joint.assign(n, -1);
        for (int j = 0; j < static_cast<int>(topo.size()); ++j) orig_to_joint[topo[j]] = j;
        by_name.clear();
        by_lower.clear();
        for (int j = 0; j < static_cast<int>(topo.size()); ++j) {
            const std::string& nm = bones[topo[j]].name;
            if (!nm.empty() && !by_name.count(nm)) by_name[nm] = j;
            std::string low = to_lower_ascii(trim_edges(nm));
            if (!low.empty() && !by_lower.count(low)) by_lower[low] = j;
        }
    }

    // Resolve mesh/animation bone name -> joint (exact, lower, ancestor walk).
    int resolve(const std::string& name) const {
        if (name.empty()) return -1;
        auto it = by_name.find(name);
        if (it != by_name.end()) return it->second;
        std::string low = to_lower_ascii(trim_edges(name));
        auto lt = by_lower.find(low);
        if (lt != by_lower.end()) return lt->second;
        // Ancestor walk: find orig bone by name, walk parents for a joint match.
        int orig = -1;
        for (int i = 0; i < static_cast<int>(bones.size()); ++i) {
            if (bones[i].name == name || to_lower_ascii(trim_edges(bones[i].name)) == low) {
                orig = i;
                break;
            }
        }
        int guard = 0;
        while (orig >= 0 && orig < static_cast<int>(bones.size()) && guard++ < 4096) {
            int p = bones[orig].parent_orig;
            if (p < 0 || p >= static_cast<int>(bones.size()) || p == orig) break;
            orig = p;
            auto jt = by_name.find(bones[orig].name);
            if (jt != by_name.end()) return jt->second;
            auto jl = by_lower.find(to_lower_ascii(trim_edges(bones[orig].name)));
            if (jl != by_lower.end()) return jl->second;
        }
        return -1;
    }

    // Global rest matrix (row-major) for a joint, via parent chain.
    Mat4 global_rest(int joint) const {
        int orig = topo[joint];
        Mat4 local = mat4_from_trs(bones[orig].pos, bones[orig].rot, bones[orig].scale);
        int p = bones[orig].parent_orig;
        if (p < 0 || p >= static_cast<int>(bones.size()) || p == orig) return local;
        int pj = (p < static_cast<int>(orig_to_joint.size())) ? orig_to_joint[p] : -1;
        if (pj < 0) return local;
        return mat4_mul(global_rest(pj), local);
    }

    // Column-major inverse-bind matrices for all joints (file IBM or rest-inverse).
    std::vector<float> inverse_bind_matrices() const {
        std::vector<float> o;
        o.reserve(topo.size() * 16);
        for (size_t j = 0; j < topo.size(); ++j) {
            int orig = topo[j];
            Mat4 ibm;
            bool use_file = from_file && bones[orig].file_inv && inv_world_valid(bones[orig].inv_world);
            if (use_file) {
                std::memcpy(ibm.m, bones[orig].inv_world, sizeof(ibm.m));
            } else {
                Mat4 g = global_rest(static_cast<int>(j));
                if (!mat4_affine_inverse(g, ibm)) ibm = Mat4{};
            }
            // Row-major -> column-major for glTF.
            for (int c = 0; c < 4; ++c)
                for (int r = 0; r < 4; ++r) o.push_back(ibm.m[r * 4 + c]);
        }
        return o;
    }
};

static std::vector<SkelBone> sanitize_file_bones(const m2::Gr2Skeleton& sk) {
    std::vector<SkelBone> o;
    o.reserve(sk.bones.size());
    for (size_t i = 0; i < sk.bones.size(); ++i) {
        const m2::Gr2Bone& b = sk.bones[i];
        SkelBone sb;
        sb.name = b.name.empty() ? ("Bone_" + std::to_string(i)) : b.name;
        sb.parent_orig = b.parent_index;
        sb.pos = vfinite(b.pos) ? b.pos : m2::Vec3{0, 0, 0};
        float ql2 = b.rot.x * b.rot.x + b.rot.y * b.rot.y + b.rot.z * b.rot.z + b.rot.w * b.rot.w;
        sb.rot = (qfinite(b.rot) && ql2 > 1e-8f) ? qnormalized(b.rot) : m2::Quat{0, 0, 0, 1};
        sb.scale = (vfinite(b.scale) && vlen2(b.scale) >= 1e-8f) ? b.scale : m2::Vec3{1, 1, 1};
        std::memcpy(sb.inv_world, b.inv_world, sizeof(sb.inv_world));
        sb.file_inv = true;
        o.push_back(sb);
    }
    return o;
}

static std::vector<SkelBone> synth_flat_bones(const std::vector<std::string>& names) {
    std::vector<SkelBone> o;
    for (size_t i = 0; i < names.size(); ++i) {
        SkelBone sb;
        sb.name = names[i].empty() ? ("Bone_" + std::to_string(i)) : names[i];
        o.push_back(sb);
    }
    return o;
}

// ============================================================================
// .gr2 -> .glb
// ============================================================================

struct Gr2Stats {
    int mesh_count = 0;
    int joint_count = 0;
    int anim_count = 0;
    bool synth_skeleton = false;
};

static bool convert_gr2_to_glb(const std::string& norm_vfs, const std::vector<uint8_t>& data,
                                ConvCtx& ctx, const std::string& out_path, Gr2Stats& stats,
                                std::string& err) {
    m2::Gr2File gr2;
    std::string parse_err;
    if (!m2::parse_gr2(data.data(), data.size(), gr2, parse_err)) {
        err = parse_err.empty() ? "gr2 parse failed" : parse_err;
        return false;
    }
    if (gr2.skeletons.empty() && gr2.meshes.empty() && gr2.animations.empty()) {
        err = "empty gr2 (no skeletons/meshes/animations)";
        return false;
    }
    std::string gr2_dir = get_dirname(norm_vfs);
    bool force_two_sided = norm_vfs.find("/hair/") != std::string::npos ||
                           norm_vfs.find("/wing/") != std::string::npos ||
                           norm_vfs.find("/pc/") != std::string::npos ||
                           norm_vfs.find("/pc2/") != std::string::npos;

    // --- Skeleton ---
    Skeleton skel;
    if (!gr2.skeletons.empty() && !gr2.skeletons[0].bones.empty()) {
        skel.build(sanitize_file_bones(gr2.skeletons[0]), true);
    }
    // Motion-only files (empty/missing skeleton): synthesize a flat skeleton
    // from animation track bone names so motion GLBs keep every channel for
    // runtime retargeting onto the character skeleton.
    if (skel.topo.empty() && !gr2.animations.empty()) {
        std::vector<std::string> names;
        std::set<std::string> seen;
        for (auto& a : gr2.animations)
            for (auto& t : a.tracks)
                if (!t.bone_name.empty() && !seen.count(t.bone_name)) {
                    seen.insert(t.bone_name);
                    names.push_back(t.bone_name);
                }
        skel.build(synth_flat_bones(names), false);
        stats.synth_skeleton = true;
    }
    if (skel.topo.empty()) {
        // Preserve skinning data for rigged meshes whose skeleton lives in another
        // file (armor/weapon parts): synthesize identity joints from mesh bone names
        // so JOINTS/WEIGHTS survive for runtime retargeting.
        std::vector<std::string> names;
        std::set<std::string> seen;
        for (auto& m : gr2.meshes)
            for (auto& bn : m.bone_names)
                if (!bn.empty() && !seen.count(bn)) {
                    seen.insert(bn);
                    names.push_back(bn);
                }
        if (!names.empty()) {
            skel.build(synth_flat_bones(names), false);
            stats.synth_skeleton = true;
        }
    }
    bool has_skel = !skel.topo.empty();
    stats.joint_count = static_cast<int>(skel.topo.size());

    GlbBuilder glb;
    std::unordered_map<std::string, int> tex_by_key; // "diff|op" -> texture idx
    std::unordered_map<std::string, int> mat_by_key;

    // --- Meshes ---
    std::vector<int> mesh_node_indices;
    for (size_t mi = 0; mi < gr2.meshes.size(); ++mi) {
        const m2::Gr2Mesh& m = gr2.meshes[mi];
        size_t vcount = m.positions.size();
        if (vcount == 0 || m.indices.size() < 3) continue;

        std::vector<m2::Vec2> uvs = m.uvs;
        if (uvs.size() != vcount) uvs.assign(vcount, m2::Vec2{0, 0});
        bool normals_valid = check_normals_valid(m.normals, vcount);
        std::vector<int32_t> indices = m.indices;
        if (should_swap_for_gltf(m.positions, m.normals, indices, normals_valid)) {
            for (size_t t = 0; t + 2 < indices.size(); t += 3)
                std::swap(indices[t + 1], indices[t + 2]);
        }
        std::vector<m2::Vec3> normals = m.normals;
        if (!normals_valid) normals = compute_smooth_normals_ccw(m.positions, indices);
        else if (normals.size() != vcount) normals = compute_smooth_normals_ccw(m.positions, indices);

        // Skinning classification (mirrors build_export_scene + _build_array_mesh).
        bool has_vtx_skin = m.bone_indices.size() >= vcount * 4 && m.bone_weights.size() >= vcount * 4;
        bool use_skinning = false;
        int rigid_joint = -1;
        std::vector<int32_t> local_to_joint(m.bone_names.size(), -1);
        if (has_skel) {
            for (size_t bi = 0; bi < m.bone_names.size(); ++bi)
                local_to_joint[bi] = skel.resolve(m.bone_names[bi]);
            if (has_vtx_skin) {
                use_skinning = true;
            } else if (!m.is_rigid) {
                use_skinning = false; // flagged skinned but no data -> static
            } else {
                for (int j : local_to_joint)
                    if (j >= 0) {
                        rigid_joint = j;
                        use_skinning = true;
                        break;
                    }
            }
        }

        std::vector<int32_t> joints;
        std::vector<float> weights;
        if (use_skinning) {
            joints.resize(vcount * 4);
            weights.resize(vcount * 4);
            if (has_vtx_skin) {
                for (size_t v = 0; v < vcount; ++v) {
                    int b[4];
                    float w[4];
                    for (int k = 0; k < 4; ++k) {
                        int32_t li = m.bone_indices[v * 4 + k];
                        int j = (li >= 0 && (size_t)li < local_to_joint.size()) ? local_to_joint[li] : -1;
                        if (j < 0 || j >= static_cast<int>(skel.topo.size())) {
                            b[k] = 0;
                            w[k] = 0.0f;
                        } else {
                            b[k] = j;
                            w[k] = m.bone_weights[v * 4 + k];
                            if (!std::isfinite(w[k]) || w[k] < 0) w[k] = 0;
                        }
                    }
                    float sum = w[0] + w[1] + w[2] + w[3];
                    if (sum > 1e-6f) {
                        for (int k = 0; k < 4; ++k) w[k] /= sum;
                    } else {
                        b[0] = 0; w[0] = 1.0f; w[1] = w[2] = w[3] = 0.0f;
                    }
                    for (int k = 0; k < 4; ++k) {
                        joints[v * 4 + k] = b[k];
                        weights[v * 4 + k] = w[k];
                    }
                }
            } else {
                for (size_t v = 0; v < vcount; ++v) {
                    joints[v * 4 + 0] = rigid_joint;
                    joints[v * 4 + 1] = joints[v * 4 + 2] = joints[v * 4 + 3] = 0;
                    weights[v * 4 + 0] = 1.0f;
                    weights[v * 4 + 1] = weights[v * 4 + 2] = weights[v * 4 + 3] = 0.0f;
                }
            }
        }

        // Groups -> primitives (parser guarantees >= 1 group when indices exist).
        std::vector<std::string> prims;
        int pos_acc = -1, nrm_acc = -1, uv_acc = -1, j_acc = -1, w_acc = -1;
        bool accs_done = false;
        for (auto& g : m.groups) {
            size_t tri_first = g.tri_first < 0 ? 0 : static_cast<size_t>(g.tri_first);
            size_t tri_count = g.tri_count < 0 ? 0 : static_cast<size_t>(g.tri_count);
            size_t avail_tris = indices.size() / 3;
            if (tri_first >= avail_tris) continue;
            tri_count = std::min(tri_count, avail_tris - tri_first);
            std::vector<int32_t> surf_idx;
            surf_idx.reserve(tri_count * 3);
            for (size_t t = 0; t < tri_count; ++t) {
                int32_t i0 = indices[(tri_first + t) * 3 + 0];
                int32_t i1 = indices[(tri_first + t) * 3 + 1];
                int32_t i2 = indices[(tri_first + t) * 3 + 2];
                if (i0 < 0 || i1 < 0 || i2 < 0 || (size_t)i0 >= vcount || (size_t)i1 >= vcount ||
                    (size_t)i2 >= vcount)
                    continue;
                if (i0 == i1 || i1 == i2 || i0 == i2) continue;
                surf_idx.push_back(i0);
                surf_idx.push_back(i1);
                surf_idx.push_back(i2);
            }
            if (surf_idx.size() < 3) continue;

            // Material (mirrors _build_pbr_export_material).
            const m2::Gr2Material* gmat = nullptr;
            if (g.material_index >= 0 && (size_t)g.material_index < m.materials.size())
                gmat = &m.materials[g.material_index];
            else if (!m.materials.empty())
                gmat = &m.materials[0];
            std::string mat_name, raw_diff, raw_op;
            bool mat_two = false, mat_blend = false;
            if (gmat) {
                mat_name = gmat->name;
                raw_diff = gmat->diffuse_texture;
                raw_op = gmat->opacity_texture;
                mat_two = gmat->two_sided;
                mat_blend = gmat->is_blend;
            }
            bool two_sided = m.two_sided || mat_two || force_two_sided;
            bool is_blend = mat_blend || !raw_op.empty();
            std::string diff_vfs = resolve_gr2_texture(raw_diff, gr2_dir, ctx);
            std::string op_vfs = resolve_gr2_texture(raw_op, gr2_dir, ctx);
            if (!op_vfs.empty() && op_vfs == diff_vfs) op_vfs.clear();

            std::string mat_key = std::to_string(mi) + "|" + std::to_string(g.material_index) + "|" +
                                  (two_sided ? "2" : "1") + "|" + (is_blend ? "b" : "o") + "|" + mat_name;
            int mat_idx = -1;
            auto mkit = mat_by_key.find(mat_key);
            if (mkit != mat_by_key.end()) {
                mat_idx = mkit->second;
            } else {
                int tex_idx = -1;
                std::string tex_key = diff_vfs + "|" + op_vfs;
                auto tkit = tex_by_key.find(tex_key);
                std::vector<uint8_t> rgba;
                int tw = 0, th = 0;
                const std::vector<uint8_t>* pass_bytes = nullptr;
                std::string pass_mime;
                bool has_img = false;
                if (tkit != tex_by_key.end()) {
                    tex_idx = tkit->second;
                    has_img = true;
                } else if (combine_material_rgba(diff_vfs, op_vfs, ctx, rgba, tw, th, &pass_bytes,
                                                  &pass_mime)) {
                    int img_idx = -1;
                    if (pass_bytes) {
                        img_idx = glb.add_image(*pass_bytes, pass_mime);
                    } else {
                        std::vector<uint8_t> png;
                        if (rgba_to_png_bytes(rgba, tw, th, png)) img_idx = glb.add_image(png, "image/png");
                    }
                    if (img_idx >= 0) {
                        tex_idx = glb.add_texture(img_idx);
                        tex_by_key[tex_key] = tex_idx;
                        has_img = true;
                    }
                }
                std::string src_base = to_lower_ascii(get_basename(slash_lower(raw_diff)));
                if (src_base.empty() && !diff_vfs.empty()) src_base = get_basename(diff_vfs);
                std::string glmat_name = !src_base.empty() ? src_base : mat_name;
                float factor[4] = {1, 1, 1, 1};
                if (!has_img) {
                    factor[0] = 0.75f;
                    factor[1] = 0.72f;
                    factor[2] = 0.68f;
                }
                bool use_mask = is_blend || (!op_vfs.empty()) ||
                                to_lower_ascii(mat_name).compare(0, 5, "blend") == 0;
                mat_idx = glb.add_material(glmat_name, tex_idx, factor, 0.08f, 0.78f, two_sided,
                                           use_mask, 0.30f);
                mat_by_key[mat_key] = mat_idx;
            }

            if (!accs_done) {
                pos_acc = glb.add_vec3(m.positions);
                nrm_acc = glb.add_vec3(normals);
                uv_acc = glb.add_vec2(uvs);
                if (use_skinning) {
                    j_acc = glb.add_joints(joints);
                    w_acc = glb.add_vec4_f32(weights);
                }
                accs_done = true;
            }
            int idx_acc = glb.add_indices(surf_idx);
            prims.push_back(GlbBuilder::primitive_json(idx_acc, pos_acc, nrm_acc, uv_acc, j_acc,
                                                       w_acc, mat_idx));
        }
        if (prims.empty()) continue;
        std::string mesh_name = m.name.empty() ? ("Mesh_" + std::to_string(mi)) : m.name;
        int mesh_idx = glb.add_mesh(mesh_name, prims);
        int node_idx = glb.add_node(mesh_name, nullptr, nullptr, nullptr, {}, mesh_idx, -1);
        mesh_node_indices.push_back(node_idx);
        stats.mesh_count++;
        // Stash skinning flag on node via parallel list (applied after skin creation).
        mesh_node_indices.push_back(use_skinning ? 1 : 0); // interleaved flag
    }

    // --- Joint nodes ---
    std::vector<int> joint_nodes(skel.topo.size(), -1);
    std::vector<std::vector<int>> joint_children(skel.topo.size());
    std::vector<int> joint_roots;
    for (size_t j = 0; j < skel.topo.size(); ++j) {
        int orig = skel.topo[j];
        int p = skel.bones[orig].parent_orig;
        int pj = (p >= 0 && p < static_cast<int>(skel.orig_to_joint.size())) ? skel.orig_to_joint[p] : -1;
        if (pj >= 0 && pj != static_cast<int>(j)) joint_children[pj].push_back(static_cast<int>(j));
        else joint_roots.push_back(static_cast<int>(j));
    }
    // Add joint nodes in topo order (parents before children => node indices ascend).
    for (size_t j = 0; j < skel.topo.size(); ++j) {
        int orig = skel.topo[j];
        joint_nodes[j] = static_cast<int>(glb.nodes.size());
        // Temporarily no children; patch after all joints exist.
        glb.add_node(skel.bones[orig].name, &skel.bones[orig].pos, &skel.bones[orig].rot,
                     &skel.bones[orig].scale, {}, -1, -1);
    }
    // Patch children arrays (rebuild node JSON for joints with children).
    for (size_t j = 0; j < skel.topo.size(); ++j) {
        if (joint_children[j].empty()) continue;
        int orig = skel.topo[j];
        std::vector<int> kid_nodes;
        for (int c : joint_children[j]) kid_nodes.push_back(joint_nodes[c]);
        JsonObj o;
        o.set_str("name", skel.bones[orig].name);
        o.set("translation", GlbBuilder::farr({skel.bones[orig].pos.x, skel.bones[orig].pos.y,
                                                skel.bones[orig].pos.z}));
        o.set("rotation", GlbBuilder::farr({skel.bones[orig].rot.x, skel.bones[orig].rot.y,
                                             skel.bones[orig].rot.z, skel.bones[orig].rot.w}));
        o.set("scale", GlbBuilder::farr({skel.bones[orig].scale.x, skel.bones[orig].scale.y,
                                          skel.bones[orig].scale.z}));
        JsonArr c;
        for (int k : kid_nodes) c.add_int(k);
        o.set("children", c.dump());
        glb.nodes[joint_nodes[j]] = o.dump();
    }

    // --- Skin ---
    int skin_idx = -1;
    if (has_skel) {
        bool any_skinned = false;
        for (size_t i = 1; i < mesh_node_indices.size(); i += 2)
            if (mesh_node_indices[i]) any_skinned = true;
        if (any_skinned) {
            std::vector<float> ibm = skel.inverse_bind_matrices();
            int ibm_acc = glb.add_mat4_col_major(ibm);
            std::vector<int> joints;
            for (size_t j = 0; j < skel.topo.size(); ++j) joints.push_back(joint_nodes[j]);
            int skel_root = joint_roots.empty() ? -1 : joint_nodes[joint_roots[0]];
            skin_idx = glb.add_skin("Skin", ibm_acc, joints, skel_root);
            // Patch skinned mesh nodes with skin index.
            for (size_t i = 0; i < mesh_node_indices.size(); i += 2) {
                if (!mesh_node_indices[i + 1]) continue;
                int node_idx = mesh_node_indices[i];
                // Rebuild node JSON: name + mesh + skin (mesh nodes have no TRS/children).
                // Extract mesh index from existing JSON (",\"mesh\":N" suffix pattern).
                const std::string& old = glb.nodes[node_idx];
                size_t mp = old.find("\"mesh\":");
                int mesh_ref = -1;
                if (mp != std::string::npos) mesh_ref = std::atoi(old.c_str() + mp + 7);
                size_t np = old.find("\"name\":\"");
                std::string nm = "Mesh";
                if (np != std::string::npos) {
                    size_t q0 = np + 8, q1 = old.find('"', q0);
                    if (q1 != std::string::npos) nm = old.substr(q0, q1 - q0);
                }
                JsonObj o;
                o.set_str("name", nm);
                if (mesh_ref >= 0) o.set_int("mesh", mesh_ref);
                o.set_int("skin", skin_idx);
                glb.nodes[node_idx] = o.dump();
            }
        }
    }

    // Scene roots: joint roots + mesh nodes.
    for (int r : joint_roots) glb.root_nodes.push_back(joint_nodes[r]);
    for (size_t i = 0; i < mesh_node_indices.size(); i += 2)
        glb.root_nodes.push_back(mesh_node_indices[i]);

    // --- Animations ---
    std::string file_stem = strip_ext(get_basename(norm_vfs));
    for (size_t ai = 0; ai < gr2.animations.size(); ++ai) {
        const m2::Gr2Animation& a = gr2.animations[ai];
        std::vector<std::string> samplers, channels;
        for (auto& tr : a.tracks) {
            if (tr.bone_name.empty() || tr.times.empty()) continue;
            int joint = has_skel ? skel.resolve(tr.bone_name) : -1;
            if (joint < 0) continue;
            int node_idx = joint_nodes[joint];
            size_t n = tr.times.size();
            // Sanitize keyframes; enforce strictly increasing times per channel.
            auto build_chan = [&](const auto& vals, size_t nvals, auto sanitize,
                                  const std::string& path) {
                size_t cnt = std::min(n, nvals);
                if (cnt == 0) return;
                std::vector<float> times;
                times.reserve(cnt);
                std::vector<typename std::decay<decltype(vals[0])>::type> out;
                out.reserve(cnt);
                for (size_t k = 0; k < cnt; ++k) {
                    float t = tr.times[k];
                    if (!std::isfinite(t) || t < 0) continue;
                    if (!times.empty() && t <= times.back()) continue;
                    times.push_back(t);
                    out.push_back(sanitize(vals[k]));
                }
                if (times.empty()) return;
                int in_acc = glb.add_scalar_f32(times);
                int out_acc = -1;
                using Elem = typename std::decay<decltype(vals[0])>::type;
                if constexpr (std::is_same_v<Elem, m2::Quat>) {
                    out_acc = glb.add_quats(out);
                } else {
                    out_acc = glb.add_vec3(out);
                }
                int sidx = static_cast<int>(samplers.size());
                samplers.push_back(GlbBuilder::anim_sampler(in_acc, out_acc));
                channels.push_back(GlbBuilder::anim_channel(sidx, node_idx, path));
            };
            build_chan(tr.positions, tr.positions.size(),
                       [](const m2::Vec3& p) { return vfinite(p) ? p : m2::Vec3{0, 0, 0}; },
                       "translation");
            build_chan(tr.rotations, tr.rotations.size(),
                       [](const m2::Quat& q) {
                           float l2 = q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w;
                           return (qfinite(q) && l2 > 1e-8f) ? qnormalized(q) : m2::Quat{0, 0, 0, 1};
                       },
                       "rotation");
            build_chan(tr.scales, tr.scales.size(),
                       [](const m2::Vec3& s) {
                           return (vfinite(s) && vlen2(s) >= 1e-8f) ? s : m2::Vec3{1, 1, 1};
                       },
                       "scale");
        }
        if (channels.empty()) continue;
        std::string aname = a.name.empty() ? file_stem : a.name;
        if (ai > 0 && a.name.empty()) aname += "_" + std::to_string(ai);
        glb.add_animation(aname, samplers, channels);
        stats.anim_count++;
    }

    if (stats.mesh_count == 0 && stats.anim_count == 0) {
        err = "no exportable meshes or animations";
        return false;
    }
    if (!glb.write_glb(out_path, err)) return false;
    return true;
}

// ============================================================================
// .spt -> .glb (branch + leaf surfaces; mirrors SpeedTreeBuilder materials)
// ============================================================================

static bool convert_spt_to_glb(const std::string& norm_vfs, const std::vector<uint8_t>& data,
                                ConvCtx& ctx, const std::string& out_path, int& out_meshes,
                                std::string& extras_json, std::string& err) {
    m2::SptTreeData spt;
    std::string base_dir = get_dirname(norm_vfs);
    if (!m2::parse_spt(data.data(), data.size(), base_dir, spt)) {
        err = "spt parse failed";
        return false;
    }
    std::string spt_file = to_lower_ascii(get_basename(norm_vfs));
    std::string branch_vfs = resolve_spt_texture(spt.branch_texture, base_dir, ctx);
    std::string leaf_vfs = resolve_spt_leaf(spt.composite_texture, base_dir, spt_file, ctx);

    GlbBuilder glb;
    auto build_prim = [&](const m2::SimpleMesh& sm, const std::string& tex_vfs, const float factor[4],
                          float metallic, float rough, bool dbl, bool mask, float cutoff,
                          const std::string& mat_name, std::string& prim_out) -> bool {
        size_t vcount = sm.positions.size();
        if (vcount == 0 || sm.indices.size() < 3) return false;
        std::vector<int32_t> idx;
        idx.reserve(sm.indices.size());
        for (size_t t = 0; t + 2 < sm.indices.size(); t += 3) {
            int32_t i0 = sm.indices[t], i1 = sm.indices[t + 1], i2 = sm.indices[t + 2];
            if (i0 < 0 || i1 < 0 || i2 < 0 || (size_t)i0 >= vcount || (size_t)i1 >= vcount ||
                (size_t)i2 >= vcount)
                continue;
            if (i0 == i1 || i1 == i2 || i0 == i2) continue;
            idx.push_back(i0);
            idx.push_back(i1);
            idx.push_back(i2);
        }
        if (idx.size() < 3) return false;
        std::vector<m2::Vec3> normals = sm.normals;
        bool nvalid = check_normals_valid(normals, vcount);
        if (nvalid && should_swap_for_gltf(sm.positions, normals, idx, true)) {
            for (size_t t = 0; t + 2 < idx.size(); t += 3) std::swap(idx[t + 1], idx[t + 2]);
        } else if (!nvalid) {
            // Native SPT order is Godot-CW by construction -> swap to CCW unconditionally.
            for (size_t t = 0; t + 2 < idx.size(); t += 3) std::swap(idx[t + 1], idx[t + 2]);
            normals.assign(vcount, m2::Vec3{0, 1, 0});
        }
        std::vector<m2::Vec2> uvs = sm.uvs;
        if (uvs.size() != vcount) uvs.assign(vcount, m2::Vec2{0, 0});

        int tex_idx = -1;
        float f[4] = {factor[0], factor[1], factor[2], factor[3]};
        if (!tex_vfs.empty()) {
            auto dec = load_decoded_texture(tex_vfs, ctx);
            if (dec && dec->ok) {
                int img_idx = -1;
                if (!dec->raw_bytes.empty()) {
                    img_idx = glb.add_image(dec->raw_bytes, dec->raw_mime);
                } else if (!dec->rgba.empty()) {
                    std::vector<uint8_t> png;
                    if (rgba_to_png_bytes(dec->rgba, dec->w, dec->h, png))
                        img_idx = glb.add_image(png, "image/png");
                }
                if (img_idx >= 0) {
                    tex_idx = glb.add_texture(img_idx);
                    f[0] = f[1] = f[2] = f[3] = 1.0f;
                }
            }
        }
        int mat_idx = glb.add_material(mat_name, tex_idx, f, metallic, rough, dbl, mask, cutoff);
        int pos_acc = glb.add_vec3(sm.positions);
        int nrm_acc = glb.add_vec3(normals);
        int uv_acc = glb.add_vec2(uvs);
        int idx_acc = glb.add_indices(idx);
        prim_out = GlbBuilder::primitive_json(idx_acc, pos_acc, nrm_acc, uv_acc, -1, -1, mat_idx);
        return true;
    };

    std::vector<std::string> prims;
    {
        float bf[4] = {0.40f, 0.30f, 0.21f, 1.0f};
        std::string p;
        if (build_prim(spt.branch_mesh, branch_vfs, bf, 0.0f, 0.92f, false, false, 0.0f, "bark", p))
            prims.push_back(p);
    }
    {
        float lf[4] = {0.22f, 0.44f, 0.18f, 1.0f};
        std::string p;
        if (build_prim(spt.leaf_mesh, leaf_vfs, lf, 0.0f, 0.9f, true, true, 0.33f, "leaves", p))
            prims.push_back(p);
    }
    if (prims.empty()) {
        err = "spt has no valid branch/leaf geometry";
        return false;
    }
    std::string tree_name = strip_ext(get_basename(norm_vfs));
    int mesh_idx = glb.add_mesh(tree_name.empty() ? "SpeedTree" : tree_name, prims);
    int node_idx = glb.add_node(tree_name.empty() ? "SpeedTree" : tree_name, nullptr, nullptr, nullptr,
                                {}, mesh_idx, -1);
    glb.root_nodes.push_back(node_idx);
    out_meshes = 1;
    {
        JsonObj ex;
        ex.set_str("branch_texture", branch_vfs);
        ex.set_str("composite_texture", leaf_vfs);
        ex.set_float("height_m", spt.height_m);
        ex.set_float("radius_m", spt.radius_m);
        extras_json = ex.dump();
    }
    return glb.write_glb(out_path, err);
}
// ============================================================================
// Terrain chunks -> PNG16/PNG8 + water.json (feeds build_terrain_chunk_modern)
// ============================================================================

static uint16_t rd_u16le(const uint8_t* p) { return static_cast<uint16_t>(p[0] | (p[1] << 8)); }
static int32_t rd_i32le(const uint8_t* p) {
    return static_cast<int32_t>(static_cast<uint32_t>(p[0]) | (static_cast<uint32_t>(p[1]) << 8) |
                                (static_cast<uint32_t>(p[2]) << 16) | (static_cast<uint32_t>(p[3]) << 24));
}

struct ChunkResult {
    std::vector<std::string> files; // emitted filenames
    int water_layers = 0;
    long long total_bytes = 0;
};

static bool convert_terrain_chunk(const std::string& dir_norm, ConvCtx& ctx, const std::string& out_dir,
                                   ChunkResult& cr, std::string& err) {
    std::vector<uint8_t> height, tile, attr, water, shadow_raw, shadow_dds;
    ctx.vfs->read_file(dir_norm + "/height.raw", height);
    if (height.size() < 131u * 131u * 2u) {
        err = "missing/short height.raw";
        return false;
    }
    ctx.vfs->read_file(dir_norm + "/tile.raw", tile);
    ctx.vfs->read_file(dir_norm + "/attr.atr", attr);
    ctx.vfs->read_file(dir_norm + "/water.wtr", water);
    ctx.vfs->read_file(dir_norm + "/shadowmap.raw", shadow_raw);
    ctx.vfs->read_file(dir_norm + "/shadowmap.dds", shadow_dds);

    // height.png: 131x131 gray16 BE (raw LE values byte-swapped).
    {
        std::vector<uint8_t> px(131u * 131u * 2u);
        for (size_t i = 0; i < 131u * 131u; ++i) {
            px[i * 2 + 0] = height[i * 2 + 1];
            px[i * 2 + 1] = height[i * 2 + 0];
        }
        std::vector<uint8_t> png;
        if (!png_encode(131, 131, 0, 16, px, png)) { err = "height png encode failed"; return false; }
        std::string e;
        if (!write_bin_file(out_dir + "/height.png", png, e)) { err = e; return false; }
        cr.files.push_back("height.png");
        cr.total_bytes += static_cast<long long>(png.size());
    }
    // tile.png: 258x258 gray8, no header.
    if (tile.size() >= 258u * 258u) {
        std::vector<uint8_t> px(tile.begin(), tile.begin() + 258u * 258u);
        std::vector<uint8_t> png;
        if (png_encode(258, 258, 0, 8, px, png)) {
            std::string e;
            if (write_bin_file(out_dir + "/tile.png", png, e)) {
                cr.files.push_back("tile.png");
                cr.total_bytes += static_cast<long long>(png.size());
            }
        }
    }
    // attr.png: 6B header (magic 2634, 256x256) + 65536B.
    if (attr.size() >= 6u + 256u * 256u && rd_u16le(attr.data()) == 2634u &&
        rd_u16le(attr.data() + 2) == 256u && rd_u16le(attr.data() + 4) == 256u) {
        std::vector<uint8_t> px(attr.begin() + 6, attr.begin() + 6 + 256u * 256u);
        std::vector<uint8_t> png;
        if (png_encode(256, 256, 0, 8, px, png)) {
            std::string e;
            if (write_bin_file(out_dir + "/attr.png", png, e)) {
                cr.files.push_back("attr.png");
                cr.total_bytes += static_cast<long long>(png.size());
            }
        }
    }
    // water.png + water.json (mirror spt_terrain water parse: i32 table, u16 fallback).
    if (water.size() >= 7u + 128u * 128u && rd_u16le(water.data()) == 5426u &&
        rd_u16le(water.data() + 2) == 128u && rd_u16le(water.data() + 4) == 128u) {
        uint8_t layer_count = water[6];
        if (layer_count > 0) {
            const uint8_t* map = water.data() + 7;
            const uint8_t* tbl = map + 128u * 128u;
            size_t rest = water.size() - (7u + 128u * 128u);
            std::vector<int32_t> heights;
            if (rest >= static_cast<size_t>(layer_count) * 4u) {
                for (uint8_t i = 0; i < layer_count; ++i) heights.push_back(rd_i32le(tbl + i * 4u));
            } else if (rest >= static_cast<size_t>(layer_count) * 2u) {
                for (uint8_t i = 0; i < layer_count; ++i)
                    heights.push_back(static_cast<int32_t>(rd_u16le(tbl + i * 2u)));
            }
            if (!heights.empty()) {
                std::vector<uint8_t> px(map, map + 128u * 128u);
                std::vector<uint8_t> png;
                if (png_encode(128, 128, 0, 8, px, png)) {
                    std::string e1, e2;
                    JsonObj wj;
                    wj.set("format", json_str("metin2_water"));
                    wj.set_str("source", dir_norm + "/water.wtr");
                    wj.set_int("layer_count", layer_count);
                    JsonArr ha;
                    for (int32_t v : heights) ha.add_int(v);
                    wj.set("heights_raw", ha.dump());
                    if (write_bin_file(out_dir + "/water.png", png, e1) &&
                        write_text_file(out_dir + "/water.json", wj.dump() + "\n", e2)) {
                        cr.files.push_back("water.png");
                        cr.files.push_back("water.json");
                        cr.total_bytes += static_cast<long long>(png.size());
                        cr.water_layers = layer_count;
                    }
                }
            }
        }
    }
    // shadow.png: .dds wins (decoded), else RGB555 .raw expanded <<3 exactly.
    bool shadow_done = false;
    if (!shadow_dds.empty()) {
        std::string tmp_key = dir_norm + "/shadowmap.dds";
        auto dec = load_decoded_texture(tmp_key, ctx);
        if (dec && dec->ok) {
            std::vector<uint8_t> png;
            bool ok = false;
            if (!dec->raw_bytes.empty() && dec->raw_mime == "image/png") {
                png = dec->raw_bytes;
                ok = true;
            } else if (!dec->rgba.empty()) {
                ok = rgba_to_png_bytes(dec->rgba, dec->w, dec->h, png);
            }
            if (ok) {
                std::string e;
                if (write_bin_file(out_dir + "/shadow.png", png, e)) {
                    cr.files.push_back("shadow.png");
                    cr.total_bytes += static_cast<long long>(png.size());
                    shadow_done = true;
                }
            }
        }
    }
    if (!shadow_done && shadow_raw.size() >= 256u * 256u * 2u) {
        std::vector<uint8_t> rgb(256u * 256u * 3u);
        for (size_t i = 0; i < 256u * 256u; ++i) {
            uint16_t wv = rd_u16le(shadow_raw.data() + i * 2u);
            rgb[i * 3 + 0] = static_cast<uint8_t>(((wv >> 10) & 0x1F) << 3);
            rgb[i * 3 + 1] = static_cast<uint8_t>(((wv >> 5) & 0x1F) << 3);
            rgb[i * 3 + 2] = static_cast<uint8_t>((wv & 0x1F) << 3);
        }
        std::vector<uint8_t> png;
        if (png_encode(256, 256, 2, 8, rgb, png)) {
            std::string e;
            if (write_bin_file(out_dir + "/shadow.png", png, e)) {
                cr.files.push_back("shadow.png");
                cr.total_bytes += static_cast<long long>(png.size());
            }
        }
    }
    return true;
}

// ============================================================================
// Standalone images -> textures/<rel>.png (or .jpg passthrough)
// ============================================================================

static bool convert_image_file(const std::string& norm_vfs, const std::vector<uint8_t>& data,
                                const std::string& out_path, int& w, int& h, std::string& err) {
    w = 0;
    h = 0;
    if (is_png_bytes(data)) {
        if (data.size() >= 24) {
            w = (data[16] << 24) | (data[17] << 16) | (data[18] << 8) | data[19];
            h = (data[20] << 24) | (data[21] << 16) | (data[22] << 8) | data[23];
        }
        return write_bin_file(out_path, data, err);
    }
    if (is_jpg_bytes(data)) return write_bin_file(out_path, data, err); // .jpg target
    std::string ext = get_ext(norm_vfs);
    m2::DecodedImage img;
    bool dec = false;
    if (is_dds_bytes(data) || ext == "dds") {
        dec = m2::decode_image_rgba(data.data(), data.size(), "dds", false, img);
    } else if (is_bmp_bytes(data) || ext == "bmp") {
        dec = decode_bmp_rgba(data.data(), data.size(), img);
    } else {
        dec = m2::decode_image_rgba(data.data(), data.size(), "tga", false, img);
        if (!dec) dec = m2::decode_image_rgba(data.data(), data.size(), "dds", false, img);
    }
    if (!dec || img.width <= 0 || img.height <= 0 ||
        img.rgba.size() != static_cast<size_t>(img.width) * img.height * 4) {
        err = "image decode failed";
        return false;
    }
    w = img.width;
    h = img.height;
    std::vector<uint8_t> png;
    if (!rgba_to_png_bytes(img.rgba, w, h, png)) {
        err = "png encode failed";
        return false;
    }
    return write_bin_file(out_path, png, err);
}

// ============================================================================
// Job planner
// ============================================================================

enum class JobKind {
    Gr2, Spt, Image, Mde, Mdatr, ItemProto, MobProto, Msm, Msa, Mse, ItemScale, AuraScale,
    Text, LooseText, Audio, Chunk
};

struct Job {
    JobKind kind;
    std::string vfs;        // norm VFS path (chunk: norm dir without trailing slash)
    std::string modern_rel; // output rel path (chunk: output rel dir)
    std::string loose_src;  // LooseText only: absolute filesystem source path
};

struct Result {
    std::string vfs;
    std::string modern_rel;
    std::string format; // glb/png/jpg/json/txt/wav/mp3/ogg/terrain_chunk/alias
    long long bytes = 0;
    int meshes = 0, bones = 0, animations = 0;
    int width = 0, height = 0;
    long long count = -1; // proto/scale entry count
    std::string extras;   // raw JSON object or ""
    bool ok = false;
    bool alias = false;
    std::string alias_of;
    std::string error;
};

static bool is_chunk_member_name(const std::string& base) {
    return base == "height.raw" || base == "tile.raw" || base == "attr.atr" || base == "water.wtr" ||
           base == "shadowmap.raw" || base == "shadowmap.dds";
}

static bool is_six_digits(const std::string& s) {
    if (s.size() != 6) return false;
    for (char c : s) if (c < '0' || c > '9') return false;
    return true;
}

static int image_rank(const std::string& ext) {
    if (ext == "png") return 0;
    if (ext == "tga") return 1;
    if (ext == "dds") return 2;
    if (ext == "bmp") return 3;
    if (ext == "jpg" || ext == "jpeg") return 4;
    return 9;
}

static bool is_text_ext(const std::string& ext) {
    static const std::set<std::string> k = {"txt", "cfg", "inf", "sub", "mss", "msf",
                                            "msenv", "prb", "prt", "pre", "pra", "prd",
                                            "py", "lua", "xml", "ini", "lst", "dat"};
    return k.count(ext) > 0;
}

static bool is_audio_ext(const std::string& ext) {
    return ext == "wav" || ext == "mp3" || ext == "ogg";
}

static bool is_image_ext(const std::string& ext) {
    return ext == "dds" || ext == "tga" || ext == "bmp" || ext == "png" || ext == "jpg" ||
           ext == "jpeg";
}

// ============================================================================
// Main
// ============================================================================

static void print_usage(const char* argv0) {
    std::cout << "Usage: " << argv0 << " --pack-dir <dir> --out <dir> [options]\n"
              << "  --jobs N              Worker threads (default: hardware concurrency)\n"
              << "  --prefix <vfs-path>   Only convert paths starting with prefix (repeatable)\n"
              << "  --limit N             Convert at most N jobs (debug)\n"
              << "  --dry-run             Print census only, convert nothing\n"
              << "  --dump-vfs <path> --dump-out <file>\n"
              << "                        Extract one raw pack file for debugging, then exit\n"
              << "  --inspect-gr2 <vfs-path>\n"
              << "                        Print parsed skeleton/mesh/animation summary, then exit\n";
}

static std::string utc_now() {
    std::time_t t = std::time(nullptr);
    std::tm tm{};
#if defined(_WIN32)
    gmtime_s(&tm, &t);
#else
    gmtime_r(&t, &tm);
#endif
    char buf[32];
    std::strftime(buf, sizeof(buf), "%Y-%m-%dT%H:%M:%SZ", &tm);
    return buf;
}

int main(int argc, char** argv) {
    std::string pack_dir = "@@client/pack";
    std::string out_dir;
    int jobs = 0;
    std::vector<std::string> prefixes;
    long long limit = 0;
    bool dry_run = false;
    std::string dump_vfs, dump_out, inspect_gr2;
    for (int i = 1; i < argc; ++i) {
        std::string a = argv[i];
        auto val = [&](const std::string& pfx, const char* name) -> std::string {
            if (a.compare(0, pfx.size(), pfx) == 0) return a.substr(pfx.size());
            if (a == name && i + 1 < argc) return argv[++i];
            return "";
        };
        if (a == "--help" || a == "-h") {
            print_usage(argv[0]);
            return 0;
        } else if (a.compare(0, 11, "--pack-dir=") == 0 || a == "--pack-dir") {
            std::string v = val("--pack-dir=", "--pack-dir");
            if (!v.empty()) pack_dir = v;
        } else if (a.compare(0, 6, "--out=") == 0 || a == "--out") {
            std::string v = val("--out=", "--out");
            if (!v.empty()) out_dir = v;
        } else if (a.compare(0, 7, "--jobs=") == 0 || a == "--jobs") {
            std::string v = val("--jobs=", "--jobs");
            if (!v.empty()) jobs = std::atoi(v.c_str());
        } else if (a.compare(0, 9, "--prefix=") == 0 || a == "--prefix") {
            std::string v = val("--prefix=", "--prefix");
            if (!v.empty()) prefixes.push_back(norm_vfs(v));
        } else if (a.compare(0, 8, "--limit=") == 0 || a == "--limit") {
            std::string v = val("--limit=", "--limit");
            if (!v.empty()) limit = std::atoll(v.c_str());
        } else if (a == "--dry-run") {
            dry_run = true;
        } else if (a.compare(0, 11, "--dump-vfs=") == 0 || a == "--dump-vfs") {
            std::string v = val("--dump-vfs=", "--dump-vfs");
            if (!v.empty()) dump_vfs = v;
        } else if (a.compare(0, 11, "--dump-out=") == 0 || a == "--dump-out") {
            std::string v = val("--dump-out=", "--dump-out");
            if (!v.empty()) dump_out = v;
        } else if (a.compare(0, 14, "--inspect-gr2=") == 0 || a == "--inspect-gr2") {
            std::string v = val("--inspect-gr2=", "--inspect-gr2");
            if (!v.empty()) inspect_gr2 = v;
        } else {
            std::cerr << "Unknown arg: " << a << "\n";
            print_usage(argv[0]);
            return 2;
        }
    }
    if (out_dir.empty() && !dry_run && dump_vfs.empty() && inspect_gr2.empty()) {
        std::cerr << "ERROR: --out <dir> is required\n";
        print_usage(argv[0]);
        return 2;
    }
    if (jobs <= 0) {
        jobs = static_cast<int>(std::thread::hardware_concurrency());
        if (jobs <= 0) jobs = 8;
    }

    m2::EterPackVFS vfs;
    int entry_count = vfs.init_packs(pack_dir);
    if (entry_count <= 0) {
        std::cerr << "ERROR: no pack entries from '" << pack_dir << "' (missing root.pd2?)\n";
        return 1;
    }
    std::cout << "[convert] pack entries: " << entry_count << " from " << pack_dir << "\n";

    if (!dump_vfs.empty()) {
        if (dump_out.empty()) {
            std::cerr << "ERROR: --dump-vfs requires --dump-out <file>\n";
            return 2;
        }
        std::vector<uint8_t> bytes;
        if (!vfs.read_file(dump_vfs, bytes) || bytes.empty()) {
            // Try normalized form too (pack keys vary in case/separators).
            bytes.clear();
            vfs.read_file(norm_vfs(dump_vfs), bytes);
        }
        if (bytes.empty()) {
            std::cerr << "ERROR: pack file not found or empty: " << dump_vfs << "\n";
            return 1;
        }
        std::string err;
        if (!write_bin_file(dump_out, bytes, err)) {
            std::cerr << "ERROR: dump write failed: " << err << "\n";
            return 1;
        }
        std::cout << "[dump] " << bytes.size() << " bytes -> " << dump_out << "\n";
        return 0;
    }

    if (!inspect_gr2.empty()) {
        std::vector<uint8_t> bytes;
        vfs.read_file(inspect_gr2, bytes);
        if (bytes.empty()) vfs.read_file(norm_vfs(inspect_gr2), bytes);
        if (bytes.empty()) {
            std::cerr << "ERROR: pack file not found or empty: " << inspect_gr2 << "\n";
            return 1;
        }
        m2::Gr2File gr2;
        std::string perr;
        if (!m2::parse_gr2(bytes.data(), bytes.size(), gr2, perr)) {
            std::cerr << "ERROR: gr2 parse failed: " << perr << "\n";
            return 1;
        }
        std::cout << "[inspect] skeletons=" << gr2.skeletons.size()
                  << " meshes=" << gr2.meshes.size()
                  << " animations=" << gr2.animations.size() << "\n";
        for (size_t i = 0; i < gr2.skeletons.size(); ++i)
            std::cout << "  skel[" << i << "] name='" << gr2.skeletons[i].name
                      << "' bones=" << gr2.skeletons[i].bones.size() << "\n";
        for (size_t i = 0; i < gr2.meshes.size(); ++i)
            std::cout << "  mesh[" << i << "] name='" << gr2.meshes[i].name
                      << "' verts=" << gr2.meshes[i].positions.size()
                      << " tris=" << gr2.meshes[i].indices.size() / 3
                      << " rigid=" << gr2.meshes[i].is_rigid << "\n";
        for (size_t i = 0; i < gr2.animations.size(); ++i) {
            const auto& a = gr2.animations[i];
            std::cout << "  anim[" << i << "] name='" << a.name << "' duration=" << a.duration
                      << " tracks=" << a.tracks.size() << "\n";
            for (size_t t = 0; t < a.tracks.size() && t < 40; ++t) {
                const auto& tr = a.tracks[t];
                float t0 = tr.times.empty() ? -1 : tr.times.front();
                float t1 = tr.times.empty() ? -1 : tr.times.back();
                std::cout << "    track bone='" << tr.bone_name << "' keys=" << tr.times.size()
                          << " pos=" << tr.positions.size() << " rot=" << tr.rotations.size()
                          << " scl=" << tr.scales.size() << " t=[" << t0 << "," << t1 << "]\n";
            }
            if (a.tracks.size() > 40)
                std::cout << "    ... (" << (a.tracks.size() - 40) << " more tracks)\n";
        }
        return 0;
    }

    ConvCtx ctx;
    ctx.vfs = &vfs;
    // Texture basename index: .dds first (priority), then .tga (mirrors GDScript).
    for (const char* ext : {".dds", ".tga"}) {
        for (auto& f : vfs.list_files("", ext)) {
            std::string n = norm_vfs(f);
            std::string b = get_basename(n);
            if (!b.empty() && !ctx.tex_basename_index.count(b)) ctx.tex_basename_index[b] = n;
        }
    }
    std::cout << "[convert] texture basename index: " << ctx.tex_basename_index.size() << " entries\n";

    // --- Enumerate + classify ---
    std::vector<std::string> all = vfs.list_files("", "");
    std::map<std::string, std::vector<std::string>> chunk_groups; // dir -> members
    struct Planned {
        Job job;
        std::string src_ext;
    };
    std::vector<Planned> planned;
    std::map<std::string, long long> skipped_exts;
    long long skipped_noext_binary = 0;
    for (auto& canon : all) {
        std::string n = norm_vfs(canon);
        if (n.empty()) continue;
        std::string base = get_basename(n);
        std::string dir = get_dirname(n);
        std::string dirbase = get_basename(dir);
        if (is_chunk_member_name(base) && is_six_digits(dirbase)) {
            chunk_groups[dir].push_back(n);
            continue;
        }
        std::string ext = get_ext(n);
        std::string rel = vfs_to_modern_rel(n);
        if (rel.empty()) continue;
        Job j;
        bool known = true;
        if (ext == "gr2") {
            j = {JobKind::Gr2, n, "models/" + strip_ext(rel) + ".glb"};
        } else if (ext == "spt") {
            j = {JobKind::Spt, n, "models/" + strip_ext(rel) + ".glb"};
        } else if (ext == "mde") {
            j = {JobKind::Mde, n, "data/" + strip_ext(rel) + ".json"};
        } else if (ext == "mdatr") {
            j = {JobKind::Mdatr, n, "data/" + strip_ext(rel) + ".json"};
        } else if (n.find("item_proto/") != std::string::npos) {
            j = {JobKind::ItemProto, n, "data/" + rel + ".json"};
        } else if (n.find("mob_proto/") != std::string::npos) {
            j = {JobKind::MobProto, n, "data/" + rel + ".json"};
        } else if (ext == "msm") {
            std::string r = rel.find('/') == std::string::npos ? ("root/" + rel) : rel;
            j = {JobKind::Msm, n, "data/" + strip_ext(r) + ".json"};
        } else if (ext == "msa") {
            j = {JobKind::Msa, n, "data/" + strip_ext(rel) + ".json"};
        } else if (ext == "mse") {
            j = {JobKind::Mse, n, "data/" + strip_ext(rel) + ".json"};
        } else if (base == "item_scale.txt") {
            j = {JobKind::ItemScale, n, "data/" + strip_ext(rel) + ".json"};
        } else if (base == "aura_scale.txt") {
            j = {JobKind::AuraScale, n, "data/" + strip_ext(rel) + ".json"};
        } else if (is_image_ext(ext)) {
            std::string oext = (ext == "jpg" || ext == "jpeg") ? "jpg" : "png";
            j = {JobKind::Image, n, "textures/" + strip_ext(rel) + "." + oext};
        } else if (is_audio_ext(ext)) {
            j = {JobKind::Audio, n, "audio/" + rel};
        } else if (is_text_ext(ext)) {
            j = {JobKind::Text, n, "data/" + rel};
        } else if (ext.empty()) {
            // Extensionless non-proto: sniff content (small files only).
            std::vector<uint8_t> probe;
            bool is_txt = false;
            if (vfs.read_file(n, probe) && probe.size() < 4u * 1024u * 1024u)
                is_txt = looks_like_text(probe);
            if (is_txt) {
                j = {JobKind::Text, n, "data/" + rel + ".txt"};
            } else {
                skipped_noext_binary++;
                continue;
            }
        } else {
            skipped_exts[ext]++;
            known = false;
        }
        if (known) planned.push_back({j, ext});
    }
    // Loose client configs (game_settings reads these via read_client_file_text).
    {
        std::string client_root = fs::path(pack_dir).parent_path().string();
        for (const char* rel : {"loca.cfg", "locale.cfg", "metin2.cfg", "configs/metin2.cfg"}) {
            std::error_code ec;
            std::string abs = (fs::path(client_root) / rel).string();
            if (!fs::is_regular_file(abs, ec)) continue;
            Job j{JobKind::LooseText, rel, std::string("data/client/") + rel, abs};
            planned.push_back({j, "cfg"});
        }
    }
    // Chunk jobs (one per chunk dir with height.raw present).
    struct ChunkJob {
        std::string dir;
        std::string out_rel_dir;
    };
    std::vector<ChunkJob> chunk_jobs;
    for (auto& kv : chunk_groups) {
        bool has_h = false;
        for (auto& m : kv.second)
            if (get_basename(m) == "height.raw") has_h = true;
        if (!has_h) continue;
        chunk_jobs.push_back({kv.first, "data/" + vfs_to_modern_rel(kv.first)});
    }

    // --- Collision resolution: modern path -> single winner ---
    std::map<std::string, std::vector<size_t>> by_modern;
    for (size_t i = 0; i < planned.size(); ++i) by_modern[planned[i].job.modern_rel].push_back(i);
    std::vector<char> is_alias(planned.size(), 0);
    std::vector<std::string> alias_of(planned.size());
    for (auto& kv : by_modern) {
        if (kv.second.size() < 2) continue;
        size_t winner = kv.second[0];
        bool all_images = true;
        for (size_t i : kv.second)
            if (planned[i].job.kind != JobKind::Image) all_images = false;
        if (all_images) {
            int best = 999;
            std::string best_vfs;
            for (size_t i : kv.second) {
                int r = image_rank(planned[i].src_ext);
                if (r < best || (r == best && planned[i].job.vfs < best_vfs)) {
                    best = r;
                    best_vfs = planned[i].job.vfs;
                    winner = i;
                }
            }
        } else {
            for (size_t i : kv.second)
                if (planned[i].job.vfs < planned[winner].job.vfs) winner = i;
        }
        for (size_t i : kv.second) {
            if (i == winner) continue;
            is_alias[i] = 1;
            alias_of[i] = kv.first;
        }
    }

    // --- Prefix filter + limit ---
    auto keep = [&](const std::string& vfs_path) {
        if (prefixes.empty()) return true;
        for (auto& p : prefixes)
            if (vfs_path.compare(0, p.size(), p) == 0) return true;
        return false;
    };
    std::vector<Job> jobs_list;
    std::vector<Result> alias_results;
    for (size_t i = 0; i < planned.size(); ++i) {
        if (!keep(planned[i].job.vfs)) continue;
        if (is_alias[i]) {
            Result r;
            r.vfs = planned[i].job.vfs;
            r.modern_rel = planned[i].job.modern_rel;
            r.format = "alias";
            r.ok = true;
            r.alias = true;
            r.alias_of = alias_of[i];
            alias_results.push_back(r);
            continue;
        }
        jobs_list.push_back(planned[i].job);
    }
    std::vector<ChunkJob> chunk_list;
    for (auto& c : chunk_jobs) {
        if (keep(c.dir + "/")) chunk_list.push_back(c);
    }
    if (limit > 0 && (long long)jobs_list.size() > limit) jobs_list.resize(static_cast<size_t>(limit));

    std::cout << "[convert] planned file jobs: " << jobs_list.size() << ", chunk jobs: " << chunk_list.size()
              << ", aliases: " << alias_results.size() << "\n";
    if (dry_run) {
        std::map<std::string, long long> kinds;
        for (auto& j : jobs_list) kinds[std::to_string(static_cast<int>(j.kind))]++;
        std::cout << "[dry-run] skipped extensions:\n";
        for (auto& kv : skipped_exts) std::cout << "  ." << kv.first << ": " << kv.second << "\n";
        std::cout << "[dry-run] skipped extensionless binary: " << skipped_noext_binary << "\n";
        std::cout << "[dry-run] chunk dirs: " << chunk_list.size() << "\n";
        return 0;
    }

    std::error_code ec;
    fs::create_directories(out_dir, ec);

    // --- Worker pool ---
    std::vector<Result> results(jobs_list.size() + chunk_list.size());
    std::atomic<size_t> next{0};
    std::atomic<long long> done{0};
    std::mutex print_mutex;
    size_t total = results.size();
    auto worker = [&]() {
        std::vector<uint8_t> data;
        data.reserve(4u * 1024u * 1024u);
        while (true) {
            size_t i = next.fetch_add(1);
            if (i >= total) break;
            bool is_chunk = i >= jobs_list.size();
            Result r;
            if (!is_chunk) {
                const Job& jb = jobs_list[i];
                r.vfs = jb.vfs;
                r.modern_rel = jb.modern_rel;
                std::string full = out_dir + "/" + jb.modern_rel;
                data.clear();
                if (jb.kind == JobKind::LooseText) {
                    std::ifstream f(jb.loose_src, std::ios::binary);
                    if (!f.is_open()) {
                        r.error = "loose read failed";
                        results[i] = r;
                        goto progress;
                    }
                    data.assign(std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>());
                } else if (!vfs.read_file(jb.vfs, data)) {
                    r.error = "vfs read failed";
                    results[i] = r;
                    goto progress;
                }
                std::string err;
                bool wok = false;
                switch (jb.kind) {
                    case JobKind::Gr2: {
                        Gr2Stats st;
                        wok = convert_gr2_to_glb(jb.vfs, data, ctx, full, st, err);
                        r.format = "glb";
                        r.meshes = st.mesh_count;
                        r.bones = st.joint_count;
                        r.animations = st.anim_count;
                        if (st.synth_skeleton) {
                            JsonObj ex;
                            ex.set_bool("synth_skeleton", true);
                            r.extras = ex.dump();
                        }
                        break;
                    }
                    case JobKind::Spt: {
                        int nm = 0;
                        std::string ex;
                        wok = convert_spt_to_glb(jb.vfs, data, ctx, full, nm, ex, err);
                        r.format = "glb";
                        r.meshes = nm;
                        r.extras = ex;
                        break;
                    }
                    case JobKind::Image: {
                        int w = 0, h = 0;
                        wok = convert_image_file(jb.vfs, data, full, w, h, err);
                        r.format = (jb.modern_rel.size() >= 4 &&
                                    jb.modern_rel.compare(jb.modern_rel.size() - 4, 4, ".jpg") == 0)
                                       ? "jpg"
                                       : "png";
                        r.width = w;
                        r.height = h;
                        break;
                    }
                    case JobKind::Mde: {
                        m2::MdeData mde;
                        if (!m2::parse_mde(data.data(), data.size(), mde)) {
                            err = "mde parse failed";
                        } else {
                            wok = write_text_file(full, convert_mde_json(jb.vfs, mde) + "\n", err);
                            r.meshes = static_cast<int>(mde.geoms.size());
                        }
                        r.format = "json";
                        break;
                    }
                    case JobKind::Mdatr: {
                        m2::MdatrData md;
                        if (!m2::parse_mdatr(data.data(), data.size(), md)) {
                            err = "mdatr parse failed";
                        } else {
                            wok = write_text_file(full, convert_mdatr_json(jb.vfs, md) + "\n", err);
                            r.count = static_cast<long long>(md.collisions.size());
                        }
                        r.format = "json";
                        break;
                    }
                    case JobKind::ItemProto: {
                        std::vector<m2::ItemProtoEntry> items;
                        if (!m2::parse_item_proto(data.data(), data.size(), items) || items.empty()) {
                            err = "item_proto parse failed/empty";
                        } else {
                            wok = write_text_file(full, convert_item_proto_json(jb.vfs, items) + "\n",
                                                  err);
                            r.count = static_cast<long long>(items.size());
                        }
                        r.format = "json";
                        break;
                    }
                    case JobKind::MobProto: {
                        std::vector<m2::MobProtoEntry> mobs;
                        if (!m2::parse_mob_proto(data.data(), data.size(), mobs) || mobs.empty()) {
                            err = "mob_proto parse failed/empty";
                        } else {
                            wok = write_text_file(full, convert_mob_proto_json(jb.vfs, mobs) + "\n",
                                                  err);
                            r.count = static_cast<long long>(mobs.size());
                        }
                        r.format = "json";
                        break;
                    }
                    case JobKind::Msm:
                    case JobKind::Msa:
                    case JobKind::Mse: {
                        std::string txt = vfs_bytes_to_text(data);
                        if (txt.empty()) {
                            err = "empty script";
                        } else {
                            TflParser parser;
                            TflNode root = parser.parse(txt);
                            std::string js;
                            if (jb.kind == JobKind::Msm) js = convert_msm_json(jb.vfs, root);
                            else if (jb.kind == JobKind::Msa) js = convert_msa_json(jb.vfs, root);
                            else js = convert_mse_json(jb.vfs, root);
                            wok = write_text_file(full, js + "\n", err);
                        }
                        r.format = "json";
                        break;
                    }
                    case JobKind::ItemScale:
                    case JobKind::AuraScale: {
                        std::string txt = vfs_bytes_to_text(data);
                        if (txt.empty()) {
                            err = "empty scale table";
                        } else {
                            size_t n = 0;
                            std::string js = (jb.kind == JobKind::ItemScale)
                                                 ? convert_item_scale_json(jb.vfs, txt, n)
                                                 : convert_aura_scale_json(jb.vfs, txt, n);
                            wok = write_text_file(full, js + "\n", err);
                            r.count = static_cast<long long>(n);
                        }
                        r.format = "json";
                        break;
                    }
                    case JobKind::Text:
                    case JobKind::LooseText: {
                        std::string txt = vfs_bytes_to_text(data);
                        wok = write_text_file(full, txt, err);
                        r.format = "txt";
                        break;
                    }
                    case JobKind::Audio: {
                        wok = write_bin_file(full, data, err);
                        r.format = get_ext(jb.vfs);
                        break;
                    }
                    case JobKind::Chunk:
                        err = "unreachable";
                        break;
                }
                r.ok = wok;
                if (!wok && r.error.empty()) r.error = err;
                if (wok) {
                    std::error_code fec;
                    auto sz = fs::file_size(full, fec);
                    r.bytes = fec ? 0 : static_cast<long long>(sz);
                }
                results[i] = r;
            } else {
                const ChunkJob& cj = chunk_list[i - jobs_list.size()];
                r.vfs = cj.dir + "/";
                r.modern_rel = cj.out_rel_dir + "/";
                r.format = "terrain_chunk";
                ChunkResult cr;
                std::string err;
                if (convert_terrain_chunk(cj.dir, ctx, out_dir + "/" + cj.out_rel_dir, cr, err)) {
                    r.ok = true;
                    r.bytes = cr.total_bytes;
                    JsonObj ex;
                    JsonArr fa;
                    for (auto& f : cr.files) fa.add_str(f);
                    ex.set("files", fa.dump());
                    ex.set_int("water_layers", cr.water_layers);
                    r.extras = ex.dump();
                } else {
                    r.error = err;
                }
                results[i] = r;
            }
        progress: {
            long long d = ++done;
            if (d % 500 == 0 || d == static_cast<long long>(total)) {
                std::lock_guard<std::mutex> lk(print_mutex);
                std::cout << "[convert] progress " << d << "/" << total << std::flush << "\n";
            }
        }
        }
    };
    std::vector<std::thread> pool;
    for (int t = 0; t < jobs; ++t) pool.emplace_back(worker);
    for (auto& th : pool) th.join();

    // --- Manifest ---
    long long ok_n = 0, fail_n = 0;
    std::map<std::string, long long> by_format;
    JsonArr assets, failed;
    auto emit_result = [&](const Result& r) {
        if (r.alias) {
            JsonObj e;
            e.set_str("vfs_path", r.vfs);
            e.set_str("modern_path", r.modern_rel);
            e.set("format", json_str("alias"));
            e.set_str("alias_of", r.alias_of);
            e.set_int("bytes", 0);
            e.set_int("meshes", 0);
            e.set_int("bones", 0);
            e.set_int("animations", 0);
            assets.add(e.dump());
            by_format["alias"]++;
            return;
        }
        if (r.ok) {
            ok_n++;
            by_format[r.format]++;
            JsonObj e;
            e.set_str("vfs_path", r.vfs);
            e.set_str("modern_path", r.modern_rel);
            e.set("format", json_str(r.format));
            e.set_int("bytes", r.bytes);
            e.set_int("meshes", r.meshes);
            e.set_int("bones", r.bones);
            e.set_int("animations", r.animations);
            if (r.width > 0) {
                e.set_int("width", r.width);
                e.set_int("height", r.height);
            }
            if (r.count >= 0) e.set_int("count", r.count);
            if (!r.extras.empty()) e.set("extras", r.extras);
            assets.add(e.dump());
        } else {
            fail_n++;
            JsonObj e;
            e.set_str("vfs_path", r.vfs);
            e.set_str("error", r.error);
            failed.add(e.dump());
        }
    };
    // Deterministic order: sort worker results by vfs path.
    std::vector<Result> allr = results;
    for (auto& a : alias_results) allr.push_back(a);
    std::sort(allr.begin(), allr.end(),
              [](const Result& a, const Result& b) { return a.vfs < b.vfs; });
    for (auto& r : allr) emit_result(r);

    JsonObj summary;
    summary.set_int("total_vfs_files", static_cast<long long>(all.size()));
    summary.set_int("converted", ok_n);
    summary.set_int("aliased", static_cast<long long>(alias_results.size()));
    summary.set_int("failed", fail_n);
    {
        JsonObj bf;
        for (auto& kv : by_format) bf.set_int(kv.first, kv.second);
        summary.set("by_format", bf.dump());
    }
    {
        JsonObj se;
        for (auto& kv : skipped_exts) se.set_int(kv.first, kv.second);
        se.set_int("(extensionless-binary)", skipped_noext_binary);
        summary.set("skipped_exts", se.dump());
    }
    JsonObj manifest;
    manifest.set_int("version", 2);
    manifest.set("generator", json_str("metin2_convert_all/1.0"));
    manifest.set_str("generated_at_utc", utc_now());
    manifest.set_str("pack_dir", pack_dir);
    manifest.set("summary", summary.dump());
    manifest.set("assets", assets.dump());
    manifest.set("failed", failed.dump());
    {
        std::string err;
        if (!write_text_file(out_dir + "/manifest.json", manifest.dump() + "\n", err)) {
            std::cerr << "ERROR: manifest write failed: " << err << "\n";
            return 1;
        }
    }
    std::cout << "[convert] DONE converted=" << ok_n << " aliased=" << alias_results.size()
              << " failed=" << fail_n << " formats:";
    for (auto& kv : by_format) std::cout << " " << kv.first << "=" << kv.second;
    std::cout << "\n[convert] manifest: " << out_dir << "/manifest.json\n";
    return fail_n == 0 ? 0 : 1;
}
