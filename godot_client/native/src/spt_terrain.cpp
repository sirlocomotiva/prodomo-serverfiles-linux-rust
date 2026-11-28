#include "metin2_types.h"

#include <algorithm>
#include <array>
#include <cctype>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <string>
#include <vector>

namespace m2 {

namespace {

constexpr float PI = 3.14159265358979323846f;
constexpr float TWO_PI = 2.0f * PI;

// Safe unaligned little-endian readers
inline uint16_t read_u16_le(const uint8_t* p) {
    return static_cast<uint16_t>(p[0]) | (static_cast<uint16_t>(p[1]) << 8);
}

inline uint32_t read_u32_le(const uint8_t* p) {
    return static_cast<uint32_t>(p[0]) |
           (static_cast<uint32_t>(p[1]) << 8) |
           (static_cast<uint32_t>(p[2]) << 16) |
           (static_cast<uint32_t>(p[3]) << 24);
}

inline int32_t read_i32_le(const uint8_t* p) {
    uint32_t u = read_u32_le(p);
    int32_t v = 0;
    std::memcpy(&v, &u, sizeof(v));
    return v;
}

inline float read_f32_le(const uint8_t* p) {
    uint32_t u = read_u32_le(p);
    float f = 0.0f;
    std::memcpy(&f, &u, sizeof(f));
    return f;
}

// Vector math helpers
inline Vec3 v_add(const Vec3& a, const Vec3& b) {
    return { a.x + b.x, a.y + b.y, a.z + b.z };
}

inline Vec3 v_sub(const Vec3& a, const Vec3& b) {
    return { a.x - b.x, a.y - b.y, a.z - b.z };
}

inline Vec3 v_mul(const Vec3& a, float s) {
    return { a.x * s, a.y * s, a.z * s };
}

inline float v_dot(const Vec3& a, const Vec3& b) {
    return a.x * b.x + a.y * b.y + a.z * b.z;
}

inline Vec3 v_cross(const Vec3& a, const Vec3& b) {
    return {
        a.y * b.z - a.z * b.y,
        a.z * b.x - a.x * b.z,
        a.x * b.y - a.y * b.x
    };
}

inline float v_len(const Vec3& a) {
    return std::sqrt(a.x * a.x + a.y * a.y + a.z * a.z);
}

inline Vec3 v_norm(const Vec3& a, const Vec3& fallback = { 0.0f, 1.0f, 0.0f }) {
    float l = v_len(a);
    if (l < 1e-6f) {
        return fallback;
    }
    float inv = 1.0f / l;
    return { a.x * inv, a.y * inv, a.z * inv };
}

inline float clampf(float v, float lo, float hi) {
    return std::max(lo, std::min(hi, v));
}

// Deterministic PRNG (SplitMix64)
struct DeterministicRng {
    uint64_t state;

    explicit DeterministicRng(uint64_t seed)
        : state(seed ? seed : 0x9E3779B97F4A7C15ULL) {}

    uint64_t next_u64() {
        uint64_t z = (state += 0x9E3779B97F4A7C15ULL);
        z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
        z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
        return z ^ (z >> 31);
    }

    float next_f01() {
        return static_cast<float>((next_u64() >> 40) & 0xFFFFFFu) / 16777216.0f;
    }

    float range(float lo, float hi) {
        return lo + (hi - lo) * next_f01();
    }

    int range_int(int lo, int hi) {
        if (hi <= lo) return lo;
        uint64_t span = static_cast<uint64_t>(hi - lo + 1);
        return lo + static_cast<int>(next_u64() % span);
    }
};

uint64_t fnv1a_64(const uint8_t* data, size_t len) {
    uint64_t h = 14695981039346656037ULL;
    for (size_t i = 0; i < len; ++i) {
        h ^= static_cast<uint64_t>(data[i]);
        h *= 1099511628211ULL;
    }
    return h;
}

std::string to_lower_ascii(const std::string& s) {
    std::string out;
    out.reserve(s.size());
    for (unsigned char c : s) {
        out.push_back(static_cast<char>(std::tolower(c)));
    }
    return out;
}

bool contains_icase(const std::string& hay_lower, const char* needle_lower) {
    return hay_lower.find(needle_lower) != std::string::npos;
}

std::string normalize_slashes(const std::string& s) {
    std::string out = s;
    for (char& c : out) {
        if (c == '\\') c = '/';
    }
    return out;
}

std::string extract_filename_only(const std::string& path) {
    std::string norm = normalize_slashes(path);
    size_t pos = norm.find_last_of('/');
    if (pos == std::string::npos) return norm;
    return norm.substr(pos + 1);
}

std::string strip_extension(const std::string& filename) {
    size_t dot = filename.find_last_of('.');
    size_t slash = filename.find_last_of('/');
    if (dot == std::string::npos || (slash != std::string::npos && dot < slash)) {
        return filename;
    }
    return filename.substr(0, dot);
}

bool ends_with_tex_ext(const std::string& lower_s) {
    if (lower_s.size() < 5) return false;
    std::string ext = lower_s.substr(lower_s.size() - 4);
    return ext == ".tga" || ext == ".dds";
}

// Split base_dir in case caller passed either a directory ("ymir work/tree/oak/")
// or a full .spt path ("ymir work/tree/oak/oak01.spt").
void split_base_dir_and_stem(const std::string& base_dir, std::string& dir_out, std::string& stem_out) {
    std::string norm = normalize_slashes(base_dir);
    std::string lower = to_lower_ascii(norm);
    if (lower.size() >= 4 && lower.substr(lower.size() - 4) == ".spt") {
        size_t slash = norm.find_last_of('/');
        if (slash != std::string::npos) {
            dir_out = norm.substr(0, slash + 1);
            stem_out = strip_extension(norm.substr(slash + 1));
        } else {
            dir_out.clear();
            stem_out = strip_extension(norm);
        }
    } else {
        dir_out = norm;
        if (!dir_out.empty() && dir_out.back() != '/') {
            dir_out.push_back('/');
        }
        stem_out.clear();
    }
}

// Exact SpeedTreeWrapper.cpp texture resolution:
// base_dir + NoExtension(filename) + ".dds"
std::string resolve_spt_texture_path(const std::string& dir_with_slash, const std::string& raw_tex) {
    if (raw_tex.empty()) return {};
    std::string fname = extract_filename_only(raw_tex);
    if (fname.empty()) return {};
    std::string stem = strip_extension(fname);
    if (stem.empty()) return {};
    return dir_with_slash + stem + ".dds";
}

bool is_shadow_texture_name(const std::string& lower_name) {
    return contains_icase(lower_name, "shadow");
}

bool is_composite_texture_name(const std::string& lower_name) {
    return contains_icase(lower_name, "composite") ||
           contains_icase(lower_name, "leaf") ||
           contains_icase(lower_name, "leaves") ||
           contains_icase(lower_name, "frond") ||
           contains_icase(lower_name, "foliage") ||
           contains_icase(lower_name, "needle") ||
           contains_icase(lower_name, "billboard");
}

bool is_bark_texture_name(const std::string& lower_name) {
    return contains_icase(lower_name, "bark") ||
           contains_icase(lower_name, "branch") ||
           contains_icase(lower_name, "trunk") ||
           contains_icase(lower_name, "wood") ||
           contains_icase(lower_name, "stem") ||
           contains_icase(lower_name, "body");
}

bool is_valid_filename_char(uint8_t c) {
    if (c >= 'a' && c <= 'z') return true;
    if (c >= 'A' && c <= 'Z') return true;
    if (c >= '0' && c <= '9') return true;
    return c == '_' || c == '-' || c == '.' || c == '/' || c == '\\' || c == ':' || c == ' ';
}

struct SptParsedHints {
    std::string token_branch_tex;
    std::string token_composite_tex;
    std::vector<std::string> embedded_textures;
    std::vector<std::string> embedded_words;
    bool has_seed = false;
    uint32_t seed = 0;
    bool has_size = false;
    float raw_size = 0.0f;
    float raw_variance = 0.0f;
};

// Scan SpeedTree 1.6 __IdvSpt_02_ binary chunk tokens + embedded texture strings
void scan_spt_payload(const uint8_t* data, size_t len, SptParsedHints& hints) {
    // 1. Check for SpeedTree 1.6 header magic "__IdvSpt_02_" (or "__IdvSpt_")
    size_t scan_start = 0;
    const char* magic_v2 = "__IdvSpt_02_";
    constexpr size_t magic_v2_len = 12;
    if (len >= magic_v2_len) {
        size_t search_lim = std::min(len - magic_v2_len, static_cast<size_t>(64));
        for (size_t i = 0; i <= search_lim; ++i) {
            if (std::memcmp(data + i, magic_v2, magic_v2_len) == 0) {
                scan_start = i + magic_v2_len;
                // Skip optional NUL padding after header string
                while (scan_start < len && data[scan_start] == 0 && (scan_start - (i + magic_v2_len)) < 4) {
                    ++scan_start;
                }
                break;
            }
        }
    }

    // Helper to read a length-prefixed SpeedTree string (uint32 len + bytes)
    auto try_read_st_string = [&](size_t pos, std::string& out_str, size_t& next_pos) -> bool {
        if (pos + 4 > len) return false;
        uint32_t slen = read_u32_le(data + pos);
        if (slen == 0 || slen > 260 || pos + 4 + slen > len) return false;
        size_t actual_len = slen;
        while (actual_len > 0 && data[pos + 4 + actual_len - 1] == 0) {
            --actual_len;
        }
        if (actual_len == 0) return false;
        for (size_t k = 0; k < actual_len; ++k) {
            uint8_t ch = data[pos + 4 + k];
            if (ch < 0x20 || ch > 0x7E) return false;
        }
        out_str.assign(reinterpret_cast<const char*>(data + pos + 4), actual_len);
        next_pos = pos + 4 + slen;
        return true;
    };

    // 2. Scan 4-byte aligned (and header-relative) SpeedTreeRT 1.6 tokens:
    //    File_BeginTreeInfo = 2000, File_EndTreeInfo = 2001,
    //    File_Tree_BranchTexture = 2002, File_Tree_Seed = 2003,
    //    File_Tree_Size = 2004, File_Tree_Size_Variance = 2005
    //    (Also check SpeedTree 1.6 standard token block around 2000..2005)
    for (size_t off = scan_start; off + 8 <= len; ++off) {
        uint32_t tok = read_u32_le(data + off);
        if (tok == 2000u) {
            // Walk inside TreeInfo block until File_EndTreeInfo (2001) or bounds
            size_t p = off + 4;
            int guard = 0;
            while (p + 4 <= len && guard < 32) {
                ++guard;
                uint32_t sub = read_u32_le(data + p);
                p += 4;
                if (sub == 2001u) {
                    break;
                } else if (sub == 2002u) {
                    std::string s;
                    size_t np = p;
                    if (try_read_st_string(p, s, np)) {
                        if (hints.token_branch_tex.empty()) {
                            hints.token_branch_tex = s;
                        }
                        p = np;
                    } else {
                        break;
                    }
                } else if (sub == 2003u) {
                    if (p + 4 <= len) {
                        hints.seed = read_u32_le(data + p);
                        hints.has_seed = true;
                        p += 4;
                    } else {
                        break;
                    }
                } else if (sub == 2004u) {
                    if (p + 4 <= len) {
                        float sz = read_f32_le(data + p);
                        if (std::isfinite(sz) && sz > 0.25f && sz < 50000.0f) {
                            hints.raw_size = sz;
                            hints.has_size = true;
                        }
                        p += 4;
                    } else {
                        break;
                    }
                } else if (sub == 2005u) {
                    if (p + 4 <= len) {
                        float var = read_f32_le(data + p);
                        if (std::isfinite(var) && var >= 0.0f && var < 5000.0f) {
                            hints.raw_variance = var;
                        }
                        p += 4;
                    } else {
                        break;
                    }
                } else {
                    // Unknown sub-token; stop walking this block
                    break;
                }
            }
            if (hints.has_size || !hints.token_branch_tex.empty()) {
                break;
            }
        }
    }

    // 3. Scan entire payload for embedded ASCII texture filenames (.tga / .dds)
    //    and useful species/identifier tokens
    size_t i = 0;
    while (i < len) {
        if (!is_valid_filename_char(data[i])) {
            ++i;
            continue;
        }
        size_t start = i;
        while (i < len && is_valid_filename_char(data[i]) && (i - start) < 260) {
            ++i;
        }
        size_t run_len = i - start;
        if (run_len < 4) continue;

        std::string run(reinterpret_cast<const char*>(data + start), run_len);
        // Trim leading/trailing spaces
        size_t first_ns = run.find_first_not_of(' ');
        if (first_ns == std::string::npos) continue;
        size_t last_ns = run.find_last_not_of(' ');
        run = run.substr(first_ns, last_ns - first_ns + 1);
        if (run.size() < 4) continue;

        std::string lower = to_lower_ascii(run);
        // Check if this run contains a .tga or .dds filename (even if followed by trailing chars)
        size_t ext_pos = lower.find(".tga");
        if (ext_pos == std::string::npos) {
            ext_pos = lower.find(".dds");
        }
        if (ext_pos != std::string::npos && ext_pos >= 1) {
            std::string candidate = run.substr(0, ext_pos + 4);
            // Strip any leading punctuation/noise before a valid filename/drive char
            while (!candidate.empty() &&
                   !std::isalnum(static_cast<unsigned char>(candidate.front())) &&
                   candidate.front() != '_' && candidate.front() != '/' && candidate.front() != '\\') {
                candidate.erase(candidate.begin());
            }
            std::string cand_lower = to_lower_ascii(candidate);
            if (candidate.size() >= 5 && ends_with_tex_ext(cand_lower)) {
                bool dup = false;
                for (const auto& existing : hints.embedded_textures) {
                    if (to_lower_ascii(existing) == cand_lower) {
                        dup = true;
                        break;
                    }
                }
                if (!dup) {
                    hints.embedded_textures.push_back(candidate);
                }
            }
        } else if (run.size() <= 48) {
            hints.embedded_words.push_back(lower);
        }
    }
}

enum class TreeSpecies {
    Deciduous,
    Conifer,
    Palm,
    Baobab,
    Bamboo
};

TreeSpecies detect_species(const std::string& base_dir, const SptParsedHints& hints) {
    std::string combined = to_lower_ascii(base_dir);
    for (const auto& t : hints.embedded_textures) {
        combined.push_back(' ');
        combined += to_lower_ascii(t);
    }
    for (const auto& w : hints.embedded_words) {
        combined.push_back(' ');
        combined += w;
    }

    if (contains_icase(combined, "palm") || contains_icase(combined, "coconut") ||
        contains_icase(combined, "oasis") || contains_icase(combined, "date")) {
        return TreeSpecies::Palm;
    }
    if (contains_icase(combined, "bamboo")) {
        return TreeSpecies::Bamboo;
    }
    if (contains_icase(combined, "baobab") || contains_icase(combined, "giant") ||
        contains_icase(combined, "ancient")) {
        return TreeSpecies::Baobab;
    }
    if (contains_icase(combined, "pine") || contains_icase(combined, "fir") ||
        contains_icase(combined, "spruce") || contains_icase(combined, "cedar") ||
        contains_icase(combined, "cypress") || contains_icase(combined, "conifer") ||
        contains_icase(combined, "evergreen") || contains_icase(combined, "needle")) {
        return TreeSpecies::Conifer;
    }
    return TreeSpecies::Deciduous;
}

// Append a curved tapered tube (trunk or limb) with CW outward winding (Godot RH Y-up).
// Ring vertices have smooth cylindrical normals and tiled bark UVs.
void append_branch_tube(
    SimpleMesh& mesh,
    const std::vector<Vec3>& spine,
    const std::vector<float>& radii,
    int radial_segs,
    float v_scale,
    bool cap_tip)
{
    const size_t num_rings = spine.size();
    if (num_rings < 2 || radii.size() != num_rings || radial_segs < 3) return;

    const int cols = radial_segs + 1; // seam vertex duplicated for clean UV wrap
    const int32_t base_v = static_cast<int32_t>(mesh.positions.size());

    // Build parallel-transport frames along the spine to avoid twisting
    std::vector<Vec3> tangents(num_rings);
    for (size_t r = 0; r < num_rings; ++r) {
        if (r == 0) {
            tangents[r] = v_norm(v_sub(spine[1], spine[0]));
        } else if (r + 1 == num_rings) {
            tangents[r] = v_norm(v_sub(spine[r], spine[r - 1]));
        } else {
            tangents[r] = v_norm(v_sub(spine[r + 1], spine[r - 1]));
        }
    }

    // Initial orthogonal frame (right, forward) perpendicular to tangents[0]
    Vec3 up_ref = (std::fabs(tangents[0].y) < 0.92f) ? Vec3{ 0.0f, 1.0f, 0.0f } : Vec3{ 1.0f, 0.0f, 0.0f };
    Vec3 frame_u = v_norm(v_cross(up_ref, tangents[0]), { 1.0f, 0.0f, 0.0f });
    Vec3 frame_v = v_norm(v_cross(tangents[0], frame_u), { 0.0f, 0.0f, 1.0f });

    float accum_len = 0.0f;
    for (size_t r = 0; r < num_rings; ++r) {
        if (r > 0) {
            accum_len += v_len(v_sub(spine[r], spine[r - 1]));
            // Parallel transport frame_u onto plane perpendicular to tangents[r]
            Vec3 proj = v_sub(frame_u, v_mul(tangents[r], v_dot(frame_u, tangents[r])));
            frame_u = v_norm(proj, frame_u);
            frame_v = v_norm(v_cross(tangents[r], frame_u), frame_v);
        }

        const float rad = std::max(0.01f, radii[r]);
        const float v_coord = accum_len * v_scale;

        for (int s = 0; s <= radial_segs; ++s) {
            float u_frac = static_cast<float>(s) / static_cast<float>(radial_segs);
            float theta = u_frac * TWO_PI;
            float ct = std::cos(theta);
            float st = std::sin(theta);

            // Outward radial direction: cos(theta)*u + sin(theta)*v.
            // Note: cross(tangents[r], frame_u) == frame_v, so (u, tangent, v) has
            // cross(u, v) = -tangent, wait: cross(tangent, u) = v => (tangent, u, v) is RH!
            // Let's check outward winding directly with dot(cross(c - a, b - a), normal) > 0:
            // d(pos)/d(theta) = -sin(t)*u + cos(t)*v = cross(tangent, radial)
            // d(pos)/dring    = +tangent
            // cross(d_ring, d_theta) = cross(tangent, cross(tangent, radial)) = -radial
            // cross(d_theta, d_ring) = +radial!
            // Therefore for a = (r,s), b = (r+1,s), c = (r+1,s+1):
            //   b - a ~ +d_ring, c - a ~ +d_ring + d_theta
            //   cross(c - a, b - a) = cross(d_theta, d_ring) = +radial (OUTWARD)!
            Vec3 radial = v_norm(v_add(v_mul(frame_u, ct), v_mul(frame_v, st)));
            Vec3 pos = v_add(spine[r], v_mul(radial, rad));

            mesh.positions.push_back(pos);
            mesh.normals.push_back(radial);
            mesh.uvs.push_back({ u_frac, v_coord });
        }
    }

    for (size_t r = 0; r + 1 < num_rings; ++r) {
        int32_t row0 = base_v + static_cast<int32_t>(r) * cols;
        int32_t row1 = row0 + cols;
        for (int s = 0; s < radial_segs; ++s) {
            int32_t i00 = row0 + s;
            int32_t i01 = row0 + s + 1;
            int32_t i10 = row1 + s;
            int32_t i11 = row1 + s + 1;
            // CW front-facing from outside: dot(cross(c - a, b - a), outward) > 0
            mesh.indices.push_back(i00);
            mesh.indices.push_back(i10);
            mesh.indices.push_back(i11);

            mesh.indices.push_back(i00);
            mesh.indices.push_back(i11);
            mesh.indices.push_back(i01);
        }
    }

    if (cap_tip) {
        int32_t tip_idx = static_cast<int32_t>(mesh.positions.size());
        Vec3 tip_n = tangents.back();
        Vec3 tip_pos = v_add(spine.back(), v_mul(tip_n, radii.back() * 0.5f));
        mesh.positions.push_back(tip_pos);
        mesh.normals.push_back(tip_n);
        mesh.uvs.push_back({ 0.5f, accum_len * v_scale });

        int32_t last_row = base_v + static_cast<int32_t>(num_rings - 1) * cols;
        for (int s = 0; s < radial_segs; ++s) {
            int32_t i0 = last_row + s;
            int32_t i1 = last_row + s + 1;
            // For cap facing +tangent: a=i0, b=tip, c=i1 -> c-a ~ +d_theta, b-a ~ +tangent
            // cross(c-a, b-a) = cross(d_theta, tangent) = +radial (+tip component)
            mesh.indices.push_back(i0);
            mesh.indices.push_back(tip_idx);
            mesh.indices.push_back(i1);
        }
    }
}

// Append a single oriented foliage quad (leaf card / frond) with soft outward canopy normals.
void append_foliage_card(
    SimpleMesh& mesh,
    const Vec3& center,
    const Vec3& axis_u,
    const Vec3& axis_v,
    float half_w,
    float half_h,
    const Vec3& canopy_center,
    float u0, float v0, float u1, float v1)
{
    Vec3 du = v_mul(axis_u, half_w);
    Vec3 dv = v_mul(axis_v, half_h);

    Vec3 p00 = v_sub(v_sub(center, du), dv);
    Vec3 p10 = v_sub(v_add(center, du), dv);
    Vec3 p11 = v_add(v_add(center, du), dv);
    Vec3 p01 = v_add(v_sub(center, du), dv);

    // Soft outward canopy normal blended with +Y for lush Metin2 foliage lighting
    auto calc_soft_normal = [&](const Vec3& p) -> Vec3 {
        Vec3 out_dir = v_norm(v_sub(p, canopy_center), { 0.0f, 1.0f, 0.0f });
        return v_norm(v_add(v_mul(out_dir, 0.78f), Vec3{ 0.0f, 0.22f, 0.0f }));
    };

    Vec3 n00 = calc_soft_normal(p00);
    Vec3 n10 = calc_soft_normal(p10);
    Vec3 n11 = calc_soft_normal(p11);
    Vec3 n01 = calc_soft_normal(p01);

    // Ensure CW front-face matches outward normal direction
    Vec3 avg_n = v_norm(v_add(v_add(n00, n10), v_add(n11, n01)));
    Vec3 tri_cw_n = v_cross(v_sub(p11, p00), v_sub(p10, p00));
    bool flip = (v_dot(tri_cw_n, avg_n) < 0.0f);

    int32_t base = static_cast<int32_t>(mesh.positions.size());
    mesh.positions.push_back(p00);
    mesh.positions.push_back(p10);
    mesh.positions.push_back(p11);
    mesh.positions.push_back(p01);

    mesh.normals.push_back(n00);
    mesh.normals.push_back(n10);
    mesh.normals.push_back(n11);
    mesh.normals.push_back(n01);

    mesh.uvs.push_back({ u0, v1 });
    mesh.uvs.push_back({ u1, v1 });
    mesh.uvs.push_back({ u1, v0 });
    mesh.uvs.push_back({ u0, v0 });

    if (!flip) {
        mesh.indices.push_back(base + 0);
        mesh.indices.push_back(base + 1);
        mesh.indices.push_back(base + 2);

        mesh.indices.push_back(base + 0);
        mesh.indices.push_back(base + 2);
        mesh.indices.push_back(base + 3);
    } else {
        mesh.indices.push_back(base + 0);
        mesh.indices.push_back(base + 2);
        mesh.indices.push_back(base + 1);

        mesh.indices.push_back(base + 0);
        mesh.indices.push_back(base + 3);
        mesh.indices.push_back(base + 2);
    }
}

// Append a crossed pair of foliage cards (2 intersecting quads at ~75-90 deg)
void append_crossed_foliage_cluster(
    SimpleMesh& mesh,
    const Vec3& center,
    float card_w,
    float card_h,
    float yaw,
    float pitch,
    const Vec3& canopy_center,
    float u0, float v0, float u1, float v1)
{
    auto emit_rotated = [&](float ang_y, float ang_p) {
        float cy = std::cos(ang_y);
        float sy = std::sin(ang_y);
        float cp = std::cos(ang_p);
        float sp = std::sin(ang_p);
        Vec3 u_axis = { cy, 0.0f, sy };
        Vec3 v_axis = v_norm({ -sy * sp, cp, cy * sp });
        append_foliage_card(mesh, center, u_axis, v_axis, card_w * 0.5f, card_h * 0.5f,
                            canopy_center, u0, v0, u1, v1);
    };

    emit_rotated(yaw, pitch);
    emit_rotated(yaw + PI * 0.5f, -pitch * 0.7f);
}

// Append an arching palm frond composed of 3 segmented quads along a drooping arc
void append_palm_frond(
    SimpleMesh& mesh,
    const Vec3& crown_pos,
    float azimuth,
    float length,
    float width,
    float droop,
    const Vec3& canopy_center)
{
    constexpr int segs = 3;
    Vec3 dir = { std::cos(azimuth), 0.0f, std::sin(azimuth) };
    Vec3 side = { -std::sin(azimuth), 0.0f, std::cos(azimuth) };

    std::array<Vec3, segs + 1> pts;
    for (int i = 0; i <= segs; ++i) {
        float t = static_cast<float>(i) / static_cast<float>(segs);
        float r = t * length;
        float y = std::sin(t * PI * 0.65f) * (length * 0.25f) - (t * t) * droop;
        pts[static_cast<size_t>(i)] = v_add(crown_pos, { dir.x * r, y, dir.z * r });
    }

    int32_t base = static_cast<int32_t>(mesh.positions.size());
    for (int i = 0; i <= segs; ++i) {
        float t = static_cast<float>(i) / static_cast<float>(segs);
        float half_w = width * 0.5f * (0.4f + 0.6f * std::sin(t * PI * 0.85f + 0.15f));
        Vec3 pL = v_sub(pts[static_cast<size_t>(i)], v_mul(side, half_w));
        Vec3 pR = v_add(pts[static_cast<size_t>(i)], v_mul(side, half_w));

        Vec3 nL = v_norm(v_add(v_sub(pL, canopy_center), Vec3{ 0.0f, 1.5f, 0.0f }));
        Vec3 nR = v_norm(v_add(v_sub(pR, canopy_center), Vec3{ 0.0f, 1.5f, 0.0f }));

        mesh.positions.push_back(pL);
        mesh.positions.push_back(pR);
        mesh.normals.push_back(nL);
        mesh.normals.push_back(nR);
        mesh.uvs.push_back({ 0.0f, t });
        mesh.uvs.push_back({ 1.0f, t });
    }

    for (int i = 0; i < segs; ++i) {
        int32_t v00 = base + i * 2;
        int32_t v10 = v00 + 1;
        int32_t v01 = v00 + 2;
        int32_t v11 = v00 + 3;
        // Ensure top-facing CW winding
        Vec3 p0 = mesh.positions[static_cast<size_t>(v00)];
        Vec3 p1 = mesh.positions[static_cast<size_t>(v10)];
        Vec3 p2 = mesh.positions[static_cast<size_t>(v11)];
        Vec3 cw_n = v_cross(v_sub(p2, p0), v_sub(p1, p0));
        if (cw_n.y >= 0.0f) {
            mesh.indices.push_back(v00);
            mesh.indices.push_back(v10);
            mesh.indices.push_back(v11);

            mesh.indices.push_back(v00);
            mesh.indices.push_back(v11);
            mesh.indices.push_back(v01);
        } else {
            mesh.indices.push_back(v00);
            mesh.indices.push_back(v11);
            mesh.indices.push_back(v10);

            mesh.indices.push_back(v00);
            mesh.indices.push_back(v01);
            mesh.indices.push_back(v11);
        }
    }
}

struct PixelSplatSlots {
    static constexpr int MAX_SLOTS = 8;
    uint8_t layers[MAX_SLOTS] = {};
    float weights[MAX_SLOTS] = {};
    int count = 0;

    void blend_layer(uint8_t layer, float alpha) {
        if (alpha <= 0.0f) return;
        if (count == 0) {
            layers[0] = layer;
            weights[0] = 1.0f;
            count = 1;
            return;
        }
        float inv = 1.0f - alpha;
        for (int i = 0; i < count; ++i) {
            weights[i] *= inv;
        }
        // Check if layer already exists (shouldn't for distinct ascending layers, but safe)
        for (int i = 0; i < count; ++i) {
            if (layers[i] == layer) {
                weights[i] += alpha;
                return;
            }
        }
        if (count < MAX_SLOTS) {
            layers[count] = layer;
            weights[count] = alpha;
            ++count;
        } else {
            // Replace smallest weight slot if new alpha is larger
            int min_idx = 0;
            for (int i = 1; i < MAX_SLOTS; ++i) {
                if (weights[i] < weights[min_idx]) {
                    min_idx = i;
                }
            }
            if (alpha > weights[min_idx]) {
                layers[min_idx] = layer;
                weights[min_idx] = alpha;
            }
        }
    }
};

} // namespace

bool parse_spt(const uint8_t* data, size_t len, const std::string& base_dir, SptTreeData& out) {
    out = SptTreeData{};
    if (!data || len == 0) {
        return false;
    }

    SptParsedHints hints;
    scan_spt_payload(data, len, hints);

    std::string dir_slash;
    std::string spt_stem;
    split_base_dir_and_stem(base_dir, dir_slash, spt_stem);

    // 1. Resolve branch_texture & composite_texture (exact SpeedTreeWrapper.cpp .dds rule)
    std::string raw_branch = hints.token_branch_tex;
    std::string raw_composite = hints.token_composite_tex;

    // Classify scanned embedded texture strings
    for (const std::string& tex : hints.embedded_textures) {
        std::string lower = to_lower_ascii(extract_filename_only(tex));
        if (is_shadow_texture_name(lower)) {
            continue;
        }
        if (raw_composite.empty() && contains_icase(lower, "composite")) {
            raw_composite = tex;
            continue;
        }
        if (raw_branch.empty() && is_bark_texture_name(lower)) {
            raw_branch = tex;
            continue;
        }
    }

    // Secondary pass for less explicit texture names
    for (const std::string& tex : hints.embedded_textures) {
        std::string lower = to_lower_ascii(extract_filename_only(tex));
        if (is_shadow_texture_name(lower)) {
            continue;
        }
        if (raw_composite.empty() && is_composite_texture_name(lower)) {
            raw_composite = tex;
            continue;
        }
        if (raw_branch.empty() && to_lower_ascii(tex) != to_lower_ascii(raw_composite)) {
            raw_branch = tex;
            continue;
        }
    }

    // Final fallback among remaining non-shadow embedded textures
    if (raw_composite.empty()) {
        for (const std::string& tex : hints.embedded_textures) {
            std::string lower = to_lower_ascii(extract_filename_only(tex));
            if (is_shadow_texture_name(lower)) continue;
            if (to_lower_ascii(tex) != to_lower_ascii(raw_branch)) {
                raw_composite = tex;
                break;
            }
        }
    }

    out.branch_texture = resolve_spt_texture_path(dir_slash, raw_branch);
    if (!raw_composite.empty()) {
        out.composite_texture = resolve_spt_texture_path(dir_slash, raw_composite);
    } else if (!spt_stem.empty()) {
        out.composite_texture = dir_slash + spt_stem + "CompositeMap.dds";
    } else if (!dir_slash.empty()) {
        // Derive stem from trailing folder name if available
        std::string trimmed = dir_slash.substr(0, dir_slash.size() - 1);
        size_t pos = trimmed.find_last_of('/');
        std::string folder = (pos == std::string::npos) ? trimmed : trimmed.substr(pos + 1);
        if (!folder.empty()) {
            out.composite_texture = dir_slash + folder + "CompositeMap.dds";
        }
    }

    // 2. Deterministic seed & species / dimension derivation
    uint64_t hash = fnv1a_64(data, len);
    if (hints.has_seed) {
        hash ^= (static_cast<uint64_t>(hints.seed) * 0x9E3779B97F4A7C15ULL);
    }
    DeterministicRng rng(hash);

    TreeSpecies species = detect_species(base_dir, hints);

    float default_height = 7.5f;
    float radius_ratio = 0.38f;
    switch (species) {
        case TreeSpecies::Conifer:
            default_height = rng.range(8.5f, 13.5f);
            radius_ratio = 0.28f;
            break;
        case TreeSpecies::Palm:
            default_height = rng.range(7.0f, 11.5f);
            radius_ratio = 0.30f;
            break;
        case TreeSpecies::Baobab:
            default_height = rng.range(8.0f, 13.0f);
            radius_ratio = 0.48f;
            break;
        case TreeSpecies::Bamboo:
            default_height = rng.range(6.5f, 11.0f);
            radius_ratio = 0.24f;
            break;
        case TreeSpecies::Deciduous:
        default:
            default_height = rng.range(5.8f, 10.2f);
            radius_ratio = 0.42f;
            break;
    }

    float height_m = default_height;
    if (hints.has_size) {
        float s = hints.raw_size;
        // Metin2 SPT files store size in cm (300..1600) or feet (10..55) or meters (3..16)
        if (s > 50.0f) {
            height_m = s * M2_SCALE;
        } else if (s > 18.0f) {
            height_m = s * 0.3048f;
        } else {
            height_m = s;
        }
    }
    height_m = clampf(height_m, 3.0f, 16.0f);
    float radius_m = clampf(height_m * radius_ratio * rng.range(0.88f, 1.12f), 1.5f, 6.0f);

    out.height_m = height_m;
    out.radius_m = radius_m;

    // 3. Procedural trunk + secondary limbs (branch_mesh)
    //    Trunk: 8 radial segments x 5 height rings with organic slight lean/S-curve
    constexpr int trunk_radial_segs = 8;
    constexpr int trunk_rings = 5;

    float base_radius = height_m * 0.048f;
    if (species == TreeSpecies::Baobab) base_radius = height_m * 0.115f;
    else if (species == TreeSpecies::Palm) base_radius = height_m * 0.036f;
    else if (species == TreeSpecies::Bamboo) base_radius = height_m * 0.022f;
    else if (species == TreeSpecies::Conifer) base_radius = height_m * 0.042f;
    base_radius = clampf(base_radius, 0.12f, 1.35f);

    float trunk_top_y = height_m * ((species == TreeSpecies::Conifer) ? 0.92f :
                                    (species == TreeSpecies::Palm) ? 0.88f :
                                    (species == TreeSpecies::Bamboo) ? 0.95f : 0.72f);

    float lean_dir = rng.range(0.0f, TWO_PI);
    float lean_mag = height_m * ((species == TreeSpecies::Palm) ? rng.range(0.08f, 0.16f) :
                                 (species == TreeSpecies::Conifer) ? rng.range(0.01f, 0.03f) :
                                 rng.range(0.03f, 0.08f));

    std::vector<Vec3> trunk_spine(trunk_rings);
    std::vector<float> trunk_radii(trunk_rings);
    for (int r = 0; r < trunk_rings; ++r) {
        float t = static_cast<float>(r) / static_cast<float>(trunk_rings - 1);
        float y = t * trunk_top_y;
        float bend = std::sin(t * PI * 0.85f) * lean_mag;
        float sway = std::sin(t * PI * 1.8f) * lean_mag * 0.25f;
        float x = std::cos(lean_dir) * bend - std::sin(lean_dir) * sway;
        float z = std::sin(lean_dir) * bend + std::cos(lean_dir) * sway;
        trunk_spine[static_cast<size_t>(r)] = { x, y, z };

        // Flare slightly at root, taper smoothly toward top
        float taper = std::pow(1.0f - t * 0.72f, 1.1f);
        if (r == 0) taper *= 1.25f;
        if (species == TreeSpecies::Baobab && r == 1) taper *= 1.15f;
        trunk_radii[static_cast<size_t>(r)] = std::max(0.04f, base_radius * taper);
    }

    auto sample_trunk = [&](float t) -> Vec3 {
        float ft = clampf(t, 0.0f, 1.0f) * static_cast<float>(trunk_rings - 1);
        int i0 = std::min(static_cast<int>(ft), trunk_rings - 2);
        float f = ft - static_cast<float>(i0);
        const Vec3& a = trunk_spine[static_cast<size_t>(i0)];
        const Vec3& b = trunk_spine[static_cast<size_t>(i0 + 1)];
        return v_add(v_mul(a, 1.0f - f), v_mul(b, f));
    };

    float bark_v_scale = 1.0f / std::max(0.6f, base_radius * TWO_PI);
    append_branch_tube(out.branch_mesh, trunk_spine, trunk_radii, trunk_radial_segs, bark_v_scale, true);

    // Limb tips collected for foliage placement
    struct LimbAnchor {
        Vec3 tip;
        Vec3 mid;
        Vec3 dir;
        float radius_hint;
    };
    std::vector<LimbAnchor> limb_anchors;

    int num_limbs = rng.range_int(5, 8);
    if (species == TreeSpecies::Conifer) num_limbs = 8;
    else if (species == TreeSpecies::Palm) num_limbs = 5;
    else if (species == TreeSpecies::Bamboo) num_limbs = 5;

    float az_offset = rng.range(0.0f, TWO_PI);
    for (int l = 0; l < num_limbs; ++l) {
        float frac = static_cast<float>(l) / static_cast<float>(num_limbs);
        float attach_t = 0.48f + frac * 0.44f;
        if (species == TreeSpecies::Conifer) {
            attach_t = 0.28f + frac * 0.62f;
        } else if (species == TreeSpecies::Palm) {
            attach_t = 0.90f + frac * 0.08f;
        } else if (species == TreeSpecies::Baobab) {
            attach_t = 0.68f + frac * 0.28f;
        }

        // Golden-angle azimuth distribution so limbs look balanced from every angle
        float az = az_offset + static_cast<float>(l) * 2.39996323f + rng.range(-0.22f, 0.22f);
        Vec3 origin = sample_trunk(attach_t);

        float elev = rng.range(0.32f, 0.72f); // upward angle in radians
        float limb_len = radius_m * rng.range(0.68f, 0.98f);
        if (species == TreeSpecies::Conifer) {
            // Conical profile: wider near bottom, narrow near apex
            float cone_scale = clampf(1.15f - attach_t * 0.85f, 0.22f, 1.0f);
            limb_len = radius_m * cone_scale * rng.range(0.85f, 1.05f);
            elev = rng.range(-0.18f, 0.08f);
        } else if (species == TreeSpecies::Palm) {
            limb_len = radius_m * rng.range(0.45f, 0.65f);
            elev = rng.range(0.25f, 0.55f);
        } else if (species == TreeSpecies::Bamboo) {
            limb_len = radius_m * rng.range(0.45f, 0.75f);
            elev = rng.range(0.35f, 0.70f);
        } else if (species == TreeSpecies::Baobab) {
            limb_len = radius_m * rng.range(0.75f, 1.05f);
            elev = rng.range(0.25f, 0.52f);
        }

        Vec3 dir = v_norm({ std::cos(az) * std::cos(elev), std::sin(elev), std::sin(az) * std::cos(elev) });
        constexpr int limb_rings = 4;
        std::vector<Vec3> limb_spine(limb_rings);
        std::vector<float> limb_radii(limb_rings);
        float l_base_r = std::max(0.035f, base_radius * (0.48f - attach_t * 0.22f));

        for (int k = 0; k < limb_rings; ++k) {
            float lt = static_cast<float>(k) / static_cast<float>(limb_rings - 1);
            // Natural slight upward curve on deciduous, gentle droop on conifer/palm
            float arch = (species == TreeSpecies::Conifer || species == TreeSpecies::Palm)
                             ? (-lt * lt * limb_len * 0.16f)
                             : (std::sin(lt * PI) * limb_len * 0.12f);
            Vec3 p = v_add(origin, v_mul(dir, lt * limb_len));
            p.y += arch;
            limb_spine[static_cast<size_t>(k)] = p;
            limb_radii[static_cast<size_t>(k)] = std::max(0.018f, l_base_r * (1.0f - lt * 0.74f));
        }

        if (species != TreeSpecies::Palm) {
            append_branch_tube(out.branch_mesh, limb_spine, limb_radii, 6, bark_v_scale * 1.4f, true);
        }
        limb_anchors.push_back({ limb_spine.back(), limb_spine[2], dir, limb_len * 0.55f });
    }

    // 4. Procedural foliage canopy (leaf_mesh): 40-70 oriented crossed cards / fronds
    Vec3 crown_top = trunk_spine.back();
    Vec3 canopy_center = {
        crown_top.x,
        (species == TreeSpecies::Conifer) ? (height_m * 0.56f) : (height_m * 0.72f),
        crown_top.z
    };

    if (species == TreeSpecies::Palm) {
        // 14-18 arching palm fronds radiating from the crown + inner crown clusters (50+ quads total)
        int num_fronds = rng.range_int(14, 18);
        for (int f = 0; f < num_fronds; ++f) {
            float az = az_offset + (static_cast<float>(f) / static_cast<float>(num_fronds)) * TWO_PI + rng.range(-0.12f, 0.12f);
            float f_len = radius_m * rng.range(0.85f, 1.20f);
            float f_wid = radius_m * rng.range(0.28f, 0.42f);
            float droop = f_len * rng.range(0.32f, 0.58f);
            Vec3 origin = v_add(crown_top, { 0.0f, rng.range(-0.15f, 0.25f), 0.0f });
            append_palm_frond(out.leaf_mesh, origin, az, f_len, f_wid, droop, canopy_center);
        }
    } else if (species == TreeSpecies::Conifer) {
        // Conical layered tiers from 25% height up to apex: ~28 crossed clusters = 56 cards
        constexpr int tiers = 7;
        for (int t = 0; t < tiers; ++t) {
            float tf = static_cast<float>(t) / static_cast<float>(tiers - 1);
            float tier_y = height_m * (0.26f + tf * 0.68f);
            float tier_r = radius_m * clampf(1.05f - tf * 0.90f, 0.12f, 1.05f);
            int cards_in_tier = std::max(2, static_cast<int>(std::lround(6.0f - tf * 4.0f)));
            Vec3 spine_pt = sample_trunk(clampf(tier_y / trunk_top_y, 0.0f, 1.0f));

            for (int c = 0; c < cards_in_tier; ++c) {
                float az = az_offset + static_cast<float>(t) * 0.9f +
                           (static_cast<float>(c) / static_cast<float>(cards_in_tier)) * TWO_PI + rng.range(-0.2f, 0.2f);
                float dist = tier_r * rng.range(0.55f, 0.95f);
                Vec3 pos = {
                    spine_pt.x + std::cos(az) * dist,
                    tier_y + rng.range(-0.22f, 0.22f),
                    spine_pt.z + std::sin(az) * dist
                };
                float card_w = clampf(tier_r * rng.range(0.75f, 1.15f), 0.75f, 2.4f);
                float card_h = card_w * rng.range(0.70f, 0.95f);
                append_crossed_foliage_cluster(
                    out.leaf_mesh, pos, card_w, card_h,
                    az + rng.range(-0.4f, 0.4f), rng.range(-0.35f, 0.35f),
                    canopy_center, 0.0f, 0.0f, 1.0f, 1.0f);
            }
        }
        // Apex crown tuft
        Vec3 apex_pos = { crown_top.x, height_m * 0.95f, crown_top.z };
        append_crossed_foliage_cluster(
            out.leaf_mesh, apex_pos,
            clampf(radius_m * 0.45f, 0.65f, 1.5f),
            clampf(height_m * 0.14f, 0.8f, 1.8f),
            rng.range(0.0f, TWO_PI), 0.1f,
            canopy_center, 0.0f, 0.0f, 1.0f, 1.0f);
    } else {
        // Deciduous / Baobab / Bamboo: 24-32 crossed foliage clusters (= 48-64 cards)
        // placed around limb tips, limb midpoints, and upper crown dome.
        int target_clusters = rng.range_int(24, 32);
        float base_card = clampf(radius_m * 0.62f, 0.95f, 2.6f);
        if (species == TreeSpecies::Bamboo) base_card *= 0.75f;

        for (int c = 0; c < target_clusters; ++c) {
            Vec3 pos;
            if (c < static_cast<int>(limb_anchors.size()) * 2 && !limb_anchors.empty()) {
                const auto& anchor = limb_anchors[static_cast<size_t>(c % static_cast<int>(limb_anchors.size()))];
                Vec3 base_pt = (c < static_cast<int>(limb_anchors.size())) ? anchor.tip : anchor.mid;
                float j_r = radius_m * rng.range(0.12f, 0.42f);
                float j_az = rng.range(0.0f, TWO_PI);
                float j_y = rng.range(-radius_m * 0.22f, radius_m * 0.35f);
                pos = {
                    base_pt.x + std::cos(j_az) * j_r,
                    base_pt.y + j_y,
                    base_pt.z + std::sin(j_az) * j_r
                };
            } else {
                // Upper dome fill for cohesive canopy silhouette
                float az = rng.range(0.0f, TWO_PI);
                float elev = rng.range(-0.15f, 1.25f);
                float r_scale = (species == TreeSpecies::Baobab) ? rng.range(0.45f, 1.05f) : rng.range(0.30f, 0.95f);
                float y_squash = (species == TreeSpecies::Baobab) ? 0.52f : 0.78f;
                float rad = radius_m * r_scale;
                pos = {
                    canopy_center.x + std::cos(az) * std::cos(elev) * rad,
                    canopy_center.y + std::sin(elev) * rad * y_squash,
                    canopy_center.z + std::sin(az) * std::cos(elev) * rad
                };
            }

            // Keep foliage nicely above lower trunk
            float min_leaf_y = height_m * 0.35f;
            if (pos.y < min_leaf_y) pos.y = min_leaf_y + rng.range(0.0f, 0.5f);

            float cw = base_card * rng.range(0.75f, 1.28f);
            float ch = cw * rng.range(0.80f, 1.15f);
            append_crossed_foliage_cluster(
                out.leaf_mesh, pos, cw, ch,
                rng.range(0.0f, TWO_PI), rng.range(-0.42f, 0.42f),
                canopy_center, 0.0f, 0.0f, 1.0f, 1.0f);
        }
    }

    return true;
}

bool build_terrain_chunk(
    const uint8_t* height_raw, size_t height_len,
    const uint8_t* tile_raw, size_t tile_len,
    const uint8_t* attr_raw, size_t attr_len,
    const uint8_t* water_raw, size_t water_len,
    const uint8_t* shadow_raw, size_t shadow_len,
    float height_scale, int cx, int cy,
    TerrainChunkData& out)
{
    constexpr int RAW_H_DIM = 131;
    constexpr int H_DIM = 129;
    constexpr int CELLS = 128;
    constexpr int TILE_RAW_DIM = 258;
    constexpr int SPLAT_DIM = 256;
    constexpr int ATTR_DIM = 256;
    constexpr int WATER_DIM = 128;
    constexpr int SHADOW_DIM = 256;
    constexpr float CELL_SIZE_M = 2.0f; // CELLSCALE=200 * 0.01 = 2.0m

    out = TerrainChunkData{};
    out.cx = cx;
    out.cy = cy;

    // 1. Validate & extract heightmap (131x131 uint16 LE -> 129x129 meters)
    constexpr size_t NEEDED_HEIGHT_BYTES = static_cast<size_t>(RAW_H_DIM * RAW_H_DIM) * 2u;
    if (!height_raw || height_len < NEEDED_HEIGHT_BYTES) {
        return false;
    }

    const float h_to_meters = height_scale * M2_SCALE;

    std::vector<float> raw_h_m(static_cast<size_t>(RAW_H_DIM * RAW_H_DIM));
    for (int i = 0; i < RAW_H_DIM * RAW_H_DIM; ++i) {
        uint16_t raw_val = read_u16_le(height_raw + static_cast<size_t>(i) * 2u);
        raw_h_m[static_cast<size_t>(i)] = static_cast<float>(raw_val) * h_to_meters;
    }

    out.heights.resize(static_cast<size_t>(H_DIM * H_DIM));
    for (int y = 0; y < H_DIM; ++y) {
        for (int x = 0; x < H_DIM; ++x) {
            out.heights[static_cast<size_t>(y * H_DIM + x)] =
                raw_h_m[static_cast<size_t>((y + 1) * RAW_H_DIM + (x + 1))];
        }
    }

    // 2. Build terrain_mesh (129x129 verts, border-continuous normals, 128x128x2 CW tris)
    const size_t vert_count = static_cast<size_t>(H_DIM * H_DIM);
    out.terrain_mesh.positions.resize(vert_count);
    out.terrain_mesh.normals.resize(vert_count);
    out.terrain_mesh.uvs.resize(vert_count);

    const bool has_shadow = (shadow_raw != nullptr &&
                             shadow_len >= static_cast<size_t>(SHADOW_DIM * SHADOW_DIM) * 2u);
    if (has_shadow) {
        out.terrain_mesh.colors.resize(vert_count * 4u);
    }

    constexpr float INV_CELLS = 1.0f / static_cast<float>(CELLS);
    for (int y = 0; y < H_DIM; ++y) {
        const int ry = y + 1;
        for (int x = 0; x < H_DIM; ++x) {
            const int rx = x + 1;
            const size_t vi = static_cast<size_t>(y * H_DIM + x);

            const float hC = raw_h_m[static_cast<size_t>(ry * RAW_H_DIM + rx)];
            const float hL = raw_h_m[static_cast<size_t>(ry * RAW_H_DIM + (rx - 1))];
            const float hR = raw_h_m[static_cast<size_t>(ry * RAW_H_DIM + (rx + 1))];
            const float hU = raw_h_m[static_cast<size_t>((ry - 1) * RAW_H_DIM + rx)];
            const float hD = raw_h_m[static_cast<size_t>((ry + 1) * RAW_H_DIM + rx)];

            out.terrain_mesh.positions[vi] = {
                static_cast<float>(x) * CELL_SIZE_M,
                hC,
                static_cast<float>(y) * CELL_SIZE_M
            };

            // Central finite-difference normal over 2*CELL_SIZE_M = 4.0m span
            out.terrain_mesh.normals[vi] = v_norm({ hL - hR, 2.0f * CELL_SIZE_M, hU - hD });

            out.terrain_mesh.uvs[vi] = {
                static_cast<float>(x) * INV_CELLS,
                static_cast<float>(y) * INV_CELLS
            };

            if (has_shadow) {
                int sx = std::min(x * 2, SHADOW_DIM - 1);
                int sy = std::min(y * 2, SHADOW_DIM - 1);
                uint16_t w = read_u16_le(shadow_raw + static_cast<size_t>(sy * SHADOW_DIM + sx) * 2u);
                // PRTerrainLib/Terrain.cpp:319-321 5-bit channels
                uint8_t b = static_cast<uint8_t>((w & 0x1Fu) << 3);
                uint8_t g = static_cast<uint8_t>(((w >> 5) & 0x1Fu) << 3);
                uint8_t r = static_cast<uint8_t>(((w >> 10) & 0x1Fu) << 3);
                out.terrain_mesh.colors[vi * 4u + 0u] = r;
                out.terrain_mesh.colors[vi * 4u + 1u] = g;
                out.terrain_mesh.colors[vi * 4u + 2u] = b;
                out.terrain_mesh.colors[vi * 4u + 3u] = 255u;
            }
        }
    }

    out.terrain_mesh.indices.reserve(static_cast<size_t>(CELLS * CELLS * 6));
    for (int y = 0; y < CELLS; ++y) {
        const int32_t row0 = y * H_DIM;
        const int32_t row1 = row0 + H_DIM;
        for (int x = 0; x < CELLS; ++x) {
            const int32_t v00 = row0 + x;
            const int32_t v10 = v00 + 1;
            const int32_t v01 = row1 + x;
            const int32_t v11 = v01 + 1;
            // Godot CW front-face viewed from +Y above: (v00, v10, v11) and (v00, v11, v01)
            out.terrain_mesh.indices.push_back(v00);
            out.terrain_mesh.indices.push_back(v10);
            out.terrain_mesh.indices.push_back(v11);

            out.terrain_mesh.indices.push_back(v00);
            out.terrain_mesh.indices.push_back(v11);
            out.terrain_mesh.indices.push_back(v01);
        }
    }

    // 3. Exact Metin2 RAW_GenerateSplat (AreaTerrain.cpp:635-810) + 1-pass top-4 splat packing
    constexpr size_t SPLAT_PIXELS = static_cast<size_t>(SPLAT_DIM * SPLAT_DIM);
    out.splat_indices_rgba.assign(SPLAT_PIXELS * 4u, 0u);
    out.splat_weights_rgba.assign(SPLAT_PIXELS * 4u, 0u);

    constexpr size_t NEEDED_TILE_BYTES = static_cast<size_t>(TILE_RAW_DIM * TILE_RAW_DIM);
    if (tile_raw != nullptr && tile_len >= NEEDED_TILE_BYTES) {
        std::array<uint32_t, 256> tile_counts{};
        for (size_t i = 0; i < NEEDED_TILE_BYTES; ++i) {
            ++tile_counts[tile_raw[i]];
        }

        for (int layer = 1; layer <= 255; ++layer) {
            if (tile_counts[static_cast<size_t>(layer)] > 0u) {
                out.active_layers.push_back(layer);
            }
        }

        if (!out.active_layers.empty()) {
            std::vector<uint8_t> raw_alpha(NEEDED_TILE_BYTES);
            std::vector<PixelSplatSlots> accum(SPLAT_PIXELS);

            for (int32_t layer_i32 : out.active_layers) {
                const uint8_t layer = static_cast<uint8_t>(layer_i32);

                // Binary 258x258 mask: exact AreaTerrain.cpp:674-731 logic
                for (int y = 0; y < TILE_RAW_DIM; ++y) {
                    const int row_off = y * TILE_RAW_DIM;
                    for (int x = 0; x < TILE_RAW_DIM; ++x) {
                        const int off = row_off + x;
                        const uint8_t t = tile_raw[off];
                        uint8_t mask = 0x00u;
                        if (t == layer) {
                            mask = 0xFFu;
                        } else if (t > layer) {
                            const bool has_l = (x > 0);
                            const bool has_r = (x < TILE_RAW_DIM - 1);
                            const bool has_u = (y > 0);
                            const bool has_d = (y < TILE_RAW_DIM - 1);

                            if ((has_l && has_u && tile_raw[off - TILE_RAW_DIM - 1] == layer) ||
                                (has_r && has_u && tile_raw[off - TILE_RAW_DIM + 1] == layer) ||
                                (has_l && has_d && tile_raw[off + TILE_RAW_DIM - 1] == layer) ||
                                (has_r && has_d && tile_raw[off + TILE_RAW_DIM + 1] == layer) ||
                                (has_u && tile_raw[off - TILE_RAW_DIM] == layer) ||
                                (has_d && tile_raw[off + TILE_RAW_DIM] == layer) ||
                                (has_l && tile_raw[off - 1] == layer) ||
                                (has_r && tile_raw[off + 1] == layer)) {
                                mask = 0xFFu;
                            }
                        }
                        raw_alpha[static_cast<size_t>(off)] = mask;
                    }
                }

                // 3x3 weighted smoothing kernel: exact AreaTerrain.cpp:799-810
                // ((sum_8_neighbors >> 3) + center) >> 1 into 256x256
                const uint8_t* cur_line = raw_alpha.data();
                for (int py = 0; py < SPLAT_DIM; ++py, cur_line += TILE_RAW_DIM) {
                    const size_t dst_row = static_cast<size_t>(py * SPLAT_DIM);
                    for (int px = 0; px < SPLAT_DIM; ++px) {
                        const uint8_t* p = cur_line + px;
                        const uint32_t sum8 =
                            static_cast<uint32_t>(p[0]) +
                            static_cast<uint32_t>(p[1]) +
                            static_cast<uint32_t>(p[2]) +
                            static_cast<uint32_t>(p[TILE_RAW_DIM]) +
                            static_cast<uint32_t>(p[TILE_RAW_DIM + 2]) +
                            static_cast<uint32_t>(p[TILE_RAW_DIM * 2]) +
                            static_cast<uint32_t>(p[TILE_RAW_DIM * 2 + 1]) +
                            static_cast<uint32_t>(p[TILE_RAW_DIM * 2 + 2]);
                        const uint32_t center = static_cast<uint32_t>(p[TILE_RAW_DIM + 1]);
                        const uint32_t smoothed = ((sum8 >> 3) + center) >> 1;
                        if (smoothed > 0u) {
                            accum[dst_row + static_cast<size_t>(px)].blend_layer(
                                layer, static_cast<float>(smoothed) / 255.0f);
                        }
                    }
                }
            }

            // Pack top 4 contributing layers per pixel, normalized so weights sum to 255
            const uint8_t fallback_layer = static_cast<uint8_t>(out.active_layers.front());
            for (size_t p = 0; p < SPLAT_PIXELS; ++p) {
                PixelSplatSlots& s = accum[p];
                if (s.count == 0) {
                    out.splat_indices_rgba[p * 4u + 0u] = fallback_layer;
                    out.splat_weights_rgba[p * 4u + 0u] = 255u;
                    continue;
                }

                // Sort slots descending by weight (tiny insertion sort, <= 8 items)
                for (int a = 1; a < s.count; ++a) {
                    uint8_t kl = s.layers[a];
                    float kw = s.weights[a];
                    int b = a - 1;
                    while (b >= 0 && s.weights[b] < kw) {
                        s.layers[b + 1] = s.layers[b];
                        s.weights[b + 1] = s.weights[b];
                        --b;
                    }
                    s.layers[b + 1] = kl;
                    s.weights[b + 1] = kw;
                }

                const int keep = std::min(s.count, 4);
                float total_w = 0.0f;
                for (int k = 0; k < keep; ++k) {
                    if (s.weights[k] > 0.0f) total_w += s.weights[k];
                }
                if (total_w <= 1e-7f) {
                    out.splat_indices_rgba[p * 4u + 0u] = s.layers[0];
                    out.splat_weights_rgba[p * 4u + 0u] = 255u;
                    continue;
                }

                int q[4] = { 0, 0, 0, 0 };
                int q_sum = 0;
                for (int k = 0; k < keep; ++k) {
                    out.splat_indices_rgba[p * 4u + static_cast<size_t>(k)] = s.layers[k];
                    int v = static_cast<int>(std::lround((s.weights[k] / total_w) * 255.0f));
                    v = std::max(0, std::min(255, v));
                    q[k] = v;
                    q_sum += v;
                }
                // Adjust largest weight (slot 0) so sum is strictly 255
                q[0] += (255 - q_sum);
                if (q[0] < 0) q[0] = 0;
                if (q[0] > 255) q[0] = 255;

                for (int k = 0; k < keep; ++k) {
                    out.splat_weights_rgba[p * 4u + static_cast<size_t>(k)] = static_cast<uint8_t>(q[k]);
                }
            }
        } else {
            for (size_t p = 0; p < SPLAT_PIXELS; ++p) {
                out.splat_indices_rgba[p * 4u + 0u] = 1u;
                out.splat_weights_rgba[p * 4u + 0u] = 255u;
            }
        }
    } else {
        for (size_t p = 0; p < SPLAT_PIXELS; ++p) {
            out.splat_indices_rgba[p * 4u + 0u] = 1u;
            out.splat_weights_rgba[p * 4u + 0u] = 255u;
        }
    }

    // 4. Attribute map (6B header: magic=2634, w=256, h=256 + 65536B)
    constexpr size_t ATTR_DATA_BYTES = static_cast<size_t>(ATTR_DIM * ATTR_DIM);
    out.attrs.assign(ATTR_DATA_BYTES, 0u);
    if (attr_raw != nullptr && attr_len >= 6u + ATTR_DATA_BYTES) {
        const uint16_t magic = read_u16_le(attr_raw + 0);
        const uint16_t w = read_u16_le(attr_raw + 2);
        const uint16_t h = read_u16_le(attr_raw + 4);
        if (magic == 2634u && w == ATTR_DIM && h == ATTR_DIM) {
            std::memcpy(out.attrs.data(), attr_raw + 6, ATTR_DATA_BYTES);
        }
    }

    // 5. Water map (7B header: magic=5426, w=128, h=128, layer_count + 16384B + layer heights)
    constexpr size_t WATER_CELLS = static_cast<size_t>(WATER_DIM * WATER_DIM);
    out.water_heights.assign(WATER_CELLS, -10000.0f);

    if (water_raw != nullptr && water_len >= 7u + WATER_CELLS) {
        const uint16_t magic = read_u16_le(water_raw + 0);
        const uint16_t w = read_u16_le(water_raw + 2);
        const uint16_t h = read_u16_le(water_raw + 4);
        const uint8_t layer_count = water_raw[6];

        if (magic == 5426u && w == WATER_DIM && h == WATER_DIM && layer_count > 0u) {
            const uint8_t* water_map = water_raw + 7;
            const uint8_t* height_tbl = water_map + WATER_CELLS;
            const size_t rest = water_len - (7u + WATER_CELLS);

            std::vector<int32_t> layer_heights(layer_count, -1);
            bool heights_ok = false;
            if (rest >= static_cast<size_t>(layer_count) * 4u) {
                for (uint8_t i = 0; i < layer_count; ++i) {
                    layer_heights[i] = read_i32_le(height_tbl + static_cast<size_t>(i) * 4u);
                }
                heights_ok = true;
            } else if (rest >= static_cast<size_t>(layer_count) * 2u) {
                for (uint8_t i = 0; i < layer_count; ++i) {
                    layer_heights[i] = static_cast<int32_t>(read_u16_le(height_tbl + static_cast<size_t>(i) * 2u));
                }
                heights_ok = true;
            }

            if (heights_ok) {
                constexpr float WATER_DEPTH_DIV = 4.0f * 0.8f; // 3.2m
                constexpr float WATER_MAX_ALPHA = 0.85f;

                auto corner_alpha_u8 = [&](float water_h, float terrain_h) -> uint8_t {
                    float a = clampf((water_h - terrain_h) / WATER_DEPTH_DIV, 0.0f, 1.0f) * WATER_MAX_ALPHA;
                    int v = static_cast<int>(std::lround(a * 255.0f));
                    return static_cast<uint8_t>(std::max(0, std::min(255, v)));
                };

                for (int y = 0; y < WATER_DIM; ++y) {
                    for (int x = 0; x < WATER_DIM; ++x) {
                        const uint8_t idx = water_map[y * WATER_DIM + x];
                        if (idx == 0xFFu || idx >= layer_count) {
                            continue;
                        }
                        const int32_t raw_wh = layer_heights[idx];
                        if (raw_wh < 0) {
                            continue;
                        }

                        const float water_h = static_cast<float>(raw_wh) * h_to_meters;
                        out.water_heights[static_cast<size_t>(y * WATER_DIM + x)] = water_h;

                        const float h00 = out.heights[static_cast<size_t>(y * H_DIM + x)];
                        const float h10 = out.heights[static_cast<size_t>(y * H_DIM + (x + 1))];
                        const float h01 = out.heights[static_cast<size_t>((y + 1) * H_DIM + x)];
                        const float h11 = out.heights[static_cast<size_t>((y + 1) * H_DIM + (x + 1))];

                        const uint8_t a00 = corner_alpha_u8(water_h, h00);
                        const uint8_t a10 = corner_alpha_u8(water_h, h10);
                        const uint8_t a01 = corner_alpha_u8(water_h, h01);
                        const uint8_t a11 = corner_alpha_u8(water_h, h11);

                        if ((a00 | a10 | a01 | a11) == 0u) {
                            continue;
                        }

                        const int32_t base = static_cast<int32_t>(out.water_mesh.positions.size());
                        const float x0 = static_cast<float>(x) * CELL_SIZE_M;
                        const float x1 = static_cast<float>(x + 1) * CELL_SIZE_M;
                        const float z0 = static_cast<float>(y) * CELL_SIZE_M;
                        const float z1 = static_cast<float>(y + 1) * CELL_SIZE_M;

                        const float u0 = static_cast<float>(x) * 0.25f;
                        const float u1 = static_cast<float>(x + 1) * 0.25f;
                        const float v0 = static_cast<float>(y) * 0.25f;
                        const float v1 = static_cast<float>(y + 1) * 0.25f;

                        // Vertices: 0=v00, 1=v10, 2=v01, 3=v11
                        out.water_mesh.positions.push_back({ x0, water_h, z0 });
                        out.water_mesh.positions.push_back({ x1, water_h, z0 });
                        out.water_mesh.positions.push_back({ x0, water_h, z1 });
                        out.water_mesh.positions.push_back({ x1, water_h, z1 });

                        out.water_mesh.normals.push_back({ 0.0f, 1.0f, 0.0f });
                        out.water_mesh.normals.push_back({ 0.0f, 1.0f, 0.0f });
                        out.water_mesh.normals.push_back({ 0.0f, 1.0f, 0.0f });
                        out.water_mesh.normals.push_back({ 0.0f, 1.0f, 0.0f });

                        out.water_mesh.uvs.push_back({ u0, v0 });
                        out.water_mesh.uvs.push_back({ u1, v0 });
                        out.water_mesh.uvs.push_back({ u0, v1 });
                        out.water_mesh.uvs.push_back({ u1, v1 });

                        const uint8_t alphas[4] = { a00, a10, a01, a11 };
                        for (int k = 0; k < 4; ++k) {
                            out.water_mesh.colors.push_back(255u);
                            out.water_mesh.colors.push_back(255u);
                            out.water_mesh.colors.push_back(255u);
                            out.water_mesh.colors.push_back(alphas[k]);
                        }

                        // CW top-facing winding: (v00, v10, v11) and (v00, v11, v01)
                        out.water_mesh.indices.push_back(base + 0);
                        out.water_mesh.indices.push_back(base + 1);
                        out.water_mesh.indices.push_back(base + 3);

                        out.water_mesh.indices.push_back(base + 0);
                        out.water_mesh.indices.push_back(base + 3);
                        out.water_mesh.indices.push_back(base + 2);
                    }
                }
            }
        }
    }

    return true;
}

} // namespace m2
