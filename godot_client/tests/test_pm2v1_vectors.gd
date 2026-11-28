extends SceneTree
## PM2V1 golden vectors: the Godot client's native key derivation and framing must produce the
## bytes the server's do (`crates/protocol/src/modern_aead.rs`, `golden_*` tests), which were
## first computed by the hand-written server code this repository replaced (ADR-0010).
## Run: Godot --headless --path godot_client --script res://tests/test_pm2v1_vectors.gd

## RFC 7748 section 6.1: Alice is the client, Bob the server.
const ALICE_SECRET := "77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a"
const ALICE_PUBLIC := "8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a"
const BOB_PUBLIC := "de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f"
const TOKEN := 0x11223344
const C2S_KEY := "8d7cc10ffc3bfe0ba1e5d28b209aa4ba888888ce6bae0a3678ef40a01e64f1a7"
const S2C_KEY := "e793324afa956d1689e2db0437408ed0e269831e589f3de99cd529f3bb0afde5"
## The client's first frame, the record 06 12 34.
const C2S_FRAME_0 := "03000000b46a1485c7c9b81442dc165372dbf9aec41239"
## The server's first two frames, the records fe 01 02 03 and 0a 0b.
const S2C_FRAME_0 := "04000000a85cfb474106ce938cdb874ec30fa344f8167177"
const S2C_FRAME_1 := "0200000068ee176bd8afa778e08e39b8878b78173bb3"

var _failures := 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  [PASS] %s" % label)
	else:
		_failures += 1
		printerr("  [FAIL] %s" % label)


func _run() -> void:
	var vfs: Node = root.get_node_or_null("VFS")
	_check(vfs != null, "VFS autoload with the native library")
	if vfs == null:
		quit(1)
		return
	var keys: Dictionary = vfs.pm2v1_derive_keys(TOKEN, ALICE_SECRET.hex_decode(),
		ALICE_PUBLIC.hex_decode(), BOB_PUBLIC.hex_decode())
	_check(bool(keys.get("ok", false)), "derive accepts the RFC 7748 keys")
	var c2s: PackedByteArray = keys.get("c2s", PackedByteArray())
	var s2c: PackedByteArray = keys.get("s2c", PackedByteArray())
	_check(c2s.hex_encode() == C2S_KEY, "client-to-server key")
	_check(s2c.hex_encode() == S2C_KEY, "server-to-client key")

	var sealed: PackedByteArray = vfs.pm2v1_seal(c2s, 0, PackedByteArray([0x06, 0x12, 0x34]))
	_check(sealed.hex_encode() == C2S_FRAME_0, "the client's frame 0")

	var opened0: Dictionary = vfs.pm2v1_open(s2c, 0, S2C_FRAME_0.hex_decode())
	_check(bool(opened0.get("ok", false))
		and opened0.get("data", PackedByteArray()) == PackedByteArray([0xFE, 0x01, 0x02, 0x03]),
		"the server's frame 0 opens")
	var opened1: Dictionary = vfs.pm2v1_open(s2c, 1, S2C_FRAME_1.hex_decode())
	_check(bool(opened1.get("ok", false))
		and opened1.get("data", PackedByteArray()) == PackedByteArray([0x0A, 0x0B]),
		"the server's frame 1 opens")

	# Controls: the wrong sequence number and a flipped tag bit are both refused.
	var wrong_seq: Dictionary = vfs.pm2v1_open(s2c, 1, S2C_FRAME_0.hex_decode())
	_check(not bool(wrong_seq.get("ok", false)), "frame 0 is refused as frame 1")
	var tampered := S2C_FRAME_0.hex_decode()
	tampered[tampered.size() - 1] ^= 0x01
	var bad_tag: Dictionary = vfs.pm2v1_open(s2c, 0, tampered)
	_check(not bool(bad_tag.get("ok", false)), "a flipped tag bit is refused")

	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)
