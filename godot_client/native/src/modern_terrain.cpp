#include "metin2_types.h"

#include <zlib.h>

#include <algorithm>
#include <cstdint>
#include <cstring>
#include <vector>

namespace m2 {

namespace {

inline uint32_t read_u32_be(const uint8_t* p) {
    return (static_cast<uint32_t>(p[0]) << 24) |
           (static_cast<uint32_t>(p[1]) << 16) |
           (static_cast<uint32_t>(p[2]) << 8) |
           static_cast<uint32_t>(p[3]);
}

inline void write_u16_le(uint8_t* p, uint16_t v) {
    p[0] = static_cast<uint8_t>(v & 0xFFu);
    p[1] = static_cast<uint8_t>((v >> 8) & 0xFFu);
}

inline void write_i32_le(uint8_t* p, int32_t v) {
    uint32_t u = 0;
    std::memcpy(&u, &v, sizeof(u));
    p[0] = static_cast<uint8_t>(u & 0xFFu);
    p[1] = static_cast<uint8_t>((u >> 8) & 0xFFu);
    p[2] = static_cast<uint8_t>((u >> 16) & 0xFFu);
    p[3] = static_cast<uint8_t>((u >> 24) & 0xFFu);
}

inline uint8_t paeth_predictor(int a, int b, int c) {
    const int p = a + b - c;
    const int pa = std::abs(p - a);
    const int pb = std::abs(p - b);
    const int pc = std::abs(p - c);
    if (pa <= pb && pa <= pc) return static_cast<uint8_t>(a);
    if (pb <= pc) return static_cast<uint8_t>(b);
    return static_cast<uint8_t>(c);
}

struct DecodedPng {
    uint32_t width = 0;
    uint32_t height = 0;
    uint8_t bit_depth = 0;
    uint8_t color_type = 0; // 0=Gray, 2=RGB, 6=RGBA
    std::vector<uint8_t> pixels;
};

bool decode_png_basic(const uint8_t* data, size_t len, DecodedPng& out) {
    out = DecodedPng{};
    static constexpr uint8_t kSig[8] = {0x89u, 'P', 'N', 'G', 0x0Du, 0x0Au, 0x1Au, 0x0Au};
    if (!data || len < 33u || std::memcmp(data, kSig, 8u) != 0) {
        return false;
    }

    bool saw_ihdr = false;
    bool saw_iend = false;
    std::vector<uint8_t> idat;

    size_t pos = 8u;
    while (pos + 12u <= len) {
        const uint32_t chunk_len = read_u32_be(data + pos);
        const uint8_t* chunk_type = data + pos + 4u;
        pos += 8u;
        if (chunk_len > len - pos || (len - pos) - chunk_len < 4u) {
            return false;
        }
        const uint8_t* chunk_data = data + pos;
        pos += static_cast<size_t>(chunk_len) + 4u; // skip payload + CRC

        if (std::memcmp(chunk_type, "IHDR", 4u) == 0) {
            if (saw_ihdr || chunk_len != 13u) {
                return false;
            }
            out.width = read_u32_be(chunk_data + 0u);
            out.height = read_u32_be(chunk_data + 4u);
            out.bit_depth = chunk_data[8u];
            out.color_type = chunk_data[9u];
            const uint8_t compression = chunk_data[10u];
            const uint8_t filter_method = chunk_data[11u];
            const uint8_t interlace = chunk_data[12u];

            if (out.width == 0u || out.height == 0u || out.width > 16384u || out.height > 16384u) {
                return false;
            }
            if (compression != 0u || filter_method != 0u || interlace != 0u) {
                return false;
            }
            if (out.color_type == 0u) {
                if (out.bit_depth != 8u && out.bit_depth != 16u) return false;
            } else if (out.color_type == 2u || out.color_type == 6u) {
                if (out.bit_depth != 8u) return false;
            } else {
                return false;
            }
            saw_ihdr = true;
        } else if (std::memcmp(chunk_type, "IDAT", 4u) == 0) {
            if (!saw_ihdr) return false;
            if (chunk_len > 0u) {
                const size_t old_sz = idat.size();
                if (old_sz + chunk_len > 128u * 1024u * 1024u) {
                    return false;
                }
                idat.resize(old_sz + chunk_len);
                std::memcpy(idat.data() + old_sz, chunk_data, chunk_len);
            }
        } else if (std::memcmp(chunk_type, "IEND", 4u) == 0) {
            saw_iend = true;
            break;
        }
    }

    if (!saw_ihdr || !saw_iend || idat.empty()) {
        return false;
    }

    const size_t channels = (out.color_type == 0u) ? 1u : (out.color_type == 2u ? 3u : 4u);
    const size_t bpp = channels * static_cast<size_t>(out.bit_depth / 8u);
    const size_t row_bytes = static_cast<size_t>(out.width) * bpp;
    const size_t raw_size = static_cast<size_t>(out.height) * (1u + row_bytes);

    std::vector<uint8_t> raw(raw_size);

    z_stream zs{};
    zs.next_in = idat.data();
    zs.avail_in = static_cast<uInt>(idat.size());
    if (inflateInit(&zs) != Z_OK) {
        return false;
    }

    size_t total_out = 0u;
    int zret = Z_OK;
    while (zret == Z_OK) {
        if (total_out >= raw.size()) {
            // Drain check for Z_STREAM_END without extra output
            uint8_t scratch[64];
            zs.next_out = scratch;
            zs.avail_out = sizeof(scratch);
            zret = inflate(&zs, Z_NO_FLUSH);
            if (zs.avail_out != sizeof(scratch)) {
                inflateEnd(&zs);
                return false;
            }
            break;
        }
        const size_t avail = std::min<size_t>(raw.size() - total_out, 0x40000000u);
        zs.next_out = raw.data() + total_out;
        zs.avail_out = static_cast<uInt>(avail);
        zret = inflate(&zs, Z_NO_FLUSH);
        total_out += avail - static_cast<size_t>(zs.avail_out);
    }
    inflateEnd(&zs);

    if (zret != Z_STREAM_END || total_out != raw_size) {
        return false;
    }

    out.pixels.resize(static_cast<size_t>(out.height) * row_bytes);
    for (uint32_t y = 0u; y < out.height; ++y) {
        const uint8_t* src_row = raw.data() + static_cast<size_t>(y) * (1u + row_bytes);
        const uint8_t filter = src_row[0];
        const uint8_t* src = src_row + 1u;
        uint8_t* dst = out.pixels.data() + static_cast<size_t>(y) * row_bytes;
        const uint8_t* prev = (y > 0u) ? (dst - row_bytes) : nullptr;

        switch (filter) {
            case 0u: // None
                std::memcpy(dst, src, row_bytes);
                break;
            case 1u: // Sub
                for (size_t i = 0u; i < row_bytes; ++i) {
                    const uint8_t a = (i >= bpp) ? dst[i - bpp] : 0u;
                    dst[i] = static_cast<uint8_t>(src[i] + a);
                }
                break;
            case 2u: // Up
                for (size_t i = 0u; i < row_bytes; ++i) {
                    const uint8_t b = prev ? prev[i] : 0u;
                    dst[i] = static_cast<uint8_t>(src[i] + b);
                }
                break;
            case 3u: // Average
                for (size_t i = 0u; i < row_bytes; ++i) {
                    const uint32_t a = (i >= bpp) ? dst[i - bpp] : 0u;
                    const uint32_t b = prev ? prev[i] : 0u;
                    dst[i] = static_cast<uint8_t>(src[i] + ((a + b) >> 1));
                }
                break;
            case 4u: // Paeth
                for (size_t i = 0u; i < row_bytes; ++i) {
                    const int a = (i >= bpp) ? static_cast<int>(dst[i - bpp]) : 0;
                    const int b = prev ? static_cast<int>(prev[i]) : 0;
                    const int c = (prev && i >= bpp) ? static_cast<int>(prev[i - bpp]) : 0;
                    dst[i] = static_cast<uint8_t>(src[i] + paeth_predictor(a, b, c));
                }
                break;
            default:
                out.pixels.clear();
                return false;
        }
    }

    return true;
}

} // namespace

bool build_terrain_chunk_modern(
    const uint8_t* height_png, size_t height_len,
    const uint8_t* tile_png, size_t tile_len,
    const uint8_t* attr_png, size_t attr_len,
    const uint8_t* water_png, size_t water_len,
    const std::vector<int32_t>& water_heights_raw,
    const uint8_t* shadow_png, size_t shadow_len,
    float height_scale, int32_t cx, int32_t cy,
    TerrainChunkData& out)
{
    constexpr uint32_t RAW_H_DIM = 131u;
    constexpr int H_DIM = 129;
    constexpr uint32_t TILE_RAW_DIM = 258u;
    constexpr uint32_t ATTR_DIM = 256u;
    constexpr uint32_t WATER_DIM = 128u;

    out = TerrainChunkData{};

    // 1. Decode height.png (131x131 16-bit big-endian grayscale -> 131x131 uint16 LE)
    DecodedPng h_img;
    if (!height_png || height_len == 0u || !decode_png_basic(height_png, height_len, h_img)) {
        return false;
    }
    if (h_img.width != RAW_H_DIM || h_img.height != RAW_H_DIM ||
        h_img.color_type != 0u || h_img.bit_depth != 16u ||
        h_img.pixels.size() != static_cast<size_t>(RAW_H_DIM * RAW_H_DIM) * 2u) {
        return false;
    }

    std::vector<uint8_t> height_raw(static_cast<size_t>(RAW_H_DIM * RAW_H_DIM) * 2u);
    for (size_t i = 0u; i < static_cast<size_t>(RAW_H_DIM * RAW_H_DIM); ++i) {
        // Big-endian uint16 in PNG -> little-endian uint16 for build_terrain_chunk
        const uint8_t hi = h_img.pixels[i * 2u + 0u];
        const uint8_t lo = h_img.pixels[i * 2u + 1u];
        height_raw[i * 2u + 0u] = lo;
        height_raw[i * 2u + 1u] = hi;
    }

    // 2. Decode optional tile.png (258x258 8-bit grayscale)
    std::vector<uint8_t> tile_raw;
    if (tile_png && tile_len > 0u) {
        DecodedPng t_img;
        if (decode_png_basic(tile_png, tile_len, t_img) &&
            t_img.width == TILE_RAW_DIM && t_img.height == TILE_RAW_DIM &&
            t_img.color_type == 0u && t_img.bit_depth == 8u &&
            t_img.pixels.size() == static_cast<size_t>(TILE_RAW_DIM * TILE_RAW_DIM)) {
            tile_raw = std::move(t_img.pixels);
        }
    }

    // 3. Decode optional attr.png (256x256 8-bit grayscale) -> reconstruct 6B header + 65536B
    std::vector<uint8_t> attr_raw;
    if (attr_png && attr_len > 0u) {
        DecodedPng a_img;
        if (decode_png_basic(attr_png, attr_len, a_img) &&
            a_img.width == ATTR_DIM && a_img.height == ATTR_DIM &&
            a_img.color_type == 0u && a_img.bit_depth == 8u &&
            a_img.pixels.size() == static_cast<size_t>(ATTR_DIM * ATTR_DIM)) {
            attr_raw.resize(6u + a_img.pixels.size());
            write_u16_le(attr_raw.data() + 0u, 2634u);
            write_u16_le(attr_raw.data() + 2u, static_cast<uint16_t>(ATTR_DIM));
            write_u16_le(attr_raw.data() + 4u, static_cast<uint16_t>(ATTR_DIM));
            std::memcpy(attr_raw.data() + 6u, a_img.pixels.data(), a_img.pixels.size());
        }
    }

    // 4. Decode optional water.png (128x128 8-bit grayscale) + water_heights_raw -> reconstruct water.wtr
    std::vector<uint8_t> water_raw;
    if (water_png && water_len > 0u && !water_heights_raw.empty()) {
        DecodedPng w_img;
        if (decode_png_basic(water_png, water_len, w_img) &&
            w_img.width == WATER_DIM && w_img.height == WATER_DIM &&
            w_img.color_type == 0u && w_img.bit_depth == 8u &&
            w_img.pixels.size() == static_cast<size_t>(WATER_DIM * WATER_DIM)) {
            const uint8_t layer_count = static_cast<uint8_t>(
                std::min<size_t>(water_heights_raw.size(), 255u));
            water_raw.resize(7u + w_img.pixels.size() + static_cast<size_t>(layer_count) * 4u);
            write_u16_le(water_raw.data() + 0u, 5426u);
            write_u16_le(water_raw.data() + 2u, static_cast<uint16_t>(WATER_DIM));
            write_u16_le(water_raw.data() + 4u, static_cast<uint16_t>(WATER_DIM));
            water_raw[6u] = layer_count;
            std::memcpy(water_raw.data() + 7u, w_img.pixels.data(), w_img.pixels.size());
            uint8_t* h_dst = water_raw.data() + 7u + w_img.pixels.size();
            for (uint8_t i = 0u; i < layer_count; ++i) {
                write_i32_le(h_dst + static_cast<size_t>(i) * 4u, water_heights_raw[i]);
            }
        }
    }

    // 5. Build core terrain chunk bit-identically via build_terrain_chunk
    if (!build_terrain_chunk(
            height_raw.data(), height_raw.size(),
            tile_raw.empty() ? nullptr : tile_raw.data(), tile_raw.size(),
            attr_raw.empty() ? nullptr : attr_raw.data(), attr_raw.size(),
            water_raw.empty() ? nullptr : water_raw.data(), water_raw.size(),
            nullptr, 0u,
            height_scale, static_cast<int>(cx), static_cast<int>(cy),
            out)) {
        return false;
    }

    // 6. Decode optional shadowmap.png (RGB8 or RGBA8, typically 256x256) into terrain_mesh.colors
    if (shadow_png && shadow_len > 0u) {
        DecodedPng s_img;
        if (decode_png_basic(shadow_png, shadow_len, s_img) &&
            s_img.bit_depth == 8u &&
            (s_img.color_type == 2u || s_img.color_type == 6u) &&
            s_img.width > 0u && s_img.height > 0u) {
            const size_t stride_px = (s_img.color_type == 2u) ? 3u : 4u;
            const size_t vert_count = static_cast<size_t>(H_DIM * H_DIM);
            out.terrain_mesh.colors.resize(vert_count * 4u);
            const int sw = static_cast<int>(s_img.width);
            const int sh = static_cast<int>(s_img.height);

            for (int y = 0; y < H_DIM; ++y) {
                const int sy = (sh == 256) ? std::min(y * 2, 255) : std::min((y * sh) / 128, sh - 1);
                for (int x = 0; x < H_DIM; ++x) {
                    const int sx = (sw == 256) ? std::min(x * 2, 255) : std::min((x * sw) / 128, sw - 1);
                    const size_t si = (static_cast<size_t>(sy) * static_cast<size_t>(sw) + static_cast<size_t>(sx)) * stride_px;
                    const size_t vi = static_cast<size_t>(y * H_DIM + x);
                    out.terrain_mesh.colors[vi * 4u + 0u] = s_img.pixels[si + 0u];
                    out.terrain_mesh.colors[vi * 4u + 1u] = s_img.pixels[si + 1u];
                    out.terrain_mesh.colors[vi * 4u + 2u] = s_img.pixels[si + 2u];
                    out.terrain_mesh.colors[vi * 4u + 3u] = 255u;
                }
            }
        }
    }

    return true;
}

} // namespace m2
