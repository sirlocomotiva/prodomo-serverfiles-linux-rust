//! Golden bytes for the Godot client's port of the intro network phases.
//!
//! The Godot client decodes and encodes the handshake, login, select and loading records field by
//! field from the Reference client's `Packet.h`. This test is its independent witness: every
//! record here is built by this crate's codecs from fixed field values, and the record's bytes and
//! field values are written to `godot_client/tests/golden/net_records.json`, which
//! `godot_client/tests/test_net_intro.gd` decodes and re-encodes. The test fails when the file
//! differs from what the codecs produce; `PRODOMO_BLESS_NET_RECORDS=1` rewrites it.
//!
//! In the file a field is a JSON number, a string `d:<decimal>` for a 64-bit value, a string
//! `x:<hex>` for a raw `char[N]` or `BYTE[N]` field, an array, or an object for a nested struct.
//! Field names are the client's `Packet.h` names.

use std::fmt::{self, Write};

use crate::cg_account::{
    CgEnterGame, CgLogin, CgLoginByKey, CgPlayerCreate, CgPlayerDelete, CgPlayerSelect,
};
use crate::cg_client_version::{CgClientVersion, CgClientVersionHeader};
use crate::cg_handshake::{CgHandshakeHeader, CgInboundHandshake};
use crate::cg_login::{CgEmpire, CgPong};
use crate::cg_login3::CgLogin3;
use crate::cg_name::CgChangeName;
use crate::gc::{
    GcAuthSuccess, GcBindUdp, GcCreateFailure, GcHandshake, GcLoginFailure, GcLoginKey,
    GcLoginSuccess, GcPhase, GcPing, GcPlayerCreateSuccess, GcPlayerDeleteSuccess,
    GcPlayerDeleteWrongSocialId, GcTimeSync,
};
use crate::gc_actors::{GcMainCharacter2Empire, GcMainCharacter3Bgm, GcMainCharacter4BgmVol};
use crate::gc_fields::{GcGold, GcNamed, GcPoints, HEADER_GC_CHANGE_NAME};
use crate::gc_small::{GcHeaderAndByte, HEADER_GC_EMPIRE};
use crate::simple_player::SimplePlayerRecord;

/// A field value as the golden file writes it.
enum V {
    Int(i64),
    Big(i128),
    Bytes(Vec<u8>),
    Float(f32),
    Arr(Vec<V>),
    Obj(Vec<(&'static str, V)>),
}

/// Writes `fields` as a JSON object.
fn write_obj(out: &mut String, fields: &[(&'static str, V)]) -> fmt::Result {
    out.push('{');
    for (at, (name, item)) in fields.iter().enumerate() {
        if at > 0 {
            out.push_str(", ");
        }
        write!(out, "\"{name}\": ")?;
        item.write(out)?;
    }
    out.push('}');
    Ok(())
}

impl V {
    fn write(&self, out: &mut String) -> fmt::Result {
        match self {
            V::Int(value) => write!(out, "{value}"),
            V::Big(value) => write!(out, "\"d:{value}\""),
            V::Bytes(bytes) => write!(out, "\"x:{}\"", hex(bytes)),
            V::Float(value) => write!(out, "{value:?}"),
            V::Arr(items) => {
                out.push('[');
                for (at, item) in items.iter().enumerate() {
                    if at > 0 {
                        out.push_str(", ");
                    }
                    item.write(out)?;
                }
                out.push(']');
                Ok(())
            }
            V::Obj(fields) => write_obj(out, fields),
        }
    }
}

/// One record: the client struct name, the codec that produced the bytes, the fields, the bytes.
struct Golden {
    name: &'static str,
    codec: &'static str,
    fields: Vec<(&'static str, V)>,
    bytes: Vec<u8>,
}

fn hex(bytes: &[u8]) -> String {
    bytes.iter().fold(String::new(), |mut out, byte| {
        // Writing to a `String` cannot fail.
        write!(out, "{byte:02x}").expect("write to a String");
        out
    })
}

/// A fixed-width raw field holding `text`, zero-padded.
fn field<const N: usize>(text: &[u8]) -> [u8; N] {
    let mut out = [0_u8; N];
    out[..text.len()].copy_from_slice(text);
    out
}

fn int(value: impl Into<i64>) -> V {
    V::Int(value.into())
}

fn ints<T: Copy + Into<i64>>(values: &[T]) -> V {
    V::Arr(values.iter().map(|value| int(*value)).collect())
}

/// A distinct `TSimplePlayerInformation` for slot `slot`, every field a different byte pattern.
fn player(slot: u8, name: &[u8]) -> SimplePlayerRecord {
    let base = u32::from(slot) << 4;
    SimplePlayerRecord {
        id: 0x0102_0300 + base,
        name: field(name),
        job: slot,
        level: 90 + slot,
        play_minutes: 0x0A0B_0C00 + base,
        st: 11 + slot,
        ht: 22 + slot,
        dx: 33 + slot,
        iq: 44 + slot,
        main_part: 0x1234 + u16::from(slot),
        change_name: slot & 1,
        hair_part: 0x5678 + u16::from(slot),
        sash_part: 0x2345 + u16::from(slot),
        dummy: [0xD0 + slot, 0xD1, 0xD2, 0xD3],
        x: 0x0004_1234 + i32::from(slot),
        y: -0x0003_4567 - i32::from(slot),
        addr: 0x0100_007F,
        port: 0x7533 + u16::from(slot),
        skill_group: slot % 3,
        conqueror_level: 5 + slot,
        sungma_str: 61 + slot,
        sungma_hp: 62 + slot,
        sungma_move: 63 + slot,
        sungma_immune: 64 + slot,
    }
}

fn player_fields(record: &SimplePlayerRecord) -> V {
    V::Obj(vec![
        ("dwID", int(record.id)),
        ("szName", V::Bytes(record.name.to_vec())),
        ("byJob", int(record.job)),
        ("byLevel", int(record.level)),
        ("dwPlayMinutes", int(record.play_minutes)),
        ("byST", int(record.st)),
        ("byHT", int(record.ht)),
        ("byDX", int(record.dx)),
        ("byIQ", int(record.iq)),
        ("wMainPart", int(record.main_part)),
        ("bChangeName", int(record.change_name)),
        ("wHairPart", int(record.hair_part)),
        ("wSashPart", int(record.sash_part)),
        ("bDummy", V::Bytes(record.dummy.to_vec())),
        ("x", int(record.x)),
        ("y", int(record.y)),
        ("lAddr", int(record.addr)),
        ("wPort", int(record.port)),
        ("bySkillGroup", int(record.skill_group)),
        ("byConquerorLevel", int(record.conqueror_level)),
        ("bySungmaStr", int(record.sungma_str)),
        ("bySungmaHp", int(record.sungma_hp)),
        ("bySungmaMove", int(record.sungma_move)),
        ("bySungmaImmune", int(record.sungma_immune)),
    ])
}

fn handshake_records() -> Vec<Golden> {
    let handshake = GcHandshake::new(0x1122_3344, 0x5566_7788, -0x0102_0304);
    let echo = CgInboundHandshake::new(CgHandshakeHeader::Handshake, 0x1122_3344, 0x5364_7180, 0);
    let time_sync =
        CgInboundHandshake::new(CgHandshakeHeader::TimeSync, 0x0A0B_0C0D, 0x0E0F_1011, 0);
    vec![
        Golden {
            name: "TPacketGCHandshake",
            codec: "gc.rs GcHandshake::encode",
            fields: vec![
                ("header", int(0xFF)),
                ("dwHandshake", int(0x1122_3344)),
                ("dwTime", int(0x5566_7788)),
                ("lDelta", int(-0x0102_0304)),
            ],
            bytes: handshake.encode(),
        },
        Golden {
            name: "TPacketGCPhase",
            codec: "gc.rs GcPhase::encode",
            fields: vec![("header", int(0xFD)), ("phase", int(2))],
            bytes: GcPhase::new(2).encode(),
        },
        Golden {
            name: "TPacketGCPing",
            codec: "gc.rs GcPing::encode",
            fields: vec![("header", int(44))],
            bytes: GcPing.encode(),
        },
        Golden {
            name: "TPacketGCBlank",
            codec: "gc.rs GcTimeSync::encode (HEADER_GC_HANDSHAKE_OK)",
            fields: vec![("header", int(0xFC))],
            bytes: GcTimeSync::new().encode(),
        },
        Golden {
            name: "TPacketGCBindUDP",
            codec: "gc.rs GcBindUdp::encode",
            fields: vec![
                ("header", int(0xFE)),
                ("addr", int(0x0403_02C0)),
                ("port", int(0x7531)),
            ],
            bytes: GcBindUdp::new(0x0403_02C0, 0x7531).encode(),
        },
        Golden {
            name: "TPacketCGHandshake",
            codec: "cg_handshake.rs CgInboundHandshake::encode (HEADER_CG_HANDSHAKE)",
            fields: vec![
                ("header", int(0xFF)),
                ("dwHandshake", int(0x1122_3344)),
                ("dwTime", int(0x5364_7180)),
                ("lDelta", int(0)),
            ],
            bytes: echo.encode(),
        },
        Golden {
            name: "TPacketCGHandshake",
            codec: "cg_handshake.rs CgInboundHandshake::encode (HEADER_CG_TIME_SYNC)",
            fields: vec![
                ("header", int(0xFC)),
                ("dwHandshake", int(0x0A0B_0C0D)),
                ("dwTime", int(0x0E0F_1011)),
                ("lDelta", int(0)),
            ],
            bytes: time_sync.encode(),
        },
        Golden {
            name: "TPacketCGPong",
            codec: "cg_login.rs CgPong::encode",
            fields: vec![("bHeader", int(0xFE))],
            bytes: CgPong::new().encode(),
        },
    ]
}

fn auth_records() -> Vec<Golden> {
    let key = [0x0102_0304_u32, 0x1121_3141, 0x5161_7181, 0x91A1_B1C1];
    let login3 = CgLogin3::new(field(b"loginname"), field(b"pass\x01word"), key, 2);
    let login2 = CgLoginByKey::new(field(b"loginname"), 0x0BAD_F00D, key);
    let login = CgLogin::new(field(b"plainlogin"), field(b"secret!"));
    vec![
        Golden {
            name: "TPacketCGLogin3",
            codec: "cg_login3.rs CgLogin3::encode (the server's 66-byte record)",
            fields: vec![
                ("header", int(111)),
                ("name", V::Bytes(field::<31>(b"loginname").to_vec())),
                ("pwd", V::Bytes(field::<17>(b"pass\x01word").to_vec())),
                ("adwClientKey", ints(&key)),
                ("bLanguage", int(2)),
            ],
            bytes: login3.encode(),
        },
        Golden {
            name: "TPacketCGLogin2",
            codec: "cg_account.rs CgLoginByKey::encode",
            fields: vec![
                ("header", int(109)),
                ("name", V::Bytes(field::<31>(b"loginname").to_vec())),
                ("login_key", int(0x0BAD_F00D)),
                ("adwClientKey", ints(&key)),
            ],
            bytes: login2.encode(),
        },
        Golden {
            name: "TPacketCGLogin",
            codec: "cg_account.rs CgLogin::encode",
            fields: vec![
                ("header", int(1)),
                ("name", V::Bytes(field::<31>(b"plainlogin").to_vec())),
                ("pwd", V::Bytes(field::<17>(b"secret!").to_vec())),
            ],
            bytes: login.encode(),
        },
        Golden {
            name: "TPacketGCAuthSuccess",
            codec: "gc.rs GcAuthSuccess::encode",
            fields: vec![
                ("bHeader", int(150)),
                ("dwLoginKey", int(0xA1B2_C3D4_u32)),
                ("bResult", int(1)),
            ],
            bytes: GcAuthSuccess::new(0xA1B2_C3D4, 1).encode(),
        },
        Golden {
            name: "TPacketGCLoginFailure",
            codec: "gc.rs GcLoginFailure::encode",
            fields: vec![
                ("header", int(7)),
                ("szStatus", V::Bytes(field::<9>(b"WRONGPWD").to_vec())),
            ],
            bytes: GcLoginFailure::new(b"WRONGPWD").encode(),
        },
        Golden {
            name: "TPacketGCLoginKey",
            codec: "gc.rs GcLoginKey::encode",
            fields: vec![("bHeader", int(118)), ("dwLoginKey", int(0x0BAD_F00D))],
            bytes: GcLoginKey::new(0x0BAD_F00D).encode(),
        },
    ]
}

fn select_records() -> Vec<Golden> {
    let players = [
        player(0, b"Alpha"),
        player(1, b"Bravo2"),
        player(2, b"Charlie33"),
        player(3, b""),
    ];
    let guild_ids = [0x0000_0101_u32, 0x0202_0000, 0, 0x7FFF_FFFF];
    let guild_names: [[u8; 13]; 4] = [
        field(b"Guild1"),
        field(b""),
        field(b"ABCDEFGHIJKL"),
        field(b"g"),
    ];
    let login_success =
        GcLoginSuccess::new(players, guild_ids, guild_names, 0x1357_9BDF, 0x2468_ACE0);
    let created = player(2, b"NewHero");
    let mut out = vec![
        Golden {
            name: "TPacketGCLoginSuccess4",
            codec: "gc.rs GcLoginSuccess::encode (HEADER_GC_LOGIN_SUCCESS_NEWSLOT)",
            fields: vec![
                ("header", int(32)),
                (
                    "akSimplePlayerInformation",
                    V::Arr(players.iter().map(player_fields).collect()),
                ),
                ("guild_id", ints(&guild_ids)),
                (
                    "guild_name",
                    V::Arr(
                        guild_names
                            .iter()
                            .map(|name| V::Bytes(name.to_vec()))
                            .collect(),
                    ),
                ),
                ("handle", int(0x1357_9BDF)),
                ("random_key", int(0x2468_ACE0)),
            ],
            bytes: login_success.encode(),
        },
        Golden {
            name: "TPacketGCPlayerCreateSuccess",
            codec: "gc.rs GcPlayerCreateSuccess::encode",
            fields: vec![
                ("header", int(8)),
                ("bAccountCharacterSlot", int(2)),
                ("kSimplePlayerInfomation", player_fields(&created)),
            ],
            bytes: GcPlayerCreateSuccess::new(2, created).encode(),
        },
        Golden {
            name: "TPacketGCCreateFailure",
            codec: "gc.rs GcCreateFailure::encode",
            fields: vec![("header", int(9)), ("bType", int(1))],
            bytes: GcCreateFailure::new(1).encode(),
        },
        Golden {
            name: "TPacketGCDestroyCharacterSuccess",
            codec: "gc.rs GcPlayerDeleteSuccess::encode",
            fields: vec![("header", int(10)), ("account_index", int(3))],
            bytes: GcPlayerDeleteSuccess::new(3).encode(),
        },
        Golden {
            name: "TPacketGCBlank",
            codec: "gc.rs GcPlayerDeleteWrongSocialId::encode",
            fields: vec![("header", int(11))],
            bytes: GcPlayerDeleteWrongSocialId.encode(),
        },
    ];
    let mut named = Vec::new();
    GcNamed::new(HEADER_GC_CHANGE_NAME, 0x0102_0310, field(b"Renamed")).encode_into(&mut named);
    out.push(Golden {
        name: "TPacketGCChangeName",
        codec: "gc_fields.rs GcNamed::encode_into (HEADER_GC_CHANGE_NAME)",
        fields: vec![
            ("header", int(107)),
            ("pid", int(0x0102_0310)),
            ("name", V::Bytes(field::<25>(b"Renamed").to_vec())),
        ],
        bytes: named,
    });
    // `GcHeaderAndByte` has no encoder; its decoder witnesses the two bytes instead.
    let empire = vec![HEADER_GC_EMPIRE, 2];
    assert_eq!(
        GcHeaderAndByte::decode(&empire).map(|record| (record.header, record.value)),
        Ok((HEADER_GC_EMPIRE, 2))
    );
    out.push(Golden {
        name: "TPacketGCEmpire",
        codec: "gc_small.rs GcHeaderAndByte::decode (decoder witness)",
        fields: vec![("bHeader", int(90)), ("bEmpire", int(2))],
        bytes: empire,
    });
    out.extend(select_requests());
    out
}

fn select_requests() -> Vec<Golden> {
    vec![
        Golden {
            name: "TPacketCGEmpire",
            codec: "cg_login.rs CgEmpire::encode",
            fields: vec![("bHeader", int(90)), ("bEmpire", int(3))],
            bytes: CgEmpire::new(3).encode(),
        },
        Golden {
            name: "TPacketCGSelectCharacter",
            codec: "cg_account.rs CgPlayerSelect::encode",
            fields: vec![("header", int(6)), ("player_index", int(2))],
            bytes: CgPlayerSelect::new(2).encode(),
        },
        Golden {
            name: "TPacketCGDestroyCharacter",
            codec: "cg_account.rs CgPlayerDelete::encode",
            fields: vec![
                ("header", int(5)),
                ("index", int(1)),
                ("szPrivateCode", V::Bytes(field::<8>(b"1234567").to_vec())),
            ],
            bytes: CgPlayerDelete::new(1, field(b"1234567")).encode(),
        },
        Golden {
            name: "TPacketCGCreateCharacter",
            codec: "cg_account.rs CgPlayerCreate::encode",
            fields: vec![
                ("header", int(4)),
                ("index", int(2)),
                ("name", V::Bytes(field::<25>(b"NewHero").to_vec())),
                ("job", int(3)),
                ("shape", int(1)),
                ("CON", int(4)),
                ("INT", int(5)),
                ("STR", int(6)),
                ("DEX", int(7)),
            ],
            bytes: CgPlayerCreate::new(2, field(b"NewHero"), 3, 1, 4, 5, 6, 7).encode(),
        },
        Golden {
            name: "TPacketCGChangeName",
            codec: "cg_name.rs CgChangeName::encode",
            fields: vec![
                ("header", int(106)),
                ("index", int(1)),
                ("name", V::Bytes(field::<25>(b"Renamed").to_vec())),
            ],
            bytes: CgChangeName::new(1, field(b"Renamed")).encode(),
        },
    ]
}

fn main_character_records() -> Vec<Golden> {
    let mut empire = Vec::new();
    GcMainCharacter2Empire::new(
        0x0A0B_0C0D,
        0x0102,
        field(b"Hero"),
        0x0004_5678,
        -0x0002_3456,
        0x0102,
        3,
        2,
    )
    .encode_into(&mut empire);
    let mut bgm = Vec::new();
    GcMainCharacter3Bgm::new(
        0x0A0B_0C0E,
        0x0203,
        field(b"Hero3"),
        field(b"music.mp3"),
        0x0005_6789,
        -0x0003_4567,
        -5,
        1,
        0,
    )
    .encode_into(&mut bgm);
    let mut vol = Vec::new();
    GcMainCharacter4BgmVol::new(
        0x0A0B_0C0F,
        0x0304,
        field(b"Hero4"),
        field(b"field.mp3"),
        0.75,
        0x0006_789A,
        -0x0004_5678,
        7,
        2,
        1,
    )
    .encode_into(&mut vol);
    vec![
        Golden {
            name: "TPacketGCMainCharacter2_EMPIRE",
            codec: "gc_actors.rs GcMainCharacter2Empire::encode_into",
            fields: vec![
                ("header", int(113)),
                ("dwVID", int(0x0A0B_0C0D)),
                ("wRaceNum", int(0x0102)),
                ("szName", V::Bytes(field::<25>(b"Hero").to_vec())),
                ("lX", int(0x0004_5678)),
                ("lY", int(-0x0002_3456)),
                ("lZ", int(0x0102)),
                ("byEmpire", int(3)),
                ("bySkillGroup", int(2)),
            ],
            bytes: empire,
        },
        Golden {
            name: "TPacketGCMainCharacter3_BGM",
            codec: "gc_actors.rs GcMainCharacter3Bgm::encode_into",
            fields: vec![
                ("header", int(137)),
                ("dwVID", int(0x0A0B_0C0E)),
                ("wRaceNum", int(0x0203)),
                ("szUserName", V::Bytes(field::<25>(b"Hero3").to_vec())),
                ("szBGMName", V::Bytes(field::<25>(b"music.mp3").to_vec())),
                ("lX", int(0x0005_6789)),
                ("lY", int(-0x0003_4567)),
                ("lZ", int(-5)),
                ("byEmpire", int(1)),
                ("bySkillGroup", int(0)),
            ],
            bytes: bgm,
        },
        Golden {
            name: "TPacketGCMainCharacter4_BGM_VOL",
            codec: "gc_actors.rs GcMainCharacter4BgmVol::encode_into",
            fields: vec![
                ("header", int(138)),
                ("dwVID", int(0x0A0B_0C0F)),
                ("wRaceNum", int(0x0304)),
                ("szUserName", V::Bytes(field::<25>(b"Hero4").to_vec())),
                ("szBGMName", V::Bytes(field::<25>(b"field.mp3").to_vec())),
                ("fBGMVol", V::Float(0.75)),
                ("lX", int(0x0006_789A)),
                ("lY", int(-0x0004_5678)),
                ("lZ", int(7)),
                ("byEmpire", int(2)),
                ("bySkillGroup", int(1)),
            ],
            bytes: vol,
        },
    ]
}

fn loading_records() -> Vec<Golden> {
    let mut points = [0_i64; 255];
    points[1] = 99;
    points[12] = 0x0102_0304_0506_0708;
    points[13] = -0x0102_0304_0506;
    points[173] = 7;
    points[254] = i64::MIN + 0x1234;
    let mut points_bytes = Vec::new();
    GcPoints::new(points).encode_into(&mut points_bytes);
    let mut gold = Vec::new();
    GcGold::new(0xF102_0304_0506_0708).encode_into(&mut gold);
    vec![
        Golden {
            name: "TPacketGCPoints",
            codec: "gc_fields.rs GcPoints::encode_into",
            fields: vec![
                ("header", int(16)),
                (
                    "points",
                    V::Arr(
                        points
                            .iter()
                            .map(|value| V::Big(i128::from(*value)))
                            .collect(),
                    ),
                ),
            ],
            bytes: points_bytes,
        },
        Golden {
            name: "TPacketGCGold",
            codec: "gc_fields.rs GcGold::encode_into",
            fields: vec![
                ("header", int(224)),
                ("gold", V::Big(0xF102_0304_0506_0708)),
            ],
            bytes: gold,
        },
        Golden {
            name: "TPacketCGEnterFrontGame",
            codec: "cg_account.rs CgEnterGame::encode",
            fields: vec![("header", int(10))],
            bytes: CgEnterGame::new().encode(),
        },
        Golden {
            name: "TPacketCGClientVersion2",
            codec: "cg_client_version.rs CgClientVersion::encode (HEADER_CG_CLIENT_VERSION2)",
            fields: vec![
                ("header", int(241)),
                (
                    "filename",
                    V::Bytes(field::<33>(b"metin2client.exe").to_vec()),
                ),
                ("timestamp", V::Bytes(field::<33>(b"1215955205").to_vec())),
            ],
            bytes: CgClientVersion::new(
                CgClientVersionHeader::Version2,
                field(b"metin2client.exe"),
                field(b"1215955205"),
            )
            .encode(),
        },
    ]
}

fn golden_json() -> Result<String, fmt::Error> {
    let mut records = handshake_records();
    records.extend(auth_records());
    records.extend(select_records());
    records.extend(main_character_records());
    records.extend(loading_records());
    let mut out = String::from(
        "{\n\"source\": \"crates/protocol/src/net_records_golden.rs\",\n\"records\": [\n",
    );
    for (at, record) in records.iter().enumerate() {
        if at > 0 {
            out.push_str(",\n");
        }
        write!(
            out,
            "{{\"name\": \"{}\", \"codec\": \"{}\", \"size\": {}, \"hex\": \"{}\", \"fields\": ",
            record.name,
            record.codec,
            record.bytes.len(),
            hex(&record.bytes)
        )?;
        write_obj(&mut out, &record.fields)?;
        out.push('}');
    }
    out.push_str("\n]\n}\n");
    Ok(out)
}

#[test]
fn godot_net_records_golden_file_matches_the_codecs() {
    let path = concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/../../godot_client/tests/golden/net_records.json"
    );
    let expected = golden_json().expect("format the golden file");
    if std::env::var_os("PRODOMO_BLESS_NET_RECORDS").is_some() {
        std::fs::write(path, &expected).expect("write the golden file");
    }
    let actual = std::fs::read_to_string(path).expect("read the golden file");
    assert!(
        actual == expected,
        "{path} differs from the codecs; expected:\n{expected}"
    );
}
