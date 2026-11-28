#pragma once

#include <cstdint>
#include <string>
#include <vector>

namespace m2 {

struct Vec2 { float x = 0.0f, y = 0.0f; };
struct Vec3 { float x = 0.0f, y = 0.0f, z = 0.0f; };
struct Quat { float x = 0.0f, y = 0.0f, z = 0.0f, w = 1.0f; };

// Metin2 RH Z-up (100 units = 1m) -> Godot RH Y-up (1 unit = 1m)
// Pure proper rotation Rx(-90 deg), det = +1: (x, y, z) -> (x, z, -y) * 0.01
static constexpr float M2_SCALE = 0.01f;

inline Vec3 m2_pos_to_godot(float x, float y, float z) {
    return { x * M2_SCALE, z * M2_SCALE, -y * M2_SCALE };
}
inline Vec3 m2_dir_to_godot(float x, float y, float z) {
    return { x, z, -y };
}
// Conjugate quaternion by Rx(-90): q' = Rx(-90) * q * Rx(+90) => (qx, qz, -qy, qw)
inline Quat m2_quat_to_godot(float x, float y, float z, float w) {
    return { x, z, -y, w };
}

// --- LZO & TEA ---
uint32_t crc32_buf(const uint8_t* data, size_t len);
void tea_encrypt_buf(uint32_t* dest, const uint32_t* src, const uint32_t key[4], size_t size_bytes);
void tea_decrypt_buf(uint32_t* dest, const uint32_t* src, const uint32_t key[4], size_t size_bytes);
void build_myevan_decrypt_key(const uint32_t client_key[4], uint32_t out_decrypt_key[4]);
bool lzo1x_decompress_safe(const uint8_t* in, size_t in_len, uint8_t* out, size_t& out_len);
bool decode_mcoz(const uint8_t* raw, size_t raw_len, const uint32_t key[4], std::vector<uint8_t>& out);

// --- EterPack VFS ---
class EterPackVFS {
public:
    int init_packs(const std::string& pack_dir);
    bool file_exists(const std::string& path) const;
    bool read_file(const std::string& path, std::vector<uint8_t>& out) const;
    std::vector<std::string> list_files(const std::string& prefix, const std::string& ext) const;
    static std::string normalize_path(const std::string& p);

private:
    struct PackEntry {
        int pack_idx = -1;
        uint32_t data_pos = 0;
        uint32_t data_size = 0;
        uint32_t real_size = 0;
        uint8_t comp_type = 0;
        std::string canonical_path;
    };
    struct PackFile {
        std::string name;
        std::string data_path;
    };
    std::string pack_dir_;
    std::string client_root_dir_;
    std::vector<PackFile> packs_;
    std::vector<PackEntry> entries_;
    // Hash maps are implemented in eter_pack.cpp via pimpl or inline members;
    // keep lookup indices here for simplicity.
    void* index_impl_ = nullptr;

public:
    EterPackVFS();
    ~EterPackVFS();
    EterPackVFS(const EterPackVFS&) = delete;
    EterPackVFS& operator=(const EterPackVFS&) = delete;
};

// --- Item & Mob Proto ---
struct ItemProtoEntry {
    uint32_t vnum = 0;
    uint32_t vnum_range = 0;
    std::string name;
    std::string locale_name;
    uint8_t type = 0, subtype = 0, weight = 0, size = 1;
    uint32_t antiflags = 0, flags = 0, wearflags = 0, immuneflag = 0;
    uint32_t buy_price = 0, sell_price = 0;
    uint8_t limit_types[2] = {};
    int32_t limit_values[2] = {};
    uint8_t apply_types[3] = {};
    int32_t apply_values[3] = {};
    int32_t values[6] = {};
    int32_t sockets[3] = {};
    uint32_t refined_vnum = 0;
    uint16_t refine_set = 0;
    uint8_t magic_pct = 0, specular = 0, gain_socket_pct = 0;
};

struct MobProtoEntry {
    uint32_t vnum = 0;
    std::string name;
    std::string locale_name;
    uint8_t type = 0, rank = 0, battle_type = 0, level = 0, size = 0;
    uint32_t gold_min = 0, gold_max = 0, exp = 0, max_hp = 0;
    uint8_t regen_cycle = 0, regen_percent = 0;
    uint16_t def = 0;
    uint32_t ai_flag = 0, race_flag = 0, immune_flag = 0;
    uint8_t st = 0, dx = 0, ht = 0, iq = 0;
    uint32_t damage_min = 0, damage_max = 0;
    int16_t attack_speed = 100, move_speed = 100;
    uint8_t aggressive_hp_pct = 0;
    uint16_t aggressive_sight = 0, attack_range = 175;
    uint32_t drop_item_vnum = 0;
    uint8_t mount_capacity = 0, on_click = 0, empire = 0;
    std::string folder;
    float dam_multiply = 1.0f;
};

bool parse_item_proto(const uint8_t* data, size_t len, std::vector<ItemProtoEntry>& out);
bool parse_mob_proto(const uint8_t* data, size_t len, std::vector<MobProtoEntry>& out);

// --- Image Decoding (DDS DXT1/3/5 + uncompressed + TGA) ---
struct DecodedImage {
    int width = 0;
    int height = 0;
    std::vector<uint8_t> rgba; // RGBA8
};
bool decode_image_rgba(const uint8_t* data, size_t len, const std::string& ext, bool color_key_magenta, DecodedImage& out);

// --- EffectMesh (.mde) & Building Collision (.mdatr) ---
struct MdeFrame {
    float visibility = 1.0f;
    std::vector<Vec3> positions;
    std::vector<Vec2> uvs;
    std::vector<int32_t> indices;
};
struct MdeGeom {
    std::string object_name;
    std::string diffuse_map;
    std::vector<MdeFrame> frames;
};
struct MdeData {
    int frame_count = 0;
    std::vector<MdeGeom> geoms;
};
bool parse_mde(const uint8_t* data, size_t len, MdeData& out);

struct MdatrCollision {
    int type = 0; // 0=plane,1=box,2=sphere,3=cylinder,4=aabb,5=obb
    Vec3 position;
    Vec3 dimensions; // or normal/extents
    Quat rotation;
    float radius = 0.0f;
};
struct MdatrData {
    std::vector<MdatrCollision> collisions;
    std::vector<Vec3> height_verts; // triangles in Godot space
};
bool parse_mdatr(const uint8_t* data, size_t len, MdatrData& out);

// --- Granny2 (.gr2) ---
bool gr2_decompress_oodle1(const uint8_t* cbuf, uint32_t csize, uint32_t stop0, uint32_t stop1, uint32_t dsize, uint8_t* dbuf);
bool gr2_decompress_bitknit(const uint8_t* cbuf, uint32_t csize, uint32_t dsize, uint8_t* dbuf);

struct Gr2Bone {
    std::string name;
    int32_t parent_index = -1;
    Vec3 pos;
    Quat rot;
    Vec3 scale = {1.0f, 1.0f, 1.0f};
    float inv_world[16] = {}; // column-major or row-major 4x4 in Godot space (row-major 4x4)
};

struct Gr2Skeleton {
    std::string name;
    std::vector<Gr2Bone> bones;
};

struct Gr2Material {
    std::string name;
    std::string diffuse_texture;
    std::string opacity_texture;
    bool two_sided = false;
    bool is_blend = false;
};

struct Gr2TriGroup {
    int32_t material_index = 0;
    int32_t tri_first = 0;
    int32_t tri_count = 0;
};

struct Gr2Mesh {
    std::string name;
    bool is_rigid = true;
    bool two_sided = false;
    std::vector<Vec3> positions;
    std::vector<Vec3> normals;
    std::vector<Vec2> uvs;
    std::vector<int32_t> bone_indices;  // 4 per vertex if !is_rigid
    std::vector<float> bone_weights;    // 4 per vertex if !is_rigid
    std::vector<int32_t> indices;       // 3 per triangle
    std::vector<std::string> bone_names;
    std::vector<Gr2TriGroup> groups;
    std::vector<Gr2Material> materials;
};

struct Gr2AnimTrack {
    std::string bone_name;
    std::vector<float> times;
    std::vector<Vec3> positions;
    std::vector<Quat> rotations;
    std::vector<Vec3> scales;
};

struct Gr2Animation {
    std::string name;
    float duration = 0.0f;
    float time_step = 1.0f / 30.0f;
    std::vector<Gr2AnimTrack> tracks;
};

struct Gr2File {
    std::vector<Gr2Skeleton> skeletons;
    std::vector<Gr2Mesh> meshes;
    std::vector<Gr2Animation> animations;
};

bool parse_gr2(const uint8_t* data, size_t len, Gr2File& out, std::string& err_msg);

// --- SpeedTree (.spt) ---
struct SimpleMesh {
    std::vector<Vec3> positions;
    std::vector<Vec3> normals;
    std::vector<Vec2> uvs;
    std::vector<int32_t> indices;
    std::vector<uint8_t> colors; // optional RGBA8 per vertex
};

struct SptTreeData {
    std::string branch_texture;
    std::string composite_texture;
    float height_m = 6.0f;
    float radius_m = 2.5f;
    SimpleMesh branch_mesh;
    SimpleMesh leaf_mesh;
};
bool parse_spt(const uint8_t* data, size_t len, const std::string& base_dir, SptTreeData& out);

// --- PRTerrainLib Chunk ---
struct TerrainChunkData {
    int cx = 0, cy = 0;
    std::vector<float> heights;       // 129*129 heights in Godot meters (Y)
    std::vector<uint8_t> attrs;       // 256*256 attribute flags
    std::vector<int32_t> active_layers; // texture indices (1-based) present
    // Splat map 256x256: up to 4 top layers per pixel (indices R,G,B,A and normalized weights R,G,B,A)
    std::vector<uint8_t> splat_indices_rgba; // 256*256*4
    std::vector<uint8_t> splat_weights_rgba; // 256*256*4
    SimpleMesh terrain_mesh;
    SimpleMesh water_mesh;
    std::vector<float> water_heights; // 128*128 water Y in meters (-10000 if no water)
};

bool build_terrain_chunk(
    const uint8_t* height_raw, size_t height_len,
    const uint8_t* tile_raw, size_t tile_len,
    const uint8_t* attr_raw, size_t attr_len,
    const uint8_t* water_raw, size_t water_len,
    const uint8_t* shadow_raw, size_t shadow_len,
    float height_scale, int cx, int cy,
    TerrainChunkData& out);

bool build_terrain_chunk_modern(
    const uint8_t* height_png, size_t height_len,
    const uint8_t* tile_png, size_t tile_len,
    const uint8_t* attr_png, size_t attr_len,
    const uint8_t* water_png, size_t water_len,
    const std::vector<int32_t>& water_heights_raw,
    const uint8_t* shadow_png, size_t shadow_len,
    float height_scale, int32_t cx, int32_t cy,
    TerrainChunkData& out);

} // namespace m2
