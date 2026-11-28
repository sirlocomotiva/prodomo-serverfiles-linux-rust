#include "metin2_types.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <string>
#include <unordered_map>
#include <vector>

namespace m2 {

namespace {

// --- Safe little-endian binary reader ---

struct BinReader {
    const uint8_t* ptr = nullptr;
    size_t len = 0;
    size_t pos = 0;

    bool has(size_t n) const {
        return pos <= len && n <= len - pos;
    }

    bool skip(size_t n) {
        if (!has(n)) return false;
        pos += n;
        return true;
    }

    bool read_bytes(void* dst, size_t n) {
        if (!has(n)) return false;
        if (n > 0) std::memcpy(dst, ptr + pos, n);
        pos += n;
        return true;
    }

    bool read_u8(uint8_t& v) {
        if (!has(1)) return false;
        v = ptr[pos++];
        return true;
    }

    bool read_u16(uint16_t& v) {
        if (!has(2)) return false;
        v = static_cast<uint16_t>(ptr[pos]) |
            (static_cast<uint16_t>(ptr[pos + 1]) << 8);
        pos += 2;
        return true;
    }

    bool read_i16(int16_t& v) {
        uint16_t u = 0;
        if (!read_u16(u)) return false;
        std::memcpy(&v, &u, sizeof(v));
        return true;
    }

    bool read_u32(uint32_t& v) {
        if (!has(4)) return false;
        v = static_cast<uint32_t>(ptr[pos]) |
            (static_cast<uint32_t>(ptr[pos + 1]) << 8) |
            (static_cast<uint32_t>(ptr[pos + 2]) << 16) |
            (static_cast<uint32_t>(ptr[pos + 3]) << 24);
        pos += 4;
        return true;
    }

    bool read_i32(int32_t& v) {
        uint32_t u = 0;
        if (!read_u32(u)) return false;
        std::memcpy(&v, &u, sizeof(v));
        return true;
    }

    bool read_f32(float& v) {
        uint32_t u = 0;
        if (!read_u32(u)) return false;
        std::memcpy(&v, &u, sizeof(v));
        return true;
    }
};

inline uint16_t load_u16_le(const uint8_t* p) {
    return static_cast<uint16_t>(p[0]) | (static_cast<uint16_t>(p[1]) << 8);
}

inline uint32_t load_u32_le(const uint8_t* p) {
    return static_cast<uint32_t>(p[0]) |
           (static_cast<uint32_t>(p[1]) << 8) |
           (static_cast<uint32_t>(p[2]) << 16) |
           (static_cast<uint32_t>(p[3]) << 24);
}

// --- Windows-1250 / Latin-1 -> UTF-8 conversion ---

static constexpr uint16_t kCp1250High[128] = {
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

std::string cp1250_fixed_to_utf8(const uint8_t* buf, size_t max_len) {
    size_t n = 0;
    while (n < max_len && buf[n] != 0) {
        ++n;
    }
    std::string out;
    out.reserve(n + 8);
    for (size_t i = 0; i < n; ++i) {
        uint8_t b = buf[i];
        if (b < 0x80u) {
            out.push_back(static_cast<char>(b));
        } else {
            uint16_t cp = kCp1250High[b - 0x80u];
            if (cp < 0x80u) {
                out.push_back(static_cast<char>(cp));
            } else if (cp < 0x800u) {
                out.push_back(static_cast<char>(0xC0u | (cp >> 6)));
                out.push_back(static_cast<char>(0x80u | (cp & 0x3Fu)));
            } else {
                out.push_back(static_cast<char>(0xE0u | (cp >> 12)));
                out.push_back(static_cast<char>(0x80u | ((cp >> 6) & 0x3Fu)));
                out.push_back(static_cast<char>(0x80u | (cp & 0x3Fu)));
            }
        }
    }
    return out;
}

// --- DDS / TGA image decoding helpers ---

static constexpr uint32_t kMaxImageDim = 16384u;

inline void decode_rgb565(uint16_t c, uint8_t& r, uint8_t& g, uint8_t& b) {
    uint8_t r5 = static_cast<uint8_t>((c >> 11) & 0x1Fu);
    uint8_t g6 = static_cast<uint8_t>((c >> 5) & 0x3Fu);
    uint8_t b5 = static_cast<uint8_t>(c & 0x1Fu);
    r = static_cast<uint8_t>((r5 << 3) | (r5 >> 2));
    g = static_cast<uint8_t>((g6 << 2) | (g6 >> 4));
    b = static_cast<uint8_t>((b5 << 3) | (b5 >> 2));
}

struct ChannelMask {
    uint32_t mask = 0;
    uint32_t shift = 0;
    uint32_t max_val = 0;

    static ChannelMask from_mask(uint32_t m) {
        ChannelMask cm;
        cm.mask = m;
        if (m == 0u) return cm;
        uint32_t s = 0;
        while (((m >> s) & 1u) == 0u) {
            ++s;
        }
        cm.shift = s;
        cm.max_val = m >> s;
        return cm;
    }

    uint8_t extract(uint32_t pixel, uint8_t default_val = 0) const {
        if (mask == 0u || max_val == 0u) return default_val;
        uint32_t v = (pixel & mask) >> shift;
        if (max_val == 255u) return static_cast<uint8_t>(v);
        return static_cast<uint8_t>((static_cast<uint64_t>(v) * 255u + (max_val / 2u)) / max_val);
    }
};

void decode_dxt_color_block(const uint8_t* blk, bool allow_1bit_alpha, uint8_t col[4][4]) {
    uint16_t c0 = load_u16_le(blk + 0);
    uint16_t c1 = load_u16_le(blk + 2);

    decode_rgb565(c0, col[0][0], col[0][1], col[0][2]);
    col[0][3] = 255;
    decode_rgb565(c1, col[1][0], col[1][1], col[1][2]);
    col[1][3] = 255;

    if (!allow_1bit_alpha || c0 > c1) {
        col[2][0] = static_cast<uint8_t>((2u * col[0][0] + col[1][0] + 1u) / 3u);
        col[2][1] = static_cast<uint8_t>((2u * col[0][1] + col[1][1] + 1u) / 3u);
        col[2][2] = static_cast<uint8_t>((2u * col[0][2] + col[1][2] + 1u) / 3u);
        col[2][3] = 255;

        col[3][0] = static_cast<uint8_t>((col[0][0] + 2u * col[1][0] + 1u) / 3u);
        col[3][1] = static_cast<uint8_t>((col[0][1] + 2u * col[1][1] + 1u) / 3u);
        col[3][2] = static_cast<uint8_t>((col[0][2] + 2u * col[1][2] + 1u) / 3u);
        col[3][3] = 255;
    } else {
        col[2][0] = static_cast<uint8_t>((static_cast<uint32_t>(col[0][0]) + col[1][0]) / 2u);
        col[2][1] = static_cast<uint8_t>((static_cast<uint32_t>(col[0][1]) + col[1][1]) / 2u);
        col[2][2] = static_cast<uint8_t>((static_cast<uint32_t>(col[0][2]) + col[1][2]) / 2u);
        col[2][3] = 255;

        col[3][0] = 0;
        col[3][1] = 0;
        col[3][2] = 0;
        col[3][3] = 0;
    }
}

bool decode_dds(const uint8_t* data, size_t len, DecodedImage& out) {
    if (len < 128u || std::memcmp(data, "DDS ", 4) != 0) {
        return false;
    }

    uint32_t dw_size = load_u32_le(data + 4);
    uint32_t dw_flags = load_u32_le(data + 8);
    uint32_t height = load_u32_le(data + 12);
    uint32_t width = load_u32_le(data + 16);
    uint32_t pitch_or_linear = load_u32_le(data + 20);

    if (dw_size != 124u || width == 0u || height == 0u ||
        width > kMaxImageDim || height > kMaxImageDim) {
        return false;
    }

    // DDS_PIXELFORMAT at offset 76 (4 + 72)
    uint32_t pf_flags = load_u32_le(data + 80);
    const uint8_t* pf_fourcc = data + 84;
    uint32_t rgb_bit_count = load_u32_le(data + 88);
    uint32_t r_mask_raw = load_u32_le(data + 92);
    uint32_t g_mask_raw = load_u32_le(data + 96);
    uint32_t b_mask_raw = load_u32_le(data + 100);
    uint32_t a_mask_raw = load_u32_le(data + 104);

    static constexpr uint32_t DDPF_ALPHAPIXELS = 0x1u;
    static constexpr uint32_t DDPF_ALPHA       = 0x2u;
    static constexpr uint32_t DDPF_FOURCC      = 0x4u;
    static constexpr uint32_t DDPF_RGB         = 0x40u;
    static constexpr uint32_t DDPF_LUMINANCE   = 0x20000u;
    static constexpr uint32_t DDSD_PITCH       = 0x8u;

    const uint8_t* src = data + 128;
    size_t src_len = len - 128u;

    out.width = static_cast<int>(width);
    out.height = static_cast<int>(height);
    out.rgba.assign(static_cast<size_t>(width) * height * 4u, 0u);

    // Check DDPF_FOURCC first (ignore bogus rgbBitCount like 256 in Metin2 DDS files).
    if ((pf_flags & DDPF_FOURCC) != 0u) {
        int dxt_ver = 0;
        if (std::memcmp(pf_fourcc, "DXT1", 4) == 0) {
            dxt_ver = 1;
        } else if (std::memcmp(pf_fourcc, "DXT3", 4) == 0 || std::memcmp(pf_fourcc, "DXT2", 4) == 0) {
            dxt_ver = 3; // DXT2 = DXT3 with premultiplied alpha; decoded straight (lightmaps/effects)
        } else if (std::memcmp(pf_fourcc, "DXT5", 4) == 0 || std::memcmp(pf_fourcc, "DXT4", 4) == 0) {
            dxt_ver = 5; // DXT4 = DXT5 with premultiplied alpha; decoded straight
        } else {
            out.rgba.clear();
            out.width = 0;
            out.height = 0;
            return false;
        }

        size_t bx_count = (static_cast<size_t>(width) + 3u) / 4u;
        size_t by_count = (static_cast<size_t>(height) + 3u) / 4u;
        size_t block_bytes = (dxt_ver == 1) ? 8u : 16u;
        uint64_t required = static_cast<uint64_t>(bx_count) * by_count * block_bytes;
        if (required > src_len) {
            out.rgba.clear();
            out.width = 0;
            out.height = 0;
            return false;
        }

        const uint8_t* blk = src;
        for (size_t by = 0; by < by_count; ++by) {
            for (size_t bx = 0; bx < bx_count; ++bx) {
                uint8_t col[4][4];
                if (dxt_ver == 1) {
                    decode_dxt_color_block(blk, true, col);
                    uint32_t lut = load_u32_le(blk + 4);
                    for (size_t py = 0; py < 4u; ++py) {
                        size_t y = by * 4u + py;
                        if (y >= height) continue;
                        for (size_t px = 0; px < 4u; ++px) {
                            size_t x = bx * 4u + px;
                            if (x >= width) continue;
                            uint32_t ci = (lut >> (2u * (py * 4u + px))) & 0x3u;
                            uint8_t* dst = &out.rgba[(y * width + x) * 4u];
                            dst[0] = col[ci][0];
                            dst[1] = col[ci][1];
                            dst[2] = col[ci][2];
                            dst[3] = col[ci][3];
                        }
                    }
                    blk += 8;
                } else if (dxt_ver == 3) {
                    decode_dxt_color_block(blk + 8, false, col);
                    uint32_t lut = load_u32_le(blk + 12);
                    for (size_t py = 0; py < 4u; ++py) {
                        size_t y = by * 4u + py;
                        if (y >= height) continue;
                        for (size_t px = 0; px < 4u; ++px) {
                            size_t x = bx * 4u + px;
                            if (x >= width) continue;
                            size_t k = py * 4u + px;
                            uint8_t a4 = (k & 1u) ? static_cast<uint8_t>(blk[k / 2u] >> 4)
                                                  : static_cast<uint8_t>(blk[k / 2u] & 0x0Fu);
                            uint8_t a8 = static_cast<uint8_t>((a4 << 4) | a4);
                            uint32_t ci = (lut >> (2u * k)) & 0x3u;
                            uint8_t* dst = &out.rgba[(y * width + x) * 4u];
                            dst[0] = col[ci][0];
                            dst[1] = col[ci][1];
                            dst[2] = col[ci][2];
                            dst[3] = a8;
                        }
                    }
                    blk += 16;
                } else {
                    // DXT5 (BC3)
                    uint8_t a0 = blk[0];
                    uint8_t a1 = blk[1];
                    uint8_t alpha[8];
                    alpha[0] = a0;
                    alpha[1] = a1;
                    if (a0 > a1) {
                        alpha[2] = static_cast<uint8_t>((6u * a0 + 1u * a1 + 3u) / 7u);
                        alpha[3] = static_cast<uint8_t>((5u * a0 + 2u * a1 + 3u) / 7u);
                        alpha[4] = static_cast<uint8_t>((4u * a0 + 3u * a1 + 3u) / 7u);
                        alpha[5] = static_cast<uint8_t>((3u * a0 + 4u * a1 + 3u) / 7u);
                        alpha[6] = static_cast<uint8_t>((2u * a0 + 5u * a1 + 3u) / 7u);
                        alpha[7] = static_cast<uint8_t>((1u * a0 + 6u * a1 + 3u) / 7u);
                    } else {
                        alpha[2] = static_cast<uint8_t>((4u * a0 + 1u * a1 + 2u) / 5u);
                        alpha[3] = static_cast<uint8_t>((3u * a0 + 2u * a1 + 2u) / 5u);
                        alpha[4] = static_cast<uint8_t>((2u * a0 + 3u * a1 + 2u) / 5u);
                        alpha[5] = static_cast<uint8_t>((1u * a0 + 4u * a1 + 2u) / 5u);
                        alpha[6] = 0;
                        alpha[7] = 255;
                    }
                    uint64_t abits =
                        static_cast<uint64_t>(blk[2]) |
                        (static_cast<uint64_t>(blk[3]) << 8) |
                        (static_cast<uint64_t>(blk[4]) << 16) |
                        (static_cast<uint64_t>(blk[5]) << 24) |
                        (static_cast<uint64_t>(blk[6]) << 32) |
                        (static_cast<uint64_t>(blk[7]) << 40);

                    decode_dxt_color_block(blk + 8, false, col);
                    uint32_t lut = load_u32_le(blk + 12);

                    for (size_t py = 0; py < 4u; ++py) {
                        size_t y = by * 4u + py;
                        if (y >= height) continue;
                        for (size_t px = 0; px < 4u; ++px) {
                            size_t x = bx * 4u + px;
                            if (x >= width) continue;
                            size_t k = py * 4u + px;
                            uint32_t ai = static_cast<uint32_t>((abits >> (3u * k)) & 0x7u);
                            uint32_t ci = (lut >> (2u * k)) & 0x3u;
                            uint8_t* dst = &out.rgba[(y * width + x) * 4u];
                            dst[0] = col[ci][0];
                            dst[1] = col[ci][1];
                            dst[2] = col[ci][2];
                            dst[3] = alpha[ai];
                        }
                    }
                    blk += 16;
                }
            }
        }
        return true;
    }

    // Uncompressed DDS formats
    if (rgb_bit_count != 8u && rgb_bit_count != 16u &&
        rgb_bit_count != 24u && rgb_bit_count != 32u) {
        out.rgba.clear();
        out.width = 0;
        out.height = 0;
        return false;
    }

    size_t bpp = rgb_bit_count / 8u;
    size_t row_pitch = static_cast<size_t>(width) * bpp;
    if ((dw_flags & DDSD_PITCH) != 0u &&
        pitch_or_linear >= row_pitch &&
        pitch_or_linear < row_pitch + 64u &&
        static_cast<uint64_t>(pitch_or_linear) * height <= src_len) {
        row_pitch = pitch_or_linear;
    }

    if (static_cast<uint64_t>(row_pitch) * height > src_len) {
        out.rgba.clear();
        out.width = 0;
        out.height = 0;
        return false;
    }

    bool has_alpha_flag = (pf_flags & DDPF_ALPHAPIXELS) != 0u;
    bool is_luminance = (pf_flags & DDPF_LUMINANCE) != 0u;
    bool is_alpha_only = ((pf_flags & DDPF_ALPHA) != 0u) && ((pf_flags & DDPF_RGB) == 0u) && !is_luminance;

    if (!is_luminance && !is_alpha_only &&
        r_mask_raw == 0u && g_mask_raw == 0u && b_mask_raw == 0u) {
        // Fallback defaults if masks were omitted
        if (rgb_bit_count == 32u) {
            r_mask_raw = 0x00FF0000u;
            g_mask_raw = 0x0000FF00u;
            b_mask_raw = 0x000000FFu;
            if (has_alpha_flag) a_mask_raw = 0xFF000000u;
        } else if (rgb_bit_count == 24u) {
            r_mask_raw = 0x00FF0000u;
            g_mask_raw = 0x0000FF00u;
            b_mask_raw = 0x000000FFu;
        } else if (rgb_bit_count == 16u) {
            if (has_alpha_flag) {
                r_mask_raw = 0x7C00u;
                g_mask_raw = 0x03E0u;
                b_mask_raw = 0x001Fu;
                a_mask_raw = 0x8000u;
            } else {
                r_mask_raw = 0xF800u;
                g_mask_raw = 0x07E0u;
                b_mask_raw = 0x001Fu;
            }
        } else {
            is_luminance = true;
            r_mask_raw = 0xFFu;
        }
    }

    if (rgb_bit_count == 8u && !is_alpha_only && !is_luminance &&
        r_mask_raw != 0u && g_mask_raw == 0u && b_mask_raw == 0u) {
        is_luminance = true;
    }

    ChannelMask rm = ChannelMask::from_mask(is_luminance ? (r_mask_raw ? r_mask_raw : 0xFFu) : r_mask_raw);
    ChannelMask gm = ChannelMask::from_mask(g_mask_raw);
    ChannelMask bm = ChannelMask::from_mask(b_mask_raw);
    ChannelMask am = ChannelMask::from_mask(
        is_alpha_only ? (a_mask_raw ? a_mask_raw : 0xFFu)
                      : (has_alpha_flag ? a_mask_raw : 0u));

    for (size_t y = 0; y < height; ++y) {
        const uint8_t* row = src + y * row_pitch;
        for (size_t x = 0; x < width; ++x) {
            const uint8_t* p = row + x * bpp;
            uint32_t px = 0;
            if (bpp == 1u) {
                px = p[0];
            } else if (bpp == 2u) {
                px = load_u16_le(p);
            } else if (bpp == 3u) {
                px = static_cast<uint32_t>(p[0]) |
                     (static_cast<uint32_t>(p[1]) << 8) |
                     (static_cast<uint32_t>(p[2]) << 16);
            } else {
                px = load_u32_le(p);
            }

            uint8_t* dst = &out.rgba[(y * width + x) * 4u];
            if (is_alpha_only) {
                dst[0] = 255;
                dst[1] = 255;
                dst[2] = 255;
                dst[3] = am.extract(px, 255);
            } else if (is_luminance) {
                uint8_t lum = rm.extract(px, 0);
                dst[0] = lum;
                dst[1] = lum;
                dst[2] = lum;
                dst[3] = am.extract(px, 255);
            } else {
                dst[0] = rm.extract(px, 0);
                dst[1] = gm.extract(px, 0);
                dst[2] = bm.extract(px, 0);
                dst[3] = am.extract(px, 255);
            }
        }
    }

    return true;
}

inline void decode_tga_pixel(const uint8_t* p, bool grayscale, uint8_t bpp, uint8_t alpha_bits, uint8_t rgba[4]) {
    if (grayscale) {
        rgba[0] = p[0];
        rgba[1] = p[0];
        rgba[2] = p[0];
        rgba[3] = (bpp == 16u) ? p[1] : 255u;
        return;
    }

    if (bpp == 32u) {
        rgba[0] = p[2];
        rgba[1] = p[1];
        rgba[2] = p[0];
        rgba[3] = p[3];
    } else if (bpp == 24u) {
        rgba[0] = p[2];
        rgba[1] = p[1];
        rgba[2] = p[0];
        rgba[3] = 255u;
    } else {
        // 16-bit (or 15-bit) A1R5G5B5 / X1R5G5B5
        uint16_t v = load_u16_le(p);
        uint8_t b5 = static_cast<uint8_t>(v & 0x1Fu);
        uint8_t g5 = static_cast<uint8_t>((v >> 5) & 0x1Fu);
        uint8_t r5 = static_cast<uint8_t>((v >> 10) & 0x1Fu);
        rgba[0] = static_cast<uint8_t>((r5 << 3) | (r5 >> 2));
        rgba[1] = static_cast<uint8_t>((g5 << 3) | (g5 >> 2));
        rgba[2] = static_cast<uint8_t>((b5 << 3) | (b5 >> 2));
        rgba[3] = (alpha_bits > 0u) ? ((v & 0x8000u) ? 255u : 0u) : 255u;
    }
}

bool decode_tga(const uint8_t* data, size_t len, DecodedImage& out) {
    if (len < 18u) {
        return false;
    }

    uint8_t id_len = data[0];
    uint8_t cm_type = data[1];
    uint8_t img_type = data[2];
    uint16_t cm_len = load_u16_le(data + 5);
    uint8_t cm_entry_bits = data[7];
    uint16_t width = load_u16_le(data + 12);
    uint16_t height = load_u16_le(data + 14);
    uint8_t pixel_depth = data[16];
    uint8_t descriptor = data[17];

    bool is_rle = (img_type == 10u || img_type == 11u);
    bool is_gray = (img_type == 3u || img_type == 11u);
    bool is_truecolor = (img_type == 2u || img_type == 10u);

    if (!is_gray && !is_truecolor) {
        return false;
    }
    if (width == 0u || height == 0u || width > kMaxImageDim || height > kMaxImageDim) {
        return false;
    }

    if (is_gray) {
        if (pixel_depth != 8u && pixel_depth != 16u) return false;
    } else {
        if (pixel_depth != 15u && pixel_depth != 16u &&
            pixel_depth != 24u && pixel_depth != 32u) {
            return false;
        }
    }

    size_t bpp = (pixel_depth == 15u) ? 2u : static_cast<size_t>(pixel_depth / 8u);
    size_t offset = 18u + static_cast<size_t>(id_len);
    if (offset > len) return false;

    if (cm_type != 0u) {
        size_t cm_entry_bytes = (static_cast<size_t>(cm_entry_bits) + 7u) / 8u;
        uint64_t cm_total = static_cast<uint64_t>(cm_len) * cm_entry_bytes;
        if (cm_total > len - offset) return false;
        offset += static_cast<size_t>(cm_total);
    }

    bool top_down = (descriptor & 0x20u) != 0u;
    bool right_to_left = (descriptor & 0x10u) != 0u;
    uint8_t alpha_bits = static_cast<uint8_t>(descriptor & 0x0Fu);

    size_t total_pixels = static_cast<size_t>(width) * height;
    out.width = static_cast<int>(width);
    out.height = static_cast<int>(height);
    out.rgba.assign(total_pixels * 4u, 0u);

    auto write_pixel = [&](size_t idx, const uint8_t px[4]) {
        size_t x = idx % width;
        size_t y = idx / width;
        size_t dst_x = right_to_left ? (width - 1u - x) : x;
        size_t dst_y = top_down ? y : (height - 1u - y);
        uint8_t* dst = &out.rgba[(dst_y * width + dst_x) * 4u];
        dst[0] = px[0];
        dst[1] = px[1];
        dst[2] = px[2];
        dst[3] = px[3];
    };

    if (!is_rle) {
        uint64_t needed = static_cast<uint64_t>(total_pixels) * bpp;
        if (needed > len - offset) {
            out.rgba.clear();
            out.width = 0;
            out.height = 0;
            return false;
        }
        const uint8_t* src = data + offset;
        uint8_t px[4];
        for (size_t i = 0; i < total_pixels; ++i) {
            decode_tga_pixel(src + i * bpp, is_gray, pixel_depth, alpha_bits, px);
            write_pixel(i, px);
        }
    } else {
        size_t px_idx = 0;
        uint8_t px[4];
        while (px_idx < total_pixels) {
            if (offset >= len) {
                out.rgba.clear();
                out.width = 0;
                out.height = 0;
                return false;
            }
            uint8_t pkt = data[offset++];
            size_t run_len = static_cast<size_t>(pkt & 0x7Fu) + 1u;
            size_t emit_len = std::min(run_len, total_pixels - px_idx);
            if ((pkt & 0x80u) != 0u) {
                if (bpp > len - offset) {
                    out.rgba.clear();
                    out.width = 0;
                    out.height = 0;
                    return false;
                }
                decode_tga_pixel(data + offset, is_gray, pixel_depth, alpha_bits, px);
                offset += bpp;
                for (size_t k = 0; k < emit_len; ++k) {
                    write_pixel(px_idx++, px);
                }
            } else {
                uint64_t raw_bytes = static_cast<uint64_t>(run_len) * bpp;
                if (raw_bytes > len - offset) {
                    out.rgba.clear();
                    out.width = 0;
                    out.height = 0;
                    return false;
                }
                for (size_t k = 0; k < run_len; ++k) {
                    if (k < emit_len) {
                        decode_tga_pixel(data + offset, is_gray, pixel_depth, alpha_bits, px);
                        write_pixel(px_idx++, px);
                    }
                    offset += bpp;
                }
            }
        }
    }

    return true;
}

std::string normalize_ext(const std::string& ext) {
    std::string s;
    s.reserve(ext.size());
    size_t start = 0;
    if (!ext.empty() && ext[0] == '.') start = 1;
    for (size_t i = start; i < ext.size(); ++i) {
        s.push_back(static_cast<char>(std::tolower(static_cast<unsigned char>(ext[i]))));
    }
    return s;
}

} // namespace

// --- Item Proto ---

bool parse_item_proto(const uint8_t* data, size_t len, std::vector<ItemProtoEntry>& out) {
    out.clear();
    if (!data || len < 12u) {
        return false;
    }

    static constexpr uint32_t kItemProtoKey[4] = {
        173217u,
        72619434u,
        408587239u,
        27973291u,
    };

    BinReader r{data, len, 0};
    uint8_t fourcc[4];
    if (!r.read_bytes(fourcc, 4)) return false;

    uint32_t stride = 0;
    if (std::memcmp(fourcc, "MIPX", 4) == 0) {
        uint32_t version = 0;
        if (!r.read_u32(version) || !r.read_u32(stride)) return false;
        if (version != 1u) return false;
    } else if (std::memcmp(fourcc, "MIPT", 4) != 0) {
        return false;
    }

    uint32_t count = 0;
    uint32_t data_size = 0;
    if (!r.read_u32(count) || !r.read_u32(data_size)) return false;
    if (!r.has(data_size)) return false;

    if (count == 0u) {
        return true;
    }
    if (data_size == 0u) {
        return false;
    }

    std::vector<uint8_t> decompressed;
    if (!decode_mcoz(data + r.pos, data_size, kItemProtoKey, decompressed)) {
        return false;
    }

    if (stride == 0u) {
        if (decompressed.size() < count) return false;
        size_t detected = decompressed.size() / count;
        if (decompressed.size() % count != 0u) return false;
        stride = static_cast<uint32_t>(detected);
    }

    // Supported strides:
    // Prodomo (ITEM_NAME_MAX_LEN = 36 -> 37 bytes each):
    //   176 = r152 (no vnum_range)
    //   180 = r156 (canonical Prodomo)
    //   182 = r158 (with trailing uint16_t wWearableFlag)
    // Classic (ITEM_NAME_MAX_LEN = 24 -> 25 bytes each):
    //   152 = r152, 156 = r156, 158 = r158
    size_t name_buf_len = 0;
    bool has_vnum_range = false;
    if (stride == 176u) {
        name_buf_len = 37u;
        has_vnum_range = false;
    } else if (stride == 180u || stride == 182u) {
        name_buf_len = 37u;
        has_vnum_range = true;
    } else if (stride == 152u) {
        name_buf_len = 25u;
        has_vnum_range = false;
    } else if (stride == 156u || stride == 158u) {
        name_buf_len = 25u;
        has_vnum_range = true;
    } else {
        return false;
    }

    if (static_cast<uint64_t>(count) * stride > decompressed.size()) {
        return false;
    }

    out.reserve(count);
    for (uint32_t i = 0; i < count; ++i) {
        BinReader rec{decompressed.data() + static_cast<size_t>(i) * stride, stride, 0};
        ItemProtoEntry e{};

        if (!rec.read_u32(e.vnum)) return false;
        if (has_vnum_range) {
            if (!rec.read_u32(e.vnum_range)) return false;
        } else {
            e.vnum_range = 0u;
        }

        if (!rec.has(name_buf_len * 2u)) return false;
        e.name = cp1250_fixed_to_utf8(rec.ptr + rec.pos, name_buf_len);
        rec.pos += name_buf_len;
        e.locale_name = cp1250_fixed_to_utf8(rec.ptr + rec.pos, name_buf_len);
        rec.pos += name_buf_len;

        if (!rec.read_u8(e.type) ||
            !rec.read_u8(e.subtype) ||
            !rec.read_u8(e.weight) ||
            !rec.read_u8(e.size) ||
            !rec.read_u32(e.antiflags) ||
            !rec.read_u32(e.flags) ||
            !rec.read_u32(e.wearflags) ||
            !rec.read_u32(e.immuneflag) ||
            !rec.read_u32(e.buy_price) ||
            !rec.read_u32(e.sell_price)) {
            return false;
        }

        for (int k = 0; k < 2; ++k) {
            if (!rec.read_u8(e.limit_types[k]) || !rec.read_i32(e.limit_values[k])) {
                return false;
            }
        }
        for (int k = 0; k < 3; ++k) {
            if (!rec.read_u8(e.apply_types[k]) || !rec.read_i32(e.apply_values[k])) {
                return false;
            }
        }
        for (int k = 0; k < 6; ++k) {
            if (!rec.read_i32(e.values[k])) return false;
        }
        for (int k = 0; k < 3; ++k) {
            if (!rec.read_i32(e.sockets[k])) return false;
        }

        if (!rec.read_u32(e.refined_vnum) ||
            !rec.read_u16(e.refine_set) ||
            !rec.read_u8(e.magic_pct) ||
            !rec.read_u8(e.specular) ||
            !rec.read_u8(e.gain_socket_pct)) {
            return false;
        }

        out.push_back(std::move(e));
    }

    return true;
}

// --- Mob Proto ---

bool parse_mob_proto(const uint8_t* data, size_t len, std::vector<MobProtoEntry>& out) {
    out.clear();
    if (!data || len < 12u) {
        return false;
    }

    static constexpr uint32_t kMobProtoKey[4] = {
        4813894u,
        18955u,
        552631u,
        6822045u,
    };

    BinReader r{data, len, 0};
    uint8_t fourcc[4];
    if (!r.read_bytes(fourcc, 4)) return false;
    if (std::memcmp(fourcc, "MMPT", 4) != 0) {
        return false;
    }

    uint32_t count = 0;
    uint32_t data_size = 0;
    if (!r.read_u32(count) || !r.read_u32(data_size)) return false;
    if (!r.has(data_size)) return false;

    if (count == 0u) {
        return true;
    }
    if (data_size == 0u) {
        return false;
    }

    std::vector<uint8_t> decompressed;
    if (!decode_mcoz(data + r.pos, data_size, kMobProtoKey, decompressed)) {
        return false;
    }

    if (decompressed.size() < count) return false;
    size_t stride = decompressed.size() / count;

    bool has_lvl_pct = false;
    size_t resist_count = 0;
    if (stride == 235u || stride == 255u) {
        has_lvl_pct = false;
        resist_count = 11u;
    } else if (stride == 256u) {
        has_lvl_pct = false;
        resist_count = 12u;
    } else if (stride == 262u || stride == 263u) {
        has_lvl_pct = true;
        resist_count = 13u;
    } else {
        return false;
    }

    if (static_cast<uint64_t>(count) * stride > decompressed.size()) {
        return false;
    }

    static constexpr size_t kCharNameBufLen = 25u; // CHARACTER_NAME_MAX_LEN (24) + 1
    static constexpr size_t kEnchantsCount = 6u;
    static constexpr size_t kFolderBufLen = 65u;   // 64 + 1

    out.reserve(count);
    for (uint32_t i = 0; i < count; ++i) {
        BinReader rec{decompressed.data() + static_cast<size_t>(i) * stride, stride, 0};
        MobProtoEntry e{};

        if (!rec.read_u32(e.vnum)) return false;

        if (!rec.has(kCharNameBufLen * 2u)) return false;
        e.name = cp1250_fixed_to_utf8(rec.ptr + rec.pos, kCharNameBufLen);
        rec.pos += kCharNameBufLen;
        e.locale_name = cp1250_fixed_to_utf8(rec.ptr + rec.pos, kCharNameBufLen);
        rec.pos += kCharNameBufLen;

        if (!rec.read_u8(e.type) ||
            !rec.read_u8(e.rank) ||
            !rec.read_u8(e.battle_type) ||
            !rec.read_u8(e.level)) {
            return false;
        }

        if (has_lvl_pct) {
            if (!rec.skip(1)) return false; // bLvlPct
        }

        if (!rec.read_u8(e.size) ||
            !rec.read_u32(e.gold_min) ||
            !rec.read_u32(e.gold_max) ||
            !rec.read_u32(e.exp) ||
            !rec.read_u32(e.max_hp) ||
            !rec.read_u8(e.regen_cycle) ||
            !rec.read_u8(e.regen_percent) ||
            !rec.read_u16(e.def) ||
            !rec.read_u32(e.ai_flag) ||
            !rec.read_u32(e.race_flag) ||
            !rec.read_u32(e.immune_flag) ||
            !rec.read_u8(e.st) ||
            !rec.read_u8(e.dx) ||
            !rec.read_u8(e.ht) ||
            !rec.read_u8(e.iq) ||
            !rec.read_u32(e.damage_min) ||
            !rec.read_u32(e.damage_max) ||
            !rec.read_i16(e.attack_speed) ||
            !rec.read_i16(e.move_speed) ||
            !rec.read_u8(e.aggressive_hp_pct) ||
            !rec.read_u16(e.aggressive_sight) ||
            !rec.read_u16(e.attack_range)) {
            return false;
        }

        // cEnchants[6] + cResists[11/12/13] + dwResurrectionVnum(4)
        if (!rec.skip(kEnchantsCount + resist_count + 4u)) return false;

        if (!rec.read_u32(e.drop_item_vnum) ||
            !rec.read_u8(e.mount_capacity) ||
            !rec.read_u8(e.on_click) ||
            !rec.read_u8(e.empire)) {
            return false;
        }

        if (!rec.has(kFolderBufLen)) return false;
        e.folder = cp1250_fixed_to_utf8(rec.ptr + rec.pos, kFolderBufLen);
        rec.pos += kFolderBufLen;

        if (!rec.read_f32(e.dam_multiply)) return false;

        out.push_back(std::move(e));
    }

    return true;
}

// --- Image Decoding (DDS + TGA) ---

bool decode_image_rgba(const uint8_t* data, size_t len, const std::string& ext,
                       bool color_key_magenta, DecodedImage& out) {
    out.width = 0;
    out.height = 0;
    out.rgba.clear();

    if (!data || len == 0u) {
        return false;
    }

    std::string norm_ext = normalize_ext(ext);
    bool ok = false;

    if (len >= 4u && std::memcmp(data, "DDS ", 4) == 0) {
        ok = decode_dds(data, len, out);
    } else if (norm_ext == "dds") {
        ok = decode_dds(data, len, out);
    } else if (norm_ext == "tga" || norm_ext.empty()) {
        ok = decode_tga(data, len, out);
    } else {
        return false;
    }

    if (!ok) {
        out.width = 0;
        out.height = 0;
        out.rgba.clear();
        return false;
    }

    if (color_key_magenta) {
        for (size_t i = 0; i + 3u < out.rgba.size(); i += 4u) {
            if (out.rgba[i] == 255u && out.rgba[i + 1u] == 0u && out.rgba[i + 2u] == 255u) {
                out.rgba[i + 3u] = 0u;
            }
        }
    }

    return true;
}

// --- EffectMesh (.mde) ---

bool parse_mde(const uint8_t* data, size_t len, MdeData& out) {
    out.frame_count = 0;
    out.geoms.clear();

    if (!data || len < 19u) {
        return false;
    }

    int version = 0;
    if (std::memcmp(data, "EffectData\0", 11) == 0) {
        version = 1;
    } else if (std::memcmp(data, "MDEData002\0", 11) == 0) {
        version = 2;
    } else {
        return false;
    }

    BinReader r{data, len, 11};
    int32_t geom_count = 0;
    int32_t frame_count = 0;
    if (!r.read_i32(geom_count) || !r.read_i32(frame_count)) {
        return false;
    }
    if (geom_count < 0 || frame_count < 0) {
        return false;
    }
    // Each geom header is at least 160 bytes (32 + 128).
    if (static_cast<uint64_t>(geom_count) * 160u > r.len - r.pos) {
        return false;
    }

    out.frame_count = frame_count;
    out.geoms.resize(static_cast<size_t>(geom_count));

    std::vector<Vec3> raw_verts;
    std::vector<int32_t> pos_indices;
    std::vector<Vec2> raw_uvs;
    std::vector<int32_t> uv_indices;
    std::unordered_map<uint64_t, int32_t> vert_dedup;

    for (int32_t n = 0; n < geom_count; ++n) {
        MdeGeom& geom = out.geoms[static_cast<size_t>(n)];
        if (!r.has(32u + 128u)) return false;

        geom.object_name = cp1250_fixed_to_utf8(r.ptr + r.pos, 32u);
        r.pos += 32u;
        geom.diffuse_map = cp1250_fixed_to_utf8(r.ptr + r.pos, 128u);
        r.pos += 128u;

        uint32_t v1_vert_count = 0;
        uint32_t v1_idx_count = 0;
        uint32_t v1_uv_count = 0;
        if (version == 1) {
            if (!r.read_u32(v1_vert_count) ||
                !r.read_u32(v1_idx_count) ||
                !r.read_u32(v1_uv_count)) {
                return false;
            }
        }

        // Minimum bytes per frame: 4 (v1) or 17 (v2)
        size_t min_frame_bytes = (version == 1) ? 4u : 17u;
        if (static_cast<uint64_t>(frame_count) * min_frame_bytes > r.len - r.pos) {
            return false;
        }

        geom.frames.resize(static_cast<size_t>(frame_count));

        for (int32_t i = 0; i < frame_count; ++i) {
            MdeFrame& frame = geom.frames[static_cast<size_t>(i)];

            uint32_t vert_count = 0;
            uint32_t idx_count = 0;
            uint32_t uv_count = 0;

            if (version == 2) {
                uint8_t changed_frame = 0;
                if (!r.read_u8(changed_frame) ||
                    !r.read_f32(frame.visibility) ||
                    !r.read_u32(vert_count) ||
                    !r.read_u32(idx_count) ||
                    !r.read_u32(uv_count)) {
                    return false;
                }
            } else {
                vert_count = v1_vert_count;
                idx_count = v1_idx_count;
                uv_count = v1_uv_count;
                if (!r.read_f32(frame.visibility)) {
                    return false;
                }
            }

            uint64_t payload_bytes =
                static_cast<uint64_t>(vert_count) * 12u +
                static_cast<uint64_t>(idx_count) * 4u +
                static_cast<uint64_t>(uv_count) * 8u +
                static_cast<uint64_t>(idx_count) * 4u;
            if (payload_bytes > r.len - r.pos) {
                return false;
            }

            raw_verts.resize(vert_count);
            for (uint32_t v = 0; v < vert_count; ++v) {
                float x = 0.0f, y = 0.0f, z = 0.0f;
                if (!r.read_f32(x) || !r.read_f32(y) || !r.read_f32(z)) return false;
                raw_verts[v] = m2_pos_to_godot(x, y, z);
            }

            pos_indices.resize(idx_count);
            for (uint32_t j = 0; j < idx_count; ++j) {
                if (!r.read_i32(pos_indices[j])) return false;
            }

            raw_uvs.resize(uv_count);
            for (uint32_t t = 0; t < uv_count; ++t) {
                float u = 0.0f, v = 0.0f;
                if (!r.read_f32(u) || !r.read_f32(v)) return false;
                raw_uvs[t] = {u, -v}; // Flip V as in EffectMesh.cpp
            }

            uv_indices.resize(idx_count);
            for (uint32_t j = 0; j < idx_count; ++j) {
                if (!r.read_i32(uv_indices[j])) return false;
            }

            if (idx_count == 0u) {
                continue;
            }

            vert_dedup.clear();
            vert_dedup.reserve(idx_count);
            frame.positions.reserve(vert_count);
            frame.uvs.reserve(vert_count);
            frame.indices.reserve(idx_count);

            for (uint32_t j = 0; j < idx_count; ++j) {
                int32_t pi = pos_indices[j];
                int32_t ti = uv_indices[j];
                if (pi < 0 || static_cast<uint32_t>(pi) >= vert_count) {
                    return false;
                }
                Vec2 uv{0.0f, 0.0f};
                uint32_t ti_key = 0u;
                if (uv_count > 0u) {
                    if (ti < 0 || static_cast<uint32_t>(ti) >= uv_count) {
                        return false;
                    }
                    uv = raw_uvs[static_cast<size_t>(ti)];
                    ti_key = static_cast<uint32_t>(ti);
                }

                uint64_t key = (static_cast<uint64_t>(static_cast<uint32_t>(pi)) << 32) | ti_key;
                auto it = vert_dedup.find(key);
                int32_t out_idx = 0;
                if (it != vert_dedup.end()) {
                    out_idx = it->second;
                } else {
                    out_idx = static_cast<int32_t>(frame.positions.size());
                    vert_dedup.emplace(key, out_idx);
                    frame.positions.push_back(raw_verts[static_cast<size_t>(pi)]);
                    frame.uvs.push_back(uv);
                }
                frame.indices.push_back(out_idx);
            }
        }
    }

    return true;
}

// --- Building Collision & Height Data (.mdatr) ---

bool parse_mdatr(const uint8_t* data, size_t len, MdatrData& out) {
    out.collisions.clear();
    out.height_verts.clear();

    if (!data || len < 22u) {
        return false;
    }

    if (std::memcmp(data, "AttributeData\0", 14) != 0) {
        return false;
    }

    BinReader r{data, len, 14};
    uint32_t collision_count = 0;
    uint32_t height_count = 0;
    if (!r.read_u32(collision_count) || !r.read_u32(height_count)) {
        return false;
    }

    // Min sizes: collision >= 4 + 32 + 12 + 4 + 16 = 68B, height >= 32 + 4 = 36B
    uint64_t min_bytes = static_cast<uint64_t>(collision_count) * 68u +
                         static_cast<uint64_t>(height_count) * 36u;
    if (min_bytes > r.len - r.pos) {
        return false;
    }

    out.collisions.reserve(collision_count);
    for (uint32_t i = 0; i < collision_count; ++i) {
        uint32_t dw_type = 0;
        if (!r.read_u32(dw_type)) return false;
        if (!r.skip(32u)) return false; // szName[32]

        float px = 0.0f, py = 0.0f, pz = 0.0f;
        if (!r.read_f32(px) || !r.read_f32(py) || !r.read_f32(pz)) return false;

        float d0 = 0.0f, d1 = 0.0f, d2 = 0.0f;
        switch (dw_type) {
            case 0u: // COLLISION_TYPE_PLANE: width (X), length (Y)
                if (!r.read_f32(d0) || !r.read_f32(d1)) return false;
                break;
            case 1u: // COLLISION_TYPE_BOX: dx, dy, dz
            case 4u: // COLLISION_TYPE_AABB: hx, hy, hz
            case 5u: // COLLISION_TYPE_OBB: hx, hy, hz
                if (!r.read_f32(d0) || !r.read_f32(d1) || !r.read_f32(d2)) return false;
                break;
            case 2u: // COLLISION_TYPE_SPHERE: radius
                if (!r.read_f32(d0)) return false;
                break;
            case 3u: // COLLISION_TYPE_CYLINDER: radius, height (along Z-up)
                if (!r.read_f32(d0) || !r.read_f32(d1)) return false;
                break;
            default:
                return false;
        }

        float qx = 0.0f, qy = 0.0f, qz = 0.0f, qw = 1.0f;
        if (!r.read_f32(qx) || !r.read_f32(qy) || !r.read_f32(qz) || !r.read_f32(qw)) {
            return false;
        }

        MdatrCollision col{};
        col.type = static_cast<int>(dw_type);
        col.position = m2_pos_to_godot(px, py, pz);

        float qlen2 = qx * qx + qy * qy + qz * qz + qw * qw;
        if (qlen2 > 1e-12f) {
            col.rotation = m2_quat_to_godot(qx, qy, qz, qw);
        } else {
            col.rotation = {0.0f, 0.0f, 0.0f, 1.0f};
        }

        switch (dw_type) {
            case 0u: // PLANE (Metin2 XY -> Godot XZ)
                col.dimensions = {std::fabs(d0) * M2_SCALE, 0.0f, std::fabs(d1) * M2_SCALE};
                col.radius = 0.0f;
                break;
            case 1u: // BOX
            case 4u: // AABB
            case 5u: // OBB (Metin2 X,Y,Z -> Godot X,Z,Y)
                col.dimensions = {
                    std::fabs(d0) * M2_SCALE,
                    std::fabs(d2) * M2_SCALE,
                    std::fabs(d1) * M2_SCALE,
                };
                col.radius = 0.0f;
                break;
            case 2u: // SPHERE
                col.radius = std::fabs(d0) * M2_SCALE;
                col.dimensions = {col.radius, col.radius, col.radius};
                break;
            case 3u: // CYLINDER (radius, height along Metin2 Z -> Godot Y)
                col.radius = std::fabs(d0) * M2_SCALE;
                col.dimensions = {col.radius, std::fabs(d1) * M2_SCALE, col.radius};
                break;
        }

        out.collisions.push_back(col);
    }

    for (uint32_t j = 0; j < height_count; ++j) {
        if (!r.skip(32u)) return false; // szName[32]

        uint32_t vert_count = 0;
        if (!r.read_u32(vert_count)) return false;

        uint64_t vert_bytes = static_cast<uint64_t>(vert_count) * 12u;
        if (vert_bytes > r.len - r.pos) {
            return false;
        }

        uint32_t tri_verts = (vert_count / 3u) * 3u;
        out.height_verts.reserve(out.height_verts.size() + tri_verts);

        for (uint32_t k = 0; k < vert_count; ++k) {
            float vx = 0.0f, vy = 0.0f, vz = 0.0f;
            if (!r.read_f32(vx) || !r.read_f32(vy) || !r.read_f32(vz)) return false;
            if (k < tri_verts) {
                out.height_verts.push_back(m2_pos_to_godot(vx, vy, vz));
            }
        }
    }

    return true;
}

} // namespace m2
