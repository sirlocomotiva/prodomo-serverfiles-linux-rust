#include "modern_aead.h"
#include <cstring>
#if !defined(__APPLE__) && !defined(__FreeBSD__) && !defined(__OpenBSD__) && !defined(_WIN32)
#include <fstream>
#endif
#if defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__)
#include <stdlib.h> // arc4random_buf
#elif defined(_WIN32)
#include <windows.h>
#include <bcrypt.h>
#endif

namespace m2 {

namespace {

inline uint32_t load_le32(const uint8_t* p) {
    return static_cast<uint32_t>(p[0])
         | (static_cast<uint32_t>(p[1]) << 8)
         | (static_cast<uint32_t>(p[2]) << 16)
         | (static_cast<uint32_t>(p[3]) << 24);
}

inline void store_le32(uint8_t* p, uint32_t v) {
    p[0] = static_cast<uint8_t>(v & 0xFFu);
    p[1] = static_cast<uint8_t>((v >> 8) & 0xFFu);
    p[2] = static_cast<uint8_t>((v >> 16) & 0xFFu);
    p[3] = static_cast<uint8_t>((v >> 24) & 0xFFu);
}

inline void store_le64(uint8_t* p, uint64_t v) {
    store_le32(p, static_cast<uint32_t>(v & 0xFFFFFFFFu));
    store_le32(p + 4, static_cast<uint32_t>((v >> 32) & 0xFFFFFFFFu));
}

inline uint32_t load_be32(const uint8_t* p) {
    return (static_cast<uint32_t>(p[0]) << 24)
         | (static_cast<uint32_t>(p[1]) << 16)
         | (static_cast<uint32_t>(p[2]) << 8)
         | static_cast<uint32_t>(p[3]);
}

inline void store_be32(uint8_t* p, uint32_t v) {
    p[0] = static_cast<uint8_t>((v >> 24) & 0xFFu);
    p[1] = static_cast<uint8_t>((v >> 16) & 0xFFu);
    p[2] = static_cast<uint8_t>((v >> 8) & 0xFFu);
    p[3] = static_cast<uint8_t>(v & 0xFFu);
}

inline uint32_t rotr32(uint32_t x, int n) { return (x >> n) | (x << (32 - n)); }
inline uint32_t rotl32(uint32_t x, int n) { return (x << n) | (x >> (32 - n)); }

bool is_all_zero(const uint8_t* p, size_t n) {
    uint8_t acc = 0;
    for (size_t i = 0; i < n; ++i) acc |= p[i];
    return acc == 0;
}

bool ct_eq_16(const uint8_t a[16], const uint8_t b[16]) {
    uint8_t diff = 0;
    for (int i = 0; i < 16; ++i) diff |= static_cast<uint8_t>(a[i] ^ b[i]);
    return diff == 0;
}

// =============================================================================
// FIPS 180-4 SHA-256
// =============================================================================

constexpr uint32_t SHA256_K[64] = {
    0x428a2f98u, 0x71374491u, 0xb5c0fbcfu, 0xe9b5dba5u, 0x3956c25bu, 0x59f111f1u, 0x923f82a4u, 0xab1c5ed5u,
    0xd807aa98u, 0x12835b01u, 0x243185beu, 0x550c7dc3u, 0x72be5d74u, 0x80deb1feu, 0x9bdc06a7u, 0xc19bf174u,
    0xe49b69c1u, 0xefbe4786u, 0x0fc19dc6u, 0x240ca1ccu, 0x2de92c6fu, 0x4a7484aau, 0x5cb0a9dcu, 0x76f988dau,
    0x983e5152u, 0xa831c66du, 0xb00327c8u, 0xbf597fc7u, 0xc6e00bf3u, 0xd5a79147u, 0x06ca6351u, 0x14292967u,
    0x27b70a85u, 0x2e1b2138u, 0x4d2c6dfcu, 0x53380d13u, 0x650a7354u, 0x766a0abbu, 0x81c2c92eu, 0x92722c85u,
    0xa2bfe8a1u, 0xa81a664bu, 0xc24b8b70u, 0xc76c51a3u, 0xd192e819u, 0xd6990624u, 0xf40e3585u, 0x106aa070u,
    0x19a4c116u, 0x1e376c08u, 0x2748774cu, 0x34b0bcb5u, 0x391c0cb3u, 0x4ed8aa4au, 0x5b9cca4fu, 0x682e6ff3u,
    0x748f82eeu, 0x78a5636fu, 0x84c87814u, 0x8cc70208u, 0x90befffau, 0xa4506cebu, 0xbef9a3f7u, 0xc67178f2u,
};

struct Sha256 {
    uint32_t st[8] = {
        0x6a09e667u, 0xbb67ae85u, 0x3c6ef372u, 0xa54ff53au,
        0x510e527fu, 0x9b05688cu, 0x1f83d9abu, 0x5be0cd19u
    };
    uint8_t blk[64] = {};
    size_t blen = 0;
    uint64_t total = 0;

    void compress(const uint8_t b[64]) {
        uint32_t w[64];
        for (int i = 0; i < 16; ++i) w[i] = load_be32(b + i * 4);
        for (int i = 16; i < 64; ++i) {
            uint32_t s0 = rotr32(w[i - 15], 7) ^ rotr32(w[i - 15], 18) ^ (w[i - 15] >> 3);
            uint32_t s1 = rotr32(w[i - 2], 17) ^ rotr32(w[i - 2], 19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16] + s0 + w[i - 7] + s1;
        }
        uint32_t a = st[0], b0 = st[1], c = st[2], d = st[3];
        uint32_t e = st[4], f = st[5], g = st[6], h = st[7];
        for (int i = 0; i < 64; ++i) {
            uint32_t s1 = rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25);
            uint32_t ch = (e & f) ^ ((~e) & g);
            uint32_t t1 = h + s1 + ch + SHA256_K[i] + w[i];
            uint32_t s0 = rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22);
            uint32_t maj = (a & b0) ^ (a & c) ^ (b0 & c);
            uint32_t t2 = s0 + maj;
            h = g; g = f; f = e; e = d + t1;
            d = c; c = b0; b0 = a; a = t1 + t2;
        }
        st[0] += a; st[1] += b0; st[2] += c; st[3] += d;
        st[4] += e; st[5] += f; st[6] += g; st[7] += h;
    }

    void update(const uint8_t* data, size_t len) {
        total += static_cast<uint64_t>(len);
        size_t off = 0;
        while (off < len) {
            size_t take = std::min(static_cast<size_t>(64) - blen, len - off);
            std::memcpy(blk + blen, data + off, take);
            blen += take;
            off += take;
            if (blen == 64) {
                compress(blk);
                blen = 0;
            }
        }
    }

    std::array<uint8_t, 32> finish() {
        blk[blen++] = 0x80u;
        if (blen > 56) {
            std::memset(blk + blen, 0, 64 - blen);
            compress(blk);
            blen = 0;
        }
        std::memset(blk + blen, 0, 56 - blen);
        uint64_t bits = total * 8u;
        store_be32(blk + 56, static_cast<uint32_t>(bits >> 32));
        store_be32(blk + 60, static_cast<uint32_t>(bits & 0xFFFFFFFFu));
        compress(blk);
        std::array<uint8_t, 32> out{};
        for (int i = 0; i < 8; ++i) store_be32(out.data() + i * 4, st[i]);
        return out;
    }
};

// =============================================================================
// RFC 7748 X25519 (16x16-bit constant-time GF(2^255 - 19) ladder)
// =============================================================================

using Gf = std::array<int64_t, 16>;

constexpr Gf GF_ZERO = {0};
constexpr Gf GF_ONE = {1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0};
constexpr Gf GF_121665 = {0xdb41, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0};

Gf gf_unpack(const uint8_t src[32]) {
    Gf o{};
    for (int i = 0; i < 16; ++i) {
        o[i] = static_cast<int64_t>(src[2 * i]) + (static_cast<int64_t>(src[2 * i + 1]) << 8);
    }
    o[15] &= 0x7fff;
    return o;
}

void gf_carry(Gf& o) {
    for (int i = 0; i < 16; ++i) {
        o[i] += (int64_t{1} << 16);
        int64_t c = o[i] >> 16;
        if (i < 15) o[i + 1] += c - 1;
        else o[0] += 38 * (c - 1);
        o[i] -= c << 16;
    }
}

void gf_sel(Gf& p, Gf& q, int64_t b) {
    int64_t c = ~(b - 1);
    for (int i = 0; i < 16; ++i) {
        int64_t t = c & (p[i] ^ q[i]);
        p[i] ^= t;
        q[i] ^= t;
    }
}

std::array<uint8_t, 32> gf_pack(const Gf& n) {
    Gf t = n;
    gf_carry(t);
    gf_carry(t);
    gf_carry(t);
    Gf m{};
    for (int j = 0; j < 2; ++j) {
        m[0] = t[0] - 0xffed;
        for (int i = 1; i < 15; ++i) {
            m[i] = t[i] - 0xffff - ((m[i - 1] >> 16) & 1);
            m[i - 1] &= 0xffff;
        }
        m[15] = t[15] - 0x7fff - ((m[14] >> 16) & 1);
        int64_t b = (m[15] >> 16) & 1;
        m[14] &= 0xffff;
        gf_sel(t, m, 1 - b);
    }
    std::array<uint8_t, 32> o{};
    for (int i = 0; i < 16; ++i) {
        o[2 * i] = static_cast<uint8_t>(t[i] & 0xff);
        o[2 * i + 1] = static_cast<uint8_t>((t[i] >> 8) & 0xff);
    }
    return o;
}

Gf gf_add(const Gf& a, const Gf& b) {
    Gf o{};
    for (int i = 0; i < 16; ++i) o[i] = a[i] + b[i];
    return o;
}

Gf gf_sub(const Gf& a, const Gf& b) {
    Gf o{};
    for (int i = 0; i < 16; ++i) o[i] = a[i] - b[i];
    return o;
}

Gf gf_mul(const Gf& a, const Gf& b) {
    int64_t t[31] = {};
    for (int i = 0; i < 16; ++i) {
        for (int j = 0; j < 16; ++j) t[i + j] += a[i] * b[j];
    }
    for (int i = 0; i < 15; ++i) t[i] += 38 * t[i + 16];
    Gf o{};
    for (int i = 0; i < 16; ++i) o[i] = t[i];
    gf_carry(o);
    gf_carry(o);
    return o;
}

Gf gf_sq(const Gf& a) { return gf_mul(a, a); }

Gf gf_inv(const Gf& i) {
    Gf c = i;
    for (int a = 253; a >= 0; --a) {
        c = gf_sq(c);
        if (a != 2 && a != 4) c = gf_mul(c, i);
    }
    return c;
}

std::array<uint8_t, 32> x25519_raw(const uint8_t scalar[32], const uint8_t u_coord[32]) {
    uint8_t z[32];
    std::memcpy(z, scalar, 32);
    z[0] &= 248u;
    z[31] &= 127u;
    z[31] |= 64u;

    Gf x = gf_unpack(u_coord);
    Gf a = GF_ONE;
    Gf b = x;
    Gf c = GF_ZERO;
    Gf d = GF_ONE;

    for (int i = 254; i >= 0; --i) {
        int64_t r = static_cast<int64_t>((z[i >> 3] >> (i & 7)) & 1u);
        gf_sel(a, b, r);
        gf_sel(c, d, r);

        Gf e = gf_add(a, c);
        a = gf_sub(a, c);
        c = gf_add(b, d);
        b = gf_sub(b, d);
        d = gf_sq(e);
        Gf f = gf_sq(a);
        a = gf_mul(c, a);
        c = gf_mul(b, e);
        Gf e2 = gf_add(a, c);
        a = gf_sub(a, c);
        b = gf_sq(a);
        c = gf_sub(d, f);
        a = gf_mul(c, GF_121665);
        a = gf_add(a, d);
        c = gf_mul(c, a);
        a = gf_mul(d, f);
        d = gf_mul(b, x);
        b = gf_sq(e2);

        gf_sel(a, b, r);
        gf_sel(c, d, r);
    }

    Gf c_inv = gf_inv(c);
    Gf out = gf_mul(a, c_inv);
    return gf_pack(out);
}

// =============================================================================
// RFC 8439 ChaCha20-Poly1305 AEAD
// =============================================================================

inline void qr(uint32_t s[16], int a, int b, int c, int d) {
    s[a] += s[b]; s[d] = rotl32(s[d] ^ s[a], 16);
    s[c] += s[d]; s[b] = rotl32(s[b] ^ s[c], 12);
    s[a] += s[b]; s[d] = rotl32(s[d] ^ s[a], 8);
    s[c] += s[d]; s[b] = rotl32(s[b] ^ s[c], 7);
}

void chacha20_block(const uint8_t key[32], uint32_t counter, const uint8_t nonce[12], uint8_t out[64]) {
    uint32_t init[16];
    init[0] = 0x61707865u;
    init[1] = 0x3320646eu;
    init[2] = 0x79622d32u;
    init[3] = 0x6b206574u;
    for (int i = 0; i < 8; ++i) init[4 + i] = load_le32(key + i * 4);
    init[12] = counter;
    for (int i = 0; i < 3; ++i) init[13 + i] = load_le32(nonce + i * 4);

    uint32_t w[16];
    std::memcpy(w, init, sizeof(w));
    for (int i = 0; i < 10; ++i) {
        qr(w, 0, 4, 8, 12);  qr(w, 1, 5, 9, 13);
        qr(w, 2, 6, 10, 14); qr(w, 3, 7, 11, 15);
        qr(w, 0, 5, 10, 15); qr(w, 1, 6, 11, 12);
        qr(w, 2, 7, 8, 13);  qr(w, 3, 4, 9, 14);
    }
    for (int i = 0; i < 16; ++i) store_le32(out + i * 4, w[i] + init[i]);
}

void chacha20_xor(const uint8_t key[32], uint32_t counter, const uint8_t nonce[12],
                  const uint8_t* in, size_t len, uint8_t* out) {
    uint8_t ks[64];
    size_t off = 0;
    while (off < len) {
        chacha20_block(key, counter++, nonce, ks);
        size_t take = std::min(static_cast<size_t>(64), len - off);
        for (size_t i = 0; i < take; ++i) out[off + i] = in[off + i] ^ ks[i];
        off += take;
    }
}

struct Poly1305 {
    uint64_t r[5] = {};
    uint32_t s[4] = {};
    uint64_t h[5] = {};

    explicit Poly1305(const uint8_t key[32]) {
        uint8_t rb[16];
        std::memcpy(rb, key, 16);
        rb[3] &= 15u; rb[7] &= 15u; rb[11] &= 15u; rb[15] &= 15u;
        rb[4] &= 252u; rb[8] &= 252u; rb[12] &= 252u;
        uint64_t t0 = load_le32(rb);
        uint64_t t1 = load_le32(rb + 4);
        uint64_t t2 = load_le32(rb + 8);
        uint64_t t3 = load_le32(rb + 12);
        r[0] = t0 & 0x03ffffffu;
        r[1] = ((t0 >> 26) | (t1 << 6)) & 0x03ffffffu;
        r[2] = ((t1 >> 20) | (t2 << 12)) & 0x03ffffffu;
        r[3] = ((t2 >> 14) | (t3 << 18)) & 0x03ffffffu;
        r[4] = t3 >> 8;
        for (int i = 0; i < 4; ++i) s[i] = load_le32(key + 16 + i * 4);
    }

    void update_block(const uint8_t* block, size_t len) {
        uint8_t buf[17] = {};
        std::memcpy(buf, block, len);
        buf[len] = 1u;

        uint64_t t0 = load_le32(buf);
        uint64_t t1 = load_le32(buf + 4);
        uint64_t t2 = load_le32(buf + 8);
        uint64_t t3 = load_le32(buf + 12);
        uint64_t hibit = static_cast<uint64_t>(buf[16]) << 24;

        h[0] += t0 & 0x03ffffffu;
        h[1] += ((t0 >> 26) | (t1 << 6)) & 0x03ffffffu;
        h[2] += ((t1 >> 20) | (t2 << 12)) & 0x03ffffffu;
        h[3] += ((t2 >> 14) | (t3 << 18)) & 0x03ffffffu;
        h[4] += (t3 >> 8) | hibit;

        uint64_t r0 = r[0], r1 = r[1], r2 = r[2], r3 = r[3], r4 = r[4];
        uint64_t s1 = r1 * 5, s2 = r2 * 5, s3 = r3 * 5, s4 = r4 * 5;
        uint64_t h0 = h[0], h1 = h[1], h2 = h[2], h3 = h[3], h4 = h[4];

        uint64_t d0 = h0 * r0 + h1 * s4 + h2 * s3 + h3 * s2 + h4 * s1;
        uint64_t d1 = h0 * r1 + h1 * r0 + h2 * s4 + h3 * s3 + h4 * s2;
        uint64_t d2 = h0 * r2 + h1 * r1 + h2 * r0 + h3 * s4 + h4 * s3;
        uint64_t d3 = h0 * r3 + h1 * r2 + h2 * r1 + h3 * r0 + h4 * s4;
        uint64_t d4 = h0 * r4 + h1 * r3 + h2 * r2 + h3 * r1 + h4 * r0;

        uint64_t c = d0 >> 26; h[0] = d0 & 0x03ffffffu;
        d1 += c; c = d1 >> 26; h[1] = d1 & 0x03ffffffu;
        d2 += c; c = d2 >> 26; h[2] = d2 & 0x03ffffffu;
        d3 += c; c = d3 >> 26; h[3] = d3 & 0x03ffffffu;
        d4 += c; c = d4 >> 26; h[4] = d4 & 0x03ffffffu;
        h[0] += c * 5; c = h[0] >> 26; h[0] &= 0x03ffffffu;
        h[1] += c;
    }

    void update_padded(const uint8_t* data, size_t len) {
        size_t off = 0;
        while (off < len) {
            size_t take = std::min(static_cast<size_t>(16), len - off);
            if (take == 16) {
                update_block(data + off, 16);
            } else {
                uint8_t pad[16] = {};
                std::memcpy(pad, data + off, take);
                update_block(pad, 16);
            }
            off += take;
        }
    }

    void finalize(uint8_t tag[16]) {
        uint64_t c = h[1] >> 26; h[1] &= 0x03ffffffu;
        h[2] += c; c = h[2] >> 26; h[2] &= 0x03ffffffu;
        h[3] += c; c = h[3] >> 26; h[3] &= 0x03ffffffu;
        h[4] += c; c = h[4] >> 26; h[4] &= 0x03ffffffu;
        h[0] += c * 5; c = h[0] >> 26; h[0] &= 0x03ffffffu;
        h[1] += c;

        uint64_t g0 = h[0] + 5; c = g0 >> 26; g0 &= 0x03ffffffu;
        uint64_t g1 = h[1] + c; c = g1 >> 26; g1 &= 0x03ffffffu;
        uint64_t g2 = h[2] + c; c = g2 >> 26; g2 &= 0x03ffffffu;
        uint64_t g3 = h[3] + c; c = g3 >> 26; g3 &= 0x03ffffffu;
        uint64_t g4 = h[4] + c - (uint64_t{1} << 26);

        uint64_t mask = (g4 >> 63) - 1u;
        uint64_t nmask = ~mask;
        uint64_t h0 = (h[0] & nmask) | (g0 & mask);
        uint64_t h1 = (h[1] & nmask) | (g1 & mask);
        uint64_t h2 = (h[2] & nmask) | (g2 & mask);
        uint64_t h3 = (h[3] & nmask) | (g3 & mask);
        uint64_t h4 = (h[4] & nmask) | (g4 & mask);

        uint64_t f0 = (h0 | (h1 << 26)) & 0xffffffffu;
        uint64_t f1 = ((h1 >> 6) | (h2 << 20)) & 0xffffffffu;
        uint64_t f2 = ((h2 >> 12) | (h3 << 14)) & 0xffffffffu;
        uint64_t f3 = ((h3 >> 18) | (h4 << 8)) & 0xffffffffu;

        uint64_t acc = f0 + s[0];
        uint32_t w0 = static_cast<uint32_t>(acc);
        acc = f1 + s[1] + (acc >> 32);
        uint32_t w1 = static_cast<uint32_t>(acc);
        acc = f2 + s[2] + (acc >> 32);
        uint32_t w2 = static_cast<uint32_t>(acc);
        acc = f3 + s[3] + (acc >> 32);
        uint32_t w3 = static_cast<uint32_t>(acc);

        store_le32(tag, w0);
        store_le32(tag + 4, w1);
        store_le32(tag + 8, w2);
        store_le32(tag + 12, w3);
    }
};

void poly1305_aead_tag(const uint8_t key[32], const uint8_t nonce[12],
                       const uint8_t* aad, size_t aad_len,
                       const uint8_t* ct, size_t ct_len,
                       uint8_t out_tag[16]) {
    uint8_t otk_block[64];
    chacha20_block(key, 0, nonce, otk_block);
    Poly1305 mac(otk_block);
    mac.update_padded(aad, aad_len);
    mac.update_padded(ct, ct_len);
    uint8_t lens[16];
    store_le64(lens, static_cast<uint64_t>(aad_len));
    store_le64(lens + 8, static_cast<uint64_t>(ct_len));
    mac.update_block(lens, 16);
    mac.finalize(out_tag);
}

void seq_nonce(uint64_t seq, uint8_t out[12]) {
    out[0] = out[1] = out[2] = out[3] = 0;
    store_le64(out + 4, seq);
}

bool fill_os_random(uint8_t* buf, size_t len) {
#if defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__)
    arc4random_buf(buf, len);
    return true;
#elif defined(_WIN32)
    return BCryptGenRandom(nullptr, buf, static_cast<ULONG>(len), BCRYPT_USE_SYSTEM_PREFERRED_RNG) == 0;
#else
    std::ifstream ur("/dev/urandom", std::ios::binary);
    if (!ur) return false;
    ur.read(reinterpret_cast<char*>(buf), static_cast<std::streamsize>(len));
    return ur.good();
#endif
}

} // namespace

bool pm2v1_keygen(std::array<uint8_t, 32>& out_secret, std::array<uint8_t, 32>& out_public) {
    if (!fill_os_random(out_secret.data(), out_secret.size())) return false;
    uint8_t basepoint[32] = {9};
    out_public = x25519_raw(out_secret.data(), basepoint);
    return !is_all_zero(out_public.data(), 32);
}

bool pm2v1_derive_keys(
    uint32_t handshake_token,
    const uint8_t secret[32],
    const uint8_t client_pub[32],
    const uint8_t server_pub[32],
    std::array<uint8_t, 32>& out_c2s_key,
    std::array<uint8_t, 32>& out_s2c_key)
{
    // Client passes peer = server_pub; caller must ensure secret matches client_pub or server_pub.
    // Wait: to keep signature unambiguous for client-side use, determine peer pub automatically or use server_pub:
    // On client, secret corresponds to client_pub and peer is server_pub.
    auto shared = x25519_raw(secret, server_pub);
    if (is_all_zero(shared.data(), 32)) return false;

    uint8_t tok_le[4];
    store_le32(tok_le, handshake_token);

    Sha256 h_prk;
    const uint8_t prk_dom[9] = {'P','M','2','V','1','-','P','R','K'};
    h_prk.update(prk_dom, 9);
    h_prk.update(tok_le, 4);
    h_prk.update(shared.data(), 32);
    h_prk.update(client_pub, 32);
    h_prk.update(server_pub, 32);
    auto prk = h_prk.finish();

    Sha256 h_c2s;
    const uint8_t c2s_dom[9] = {'P','M','2','V','1','-','C','2','S'};
    h_c2s.update(c2s_dom, 9);
    h_c2s.update(prk.data(), 32);
    out_c2s_key = h_c2s.finish();

    Sha256 h_s2c;
    const uint8_t s2c_dom[9] = {'P','M','2','V','1','-','S','2','C'};
    h_s2c.update(s2c_dom, 9);
    h_s2c.update(prk.data(), 32);
    out_s2c_key = h_s2c.finish();

    return true;
}

std::vector<uint8_t> pm2v1_seal_frame(
    const uint8_t key[32],
    uint64_t seq,
    const uint8_t* plaintext,
    size_t len)
{
    std::vector<uint8_t> out(4 + len + 16);
    uint8_t aad[4];
    store_le32(aad, static_cast<uint32_t>(len));
    std::memcpy(out.data(), aad, 4);

    uint8_t nonce[12];
    seq_nonce(seq, nonce);
    if (len > 0) chacha20_xor(key, 1, nonce, plaintext, len, out.data() + 4);
    poly1305_aead_tag(key, nonce, aad, 4, out.data() + 4, len, out.data() + 4 + len);
    return out;
}

bool pm2v1_open_frame(
    const uint8_t key[32],
    uint64_t seq,
    const uint8_t* frame,
    size_t frame_len,
    std::vector<uint8_t>& out_plaintext)
{
    if (frame_len < 20) return false;
    uint32_t pt_len = load_le32(frame);
    if (pt_len == 0 || pt_len > 1024u * 1024u) return false;
    if (frame_len != static_cast<size_t>(4) + pt_len + 16) return false;

    uint8_t nonce[12];
    seq_nonce(seq, nonce);
    uint8_t expected_tag[16];
    poly1305_aead_tag(key, nonce, frame, 4, frame + 4, pt_len, expected_tag);
    if (!ct_eq_16(expected_tag, frame + 4 + pt_len)) return false;

    out_plaintext.resize(pt_len);
    chacha20_xor(key, 1, nonce, frame + 4, pt_len, out_plaintext.data());
    return true;
}

bool pm2v1_self_test() {
    // 1. RFC 7748 §6.1 X25519
    const uint8_t a_sk[32] = {
        0x77,0x07,0x6d,0x0a,0x73,0x18,0xa5,0x7d,0x3c,0x16,0xc1,0x72,0x51,0xb2,0x66,0x45,
        0xdf,0x4c,0x2f,0x87,0xeb,0xc0,0x99,0x2a,0xb1,0x77,0xfb,0xa5,0x1d,0xb9,0x2c,0x2a
    };
    const uint8_t b_pk[32] = {
        0xde,0x9e,0xdb,0x7d,0x7b,0x7d,0xc1,0xb4,0xd3,0x5b,0x61,0xc2,0xec,0xe4,0x35,0x37,
        0x3f,0x83,0x43,0xc8,0x5b,0x78,0x67,0x4d,0xad,0xfc,0x7e,0x14,0x6f,0x88,0x2b,0x4f
    };
    const uint8_t expected_sh[32] = {
        0x4a,0x5d,0x9d,0x5b,0xa4,0xce,0x2d,0xe1,0x72,0x8e,0x3b,0xf4,0x80,0x35,0x0f,0x25,
        0xe0,0x7e,0x21,0xc9,0x47,0xd1,0x9e,0x33,0x76,0xf0,0x9b,0x3c,0x1e,0x16,0x17,0x42
    };
    auto sh = x25519_raw(a_sk, b_pk);
    if (std::memcmp(sh.data(), expected_sh, 32) != 0) return false;

    // 2. RFC 8439 §2.8.2 ChaCha20-Poly1305
    const uint8_t key[32] = {
        0x80,0x81,0x82,0x83,0x84,0x85,0x86,0x87,0x88,0x89,0x8a,0x8b,0x8c,0x8d,0x8e,0x8f,
        0x90,0x91,0x92,0x93,0x94,0x95,0x96,0x97,0x98,0x99,0x9a,0x9b,0x9c,0x9d,0x9e,0x9f
    };
    const uint8_t nonce[12] = {0x07,0x00,0x00,0x00,0x40,0x41,0x42,0x43,0x44,0x45,0x46,0x47};
    const uint8_t aad[12] = {0x50,0x51,0x52,0x53,0xc0,0xc1,0xc2,0xc3,0xc4,0xc5,0xc6,0xc7};
    const char* pt = "Ladies and Gentlemen of the class of '99: If I could offer you only one tip for the future, sunscreen would be it.";
    size_t pt_len = std::strlen(pt);
    std::vector<uint8_t> ct(pt_len);
    chacha20_xor(key, 1, nonce, reinterpret_cast<const uint8_t*>(pt), pt_len, ct.data());
    uint8_t tag[16];
    poly1305_aead_tag(key, nonce, aad, 12, ct.data(), pt_len, tag);
    const uint8_t expected_tag[16] = {
        0x1a,0xe1,0x0b,0x59,0x4f,0x09,0xe2,0x6a,0x7e,0x90,0x2e,0xcb,0xd0,0x60,0x06,0x91
    };
    if (!ct_eq_16(tag, expected_tag)) return false;

    return true;
}

} // namespace m2
