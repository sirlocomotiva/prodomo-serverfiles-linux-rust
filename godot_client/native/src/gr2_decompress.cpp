#include "metin2_types.h"

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <vector>

namespace m2 {
namespace {

inline uint16_t read_u16_le(const uint8_t* p) {
    uint16_t v = 0;
    std::memcpy(&v, p, sizeof(v));
    return v;
}

inline uint32_t read_u32_le(const uint8_t* p) {
    uint32_t v = 0;
    std::memcpy(&v, p, sizeof(v));
    return v;
}

// ============================================================================
// Granny2 Oodle1 (comp = 2) adaptive range-coded LZ77 decompressor
// ============================================================================

struct Oodle1Params {
    uint32_t decoded_value_max = 0;
    uint32_t backref_value_max = 0;
    uint32_t decoded_count = 0;
    uint32_t highbit_count = 0;
    uint8_t sizes_count[4] = {};
};

inline Oodle1Params unpack_oodle1_params(const uint8_t* p) {
    Oodle1Params out{};
    const uint32_t w0 = read_u32_le(p + 0);
    const uint32_t w1 = read_u32_le(p + 4);
    out.decoded_value_max = w0 & 0x1FFu;
    out.backref_value_max = w0 >> 9;
    out.decoded_count = w1 & 0x1FFu;
    out.highbit_count = w1 >> 19;
    out.sizes_count[0] = p[8];
    out.sizes_count[1] = p[9];
    out.sizes_count[2] = p[10];
    out.sizes_count[3] = p[11];
    return out;
}

struct Oodle1RangeDecoder {
    uint32_t numer = 0;
    uint32_t denom = 0x80u;
    uint32_t next_denom = 1;
    const uint8_t* stream = nullptr;
    const uint8_t* stream_end = nullptr;
    bool error = false;

    void init(const uint8_t* start, const uint8_t* end) {
        stream = start;
        stream_end = end;
        error = false;
        if (stream >= stream_end) {
            error = true;
            numer = 0;
            denom = 0x80u;
            return;
        }
        numer = static_cast<uint32_t>(stream[0] >> 1);
        denom = 0x80u;
        next_denom = 1;
    }

    uint16_t decode(uint32_t max_val) {
        if (error || max_val == 0) {
            error = true;
            return 0;
        }
        while (denom <= 0x800000u) {
            if (static_cast<size_t>(stream_end - stream) < 2u) {
                error = true;
                return 0;
            }
            numer <<= 8;
            numer |= static_cast<uint32_t>((stream[0] << 7) & 0x80u);
            numer |= static_cast<uint32_t>((stream[1] >> 1) & 0x7Fu);
            ++stream;
            denom <<= 8;
        }
        next_denom = denom / max_val;
        if (next_denom == 0) {
            error = true;
            return 0;
        }
        const uint32_t q = numer / next_denom;
        return static_cast<uint16_t>(std::min<uint32_t>(q, max_val - 1u));
    }

    uint16_t commit(uint32_t max_val, uint16_t val, uint16_t err) {
        numer -= next_denom * static_cast<uint32_t>(val);
        if (static_cast<uint32_t>(val) + static_cast<uint32_t>(err) < max_val) {
            denom = next_denom * static_cast<uint32_t>(err);
        } else {
            denom -= next_denom * static_cast<uint32_t>(val);
        }
        return val;
    }

    uint16_t decode_commit(uint32_t max_val) {
        const uint16_t v = decode(max_val);
        if (error) {
            return 0;
        }
        return commit(max_val, v, 1);
    }
};

struct Oodle1DecodeResult {
    uint32_t new_index = 0xFFFFu;
    uint16_t value = 0;
};

struct Oodle1WeighWindow {
    std::vector<uint16_t> ranges;
    std::vector<uint16_t> weights;
    std::vector<uint16_t> values;
    uint16_t weight_total = 4;
    uint16_t thresh_increase = 4;
    uint16_t thresh_increase_cap = 128;
    uint16_t thresh_range_rebuild = 8;
    uint16_t thresh_weight_rebuild = 256;
    uint32_t count_cap = 1;

    void init(uint32_t max_value, uint32_t count_cap_in) {
        weight_total = 4;
        count_cap = count_cap_in + 1u;

        ranges.assign({0u, 0x4000u});
        weights.assign({4u});
        values.assign({0u});

        thresh_increase = 4;
        thresh_range_rebuild = 8;

        const uint32_t scaled = max_value * 32u;
        const uint32_t twr = std::max<uint32_t>(256u, std::min<uint32_t>(scaled, 15160u));
        thresh_weight_rebuild = static_cast<uint16_t>(twr);

        if (max_value > 64u) {
            const uint32_t cap = std::min<uint32_t>(2u * max_value, twr / 2u - 32u);
            thresh_increase_cap = static_cast<uint16_t>(cap);
        } else {
            thresh_increase_cap = 128u;
        }
    }

    void rebuild_ranges() {
        const size_t n = weights.size();
        ranges.resize(n + 1u);

        const uint32_t range_weight = (weight_total > 0) ? (0x20000u / static_cast<uint32_t>(weight_total)) : 0u;
        uint16_t range_start = 0;
        for (size_t i = 0; i < n; ++i) {
            ranges[i] = range_start;
            range_start = static_cast<uint16_t>(
                range_start + ((static_cast<uint32_t>(weights[i]) * range_weight) >> 3));
        }
        ranges[n] = 0x4000u;

        if (static_cast<uint32_t>(thresh_increase) * 2u <= static_cast<uint32_t>(thresh_increase_cap)) {
            thresh_increase = static_cast<uint16_t>(thresh_increase * 2u);
            thresh_range_rebuild = static_cast<uint16_t>(weight_total + thresh_increase);
        } else {
            thresh_range_rebuild = static_cast<uint16_t>(weight_total + thresh_increase_cap);
        }
    }

    void rebuild_weights() {
        uint16_t total = 0;
        for (uint16_t& w : weights) {
            w = static_cast<uint16_t>(w >> 1);
            total = static_cast<uint16_t>(total + w);
        }
        weight_total = total;

        for (size_t i = 1; i < weights.size(); ++i) {
            while (i < weights.size() && weights[i] == 0) {
                weights[i] = weights.back();
                values[i] = values.back();
                weights.pop_back();
                values.pop_back();
            }
        }

        if (weights.size() > 1) {
            size_t max_idx = 1;
            uint16_t max_w = 0;
            for (size_t i = 1; i < weights.size(); ++i) {
                if (weights[i] > max_w) {
                    max_w = weights[i];
                    max_idx = i;
                }
            }
            if (max_w > 0 && max_idx < weights.size() - 1u) {
                std::swap(weights[max_idx], weights.back());
                std::swap(values[max_idx], values.back());
            }
        }

        if (weights.size() < count_cap && weights[0] == 0) {
            weights[0] = 1;
            ++weight_total;
        }
    }

    Oodle1DecodeResult try_decode(Oodle1RangeDecoder& decoder) {
        if (weight_total >= thresh_range_rebuild) {
            if (thresh_range_rebuild >= thresh_weight_rebuild) {
                rebuild_weights();
            }
            rebuild_ranges();
        }

        const uint16_t val = decoder.decode(0x4000u);
        if (decoder.error || ranges.size() < 2) {
            decoder.error = true;
            return {};
        }

        auto it = std::upper_bound(ranges.begin(), ranges.end(), val);
        size_t idx = (it == ranges.begin()) ? 0u : static_cast<size_t>((it - ranges.begin()) - 1);
        if (idx + 1u >= ranges.size()) {
            idx = ranges.size() - 2u;
        }

        decoder.commit(0x4000u, ranges[idx], static_cast<uint16_t>(ranges[idx + 1u] - ranges[idx]));

        ++weights[idx];
        ++weight_total;

        if (idx > 0) {
            return {0xFFFFu, values[idx]};
        }

        if (weights.size() >= ranges.size() && decoder.decode_commit(2u) == 1u) {
            if (decoder.error) {
                return {};
            }
            const uint32_t unranked = static_cast<uint32_t>(weights.size() - ranges.size() + 1u);
            const size_t sym_idx = (ranges.size() - 1u) + static_cast<size_t>(decoder.decode_commit(unranked));
            if (decoder.error || sym_idx >= weights.size()) {
                decoder.error = true;
                return {};
            }
            weights[sym_idx] = static_cast<uint16_t>(weights[sym_idx] + 2u);
            weight_total = static_cast<uint16_t>(weight_total + 2u);
            return {0xFFFFu, values[sym_idx]};
        }
        if (decoder.error) {
            return {};
        }

        if (weights.size() >= 65535u) {
            decoder.error = true;
            return {};
        }

        values.push_back(0u);
        weights.push_back(2u);
        weight_total = static_cast<uint16_t>(weight_total + 2u);

        if (weights.size() == count_cap) {
            weight_total = static_cast<uint16_t>(weight_total - weights[0]);
            weights[0] = 0;
        }

        return {static_cast<uint32_t>(values.size() - 1u), 0u};
    }
};

struct Oodle1Dictionary {
    uint32_t decoded_size = 0;
    uint32_t backref_size = 0;
    uint32_t decoded_value_max = 0;
    uint32_t backref_value_max = 0;
    uint32_t lowbit_value_max = 1;
    uint32_t midbit_value_max = 1;
    uint32_t highbit_value_max = 1;

    Oodle1WeighWindow lowbit_window;
    Oodle1WeighWindow highbit_window;
    std::vector<Oodle1WeighWindow> midbit_windows;
    std::array<Oodle1WeighWindow, 4> decoded_windows;
    std::array<Oodle1WeighWindow, 65> size_windows;

    bool init(const Oodle1Params& params) {
        if (params.decoded_value_max == 0) {
            return false;
        }
        decoded_size = 0;
        backref_size = 0;

        decoded_value_max = params.decoded_value_max;
        backref_value_max = params.backref_value_max;
        lowbit_value_max = std::min<uint32_t>(backref_value_max + 1u, 4u);
        midbit_value_max = std::min<uint32_t>(backref_value_max / 4u + 1u, 256u);
        highbit_value_max = backref_value_max / 1024u + 1u;

        lowbit_window.init(lowbit_value_max - 1u, lowbit_value_max);
        highbit_window.init(highbit_value_max - 1u, params.highbit_count + 1u);

        midbit_windows.resize(highbit_value_max);
        for (uint32_t i = 0; i < highbit_value_max; ++i) {
            midbit_windows[i].init(midbit_value_max - 1u, midbit_value_max);
        }

        for (size_t i = 0; i < 4; ++i) {
            decoded_windows[i].init(decoded_value_max - 1u, params.decoded_count);
        }

        size_t idx = 0;
        for (size_t i = 0; i < 4; ++i) {
            for (size_t j = 0; j < 16; ++j) {
                size_windows[idx++].init(64u, params.sizes_count[3u - i]);
            }
        }
        size_windows[idx].init(64u, params.sizes_count[0]);
        return true;
    }

    uint32_t decompress_block(
        Oodle1RangeDecoder& decoder,
        uint8_t* dbuf,
        uint8_t* dptr,
        uint8_t* dend)
    {
        if (backref_size >= size_windows.size()) {
            decoder.error = true;
            return 0;
        }

        Oodle1DecodeResult d1 = size_windows[backref_size].try_decode(decoder);
        if (decoder.error) {
            return 0;
        }
        if (d1.new_index != 0xFFFFu) {
            const uint16_t v = decoder.decode_commit(65u);
            if (decoder.error) {
                return 0;
            }
            size_windows[backref_size].values[d1.new_index] = v;
            d1.value = v;
        }
        backref_size = d1.value;
        if (backref_size >= 65u) {
            decoder.error = true;
            return 0;
        }

        if (backref_size > 0) {
            static constexpr uint32_t kLongSizes[4] = {128u, 192u, 256u, 512u};
            const uint32_t match_len = (backref_size < 61u)
                ? (backref_size + 1u)
                : kLongSizes[backref_size - 61u];
            const uint32_t backref_range = std::min<uint32_t>(backref_value_max, decoded_size);

            Oodle1DecodeResult d3 = lowbit_window.try_decode(decoder);
            if (decoder.error) {
                return 0;
            }
            if (d3.new_index != 0xFFFFu) {
                const uint16_t v = decoder.decode_commit(lowbit_value_max);
                if (decoder.error) {
                    return 0;
                }
                lowbit_window.values[d3.new_index] = v;
                d3.value = v;
            }

            Oodle1DecodeResult d4 = highbit_window.try_decode(decoder);
            if (decoder.error) {
                return 0;
            }
            if (d4.new_index != 0xFFFFu) {
                const uint16_t v = decoder.decode_commit(backref_range / 1024u + 1u);
                if (decoder.error) {
                    return 0;
                }
                highbit_window.values[d4.new_index] = v;
                d4.value = v;
            }
            if (d4.value >= midbit_windows.size()) {
                decoder.error = true;
                return 0;
            }

            Oodle1DecodeResult d5 = midbit_windows[d4.value].try_decode(decoder);
            if (decoder.error) {
                return 0;
            }
            if (d5.new_index != 0xFFFFu) {
                const uint16_t v = decoder.decode_commit(std::min<uint32_t>(backref_range / 4u + 1u, 256u));
                if (decoder.error) {
                    return 0;
                }
                midbit_windows[d4.value].values[d5.new_index] = v;
                d5.value = v;
            }

            const uint32_t backref_offset =
                (static_cast<uint32_t>(d4.value) << 10) +
                (static_cast<uint32_t>(d5.value) << 2) +
                static_cast<uint32_t>(d3.value) + 1u;

            const size_t produced_total = static_cast<size_t>(dptr - dbuf);
            const size_t remaining_out = static_cast<size_t>(dend - dptr);
            if (backref_offset == 0 ||
                backref_offset > decoded_size ||
                backref_offset > produced_total ||
                match_len > remaining_out)
            {
                decoder.error = true;
                return 0;
            }

            for (uint32_t k = 0; k < match_len; ++k) {
                dptr[k] = dptr[static_cast<ptrdiff_t>(k) - static_cast<ptrdiff_t>(backref_offset)];
            }
            decoded_size += match_len;
            return match_len;
        }

        if (dptr >= dend) {
            decoder.error = true;
            return 0;
        }

        const size_t align_ctx = static_cast<size_t>(dptr - dbuf) & 3u;
        Oodle1DecodeResult d2 = decoded_windows[align_ctx].try_decode(decoder);
        if (decoder.error) {
            return 0;
        }
        if (d2.new_index != 0xFFFFu) {
            const uint16_t v = decoder.decode_commit(decoded_value_max);
            if (decoder.error) {
                return 0;
            }
            decoded_windows[align_ctx].values[d2.new_index] = v;
            d2.value = v;
        }

        dptr[0] = static_cast<uint8_t>(d2.value & 0xFFu);
        ++decoded_size;
        return 1u;
    }
};

// ============================================================================
// Granny2 BitKnit / BitKnit2 (comp = 4) adaptive rANS + LZ77 decompressor
// Exact match to RAD Granny 2.11.8.0 (0x75B1 magic, 64KB quanta, raw quantum
// 0x0000 support, 2 interleaved rANS states, 8-entry LRU offset cache).
// ============================================================================

template <uint32_t NumSyms, uint32_t LutBits>
struct BitKnitModel {
    static constexpr uint32_t kLutSize = 1u << LutBits;
    static constexpr uint32_t kShift = 15u - LutBits;
    static constexpr uint16_t kAdaptBonus = static_cast<uint16_t>(32769u - 1024u * 31u - NumSyms);

    uint16_t lut[kLutSize];
    uint16_t a[NumSyms + 1u];
    uint16_t freq[NumSyms];
    uint32_t adapt_interval = 1024u;

    void build_lut() {
        uint32_t cur = 0;
        for (uint32_t s = 0; s < NumSyms; ++s) {
            const uint32_t end = static_cast<uint32_t>(a[s + 1u] - 1u) >> kShift;
            while (cur <= end && cur < kLutSize) {
                lut[cur++] = static_cast<uint16_t>(s);
            }
        }
    }

    void init_uniform() {
        for (uint32_t i = 0; i <= NumSyms; ++i) {
            a[i] = static_cast<uint16_t>((i * 0x8000u) / NumSyms);
        }
        for (uint32_t i = 0; i < NumSyms; ++i) {
            freq[i] = 1u;
        }
        adapt_interval = 1024u;
        build_lut();
    }

    void init_command() {
        // Matches granny2.11.8.0: first 264 symbols share 0x7FDC evenly,
        // remaining 36 symbols (264..299) have initial probability 1 each.
        for (uint32_t i = 0; i < 264u; ++i) {
            a[i] = static_cast<uint16_t>((i * 0x7FDCu) / 264u);
        }
        for (uint32_t i = 264u; i <= NumSyms; ++i) {
            a[i] = static_cast<uint16_t>(i + 0x7ED4u);
        }
        for (uint32_t i = 0; i < NumSyms; ++i) {
            freq[i] = 1u;
        }
        adapt_interval = 1024u;
        build_lut();
    }

    void adapt(uint32_t last_sym) {
        adapt_interval = 1024u;
        freq[last_sym] = static_cast<uint16_t>(freq[last_sym] + kAdaptBonus);
        int32_t sum = 0;
        for (uint32_t i = 0; i < NumSyms; ++i) {
            sum += static_cast<int32_t>(freq[i]);
            a[i + 1u] = static_cast<uint16_t>(
                static_cast<int32_t>(a[i + 1u]) + ((sum - static_cast<int32_t>(a[i + 1u])) >> 1));
            freq[i] = 1u;
        }
        build_lut();
    }

    bool decode(
        uint32_t& bits,
        uint32_t& bits2,
        const uint8_t*& src,
        const uint8_t* src_end,
        uint32_t& out_sym)
    {
        const uint32_t v = bits & 0x7FFFu;
        uint32_t sym = lut[v >> kShift];
        while (a[sym + 1u] <= v) {
            ++sym;
        }

        const uint32_t start = a[sym];
        const uint32_t width = static_cast<uint32_t>(a[sym + 1u] - start);
        bits = width * (bits >> 15) + (v - start);
        if (bits < 0x10000u) {
            if (static_cast<size_t>(src_end - src) < 2u) {
                return false;
            }
            bits = (bits << 16) | static_cast<uint32_t>(read_u16_le(src));
            src += 2;
        }

        freq[sym] = static_cast<uint16_t>(freq[sym] + 31u);
        if (--adapt_interval == 0u) {
            adapt(sym);
        }

        std::swap(bits, bits2);
        out_sym = sym;
        return true;
    }
};

struct BitKnitState {
    uint32_t recent_offs[8] = {1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u};
    uint32_t recent_order = 0xFAC688u;
    uint32_t last_match_offset = 1u;

    BitKnitModel<300u, 9u> cmd_models[4];
    BitKnitModel<40u, 6u> cache_models[4];
    BitKnitModel<21u, 6u> dist_model;

    void init() {
        for (uint32_t i = 0; i < 8u; ++i) {
            recent_offs[i] = 1u;
        }
        recent_order = 0xFAC688u;
        last_match_offset = 1u;
        for (uint32_t i = 0; i < 4u; ++i) {
            cmd_models[i].init_command();
            cache_models[i].init_uniform();
        }
        dist_model.init_uniform();
    }
};

inline bool bitknit_init_quantum_states(
    uint32_t& bits,
    uint32_t& bits2,
    const uint8_t*& src,
    const uint8_t* src_end)
{
    if (static_cast<size_t>(src_end - src) < 4u) {
        return false;
    }
    const uint32_t w0 = read_u16_le(src);
    const uint32_t w1 = read_u16_le(src + 2);
    src += 4;

    const uint32_t s0 = (w0 << 16) | w1;
    const uint32_t nbits = (s0 & 0xFu) + 16u;

    uint32_t s1 = s0 >> 4;
    if (s1 < 0x10000u) {
        if (static_cast<size_t>(src_end - src) < 2u) {
            return false;
        }
        s1 = (s1 << 16) | static_cast<uint32_t>(read_u16_le(src));
        src += 2;
    }

    uint32_t s2 = s1 >> (nbits & 15u);
    if (s2 < 0x10000u) {
        if (static_cast<size_t>(src_end - src) < 2u) {
            return false;
        }
        s2 = (s2 << 16) | static_cast<uint32_t>(read_u16_le(src));
        src += 2;
    }

    // nbits is always in [16, 31], so we always pull one 16-bit word into s1.
    if (static_cast<size_t>(src_end - src) < 2u) {
        return false;
    }
    const uint32_t raw_hi = (s1 << 16) | static_cast<uint32_t>(read_u16_le(src));
    src += 2;

    const uint32_t bit = 1u << nbits;
    bits = s2;
    bits2 = (raw_hi & (bit - 1u)) | bit;
    return true;
}

} // namespace

bool gr2_decompress_oodle1(
    const uint8_t* cbuf,
    uint32_t csize,
    uint32_t stop0,
    uint32_t stop1,
    uint32_t dsize,
    uint8_t* dbuf)
{
    if (dsize == 0) {
        return true;
    }
    if (!cbuf || !dbuf || csize < 36u) {
        return false;
    }
    if (stop0 > stop1 || stop1 > dsize) {
        return false;
    }

    // Local copy with 16 bytes of zero-padding at the tail so range-decoder
    // lookahead reads never overread the caller's buffer.
    std::vector<uint8_t> padded(static_cast<size_t>(csize) + 16u, 0u);
    std::memcpy(padded.data(), cbuf, csize);

    Oodle1Params params[3];
    for (int s = 0; s < 3; ++s) {
        params[s] = unpack_oodle1_params(padded.data() + static_cast<size_t>(s) * 12u);
    }

    Oodle1RangeDecoder decoder;
    decoder.init(padded.data() + 36u, padded.data() + padded.size());
    if (decoder.error) {
        return false;
    }

    const uint32_t stops[3] = {stop0, stop1, dsize};
    uint8_t* dptr = dbuf;
    uint8_t* const dend = dbuf + dsize;
    uint32_t decoded = 0;

    for (int s = 0; s < 3; ++s) {
        const uint32_t stop = stops[s];
        if (decoded >= stop) {
            continue;
        }
        Oodle1Dictionary dict;
        if (!dict.init(params[s])) {
            return false;
        }
        while (decoded < stop) {
            const uint32_t step = dict.decompress_block(decoder, dbuf, dptr, dend);
            if (decoder.error || step == 0) {
                return false;
            }
            dptr += step;
            decoded += step;
        }
    }

    return decoded == dsize && !decoder.error;
}

bool gr2_decompress_bitknit(
    const uint8_t* cbuf,
    uint32_t csize,
    uint32_t dsize,
    uint8_t* dbuf)
{
    if (dsize == 0) {
        if (!cbuf || csize < 2u) {
            return csize == 0u;
        }
        return read_u16_le(cbuf) == 0x75B1u;
    }
    if (!cbuf || !dbuf || csize < 2u) {
        return false;
    }

    const uint8_t* src = cbuf;
    const uint8_t* const src_end = cbuf + csize;

    if (read_u16_le(src) != 0x75B1u) {
        return false;
    }
    src += 2;

    BitKnitState state;
    state.init();

    uint8_t* dst = dbuf;
    uint8_t* const dst_end = dbuf + dsize;

    while (dst < dst_end) {
        const size_t pos = static_cast<size_t>(dst - dbuf);
        const size_t q_end_off = std::min<size_t>((pos | 0xFFFFu) + 1u, static_cast<size_t>(dsize));
        uint8_t* const quantum_end = dbuf + q_end_off;

        if (static_cast<size_t>(src_end - src) < 2u) {
            return false;
        }

        const uint16_t q_hdr = read_u16_le(src);
        if (q_hdr == 0u) {
            // Uncompressed (raw) quantum
            src += 2;
            const size_t raw_len = static_cast<size_t>(quantum_end - dst);
            if (static_cast<size_t>(src_end - src) < raw_len) {
                return false;
            }
            std::memcpy(dst, src, raw_len);
            dst += raw_len;
            src += raw_len;
            if ((raw_len & 1u) != 0u) {
                if (src < src_end) {
                    ++src;
                } else if (dst < dst_end) {
                    return false;
                }
            }
            continue;
        }

        // Compressed BitKnit quantum
        uint32_t bits = 0x10000u;
        uint32_t bits2 = 0x10000u;
        if (!bitknit_init_quantum_states(bits, bits2, src, src_end)) {
            return false;
        }

        if (dst == dbuf) {
            *dst++ = static_cast<uint8_t>(bits & 0xFFu);
            bits >>= 8;
            if (bits < 0x10000u) {
                if (static_cast<size_t>(src_end - src) < 2u) {
                    return false;
                }
                bits = (bits << 16) | static_cast<uint32_t>(read_u16_le(src));
                src += 2;
            }
            std::swap(bits, bits2);
        }

        while (dst < quantum_end) {
            const size_t ctx = static_cast<size_t>(dst - dbuf) & 3u;
            uint32_t cmd = 0;
            if (!state.cmd_models[ctx].decode(bits, bits2, src, src_end, cmd)) {
                return false;
            }

            if (cmd < 256u) {
                const size_t produced = static_cast<size_t>(dst - dbuf);
                if (state.last_match_offset == 0u || state.last_match_offset > produced) {
                    return false;
                }
                const uint8_t pred = dst[-static_cast<ptrdiff_t>(state.last_match_offset)];
                *dst++ = static_cast<uint8_t>(pred + static_cast<uint8_t>(cmd));
                continue;
            }

            if (cmd >= 0x120u) {
                const uint32_t extra_bits = cmd - 0x11Fu;
                if (extra_bits > 16u) {
                    return false;
                }
                const uint32_t raw = bits;
                bits >>= extra_bits;
                if (bits < 0x10000u) {
                    if (static_cast<size_t>(src_end - src) < 2u) {
                        return false;
                    }
                    bits = (bits << 16) | static_cast<uint32_t>(read_u16_le(src));
                    src += 2;
                }
                std::swap(bits, bits2);
                const uint32_t base = 1u << extra_bits;
                cmd = base + 0x11Eu + (raw & (base - 1u));
            }

            const uint32_t match_len = cmd - 0xFEu;

            uint32_t cache_sym = 0;
            if (!state.cache_models[ctx].decode(bits, bits2, src, src_end, cache_sym)) {
                return false;
            }

            uint32_t offset = 0;
            if (cache_sym < 8u) {
                const uint32_t shift = cache_sym * 3u;
                const uint32_t slot = (state.recent_order >> shift) & 7u;
                offset = state.recent_offs[slot];
                const uint32_t keep_mask = 0xFFFFFFF8u << shift;
                state.recent_order =
                    ((slot + (state.recent_order << 3)) & ~keep_mask) |
                    (state.recent_order & keep_mask);
            } else {
                uint32_t dist_bits = 0;
                if (!state.dist_model.decode(bits, bits2, src, src_end, dist_bits)) {
                    return false;
                }

                uint32_t raw = bits;
                bits >>= (dist_bits & 15u);
                if (bits < 0x10000u) {
                    if (static_cast<size_t>(src_end - src) < 2u) {
                        return false;
                    }
                    bits = (bits << 16) | static_cast<uint32_t>(read_u16_le(src));
                    src += 2;
                }
                if (dist_bits >= 16u) {
                    if (static_cast<size_t>(src_end - src) < 2u) {
                        return false;
                    }
                    raw = (raw << 16) | static_cast<uint32_t>(read_u16_le(src));
                    src += 2;
                }
                std::swap(bits, bits2);

                const uint32_t mask = (1u << dist_bits) - 1u;
                offset = (((raw & mask) + (1u << dist_bits) - 1u) << 5) + (cache_sym - 7u);

                const uint32_t slot6 = (state.recent_order >> 18) & 7u;
                const uint32_t slot7 = (state.recent_order >> 21) & 7u;
                state.recent_offs[slot7] = state.recent_offs[slot6];
                state.recent_offs[slot6] = offset;
            }

            const size_t produced = static_cast<size_t>(dst - dbuf);
            const size_t remaining = static_cast<size_t>(dst_end - dst);
            if (offset == 0u || offset > produced || match_len > remaining) {
                return false;
            }

            for (uint32_t k = 0; k < match_len; ++k) {
                dst[k] = dst[static_cast<ptrdiff_t>(k) - static_cast<ptrdiff_t>(offset)];
            }
            dst += match_len;
            state.last_match_offset = offset;
        }

        if (bits != 0x10000u || bits2 != 0x10000u) {
            return false;
        }
    }

    return dst == dst_end;
}

} // namespace m2
