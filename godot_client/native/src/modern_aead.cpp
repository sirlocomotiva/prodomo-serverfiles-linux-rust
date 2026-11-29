#include "modern_aead.h"
#include <sodium.h>
#include <cstring>

namespace m2 {

namespace {

static_assert(crypto_scalarmult_curve25519_BYTES == 32, "X25519 key size mismatch");
static_assert(crypto_scalarmult_curve25519_SCALARBYTES == 32, "X25519 scalar size mismatch");
static_assert(crypto_hash_sha256_BYTES == 32, "SHA-256 digest size mismatch");
static_assert(crypto_aead_chacha20poly1305_ietf_KEYBYTES == 32, "AEAD key size mismatch");
static_assert(crypto_aead_chacha20poly1305_ietf_NPUBBYTES == 12, "AEAD nonce size mismatch");
static_assert(crypto_aead_chacha20poly1305_ietf_ABYTES == 16, "AEAD tag size mismatch");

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

inline void seq_nonce(uint64_t seq, uint8_t out[12]) {
    out[0] = out[1] = out[2] = out[3] = 0;
    store_le64(out + 4, seq);
}

bool ensure_sodium_init() {
    static const bool ok = (sodium_init() >= 0);
    return ok;
}

} // namespace

bool pm2v1_keygen(std::array<uint8_t, 32>& out_secret, std::array<uint8_t, 32>& out_public) {
    if (!ensure_sodium_init()) return false;
    randombytes_buf(out_secret.data(), out_secret.size());
    if (crypto_scalarmult_curve25519_base(out_public.data(), out_secret.data()) != 0) {
        sodium_memzero(out_secret.data(), out_secret.size());
        sodium_memzero(out_public.data(), out_public.size());
        return false;
    }
    if (sodium_is_zero(out_public.data(), out_public.size()) != 0) {
        sodium_memzero(out_secret.data(), out_secret.size());
        return false;
    }
    return true;
}

bool pm2v1_derive_keys(
    uint32_t handshake_token,
    const uint8_t secret[32],
    const uint8_t client_pub[32],
    const uint8_t server_pub[32],
    std::array<uint8_t, 32>& out_c2s_key,
    std::array<uint8_t, 32>& out_s2c_key)
{
    if (!ensure_sodium_init()) return false;

    uint8_t shared[crypto_scalarmult_curve25519_BYTES];
    // libsodium's crypto_scalarmult_curve25519 returns -1 if the shared secret is all zeros
    // (low-order peer public key).
    if (crypto_scalarmult_curve25519(shared, secret, server_pub) != 0 ||
        sodium_is_zero(shared, sizeof(shared)) != 0) {
        sodium_memzero(shared, sizeof(shared));
        return false;
    }

    uint8_t tok_le[4];
    store_le32(tok_le, handshake_token);

    uint8_t prk[crypto_hash_sha256_BYTES];
    crypto_hash_sha256_state st;

    static constexpr uint8_t prk_dom[9] = {'P','M','2','V','1','-','P','R','K'};
    crypto_hash_sha256_init(&st);
    crypto_hash_sha256_update(&st, prk_dom, sizeof(prk_dom));
    crypto_hash_sha256_update(&st, tok_le, sizeof(tok_le));
    crypto_hash_sha256_update(&st, shared, sizeof(shared));
    crypto_hash_sha256_update(&st, client_pub, 32);
    crypto_hash_sha256_update(&st, server_pub, 32);
    crypto_hash_sha256_final(&st, prk);
    sodium_memzero(shared, sizeof(shared));

    static constexpr uint8_t c2s_dom[9] = {'P','M','2','V','1','-','C','2','S'};
    crypto_hash_sha256_init(&st);
    crypto_hash_sha256_update(&st, c2s_dom, sizeof(c2s_dom));
    crypto_hash_sha256_update(&st, prk, sizeof(prk));
    crypto_hash_sha256_final(&st, out_c2s_key.data());

    static constexpr uint8_t s2c_dom[9] = {'P','M','2','V','1','-','S','2','C'};
    crypto_hash_sha256_init(&st);
    crypto_hash_sha256_update(&st, s2c_dom, sizeof(s2c_dom));
    crypto_hash_sha256_update(&st, prk, sizeof(prk));
    crypto_hash_sha256_final(&st, out_s2c_key.data());

    sodium_memzero(prk, sizeof(prk));
    sodium_memzero(&st, sizeof(st));
    return true;
}

std::vector<uint8_t> pm2v1_seal_frame(
    const uint8_t key[32],
    uint64_t seq,
    const uint8_t* plaintext,
    size_t len)
{
    if (!ensure_sodium_init()) return {};
    if (len > 1024u * 1024u) return {};

    std::vector<uint8_t> out(4 + len + 16);
    uint8_t aad[4];
    store_le32(aad, static_cast<uint32_t>(len));
    std::memcpy(out.data(), aad, sizeof(aad));

    uint8_t nonce[12];
    seq_nonce(seq, nonce);

    unsigned long long maclen = 0;
    const uint8_t* msg_ptr = (len > 0) ? plaintext : nullptr;
    if (crypto_aead_chacha20poly1305_ietf_encrypt_detached(
            out.data() + 4,
            out.data() + 4 + len,
            &maclen,
            msg_ptr,
            static_cast<unsigned long long>(len),
            aad,
            sizeof(aad),
            nullptr,
            nonce,
            key) != 0 || maclen != 16) {
        sodium_memzero(out.data(), out.size());
        return {};
    }
    return out;
}

bool pm2v1_open_frame(
    const uint8_t key[32],
    uint64_t seq,
    const uint8_t* frame,
    size_t frame_len,
    std::vector<uint8_t>& out_plaintext)
{
    if (!ensure_sodium_init()) return false;
    if (frame_len < 20) return false;
    uint32_t pt_len = load_le32(frame);
    if (pt_len == 0 || pt_len > 1024u * 1024u) return false;
    if (frame_len != static_cast<size_t>(4) + pt_len + 16) return false;

    uint8_t nonce[12];
    seq_nonce(seq, nonce);

    out_plaintext.resize(pt_len);
    if (crypto_aead_chacha20poly1305_ietf_decrypt_detached(
            out_plaintext.data(),
            nullptr,
            frame + 4,
            static_cast<unsigned long long>(pt_len),
            frame + 4 + pt_len,
            frame,
            4,
            nonce,
            key) != 0) {
        sodium_memzero(out_plaintext.data(), out_plaintext.size());
        out_plaintext.clear();
        return false;
    }
    return true;
}

bool pm2v1_self_test() {
    if (!ensure_sodium_init()) return false;

    // 1. FIPS 180-4 SHA-256("abc")
    const uint8_t sha_in[3] = {'a', 'b', 'c'};
    const uint8_t expected_sha[32] = {
        0xba,0x78,0x16,0xbf,0x8f,0x01,0xcf,0xea,0x41,0x41,0x40,0xde,0x5d,0xae,0x22,0x23,
        0xb0,0x03,0x61,0xa3,0x96,0x17,0x7a,0x9c,0xb4,0x10,0xff,0x61,0xf2,0x00,0x15,0xad
    };
    uint8_t sha_out[32];
    crypto_hash_sha256(sha_out, sha_in, sizeof(sha_in));
    if (sodium_memcmp(sha_out, expected_sha, 32) != 0) return false;

    // 2. RFC 7748 §6.1 X25519
    const uint8_t a_sk[32] = {
        0x77,0x07,0x6d,0x0a,0x73,0x18,0xa5,0x7d,0x3c,0x16,0xc1,0x72,0x51,0xb2,0x66,0x45,
        0xdf,0x4c,0x2f,0x87,0xeb,0xc0,0x99,0x2a,0xb1,0x77,0xfb,0xa5,0x1d,0xb9,0x2c,0x2a
    };
    const uint8_t expected_a_pk[32] = {
        0x85,0x20,0xf0,0x09,0x89,0x30,0xa7,0x54,0x74,0x8b,0x7d,0xdc,0xb4,0x3e,0xf7,0x5a,
        0x0d,0xbf,0x3a,0x0d,0x26,0x38,0x1a,0xf4,0xeb,0xa4,0xa9,0x8e,0xaa,0x9b,0x4e,0x6a
    };
    const uint8_t b_pk[32] = {
        0xde,0x9e,0xdb,0x7d,0x7b,0x7d,0xc1,0xb4,0xd3,0x5b,0x61,0xc2,0xec,0xe4,0x35,0x37,
        0x3f,0x83,0x43,0xc8,0x5b,0x78,0x67,0x4d,0xad,0xfc,0x7e,0x14,0x6f,0x88,0x2b,0x4f
    };
    const uint8_t expected_sh[32] = {
        0x4a,0x5d,0x9d,0x5b,0xa4,0xce,0x2d,0xe1,0x72,0x8e,0x3b,0xf4,0x80,0x35,0x0f,0x25,
        0xe0,0x7e,0x21,0xc9,0x47,0xd1,0x9e,0x33,0x76,0xf0,0x9b,0x3c,0x1e,0x16,0x17,0x42
    };
    uint8_t a_pk[32];
    if (crypto_scalarmult_curve25519_base(a_pk, a_sk) != 0) return false;
    if (sodium_memcmp(a_pk, expected_a_pk, 32) != 0) return false;

    uint8_t sh[32];
    if (crypto_scalarmult_curve25519(sh, a_sk, b_pk) != 0) return false;
    if (sodium_memcmp(sh, expected_sh, 32) != 0) return false;

    // 3. Low-order X25519 point rejection (zero point and order-8 point)
    const uint8_t zero_pk[32] = {};
    const uint8_t order8_pk[32] = {
        0xe0,0xeb,0x7a,0x7c,0x3b,0x41,0xb8,0xae,0x16,0x56,0xe3,0xfa,0xf1,0x9f,0xc4,0x6a,
        0xda,0x09,0x8d,0xeb,0x9c,0x32,0xb1,0xfd,0x86,0x62,0x05,0x16,0x5f,0x49,0xb8,0x00
    };
    std::array<uint8_t, 32> dummy_c2s{}, dummy_s2c{};
    if (pm2v1_derive_keys(0x11223344u, a_sk, a_pk, zero_pk, dummy_c2s, dummy_s2c)) return false;
    if (pm2v1_derive_keys(0x11223344u, a_sk, a_pk, order8_pk, dummy_c2s, dummy_s2c)) return false;

    // 4. RFC 8439 §2.8.2 ChaCha20-Poly1305 AEAD
    const uint8_t key[32] = {
        0x80,0x81,0x82,0x83,0x84,0x85,0x86,0x87,0x88,0x89,0x8a,0x8b,0x8c,0x8d,0x8e,0x8f,
        0x90,0x91,0x92,0x93,0x94,0x95,0x96,0x97,0x98,0x99,0x9a,0x9b,0x9c,0x9d,0x9e,0x9f
    };
    const uint8_t nonce[12] = {0x07,0x00,0x00,0x00,0x40,0x41,0x42,0x43,0x44,0x45,0x46,0x47};
    const uint8_t aad[12] = {0x50,0x51,0x52,0x53,0xc0,0xc1,0xc2,0xc3,0xc4,0xc5,0xc6,0xc7};
    const char* pt = "Ladies and Gentlemen of the class of '99: If I could offer you only one tip for the future, sunscreen would be it.";
    const size_t pt_len = std::strlen(pt);
    std::vector<uint8_t> ct(pt_len);
    uint8_t tag[16];
    unsigned long long maclen = 0;
    if (crypto_aead_chacha20poly1305_ietf_encrypt_detached(
            ct.data(), tag, &maclen,
            reinterpret_cast<const uint8_t*>(pt), static_cast<unsigned long long>(pt_len),
            aad, sizeof(aad), nullptr, nonce, key) != 0 || maclen != 16) {
        return false;
    }
    const uint8_t expected_tag[16] = {
        0x1a,0xe1,0x0b,0x59,0x4f,0x09,0xe2,0x6a,0x7e,0x90,0x2e,0xcb,0xd0,0x60,0x06,0x91
    };
    if (sodium_memcmp(tag, expected_tag, 16) != 0) return false;

    std::vector<uint8_t> dec(pt_len);
    if (crypto_aead_chacha20poly1305_ietf_decrypt_detached(
            dec.data(), nullptr,
            ct.data(), static_cast<unsigned long long>(pt_len),
            tag, aad, sizeof(aad), nonce, key) != 0) {
        return false;
    }
    if (std::memcmp(dec.data(), pt, pt_len) != 0) return false;

    tag[15] ^= 0x01;
    if (crypto_aead_chacha20poly1305_ietf_decrypt_detached(
            dec.data(), nullptr,
            ct.data(), static_cast<unsigned long long>(pt_len),
            tag, aad, sizeof(aad), nonce, key) == 0) {
        return false;
    }

    return true;
}

} // namespace m2
