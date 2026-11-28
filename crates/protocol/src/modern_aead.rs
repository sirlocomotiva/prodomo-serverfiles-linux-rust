//! PM2V1, the Godot client's authenticated framing (ADR-0010).
//!
//! During the handshake phase a client may send header `0xFB` (`HEADER_CG_KEY_AGREEMENT`, dead in
//! legacy because `_IMPROVED_PACKET_ENCRYPTION_` is never defined) followed by the magic `PM2V`.
//! The Reference client never does, and keeps the legacy TEA path unchanged. A client that does:
//!
//! - agrees a key with ephemeral X25519 (RFC 7748), bound to the server's handshake token and
//!   both public keys through SHA-256;
//! - sends and receives every record in a ChaCha20-Poly1305 frame (RFC 8439):
//!   `[u32_le length][ciphertext][16-byte tag]`, the length authenticated as associated data,
//!   with one key per direction and a 64-bit sequence number as the nonce.
//!
//! The records inside the frames are the Reference client's, byte for byte. The primitives are
//! the audited `x25519-dalek`, `chacha20poly1305` and `sha2` crates (owner, 2026-11-28); this
//! module owns only the hello, the key derivation and the framing. The tests pin those with
//! golden bytes that a hand-written implementation of the same primitives produced first and
//! the Godot client's native code reproduces (`godot_client/tests/test_pm2v1_vectors.gd`).

use std::error::Error;
use std::fmt;

use chacha20poly1305::aead::AeadInPlace;
use chacha20poly1305::{ChaCha20Poly1305, Key, KeyInit, Nonce, Tag};
use sha2::{Digest, Sha256};
use x25519_dalek::{PublicKey, StaticSecret};

/// The header byte of a PM2V1 hello, in both directions.
pub const PM2V1_HEADER: u8 = 0xFB;

/// The four bytes after [`PM2V1_HEADER`].
pub const PM2V1_MAGIC: [u8; 4] = *b"PM2V";

/// The protocol version a hello carries.
pub const PM2V1_VERSION: u8 = 1;

/// The width of a client or server hello.
///
/// Layout: `[header: u8][magic: 4][version: u8][token_or_time: u32_le][public_key: 32]`.
pub const PM2V1_HELLO_WIRE_SIZE: usize = 1 + 4 + 1 + 4 + 32;

/// The Poly1305 tag width (RFC 8439).
pub const AEAD_TAG_LEN: usize = 16;

/// The width of a frame's length prefix (`u32_le`).
pub const FRAME_LEN_PREFIX: usize = 4;

/// The largest record one frame may carry (1 MiB).
pub const PM2V1_MAX_FRAME_LEN: usize = 1024 * 1024;

/// A PM2V1 hello, key derivation or framing failure.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ModernAeadError {
    /// The hello had the wrong length, header, magic or version.
    InvalidHello,
    /// The client's hello did not echo the server's handshake token.
    TokenMismatch {
        /// The token the server issued.
        expected: u32,
        /// The token the client echoed.
        actual: u32,
    },
    /// The peer's public key gave the all-zero shared secret (a low-order point).
    LowOrderPublicKey,
    /// A frame's tag did not verify.
    AuthenticationFailed,
    /// A frame's length was zero or above the allowed maximum.
    FrameTooLarge {
        /// The length the frame announced or the record had.
        length: usize,
        /// The maximum in force.
        max_allowed: usize,
    },
    /// The 64-bit sequence number ran out.
    NonceExhausted,
    /// The receive buffer would exceed twice the largest frame.
    BufferOverflow,
    /// The operating system's random generator failed.
    EntropyUnavailable,
}

impl fmt::Display for ModernAeadError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidHello => f.write_str("invalid PM2V1 upgrade hello frame"),
            Self::TokenMismatch { expected, actual } => write!(
                f,
                "PM2V1 handshake token mismatch: expected {expected:#x}, got {actual:#x}"
            ),
            Self::LowOrderPublicKey => f.write_str("peer supplied a low-order X25519 public key"),
            Self::AuthenticationFailed => {
                f.write_str("ChaCha20-Poly1305 frame authentication failed")
            }
            Self::FrameTooLarge {
                length,
                max_allowed,
            } => write!(
                f,
                "PM2V1 frame length {length} outside allowed range 1..={max_allowed}"
            ),
            Self::NonceExhausted => f.write_str("PM2V1 sequence nonce counter exhausted"),
            Self::BufferOverflow => f.write_str("PM2V1 ciphertext receive buffer limit exceeded"),
            Self::EntropyUnavailable => f.write_str("the OS random generator failed"),
        }
    }
}

impl Error for ModernAeadError {}

/// A decoded PM2V1 client or server hello (42 bytes on the wire).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Pm2v1Hello {
    /// The handshake token (client hello) or the server's clock (server hello).
    pub token_or_time: u32,
    /// The sender's ephemeral X25519 public key.
    pub public_key: [u8; 32],
}

impl Pm2v1Hello {
    /// The hello's 42 wire bytes.
    #[must_use]
    pub fn encode(&self) -> [u8; PM2V1_HELLO_WIRE_SIZE] {
        let mut out = [0_u8; PM2V1_HELLO_WIRE_SIZE];
        out[0] = PM2V1_HEADER;
        out[1..5].copy_from_slice(&PM2V1_MAGIC);
        out[5] = PM2V1_VERSION;
        out[6..10].copy_from_slice(&self.token_or_time.to_le_bytes());
        out[10..42].copy_from_slice(&self.public_key);
        out
    }

    /// Decode a 42-byte hello.
    ///
    /// # Errors
    ///
    /// Returns [`ModernAeadError::InvalidHello`] when the length, header, magic or version
    /// differs.
    pub fn decode(bytes: &[u8]) -> Result<Self, ModernAeadError> {
        let Ok(bytes) = <&[u8; PM2V1_HELLO_WIRE_SIZE]>::try_from(bytes) else {
            return Err(ModernAeadError::InvalidHello);
        };
        if bytes[..6] != [PM2V1_HEADER, b'P', b'M', b'2', b'V', PM2V1_VERSION] {
            return Err(ModernAeadError::InvalidHello);
        }
        let mut token = [0_u8; 4];
        token.copy_from_slice(&bytes[6..10]);
        let mut public_key = [0_u8; 32];
        public_key.copy_from_slice(&bytes[10..]);
        Ok(Self {
            token_or_time: u32::from_le_bytes(token),
            public_key,
        })
    }
}

/// A fresh ephemeral X25519 secret from the operating system's generator.
///
/// # Errors
///
/// Returns [`ModernAeadError::EntropyUnavailable`] when the generator fails.
pub fn x25519_generate_secret() -> Result<[u8; 32], ModernAeadError> {
    let mut secret = [0_u8; 32];
    getrandom::getrandom(&mut secret).map_err(|_| ModernAeadError::EntropyUnavailable)?;
    Ok(secret)
}

/// The X25519 public key of a 32-byte secret.
#[must_use]
pub fn x25519_public_key(secret: &[u8; 32]) -> [u8; 32] {
    PublicKey::from(&StaticSecret::from(*secret)).to_bytes()
}

/// The X25519 shared secret of `secret` and the peer's public key.
///
/// # Errors
///
/// Returns [`ModernAeadError::LowOrderPublicKey`] when the peer's key is a low-order point,
/// which makes the shared secret all zeros whatever `secret` is.
pub fn x25519_diffie_hellman(
    secret: &[u8; 32],
    peer_public: &[u8; 32],
) -> Result<[u8; 32], ModernAeadError> {
    let shared = StaticSecret::from(*secret).diffie_hellman(&PublicKey::from(*peer_public));
    if !shared.was_contributory() {
        return Err(ModernAeadError::LowOrderPublicKey);
    }
    Ok(shared.to_bytes())
}

/// One key per direction, derived from the X25519 shared secret.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Pm2v1Keys {
    /// The client-to-server key.
    pub c2s_key: [u8; 32],
    /// The server-to-client key.
    pub s2c_key: [u8; 32],
}

impl Pm2v1Keys {
    /// Derive the two keys, bound to the handshake token and both public keys:
    /// `prk = SHA-256("PM2V1-PRK" || token_le || shared || client_pub || server_pub)`, then
    /// `c2s = SHA-256("PM2V1-C2S" || prk)` and `s2c = SHA-256("PM2V1-S2C" || prk)`.
    ///
    /// # Errors
    ///
    /// Returns [`ModernAeadError::LowOrderPublicKey`] if the shared secret is all zeros.
    pub fn derive(
        handshake_token: u32,
        shared_secret: &[u8; 32],
        client_pub: &[u8; 32],
        server_pub: &[u8; 32],
    ) -> Result<Self, ModernAeadError> {
        if shared_secret.iter().all(|&byte| byte == 0) {
            return Err(ModernAeadError::LowOrderPublicKey);
        }
        let prk = Sha256::new()
            .chain_update(b"PM2V1-PRK")
            .chain_update(handshake_token.to_le_bytes())
            .chain_update(shared_secret)
            .chain_update(client_pub)
            .chain_update(server_pub)
            .finalize();
        let key = |label: &[u8]| -> [u8; 32] {
            Sha256::new()
                .chain_update(label)
                .chain_update(prk)
                .finalize()
                .into()
        };
        Ok(Self {
            c2s_key: key(b"PM2V1-C2S"),
            s2c_key: key(b"PM2V1-S2C"),
        })
    }
}

/// One side of an upgraded connection: it seals what it sends and opens what it receives.
pub struct Pm2v1Channel {
    send: ChaCha20Poly1305,
    recv: ChaCha20Poly1305,
    send_seq: u64,
    recv_seq: u64,
    recv_buf: Vec<u8>,
}

impl fmt::Debug for Pm2v1Channel {
    /// Keys are left out, so a log line never carries one.
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.debug_struct("Pm2v1Channel")
            .field("send_seq", &self.send_seq)
            .field("recv_seq", &self.recv_seq)
            .field("buffered", &self.recv_buf.len())
            .finish_non_exhaustive()
    }
}

impl Pm2v1Channel {
    fn new(send_key: &[u8; 32], recv_key: &[u8; 32]) -> Self {
        Self {
            send: ChaCha20Poly1305::new(Key::from_slice(send_key)),
            recv: ChaCha20Poly1305::new(Key::from_slice(recv_key)),
            send_seq: 0,
            recv_seq: 0,
            recv_buf: Vec::new(),
        }
    }

    /// The server's side: it sends with the server-to-client key.
    #[must_use]
    pub fn server(keys: Pm2v1Keys) -> Self {
        Self::new(&keys.s2c_key, &keys.c2s_key)
    }

    /// The client's side: it sends with the client-to-server key.
    #[must_use]
    pub fn client(keys: Pm2v1Keys) -> Self {
        Self::new(&keys.c2s_key, &keys.s2c_key)
    }

    /// How many received bytes wait to be opened.
    #[must_use]
    pub fn buffered_len(&self) -> usize {
        self.recv_buf.len()
    }

    /// The received bytes that wait to be opened.
    #[must_use]
    pub fn buffered_bytes(&self) -> &[u8] {
        &self.recv_buf
    }

    /// Append bytes read from the socket.
    ///
    /// # Errors
    ///
    /// Returns [`ModernAeadError::BufferOverflow`] if the buffer would exceed twice
    /// [`PM2V1_MAX_FRAME_LEN`].
    pub fn feed_ciphertext(&mut self, data: &[u8]) -> Result<(), ModernAeadError> {
        if self.recv_buf.len().saturating_add(data.len()) > PM2V1_MAX_FRAME_LEN * 2 {
            return Err(ModernAeadError::BufferOverflow);
        }
        self.recv_buf.extend_from_slice(data);
        Ok(())
    }

    /// Seal one record into a frame: `[u32_le length][ciphertext][16-byte tag]`.
    ///
    /// # Errors
    ///
    /// Returns [`ModernAeadError::FrameTooLarge`] if `record` is empty or larger than
    /// [`PM2V1_MAX_FRAME_LEN`], or [`ModernAeadError::NonceExhausted`] when the sequence runs
    /// out.
    pub fn seal_frame(&mut self, record: &[u8]) -> Result<Vec<u8>, ModernAeadError> {
        let too_large = || ModernAeadError::FrameTooLarge {
            length: record.len(),
            max_allowed: PM2V1_MAX_FRAME_LEN,
        };
        if record.is_empty() || record.len() > PM2V1_MAX_FRAME_LEN {
            return Err(too_large());
        }
        let length = u32::try_from(record.len())
            .map_err(|_| too_large())?
            .to_le_bytes();
        let seq = self.send_seq;
        self.send_seq = seq.checked_add(1).ok_or(ModernAeadError::NonceExhausted)?;

        let mut frame = Vec::with_capacity(FRAME_LEN_PREFIX + record.len() + AEAD_TAG_LEN);
        frame.extend_from_slice(&length);
        frame.extend_from_slice(record);
        let tag = self
            .send
            .encrypt_in_place_detached(&seq_nonce(seq), &length, &mut frame[FRAME_LEN_PREFIX..])
            // Unreachable: a record is at most 1 MiB, far below ChaCha20's 256 GiB limit.
            .map_err(|_| too_large())?;
        frame.extend_from_slice(&tag);
        Ok(frame)
    }

    /// Open the next whole frame in the receive buffer, if there is one.
    ///
    /// The length is checked against `1..=max_frame_len` before anything waits for the rest of
    /// the frame, so a peer cannot make the buffer grow toward a length it announces.
    ///
    /// # Errors
    ///
    /// Returns [`ModernAeadError::FrameTooLarge`], [`ModernAeadError::AuthenticationFailed`],
    /// or [`ModernAeadError::NonceExhausted`].
    pub fn try_open_frame(
        &mut self,
        max_frame_len: usize,
    ) -> Result<Option<Vec<u8>>, ModernAeadError> {
        let Some(prefix) = self.recv_buf.first_chunk::<FRAME_LEN_PREFIX>().copied() else {
            return Ok(None);
        };
        let cap = max_frame_len.min(PM2V1_MAX_FRAME_LEN);
        let length = usize::try_from(u32::from_le_bytes(prefix)).unwrap_or(usize::MAX);
        if length == 0 || length > cap {
            return Err(ModernAeadError::FrameTooLarge {
                length,
                max_allowed: cap,
            });
        }
        let total = FRAME_LEN_PREFIX + length + AEAD_TAG_LEN;
        if self.recv_buf.len() < total {
            return Ok(None);
        }
        let seq = self.recv_seq;
        let next_seq = seq.checked_add(1).ok_or(ModernAeadError::NonceExhausted)?;

        let mut record = self.recv_buf[FRAME_LEN_PREFIX..FRAME_LEN_PREFIX + length].to_vec();
        let tag = Tag::clone_from_slice(&self.recv_buf[FRAME_LEN_PREFIX + length..total]);
        self.recv
            .decrypt_in_place_detached(&seq_nonce(seq), &prefix, &mut record, &tag)
            .map_err(|_| ModernAeadError::AuthenticationFailed)?;
        self.recv_seq = next_seq;
        self.recv_buf.drain(..total);
        Ok(Some(record))
    }
}

/// The 96-bit nonce of frame `seq`: four zero bytes, then the sequence number little-endian.
fn seq_nonce(seq: u64) -> Nonce {
    let mut nonce = Nonce::default();
    nonce[4..].copy_from_slice(&seq.to_le_bytes());
    nonce
}

#[cfg(test)]
mod tests {
    use super::*;

    fn hex(text: &str) -> Vec<u8> {
        let clean: Vec<u8> = text.bytes().filter(u8::is_ascii_hexdigit).collect();
        clean
            .chunks(2)
            .map(|pair| {
                u8::from_str_radix(std::str::from_utf8(pair).expect("ascii"), 16).expect("hex")
            })
            .collect()
    }

    fn hex_32(text: &str) -> [u8; 32] {
        hex(text).try_into().expect("32 bytes")
    }

    // RFC 7748 section 6.1. In the golden tests Alice is the client and Bob the server.
    const ALICE_SECRET: &str = "77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a";
    const ALICE_PUBLIC: &str = "8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a";
    const BOB_SECRET: &str = "5dab087e624a8a4b79e17f8b83800ee66f3bb1292618b6fd1c2f8b27ff88e0eb";
    const BOB_PUBLIC: &str = "de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f";
    const SHARED: &str = "4a5d9d5ba4ce2de1728e3bf480350f25e07e21c947d19e3376f09b3c1e161742";

    // Golden PM2V1 bytes for token 0x11223344 and the keys above. A hand-written X25519,
    // SHA-256 and ChaCha20-Poly1305 computed them first; the Godot client's native code
    // reproduces them (`godot_client/tests/test_pm2v1_vectors.gd` holds the same values).
    const TOKEN: u32 = 0x1122_3344;
    const C2S_KEY: &str = "8d7cc10ffc3bfe0ba1e5d28b209aa4ba888888ce6bae0a3678ef40a01e64f1a7";
    const S2C_KEY: &str = "e793324afa956d1689e2db0437408ed0e269831e589f3de99cd529f3bb0afde5";
    const C2S_FRAME_0: &str = "03000000 b46a14 85c7c9b81442dc165372dbf9aec41239";
    const S2C_FRAME_0: &str = "04000000 a85cfb47 4106ce938cdb874ec30fa344f8167177";
    const S2C_FRAME_1: &str = "02000000 68ee 176bd8afa778e08e39b8878b78173bb3";

    fn golden_keys() -> Pm2v1Keys {
        Pm2v1Keys {
            c2s_key: hex_32(C2S_KEY),
            s2c_key: hex_32(S2C_KEY),
        }
    }

    #[test]
    fn rfc7748_section_6_1_key_agreement() {
        let (alice, bob) = (hex_32(ALICE_SECRET), hex_32(BOB_SECRET));
        assert_eq!(x25519_public_key(&alice), hex_32(ALICE_PUBLIC));
        assert_eq!(x25519_public_key(&bob), hex_32(BOB_PUBLIC));
        let shared = hex_32(SHARED);
        assert_eq!(
            x25519_diffie_hellman(&alice, &hex_32(BOB_PUBLIC)),
            Ok(shared)
        );
        assert_eq!(
            x25519_diffie_hellman(&bob, &hex_32(ALICE_PUBLIC)),
            Ok(shared)
        );
    }

    #[test]
    fn a_low_order_public_key_is_refused() {
        let alice = hex_32(ALICE_SECRET);
        // Zero, and a point of order 8 (little-endian u), both give the all-zero secret.
        let order_8 = hex_32("e0eb7a7c3b41b8ae1656e3faf19fc46ada098deb9c32b1fd866205165f49b800");
        for point in [[0_u8; 32], order_8] {
            assert_eq!(
                x25519_diffie_hellman(&alice, &point),
                Err(ModernAeadError::LowOrderPublicKey)
            );
        }
        assert_eq!(
            Pm2v1Keys::derive(TOKEN, &[0; 32], &[1; 32], &[2; 32]),
            Err(ModernAeadError::LowOrderPublicKey)
        );
    }

    #[test]
    fn rfc8439_section_2_8_2_aead_vector() {
        let cipher = ChaCha20Poly1305::new(Key::from_slice(&hex(
            "808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f",
        )));
        let nonce = Nonce::clone_from_slice(&hex("070000004041424344454647"));
        let aad = hex("50515253c0c1c2c3c4c5c6c7");
        let mut text = b"Ladies and Gentlemen of the class of '99: If I could offer you only one \
                         tip for the future, sunscreen would be it."
            .to_vec();
        let tag = cipher
            .encrypt_in_place_detached(&nonce, &aad, &mut text)
            .expect("seal");
        assert_eq!(
            text,
            hex(
                "d31a8d34648e60db7b86afbc53ef7ec2a4aded51296e08fea9e2b5a736ee62d6\
                 3dbea45e8ca9671282fafb69da92728b1a71de0a9e060b2905d6a5b67ecd3b36\
                 92ddbd7f2d778b8c9803aee328091b58fab324e4fad675945585808b4831d7bc\
                 3ff4def08e4b7a9de576d26586cec64b6116"
            )
        );
        assert_eq!(tag.as_slice(), hex("1ae10b594f09e26a7e902ecbd0600691"));
    }

    #[test]
    fn golden_hello_bytes() {
        let hello = Pm2v1Hello {
            token_or_time: 0x1122_3344,
            public_key: hex_32(ALICE_PUBLIC),
        };
        let mut wire = vec![0xFB, b'P', b'M', b'2', b'V', 0x01, 0x44, 0x33, 0x22, 0x11];
        wire.extend_from_slice(&hex(ALICE_PUBLIC));
        assert_eq!(hello.encode().as_slice(), wire);
        assert_eq!(Pm2v1Hello::decode(&wire), Ok(hello));
    }

    #[test]
    fn a_malformed_hello_is_refused() {
        let good = Pm2v1Hello {
            token_or_time: 7,
            public_key: [9; 32],
        }
        .encode();
        assert!(Pm2v1Hello::decode(&good).is_ok());
        // Each of the six fixed bytes, and both lengths around the right one.
        for at in 0..6 {
            let mut bad = good;
            bad[at] ^= 0x01;
            assert_eq!(Pm2v1Hello::decode(&bad), Err(ModernAeadError::InvalidHello));
        }
        assert_eq!(
            Pm2v1Hello::decode(&good[..41]),
            Err(ModernAeadError::InvalidHello)
        );
        let mut long = good.to_vec();
        long.push(0);
        assert_eq!(
            Pm2v1Hello::decode(&long),
            Err(ModernAeadError::InvalidHello)
        );
    }

    #[test]
    fn golden_key_derivation() {
        let keys = Pm2v1Keys::derive(
            TOKEN,
            &hex_32(SHARED),
            &hex_32(ALICE_PUBLIC),
            &hex_32(BOB_PUBLIC),
        );
        assert_eq!(keys, Ok(golden_keys()));
        // Every input is bound: a different token, or the public keys swapped, gives others.
        let other_token = Pm2v1Keys::derive(
            TOKEN ^ 1,
            &hex_32(SHARED),
            &hex_32(ALICE_PUBLIC),
            &hex_32(BOB_PUBLIC),
        );
        let swapped = Pm2v1Keys::derive(
            TOKEN,
            &hex_32(SHARED),
            &hex_32(BOB_PUBLIC),
            &hex_32(ALICE_PUBLIC),
        );
        assert_ne!(other_token, Ok(golden_keys()));
        assert_ne!(swapped, Ok(golden_keys()));
    }

    #[test]
    fn golden_frames() {
        let mut server = Pm2v1Channel::server(golden_keys());
        assert_eq!(
            server.seal_frame(&[0xFE, 0x01, 0x02, 0x03]),
            Ok(hex(S2C_FRAME_0))
        );
        assert_eq!(server.seal_frame(&[0x0A, 0x0B]), Ok(hex(S2C_FRAME_1)));
        let mut client = Pm2v1Channel::client(golden_keys());
        assert_eq!(client.seal_frame(&[0x06, 0x12, 0x34]), Ok(hex(C2S_FRAME_0)));

        server.feed_ciphertext(&hex(C2S_FRAME_0)).expect("feed");
        assert_eq!(server.try_open_frame(256), Ok(Some(vec![0x06, 0x12, 0x34])));
        client.feed_ciphertext(&hex(S2C_FRAME_0)).expect("feed");
        client.feed_ciphertext(&hex(S2C_FRAME_1)).expect("feed");
        assert_eq!(
            client.try_open_frame(256),
            Ok(Some(vec![0xFE, 0x01, 0x02, 0x03]))
        );
        assert_eq!(client.try_open_frame(256), Ok(Some(vec![0x0A, 0x0B])));
        assert_eq!(client.try_open_frame(256), Ok(None));
    }

    #[test]
    fn a_frame_opens_only_whole_in_order_and_untouched() {
        // Split across reads: nothing opens until the last byte is there.
        let frame = hex(S2C_FRAME_0);
        let mut client = Pm2v1Channel::client(golden_keys());
        for byte in &frame[..frame.len() - 1] {
            client.feed_ciphertext(&[*byte]).expect("feed");
            assert_eq!(client.try_open_frame(256), Ok(None));
        }
        client
            .feed_ciphertext(&frame[frame.len() - 1..])
            .expect("feed");
        assert_eq!(
            client.try_open_frame(256),
            Ok(Some(vec![0xFE, 0x01, 0x02, 0x03]))
        );

        // Out of order: frame 1 first is opened with nonce 0 and fails.
        let mut client = Pm2v1Channel::client(golden_keys());
        client.feed_ciphertext(&hex(S2C_FRAME_1)).expect("feed");
        assert_eq!(
            client.try_open_frame(256),
            Err(ModernAeadError::AuthenticationFailed)
        );

        // A flipped bit anywhere fails: the length (authenticated), the ciphertext, the tag.
        // Eight more bytes let a length flipped from 4 to 5 still read as a whole frame.
        for at in [0, 5, frame.len() - 1] {
            let mut bad = frame.clone();
            bad[at] ^= 0x01;
            let mut client = Pm2v1Channel::client(golden_keys());
            client.feed_ciphertext(&bad).expect("feed");
            client.feed_ciphertext(&[0; 8]).expect("feed");
            assert_eq!(
                client.try_open_frame(256),
                Err(ModernAeadError::AuthenticationFailed),
                "bit flipped at {at}"
            );
        }
    }

    #[test]
    fn frame_lengths_are_bounded_before_buffering() {
        let mut client = Pm2v1Channel::client(golden_keys());
        client.feed_ciphertext(&[0, 0, 0, 0]).expect("feed");
        assert_eq!(
            client.try_open_frame(256),
            Err(ModernAeadError::FrameTooLarge {
                length: 0,
                max_allowed: 256
            })
        );
        let mut client = Pm2v1Channel::client(golden_keys());
        client
            .feed_ciphertext(&257_u32.to_le_bytes())
            .expect("feed");
        assert_eq!(
            client.try_open_frame(256),
            Err(ModernAeadError::FrameTooLarge {
                length: 257,
                max_allowed: 256
            })
        );
        let mut server = Pm2v1Channel::server(golden_keys());
        assert!(matches!(
            server.seal_frame(&[]),
            Err(ModernAeadError::FrameTooLarge { length: 0, .. })
        ));
        assert!(matches!(
            server.seal_frame(&vec![0; PM2V1_MAX_FRAME_LEN + 1]),
            Err(ModernAeadError::FrameTooLarge { .. })
        ));
        assert_eq!(
            server.feed_ciphertext(&vec![0; PM2V1_MAX_FRAME_LEN * 2 + 1]),
            Err(ModernAeadError::BufferOverflow)
        );
    }

    #[test]
    fn generated_secrets_differ_and_agree() {
        let client = x25519_generate_secret().expect("entropy");
        let server = x25519_generate_secret().expect("entropy");
        assert_ne!(client, server);
        let shared_c = x25519_diffie_hellman(&client, &x25519_public_key(&server));
        let shared_s = x25519_diffie_hellman(&server, &x25519_public_key(&client));
        assert_eq!(shared_c, shared_s);
    }

    #[test]
    fn the_debug_form_has_no_key() {
        let text = format!("{:?}", Pm2v1Channel::server(golden_keys()));
        assert!(
            !text.contains("e793") && !text.contains("231, 147"),
            "{text}"
        );
    }
}
