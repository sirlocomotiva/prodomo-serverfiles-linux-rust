# PM2V1 is the Godot client's default transport

Status: accepted (owner, 2026-11-28); the server side landed at ledger 747 on audited crates (see Amendments)

The Reference client frames its records with the legacy TEA boundaries: ECB-style 8-byte blocks,
a key derived from the handshake, no authentication, and zero padding. The Godot client and an
uncommitted server change add an in-band upgrade, PM2V1: during the handshake the client sends
header `0xFB` with the magic `PM2V`, the two sides agree a key with ephemeral X25519, and every
record after that travels in a ChaCha20-Poly1305 frame (`[u32 length][ciphertext][16-byte tag]`,
the length authenticated, a 64-bit sequence as the nonce).

## Decision

- The Rewrite accepts both framings on the same ports. A client that never sends `0xFB "PM2V"`
  gets the legacy TEA path unchanged, so the Reference client is not affected.
- The Godot client prefers PM2V1 and can fall back to legacy TEA.
- The records inside the frames are the Reference client's records, byte for byte. PM2V1 changes
  the framing only, never a record.

## Considered options

- **Legacy TEA only, for an exact port.** Rejected by the owner: the legacy framing has no
  authentication and no forward secrecy.
- **PM2V1 opt-in.** Rejected by the owner in favour of the default.

## Consequences

- ADR-0001 now names two framings. It is a Divergence: the Godot client's bytes on the wire differ
  from the Reference client's, although every record is the same. The Divergence register in
  `docs/STATUS.md` records it.
- Byte `0xFB` is `HEADER_CG_KEY_AGREEMENT`, dead in legacy because
  `_IMPROVED_PACKET_ENCRYPTION_` is never defined. Its row in the client-to-game inventory stays
  dead for the Reference client and gains a note.
- **The server side lands as its own ledger section before the Godot client depends on it.**
  - Today it is uncommitted, implements X25519 and ChaCha20-Poly1305 by hand, carries a
    module-wide `#![allow]`, and has four tests.
  - Before it lands:
    - It passes the RFC 7748 and RFC 8439 test vectors.
    - Its golden bytes are pinned for the hello and the frame.
    - The Clippy findings are fixed without `#[allow]`.
    - It refuses a malformed hello by closing the descriptor.
    - It passes both gate runs.
  - Moving to audited crates (`x25519-dalek`, `chacha20poly1305`) is a dependency change, so it
    is the owner's call.

## Amendments

- **2026-11-28 (owner).** The hand-written X25519 and ChaCha20-Poly1305 are replaced by audited
  implementations before PM2V1 lands: `x25519-dalek` and `chacha20poly1305` on the server (an
  online `cargo fetch`, recorded in the ledger, versions compatible with the pinned compiler),
  and an equally vetted library on the Godot client's native side in place of its home-made
  `modern_aead.cpp`. The RFC test vectors and golden bytes above still gate the section; they
  now check the framing and the wiring rather than the primitives.
