#pragma once
#include <array>
#include <cstdint>
#include <vector>

namespace m2 {

// Generate a fresh 32-byte OS-CSPRNG ephemeral X25519 keypair (RFC 7748).
bool pm2v1_keygen(std::array<uint8_t, 32>& out_secret, std::array<uint8_t, 32>& out_public);

// Derive directional 256-bit ChaCha20-Poly1305 session keys bound to handshake_token & pubkeys.
// Returns false if X25519 yields the all-zero low-order shared secret.
bool pm2v1_derive_keys(
    uint32_t handshake_token,
    const uint8_t secret[32],
    const uint8_t client_pub[32],
    const uint8_t server_pub[32],
    std::array<uint8_t, 32>& out_c2s_key,
    std::array<uint8_t, 32>& out_s2c_key);

// Encrypt and frame one record: [u32_le len][ChaCha20-Poly1305 ciphertext][16B Poly1305 tag].
std::vector<uint8_t> pm2v1_seal_frame(
    const uint8_t key[32],
    uint64_t seq,
    const uint8_t* plaintext,
    size_t len);

// Authenticate and decrypt one complete wire frame ([u32_le len][ct][16B tag]).
bool pm2v1_open_frame(
    const uint8_t key[32],
    uint64_t seq,
    const uint8_t* frame,
    size_t frame_len,
    std::vector<uint8_t>& out_plaintext);

// Self-test against official FIPS 180-4, RFC 7748 §6.1, and RFC 8439 §2.8.2 vectors.
bool pm2v1_self_test();

} // namespace m2
