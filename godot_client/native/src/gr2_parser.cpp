#include "metin2_types.h"

#include <algorithm>
#include <cmath>
#include <cctype>
#include <cstdint>
#include <cstring>
#include <limits>
#include <memory>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace m2 {
namespace {

template <typename T>
inline T clamp_val(T v, T lo, T hi) {
    return (v < lo) ? lo : ((v > hi) ? hi : v);
}

// ============================================================================
// Safe little-endian binary helpers (no UB, no unaligned casts)
// ============================================================================

inline uint8_t rd_u8(const uint8_t* p) { return p[0]; }
inline int8_t rd_i8(const uint8_t* p) { return static_cast<int8_t>(p[0]); }

inline uint16_t rd_u16(const uint8_t* p) {
    return static_cast<uint16_t>(p[0]) | (static_cast<uint16_t>(p[1]) << 8);
}

inline int16_t rd_i16(const uint8_t* p) {
    return static_cast<int16_t>(rd_u16(p));
}

inline uint32_t rd_u32(const uint8_t* p) {
    return static_cast<uint32_t>(p[0]) |
           (static_cast<uint32_t>(p[1]) << 8) |
           (static_cast<uint32_t>(p[2]) << 16) |
           (static_cast<uint32_t>(p[3]) << 24);
}

inline int32_t rd_i32(const uint8_t* p) {
    return static_cast<int32_t>(rd_u32(p));
}

inline float rd_f32(const uint8_t* p) {
    uint32_t u = rd_u32(p);
    float f = 0.0f;
    std::memcpy(&f, &u, sizeof(f));
    return f;
}

inline float u16_trunc_to_f32(uint16_t hi) {
    uint32_t u = static_cast<uint32_t>(hi) << 16;
    float f = 0.0f;
    std::memcpy(&f, &u, sizeof(f));
    return f;
}

inline float half_to_float(uint16_t h) {
    uint32_t sign = (static_cast<uint32_t>(h & 0x8000u)) << 16;
    uint32_t exp = (h >> 10) & 0x1Fu;
    uint32_t mant = h & 0x03FFu;
    uint32_t bits = 0;

    if (exp == 0) {
        if (mant == 0) {
            bits = sign;
        } else {
            // Subnormal half -> normalize
            exp = 1;
            while ((mant & 0x0400u) == 0) {
                mant <<= 1;
                --exp;
            }
            mant &= 0x03FFu;
            bits = sign | ((exp + (127u - 15u)) << 23) | (mant << 13);
        }
    } else if (exp == 31u) {
        bits = sign | 0x7F800000u | (mant << 13);
    } else {
        bits = sign | ((exp + (127u - 15u)) << 23) | (mant << 13);
    }

    float f = 0.0f;
    std::memcpy(&f, &bits, sizeof(f));
    return f;
}

inline bool iequals(const std::string& a, const char* b) {
    size_t i = 0;
    while (i < a.size() && b[i] != '\0') {
        if (std::tolower(static_cast<unsigned char>(a[i])) !=
            std::tolower(static_cast<unsigned char>(b[i]))) {
            return false;
        }
        ++i;
    }
    return i == a.size() && b[i] == '\0';
}

inline bool istarts_with(const std::string& s, const char* prefix) {
    size_t i = 0;
    while (prefix[i] != '\0') {
        if (i >= s.size()) return false;
        if (std::tolower(static_cast<unsigned char>(s[i])) !=
            std::tolower(static_cast<unsigned char>(prefix[i]))) {
            return false;
        }
        ++i;
    }
    return true;
}

inline bool icontains(const std::string& s, const char* needle) {
    size_t nlen = std::strlen(needle);
    if (nlen == 0) return true;
    if (nlen > s.size()) return false;
    for (size_t i = 0; i + nlen <= s.size(); ++i) {
        bool ok = true;
        for (size_t j = 0; j < nlen; ++j) {
            if (std::tolower(static_cast<unsigned char>(s[i + j])) !=
                std::tolower(static_cast<unsigned char>(needle[j]))) {
                ok = false;
                break;
            }
        }
        if (ok) return true;
    }
    return false;
}

inline Quat normalize_quat(Quat q) {
    float len2 = q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w;
    if (len2 > 1e-12f) {
        float inv = 1.0f / std::sqrt(len2);
        q.x *= inv;
        q.y *= inv;
        q.z *= inv;
        q.w *= inv;
    } else {
        q = {0.0f, 0.0f, 0.0f, 1.0f};
    }
    return q;
}

inline Vec3 normalize_vec3(Vec3 v) {
    float len2 = v.x * v.x + v.y * v.y + v.z * v.z;
    if (len2 > 1e-12f) {
        float inv = 1.0f / std::sqrt(len2);
        v.x *= inv;
        v.y *= inv;
        v.z *= inv;
    } else {
        v = {0.0f, 1.0f, 0.0f};
    }
    return v;
}

// ============================================================================
// GR2 Magic signatures
// ============================================================================

struct MagicInfo {
    uint8_t bytes[16];
    uint32_t ptr_size; // 4 or 8
    bool is_v7;
};

static constexpr MagicInfo kGr2Magics[] = {
    // v6 32-bit LE
    {{0xb8, 0x67, 0xb0, 0xca, 0xf8, 0x6d, 0xb1, 0x0f,
      0x84, 0x72, 0x8c, 0x7e, 0x5e, 0x19, 0x00, 0x1e}, 4, false},
    // v7 32-bit LE
    {{0x29, 0xde, 0x6c, 0xc0, 0xba, 0xa4, 0x53, 0x2b,
      0x25, 0xf5, 0xb7, 0xa5, 0xf6, 0x66, 0xe2, 0xee}, 4, true},
    // v7 64-bit LE
    {{0xe5, 0x9b, 0x49, 0x5e, 0x6f, 0x63, 0x1f, 0x14,
      0x1e, 0x13, 0xeb, 0xa9, 0x90, 0xbe, 0xed, 0xc4}, 8, true},
    // v7 32-bit LE alt (Granny 2.9/2.11)
    {{0x29, 0x75, 0x31, 0x82, 0x0b, 0x02, 0x11, 0xca,
      0x0a, 0x1a, 0xb4, 0x7c, 0x9a, 0x25, 0xa7, 0x5e}, 4, true},
    // v7 64-bit LE alt (Granny 2.9/2.11)
    {{0xb5, 0x95, 0x11, 0x0e, 0x4b, 0xb5, 0xa5, 0x6a,
      0x50, 0x28, 0x28, 0x00, 0x04, 0x30, 0x3b, 0x52}, 8, true},
};

// ============================================================================
// Granny2 Member Types (from granny2.11.8.0.h)
// ============================================================================

enum MemberType : int32_t {
    MT_End = 0,
    MT_Inline = 1,
    MT_Reference = 2,
    MT_ReferenceToArray = 3,
    MT_ArrayOfReferences = 4,
    MT_VariantReference = 5,
    MT_Unsupported = 6,
    MT_ReferenceToVariantArray = 7,
    MT_String = 8,
    MT_Transform = 9,
    MT_Real32 = 10,
    MT_Int8 = 11,
    MT_UInt8 = 12,
    MT_BinormalInt8 = 13,
    MT_NormalUInt8 = 14,
    MT_Int16 = 15,
    MT_UInt16 = 16,
    MT_BinormalInt16 = 17,
    MT_NormalUInt16 = 18,
    MT_Int32 = 19,
    MT_UInt32 = 20,
    MT_Real16 = 21,
    MT_EmptyReference = 22,
};

struct Ref {
    uint32_t sec = 0;
    uint32_t off = 0;
    bool valid = false;

    uint64_t key() const {
        return (static_cast<uint64_t>(sec) << 32) | static_cast<uint64_t>(off);
    }
};

struct SectionBuf {
    std::vector<uint8_t> data; // allocated as logical_size + 64 zeroed
    uint32_t logical_size = 0;
    std::unordered_map<uint32_t, Ref> relocs;
};

struct MemberDef {
    int32_t type = 0;
    std::string name;
    Ref ref_type;
    uint32_t array_width = 1; // 0 in file => 1
    uint32_t byte_offset = 0;
    uint32_t byte_size = 0;
};

struct StructType {
    std::vector<MemberDef> members;
    uint32_t total_size = 0;

    const MemberDef* find(const char* name) const {
        for (const auto& m : members) {
            if (m.name == name) return &m;
        }
        return nullptr;
    }

    const MemberDef* find_icase(const char* name) const {
        for (const auto& m : members) {
            if (iequals(m.name, name)) return &m;
        }
        return nullptr;
    }
};

struct Gr2Transform {
    uint32_t flags = 0;
    float pos[3] = {0.0f, 0.0f, 0.0f};
    float rot[4] = {0.0f, 0.0f, 0.0f, 1.0f};
    float scale_shear[9] = {
        1.0f, 0.0f, 0.0f,
        0.0f, 1.0f, 0.0f,
        0.0f, 0.0f, 1.0f
    };
};

// ============================================================================
// GR2 Reader Context (safe section + relocation + type-tree access)
// ============================================================================

class Gr2Reader {
public:
    uint32_t ptr_size = 4;
    bool pack8 = false; // Granny2 normally uses #pragma pack(4); auto-detected if 64-bit aligned
    std::vector<SectionBuf> sections;
    std::unordered_map<uint64_t, std::shared_ptr<StructType>> type_cache;

    bool valid_range(uint32_t sec, uint32_t off, uint32_t bytes) const {
        if (sec >= sections.size()) return false;
        const auto& s = sections[sec];
        if (off > s.logical_size) return false;
        if (bytes > s.logical_size - off) return false;
        return true;
    }

    const uint8_t* ptr_at(uint32_t sec, uint32_t off, uint32_t bytes) const {
        if (!valid_range(sec, off, bytes)) return nullptr;
        return sections[sec].data.data() + off;
    }

    const uint8_t* ptr_at(Ref r, uint32_t bytes) const {
        if (!r.valid) return nullptr;
        return ptr_at(r.sec, r.off, bytes);
    }

    Ref lookup_reloc(uint32_t sec, uint32_t off) const {
        if (sec >= sections.size()) return {};
        const auto& m = sections[sec].relocs;
        auto it = m.find(off);
        if (it == m.end()) return {};
        return it->second;
    }

    // Look up pointer after an int32 count field (handles both pack(4) at +4 and pack(8) at +8).
    Ref lookup_array_ptr(uint32_t sec, uint32_t count_off) const {
        uint32_t primary = pack8 ? (count_off + 8u) : (count_off + 4u);
        Ref r = lookup_reloc(sec, primary);
        if (r.valid) return r;
        if (ptr_size == 8u) {
            uint32_t alt = pack8 ? (count_off + 4u) : (count_off + 8u);
            return lookup_reloc(sec, alt);
        }
        return {};
    }

    std::string read_cstring(Ref r) const {
        if (!r.valid || r.sec >= sections.size()) return {};
        const auto& s = sections[r.sec];
        if (r.off >= s.logical_size) return {};
        const uint8_t* base = s.data.data() + r.off;
        uint32_t max_len = s.logical_size - r.off;
        uint32_t len = 0;
        while (len < max_len && base[len] != 0) {
            ++len;
        }
        return std::string(reinterpret_cast<const char*>(base), len);
    }

    std::string read_string_ptr_at(uint32_t sec, uint32_t off) const {
        Ref target = lookup_reloc(sec, off);
        if (!target.valid) return {};
        return read_cstring(target);
    }

    uint32_t count_ptr_pair_size() const {
        return (pack8 ? 8u : 4u) + ptr_size;
    }

    uint32_t type_def_stride() const {
        if (ptr_size == 4u) return 32u;
        return pack8 ? 48u : 44u;
    }

    void detect_64bit_packing(Ref root_type_ref) {
        pack8 = false;
        if (ptr_size != 8u || !root_type_ref.valid) return;
        // First member of granny_file_info has a non-null Name pointer.
        // Under pack(4), Name is at +4; under 8-byte alignment, Name is at +8.
        Ref at4 = lookup_reloc(root_type_ref.sec, root_type_ref.off + 4u);
        Ref at8 = lookup_reloc(root_type_ref.sec, root_type_ref.off + 8u);
        if (!at4.valid && at8.valid) {
            pack8 = true;
        }
    }

    uint32_t member_elem_size(int32_t mt, Ref ref_type, int depth) {
        switch (mt) {
            case MT_End:
                return 0;
            case MT_Inline: {
                auto st = parse_type(ref_type, depth + 1);
                return st ? st->total_size : 0u;
            }
            case MT_Reference:
            case MT_String:
            case MT_EmptyReference:
            case MT_Unsupported:
                return ptr_size;
            case MT_ReferenceToArray:
            case MT_ArrayOfReferences:
                return count_ptr_pair_size();
            case MT_VariantReference:
                return ptr_size * 2u;
            case MT_ReferenceToVariantArray:
                return ptr_size + count_ptr_pair_size();
            case MT_Transform:
                return 68u; // uint32 flags + float[3] + float[4] + float[9]
            case MT_Real32:
            case MT_Int32:
            case MT_UInt32:
                return 4u;
            case MT_Int8:
            case MT_UInt8:
            case MT_BinormalInt8:
            case MT_NormalUInt8:
                return 1u;
            case MT_Int16:
            case MT_UInt16:
            case MT_BinormalInt16:
            case MT_NormalUInt16:
            case MT_Real16:
                return 2u;
            default:
                return 0u;
        }
    }

    std::shared_ptr<StructType> parse_type(Ref type_ref, int depth = 0) {
        if (!type_ref.valid || depth > 32) return nullptr;

        uint64_t key = type_ref.key();
        auto it = type_cache.find(key);
        if (it != type_cache.end()) return it->second;

        auto st = std::make_shared<StructType>();
        // Insert early to guard against self-referential cycles
        type_cache[key] = st;

        const uint32_t stride = type_def_stride();
        const uint32_t off_name = (ptr_size == 8u && pack8) ? 8u : 4u;
        const uint32_t off_ref_type = off_name + ptr_size;
        const uint32_t off_array_width = off_ref_type + ptr_size;

        uint32_t cur_def_off = type_ref.off;
        uint32_t struct_byte_off = 0;

        for (int idx = 0; idx < 512; ++idx) {
            const uint8_t* p = ptr_at(type_ref.sec, cur_def_off, stride);
            if (!p) break;

            int32_t mt = rd_i32(p);
            if (mt == MT_End) break;
            if (mt < 0 || mt > MT_EmptyReference) break;

            MemberDef m;
            m.type = mt;
            m.name = read_string_ptr_at(type_ref.sec, cur_def_off + off_name);
            m.ref_type = lookup_reloc(type_ref.sec, cur_def_off + off_ref_type);
            int32_t aw = rd_i32(p + off_array_width);
            m.array_width = (aw > 0) ? static_cast<uint32_t>(aw) : 1u;
            if (m.array_width > 65536u) m.array_width = 1u;

            uint32_t elem_sz = member_elem_size(mt, m.ref_type, depth);
            m.byte_offset = struct_byte_off;
            m.byte_size = elem_sz * m.array_width;
            struct_byte_off += m.byte_size;

            st->members.push_back(std::move(m));

            if (cur_def_off > std::numeric_limits<uint32_t>::max() - stride) break;
            cur_def_off += stride;
        }

        st->total_size = struct_byte_off;
        return st;
    }

    // ---- Typed member accessors ----

    std::string get_string(Ref obj, const StructType& st, const char* name) const {
        const MemberDef* m = st.find(name);
        if (!m || m->type != MT_String) return {};
        return read_string_ptr_at(obj.sec, obj.off + m->byte_offset);
    }

    int32_t get_int32(Ref obj, const StructType& st, const char* name, int32_t def_val = 0) const {
        const MemberDef* m = st.find(name);
        if (!m) return def_val;
        const uint8_t* p = ptr_at(obj.sec, obj.off + m->byte_offset, m->byte_size);
        if (!p) return def_val;
        switch (m->type) {
            case MT_Int32: return rd_i32(p);
            case MT_UInt32: return static_cast<int32_t>(rd_u32(p));
            case MT_Int16: return static_cast<int32_t>(rd_i16(p));
            case MT_UInt16: return static_cast<int32_t>(rd_u16(p));
            case MT_Int8: return static_cast<int32_t>(rd_i8(p));
            case MT_UInt8: return static_cast<int32_t>(rd_u8(p));
            case MT_Real32: return static_cast<int32_t>(rd_f32(p));
            default: return def_val;
        }
    }

    uint32_t get_uint32(Ref obj, const StructType& st, const char* name, uint32_t def_val = 0) const {
        const MemberDef* m = st.find(name);
        if (!m) return def_val;
        const uint8_t* p = ptr_at(obj.sec, obj.off + m->byte_offset, m->byte_size);
        if (!p) return def_val;
        switch (m->type) {
            case MT_UInt32: return rd_u32(p);
            case MT_Int32: return static_cast<uint32_t>(rd_i32(p));
            case MT_UInt16: return static_cast<uint32_t>(rd_u16(p));
            case MT_Int16: return static_cast<uint32_t>(rd_i16(p));
            case MT_UInt8: return static_cast<uint32_t>(rd_u8(p));
            case MT_Int8: return static_cast<uint32_t>(rd_i8(p));
            default: return def_val;
        }
    }

    float get_float(Ref obj, const StructType& st, const char* name, float def_val = 0.0f) const {
        const MemberDef* m = st.find(name);
        if (!m) return def_val;
        const uint8_t* p = ptr_at(obj.sec, obj.off + m->byte_offset, m->byte_size);
        if (!p) return def_val;
        switch (m->type) {
            case MT_Real32: return rd_f32(p);
            case MT_Real16: return half_to_float(rd_u16(p));
            case MT_Int32: return static_cast<float>(rd_i32(p));
            case MT_UInt32: return static_cast<float>(rd_u32(p));
            default: return def_val;
        }
    }

    bool get_float_array(Ref obj, const StructType& st, const char* name, float* dst, uint32_t max_count) const {
        const MemberDef* m = st.find(name);
        if (!m || m->type != MT_Real32) return false;
        uint32_t n = std::min(m->array_width, max_count);
        const uint8_t* p = ptr_at(obj.sec, obj.off + m->byte_offset, n * 4u);
        if (!p) return false;
        for (uint32_t i = 0; i < n; ++i) {
            dst[i] = rd_f32(p + i * 4u);
        }
        return true;
    }

    bool get_transform(Ref obj, const StructType& st, const char* name, Gr2Transform& out) const {
        const MemberDef* m = st.find(name);
        if (!m || m->type != MT_Transform) return false;
        const uint8_t* p = ptr_at(obj.sec, obj.off + m->byte_offset, 68u);
        if (!p) return false;
        out.flags = rd_u32(p);
        for (int i = 0; i < 3; ++i) out.pos[i] = rd_f32(p + 4u + i * 4u);
        for (int i = 0; i < 4; ++i) out.rot[i] = rd_f32(p + 16u + i * 4u);
        for (int i = 0; i < 9; ++i) out.scale_shear[i] = rd_f32(p + 32u + i * 4u);
        return true;
    }

    bool get_ref(Ref obj, const StructType& st, const char* name, Ref& out_obj, std::shared_ptr<StructType>& out_type) {
        const MemberDef* m = st.find(name);
        if (!m || m->type != MT_Reference) return false;
        out_obj = lookup_reloc(obj.sec, obj.off + m->byte_offset);
        if (!out_obj.valid) return false;
        out_type = parse_type(m->ref_type);
        return out_type != nullptr;
    }

    bool get_ref_array(Ref obj, const StructType& st, const char* name,
                       uint32_t& out_count, Ref& out_data, std::shared_ptr<StructType>& out_elem_type) {
        const MemberDef* m = st.find(name);
        if (!m || m->type != MT_ReferenceToArray) return false;
        uint32_t field_off = obj.off + m->byte_offset;
        const uint8_t* p = ptr_at(obj.sec, field_off, 4u);
        if (!p) return false;
        int32_t cnt = rd_i32(p);
        if (cnt <= 0) return false;
        Ref arr = lookup_array_ptr(obj.sec, field_off);
        if (!arr.valid) return false;
        out_count = static_cast<uint32_t>(cnt);
        out_data = arr;
        out_elem_type = parse_type(m->ref_type);
        return true;
    }

    // Read a primitive array stored as ReferenceToArray (e.g. Knots, Controls, Indices)
    bool get_prim_array_info(Ref obj, const StructType& st, const char* name,
                             uint32_t& out_count, Ref& out_data, int32_t& out_prim_type) {
        const MemberDef* m = st.find(name);
        if (!m || m->type != MT_ReferenceToArray) return false;
        uint32_t field_off = obj.off + m->byte_offset;
        const uint8_t* p = ptr_at(obj.sec, field_off, 4u);
        if (!p) return false;
        int32_t cnt = rd_i32(p);
        if (cnt <= 0) return false;
        Ref arr = lookup_array_ptr(obj.sec, field_off);
        if (!arr.valid) return false;
        auto et = parse_type(m->ref_type);
        if (!et || et->members.empty()) return false;
        out_count = static_cast<uint32_t>(cnt);
        out_data = arr;
        out_prim_type = et->members[0].type;
        return true;
    }

    bool get_array_of_refs(Ref obj, const StructType& st, const char* name,
                           std::vector<Ref>& out_refs, std::shared_ptr<StructType>& out_elem_type) {
        out_refs.clear();
        const MemberDef* m = st.find(name);
        if (!m || m->type != MT_ArrayOfReferences) return false;
        uint32_t field_off = obj.off + m->byte_offset;
        const uint8_t* p = ptr_at(obj.sec, field_off, 4u);
        if (!p) return false;
        int32_t cnt = rd_i32(p);
        if (cnt <= 0 || cnt > 1000000) return false;
        Ref ptr_arr = lookup_array_ptr(obj.sec, field_off);
        if (!ptr_arr.valid) return false;
        out_elem_type = parse_type(m->ref_type);
        if (!out_elem_type) return false;

        out_refs.reserve(static_cast<size_t>(cnt));
        for (int32_t i = 0; i < cnt; ++i) {
            uint32_t entry_off = ptr_arr.off + static_cast<uint32_t>(i) * ptr_size;
            out_refs.push_back(lookup_reloc(ptr_arr.sec, entry_off));
        }
        return true;
    }

    bool get_variant(Ref obj, const StructType& st, const char* name,
                     Ref& out_obj, std::shared_ptr<StructType>& out_type) {
        const MemberDef* m = st.find(name);
        if (!m || m->type != MT_VariantReference) return false;
        uint32_t field_off = obj.off + m->byte_offset;
        Ref type_ref = lookup_reloc(obj.sec, field_off);
        Ref obj_ref = lookup_reloc(obj.sec, field_off + ptr_size);
        if (!type_ref.valid || !obj_ref.valid) return false;
        out_type = parse_type(type_ref);
        if (!out_type) return false;
        out_obj = obj_ref;
        return true;
    }

    bool get_variant_array(Ref obj, const StructType& st, const char* name,
                           uint32_t& out_count, Ref& out_data, std::shared_ptr<StructType>& out_elem_type) {
        const MemberDef* m = st.find(name);
        if (!m || m->type != MT_ReferenceToVariantArray) return false;
        uint32_t field_off = obj.off + m->byte_offset;
        Ref type_ref = lookup_reloc(obj.sec, field_off);
        uint32_t count_off = field_off + ptr_size;
        const uint8_t* p = ptr_at(obj.sec, count_off, 4u);
        if (!p || !type_ref.valid) return false;
        int32_t cnt = rd_i32(p);
        if (cnt <= 0) return false;
        Ref arr = lookup_array_ptr(obj.sec, count_off);
        if (!arr.valid) return false;
        out_elem_type = parse_type(type_ref);
        if (!out_elem_type) return false;
        out_count = static_cast<uint32_t>(cnt);
        out_data = arr;
        return true;
    }
};

// ============================================================================
// Coordinate Conversion Helpers
// ============================================================================

// Convert Granny2 row-vector 4x4 InverseWorld matrix (Metin2 RH Z-up, cm)
// to Godot row-major 4x4 affine matrix [B | o; 0 0 0 1] (Godot RH Y-up, m):
//   A = M_grn[0..2][0..2]^T, t = M_grn[3][0..2]
//   B = R * A * R^T, o = 0.01 * R * t, where R = Rx(-90 deg) = [[1,0,0],[0,0,1],[0,-1,0]]
void convert_inv_world_4x4(const float m_in[16], float m_out[16]) {
    // Check if matrix is all zeros -> emit identity
    bool all_zero = true;
    for (int i = 0; i < 16; ++i) {
        if (std::fabs(m_in[i]) > 1e-12f) {
            all_zero = false;
            break;
        }
    }
    if (all_zero) {
        for (int i = 0; i < 16; ++i) m_out[i] = 0.0f;
        m_out[0] = m_out[5] = m_out[10] = m_out[15] = 1.0f;
        return;
    }

    // Column-vector linear 3x3 A[r][c] = m_in[c*4 + r]
    float A[3][3];
    for (int r = 0; r < 3; ++r) {
        for (int c = 0; c < 3; ++c) {
            A[r][c] = m_in[c * 4 + r];
        }
    }

    // R = [[1, 0, 0], [0, 0, 1], [0, -1, 0]]
    // (R * A)[0] = A[0], (R * A)[1] = A[2], (R * A)[2] = -A[1]
    float RA[3][3];
    for (int c = 0; c < 3; ++c) {
        RA[0][c] = A[0][c];
        RA[1][c] = A[2][c];
        RA[2][c] = -A[1][c];
    }

    // B = (R * A) * R^T: col 0 = col 0, col 1 = col 2, col 2 = -col 1
    float B[3][3];
    for (int r = 0; r < 3; ++r) {
        B[r][0] = RA[r][0];
        B[r][1] = RA[r][2];
        B[r][2] = -RA[r][1];
    }

    // Translation from row 3 of row-vector matrix: (m_in[12], m_in[13], m_in[14])
    Vec3 o = m2_pos_to_godot(m_in[12], m_in[13], m_in[14]);

    m_out[0]  = B[0][0]; m_out[1]  = B[0][1]; m_out[2]  = B[0][2]; m_out[3]  = o.x;
    m_out[4]  = B[1][0]; m_out[5]  = B[1][1]; m_out[6]  = B[1][2]; m_out[7]  = o.y;
    m_out[8]  = B[2][0]; m_out[9]  = B[2][1]; m_out[10] = B[2][2]; m_out[11] = o.z;
    m_out[12] = 0.0f;    m_out[13] = 0.0f;    m_out[14] = 0.0f;    m_out[15] = 1.0f;
}

// ============================================================================
// Skeleton Extraction
// ============================================================================

void extract_skeleton(Gr2Reader& r, Ref skel_ref, const StructType& skel_type, Gr2Skeleton& out) {
    out.name = r.get_string(skel_ref, skel_type, "Name");

    uint32_t bone_count = 0;
    Ref bones_ref;
    std::shared_ptr<StructType> bone_type;
    if (!r.get_ref_array(skel_ref, skel_type, "Bones", bone_count, bones_ref, bone_type) || !bone_type) {
        return;
    }
    if (bone_count > 4096u || bone_type->total_size == 0) return;

    out.bones.reserve(bone_count);
    for (uint32_t i = 0; i < bone_count; ++i) {
        Ref b_ref = {bones_ref.sec, bones_ref.off + i * bone_type->total_size, true};
        if (!r.valid_range(b_ref.sec, b_ref.off, bone_type->total_size)) break;

        Gr2Bone bone;
        bone.name = r.get_string(b_ref, *bone_type, "Name");
        bone.parent_index = r.get_int32(b_ref, *bone_type, "ParentIndex", -1);

        Gr2Transform xform;
        if (r.get_transform(b_ref, *bone_type, "Transform", xform) ||
            r.get_transform(b_ref, *bone_type, "LocalTransform", xform)) {
            if (xform.flags & 0x1u) {
                bone.pos = m2_pos_to_godot(xform.pos[0], xform.pos[1], xform.pos[2]);
            }
            if (xform.flags & 0x2u) {
                bone.rot = normalize_quat(m2_quat_to_godot(
                    xform.rot[0], xform.rot[1], xform.rot[2], xform.rot[3]));
            }
            if (xform.flags & 0x4u) {
                // Diagonal of R * S * R^T is (s00, s22, s11)
                bone.scale = {xform.scale_shear[0], xform.scale_shear[8], xform.scale_shear[4]};
            }
        }

        float inv_m[16] = {};
        if (r.get_float_array(b_ref, *bone_type, "InverseWorldTransform", inv_m, 16u) ||
            r.get_float_array(b_ref, *bone_type, "InverseWorld4x4", inv_m, 16u)) {
            convert_inv_world_4x4(inv_m, bone.inv_world);
        } else {
            bone.inv_world[0] = bone.inv_world[5] = bone.inv_world[10] = bone.inv_world[15] = 1.0f;
        }

        out.bones.push_back(std::move(bone));
    }
}

// ============================================================================
// Material Extraction
// ============================================================================

std::string find_material_texture(Gr2Reader& r, Ref mat_ref, const StructType& mat_type,
                                  bool want_opacity, int depth = 0) {
    if (!mat_ref.valid || depth > 8) return {};

    // Check direct Texture pointer (leaf texture material; only valid when searching diffuse)
    if (!want_opacity) {
        Ref tex_ref;
        std::shared_ptr<StructType> tex_type;
        if (r.get_ref(mat_ref, mat_type, "Texture", tex_ref, tex_type) && tex_type) {
            std::string fname = r.get_string(tex_ref, *tex_type, "FromFileName");
            if (!fname.empty()) return fname;
        }
    }

    // Search Maps[]
    uint32_t map_count = 0;
    Ref maps_ref;
    std::shared_ptr<StructType> map_type;
    if (!r.get_ref_array(mat_ref, mat_type, "Maps", map_count, maps_ref, map_type) ||
        !map_type || map_type->total_size == 0) {
        return {};
    }
    if (map_count > 128u) map_count = 128u;

    std::string fallback_diffuse;
    for (uint32_t i = 0; i < map_count; ++i) {
        Ref m_ref = {maps_ref.sec, maps_ref.off + i * map_type->total_size, true};
        if (!r.valid_range(m_ref.sec, m_ref.off, map_type->total_size)) break;

        std::string usage = r.get_string(m_ref, *map_type, "Usage");
        Ref sub_mat_ref;
        std::shared_ptr<StructType> sub_mat_type;
        if ((!r.get_ref(m_ref, *map_type, "Map", sub_mat_ref, sub_mat_type) &&
             !r.get_ref(m_ref, *map_type, "Material", sub_mat_ref, sub_mat_type)) ||
            !sub_mat_type) {
            continue;
        }

        bool is_opacity_usage = icontains(usage, "opacity") ||
                                icontains(usage, "alpha") ||
                                icontains(usage, "transparen");
        bool is_diffuse_usage = icontains(usage, "diffuse") ||
                                icontains(usage, "color") ||
                                icontains(usage, "base") ||
                                usage.empty();

        if (want_opacity) {
            if (is_opacity_usage) {
                std::string t = find_material_texture(r, sub_mat_ref, *sub_mat_type, false, depth + 1);
                if (!t.empty()) return t;
            }
        } else {
            if (is_diffuse_usage && !is_opacity_usage) {
                std::string t = find_material_texture(r, sub_mat_ref, *sub_mat_type, false, depth + 1);
                if (!t.empty()) return t;
            } else if (fallback_diffuse.empty() && !is_opacity_usage) {
                fallback_diffuse = find_material_texture(r, sub_mat_ref, *sub_mat_type, false, depth + 1);
            }
        }
    }

    return want_opacity ? std::string{} : fallback_diffuse;
}

bool check_material_two_sided(Gr2Reader& r, Ref mat_ref, const StructType& mat_type) {
    Ref ext_obj;
    std::shared_ptr<StructType> ext_type;
    if (!r.get_variant(mat_ref, mat_type, "ExtendedData", ext_obj, ext_type) || !ext_type) {
        return false;
    }
    const MemberDef* m = ext_type->find_icase("Two-sided");
    if (!m) m = ext_type->find_icase("TwoSided");
    if (!m) return false;

    const uint8_t* p = r.ptr_at(ext_obj.sec, ext_obj.off + m->byte_offset, m->byte_size);
    if (!p) return false;
    switch (m->type) {
        case MT_Int32: return rd_i32(p) == 1;
        case MT_UInt32: return rd_u32(p) == 1u;
        case MT_Int16: return rd_i16(p) == 1;
        case MT_UInt16: return rd_u16(p) == 1u;
        case MT_Int8: return rd_i8(p) == 1;
        case MT_UInt8: return rd_u8(p) == 1u;
        case MT_Real32: return std::fabs(rd_f32(p) - 1.0f) < 0.01f;
        default: return false;
    }
}

void extract_material(Gr2Reader& r, Ref mat_ref, const StructType& mat_type,
                      bool mesh_two_sided, Gr2Material& out) {
    out.name = r.get_string(mat_ref, mat_type, "Name");
    out.two_sided = mesh_two_sided || check_material_two_sided(r, mat_ref, mat_type);

    bool blend_named = istarts_with(out.name, "Blend");

    uint32_t map_count = 0;
    Ref maps_ref;
    std::shared_ptr<StructType> map_type;
    bool has_maps = r.get_ref_array(mat_ref, mat_type, "Maps", map_count, maps_ref, map_type) &&
                    map_type && map_type->total_size > 0;

    if (blend_named && has_maps && map_count > 1u) {
        // Metin2 EterGrnLib/Material.cpp special case for "Blend*" materials
        Ref m0_ref = {maps_ref.sec, maps_ref.off, true};
        Ref m1_ref = {maps_ref.sec, maps_ref.off + map_type->total_size, true};
        Ref sub0, sub1;
        std::shared_ptr<StructType> sub0_t, sub1_t;
        if ((r.get_ref(m0_ref, *map_type, "Map", sub0, sub0_t) ||
             r.get_ref(m0_ref, *map_type, "Material", sub0, sub0_t)) && sub0_t) {
            out.diffuse_texture = find_material_texture(r, sub0, *sub0_t, false);
        }
        if ((r.get_ref(m1_ref, *map_type, "Map", sub1, sub1_t) ||
             r.get_ref(m1_ref, *map_type, "Material", sub1, sub1_t)) && sub1_t) {
            out.opacity_texture = find_material_texture(r, sub1, *sub1_t, false);
        }
    } else {
        out.diffuse_texture = find_material_texture(r, mat_ref, mat_type, false);
        out.opacity_texture = find_material_texture(r, mat_ref, mat_type, true);
    }

    out.is_blend = !out.opacity_texture.empty() || blend_named;
}

// ============================================================================
// Vertex Component Readers (dynamic vertex layout inspection)
// ============================================================================

float read_vertex_float(const uint8_t* p, int32_t type, uint32_t idx) {
    switch (type) {
        case MT_Real32:
            return rd_f32(p + idx * 4u);
        case MT_Real16:
            return half_to_float(rd_u16(p + idx * 2u));
        case MT_BinormalInt8:
            return std::max(-1.0f, static_cast<float>(rd_i8(p + idx)) / 127.0f);
        case MT_Int8:
            return static_cast<float>(rd_i8(p + idx)) / 127.0f;
        case MT_NormalUInt8:
        case MT_UInt8:
            return static_cast<float>(rd_u8(p + idx)) / 255.0f;
        case MT_BinormalInt16:
            return std::max(-1.0f, static_cast<float>(rd_i16(p + idx * 2u)) / 32767.0f);
        case MT_Int16:
            return static_cast<float>(rd_i16(p + idx * 2u)) / 32767.0f;
        case MT_NormalUInt16:
        case MT_UInt16:
            return static_cast<float>(rd_u16(p + idx * 2u)) / 65535.0f;
        default:
            return 0.0f;
    }
}

int32_t read_vertex_int(const uint8_t* p, int32_t type, uint32_t idx) {
    switch (type) {
        case MT_UInt8:
        case MT_NormalUInt8:
            return static_cast<int32_t>(rd_u8(p + idx));
        case MT_Int8:
        case MT_BinormalInt8:
            return static_cast<int32_t>(rd_i8(p + idx));
        case MT_UInt16:
        case MT_NormalUInt16:
            return static_cast<int32_t>(rd_u16(p + idx * 2u));
        case MT_Int16:
        case MT_BinormalInt16:
            return static_cast<int32_t>(rd_i16(p + idx * 2u));
        case MT_UInt32:
            return static_cast<int32_t>(rd_u32(p + idx * 4u));
        case MT_Int32:
            return rd_i32(p + idx * 4u);
        default:
            return 0;
    }
}

// ============================================================================
// Mesh Extraction
// ============================================================================

void extract_mesh(Gr2Reader& r, Ref mesh_ref, const StructType& mesh_type, Gr2Mesh& out) {
    out.name = r.get_string(mesh_ref, mesh_type, "Name");
    out.two_sided = istarts_with(out.name, "2x");
    out.is_rigid = true;

    // ---- Vertices (PrimaryVertexData->Vertices) ----
    Ref vdata_ref;
    std::shared_ptr<StructType> vdata_type;
    if (r.get_ref(mesh_ref, mesh_type, "PrimaryVertexData", vdata_ref, vdata_type) && vdata_type) {
        uint32_t vcount = 0;
        Ref verts_ref;
        std::shared_ptr<StructType> vert_type;
        if (r.get_variant_array(vdata_ref, *vdata_type, "Vertices", vcount, verts_ref, vert_type) &&
            vert_type && vert_type->total_size > 0 && vcount <= 5000000u) {
            const uint32_t vstride = vert_type->total_size;
            const MemberDef* m_pos = vert_type->find("Position");
            const MemberDef* m_nrm = vert_type->find("Normal");
            const MemberDef* m_uv = vert_type->find("TextureCoordinates0");
            if (!m_uv) m_uv = vert_type->find("TextureCoordinates");
            const MemberDef* m_bw = vert_type->find("BoneWeights");
            const MemberDef* m_bi = vert_type->find("BoneIndices");

            bool has_skin = (m_bw != nullptr || m_bi != nullptr);
            out.is_rigid = !has_skin;

            // Clamp vertex count to available buffer bounds
            uint32_t max_avail = 0;
            if (verts_ref.sec < r.sections.size() && verts_ref.off <= r.sections[verts_ref.sec].logical_size) {
                max_avail = (r.sections[verts_ref.sec].logical_size - verts_ref.off) / vstride;
            }
            vcount = std::min(vcount, max_avail);

            out.positions.reserve(vcount);
            out.normals.reserve(vcount);
            out.uvs.reserve(vcount);
            if (has_skin) {
                out.bone_indices.reserve(static_cast<size_t>(vcount) * 4u);
                out.bone_weights.reserve(static_cast<size_t>(vcount) * 4u);
            }

            const uint8_t* vbase = r.ptr_at(verts_ref.sec, verts_ref.off, vcount * vstride);
            if (vbase) {
                for (uint32_t i = 0; i < vcount; ++i) {
                    const uint8_t* vp = vbase + static_cast<size_t>(i) * vstride;

                    // Position
                    Vec3 pos = {0.0f, 0.0f, 0.0f};
                    if (m_pos && m_pos->array_width >= 3u) {
                        const uint8_t* fp = vp + m_pos->byte_offset;
                        float x = read_vertex_float(fp, m_pos->type, 0);
                        float y = read_vertex_float(fp, m_pos->type, 1);
                        float z = read_vertex_float(fp, m_pos->type, 2);
                        pos = m2_pos_to_godot(x, y, z);
                    }
                    out.positions.push_back(pos);

                    // Normal
                    Vec3 nrm = {0.0f, 1.0f, 0.0f};
                    if (m_nrm && m_nrm->array_width >= 3u) {
                        const uint8_t* fp = vp + m_nrm->byte_offset;
                        float nx = read_vertex_float(fp, m_nrm->type, 0);
                        float ny = read_vertex_float(fp, m_nrm->type, 1);
                        float nz = read_vertex_float(fp, m_nrm->type, 2);
                        nrm = normalize_vec3(m2_dir_to_godot(nx, ny, nz));
                    }
                    out.normals.push_back(nrm);

                    // UV0
                    Vec2 uv = {0.0f, 0.0f};
                    if (m_uv && m_uv->array_width >= 2u) {
                        const uint8_t* fp = vp + m_uv->byte_offset;
                        uv.x = read_vertex_float(fp, m_uv->type, 0);
                        uv.y = read_vertex_float(fp, m_uv->type, 1);
                    }
                    out.uvs.push_back(uv);

                    // Skinning
                    if (has_skin) {
                        int32_t bi[4] = {0, 0, 0, 0};
                        float bw[4] = {0.0f, 0.0f, 0.0f, 0.0f};

                        if (m_bi) {
                            uint32_t nw = std::min(m_bi->array_width, 4u);
                            const uint8_t* ip = vp + m_bi->byte_offset;
                            for (uint32_t k = 0; k < nw; ++k) {
                                bi[k] = read_vertex_int(ip, m_bi->type, k);
                            }
                        }

                        if (m_bw) {
                            uint32_t nw = std::min(m_bw->array_width, 4u);
                            const uint8_t* wp = vp + m_bw->byte_offset;
                            for (uint32_t k = 0; k < nw; ++k) {
                                bw[k] = std::max(0.0f, read_vertex_float(wp, m_bw->type, k));
                            }
                        } else {
                            // BoneIndices without BoneWeights => single bone rigid skinning
                            bw[0] = 1.0f;
                        }

                        float sum = bw[0] + bw[1] + bw[2] + bw[3];
                        if (sum > 1e-6f) {
                            float inv = 1.0f / sum;
                            for (int k = 0; k < 4; ++k) bw[k] *= inv;
                        } else {
                            bw[0] = 1.0f;
                            bw[1] = bw[2] = bw[3] = 0.0f;
                        }

                        for (int k = 0; k < 4; ++k) {
                            out.bone_indices.push_back(bi[k]);
                            out.bone_weights.push_back(bw[k]);
                        }
                    }
                }
            }
        }
    }

    // ---- Topology (PrimaryTopology) ----
    Ref topo_ref;
    std::shared_ptr<StructType> topo_type;
    if (r.get_ref(mesh_ref, mesh_type, "PrimaryTopology", topo_ref, topo_type) && topo_type) {
        // Indices (32-bit) or Indices16 (16-bit)
        uint32_t icount = 0;
        Ref iref;
        int32_t itype = 0;
        if (r.get_prim_array_info(topo_ref, *topo_type, "Indices", icount, iref, itype) &&
            icount <= 15000000u) {
            uint32_t esz = (itype == MT_Int16 || itype == MT_UInt16) ? 2u : 4u;
            const uint8_t* ip = r.ptr_at(iref.sec, iref.off, icount * esz);
            if (ip) {
                out.indices.reserve(icount);
                for (uint32_t i = 0; i < icount; ++i) {
                    if (esz == 2u) {
                        out.indices.push_back(static_cast<int32_t>(rd_u16(ip + i * 2u)));
                    } else {
                        out.indices.push_back(rd_i32(ip + i * 4u));
                    }
                }
            }
        } else if (r.get_prim_array_info(topo_ref, *topo_type, "Indices16", icount, iref, itype) &&
                   icount <= 15000000u) {
            const uint8_t* ip = r.ptr_at(iref.sec, iref.off, icount * 2u);
            if (ip) {
                out.indices.reserve(icount);
                for (uint32_t i = 0; i < icount; ++i) {
                    out.indices.push_back(static_cast<int32_t>(rd_u16(ip + i * 2u)));
                }
            }
        }

        // Triangle material groups
        uint32_t gcount = 0;
        Ref gref;
        std::shared_ptr<StructType> gtype;
        if (r.get_ref_array(topo_ref, *topo_type, "Groups", gcount, gref, gtype) &&
            gtype && gtype->total_size > 0 && gcount <= 65536u) {
            out.groups.reserve(gcount);
            for (uint32_t i = 0; i < gcount; ++i) {
                Ref gr = {gref.sec, gref.off + i * gtype->total_size, true};
                if (!r.valid_range(gr.sec, gr.off, gtype->total_size)) break;
                Gr2TriGroup g;
                g.material_index = r.get_int32(gr, *gtype, "MaterialIndex", 0);
                g.tri_first = r.get_int32(gr, *gtype, "TriFirst", 0);
                g.tri_count = r.get_int32(gr, *gtype, "TriCount", 0);
                out.groups.push_back(g);
            }
        }
    }

    if (out.groups.empty() && out.indices.size() >= 3u) {
        out.groups.push_back({0, 0, static_cast<int32_t>(out.indices.size() / 3u)});
    }

    // ---- BoneBindings ----
    uint32_t bb_count = 0;
    Ref bb_ref;
    std::shared_ptr<StructType> bb_type;
    if (r.get_ref_array(mesh_ref, mesh_type, "BoneBindings", bb_count, bb_ref, bb_type) &&
        bb_type && bb_type->total_size > 0 && bb_count <= 4096u) {
        out.bone_names.reserve(bb_count);
        for (uint32_t i = 0; i < bb_count; ++i) {
            Ref br = {bb_ref.sec, bb_ref.off + i * bb_type->total_size, true};
            if (!r.valid_range(br.sec, br.off, bb_type->total_size)) break;
            out.bone_names.push_back(r.get_string(br, *bb_type, "BoneName"));
        }
    }

    // ---- MaterialBindings ----
    uint32_t mb_count = 0;
    Ref mb_ref;
    std::shared_ptr<StructType> mb_type;
    if (r.get_ref_array(mesh_ref, mesh_type, "MaterialBindings", mb_count, mb_ref, mb_type) &&
        mb_type && mb_type->total_size > 0 && mb_count <= 4096u) {
        out.materials.reserve(mb_count);
        for (uint32_t i = 0; i < mb_count; ++i) {
            Ref mr = {mb_ref.sec, mb_ref.off + i * mb_type->total_size, true};
            if (!r.valid_range(mr.sec, mr.off, mb_type->total_size)) break;

            Gr2Material gm;
            gm.two_sided = out.two_sided;

            Ref mat_ref;
            std::shared_ptr<StructType> mat_type;
            if (r.get_ref(mr, *mb_type, "Material", mat_ref, mat_type) && mat_type) {
                extract_material(r, mat_ref, *mat_type, out.two_sided, gm);
                if (gm.two_sided) out.two_sided = true;
            }
            out.materials.push_back(std::move(gm));
        }
    }
}

// ============================================================================
// Granny2 Curve Decoding & B-Spline Evaluation
// ============================================================================

// Exact 16-entry (scale, offset) lookup table from granny2.11.8.0.dll (0x10082fd0)
struct D4nTableEntry {
    float scale;
    float offset;
};

static constexpr D4nTableEntry kD4nScaleOffsetTable[16] = {
    { 1.414213538f, -0.707106769f},
    { 0.707106769f, -0.353553385f},
    { 0.353553385f, -0.530330062f},
    { 0.353553385f, -0.176776692f},
    { 0.353553385f,  0.176776692f},
    { 0.176776692f, -0.176776692f},
    { 0.176776692f, -0.088388346f},
    { 0.176776692f,  0.000000000f},
    {-1.414213538f,  0.707106769f},
    {-0.707106769f,  0.353553385f},
    {-0.353553385f,  0.530330062f},
    {-0.353553385f,  0.176776692f},
    {-0.353553385f, -0.176776692f},
    {-0.176776692f,  0.176776692f},
    {-0.176776692f,  0.088388346f},
    {-0.176776692f, -0.000000000f},
};

struct DecodedCurve {
    int degree = 0;
    int dim = 0;
    bool is_identity = true;
    bool is_constant = false;
    std::vector<float> knots;    // size K
    std::vector<float> controls; // size K * dim (or 1 * dim if constant)
};

// Read a primitive numeric array (Real32, UInt16, UInt8) into vector<float> or raw uints
bool read_f32_array(Gr2Reader& r, Ref obj, const StructType& st, const char* name, std::vector<float>& out) {
    out.clear();
    uint32_t cnt = 0;
    Ref ref;
    int32_t pt = 0;
    if (!r.get_prim_array_info(obj, st, name, cnt, ref, pt) || cnt > 2000000u) return false;
    if (pt != MT_Real32) return false;
    const uint8_t* p = r.ptr_at(ref.sec, ref.off, cnt * 4u);
    if (!p) return false;
    out.resize(cnt);
    for (uint32_t i = 0; i < cnt; ++i) out[i] = rd_f32(p + i * 4u);
    return true;
}

bool read_u16_array(Gr2Reader& r, Ref obj, const StructType& st, const char* name, std::vector<uint16_t>& out) {
    out.clear();
    uint32_t cnt = 0;
    Ref ref;
    int32_t pt = 0;
    if (!r.get_prim_array_info(obj, st, name, cnt, ref, pt) || cnt > 4000000u) return false;
    if (pt != MT_UInt16 && pt != MT_Int16 && pt != MT_NormalUInt16 && pt != MT_BinormalInt16) return false;
    const uint8_t* p = r.ptr_at(ref.sec, ref.off, cnt * 2u);
    if (!p) return false;
    out.resize(cnt);
    for (uint32_t i = 0; i < cnt; ++i) out[i] = rd_u16(p + i * 2u);
    return true;
}

bool read_u8_array(Gr2Reader& r, Ref obj, const StructType& st, const char* name, std::vector<uint8_t>& out) {
    out.clear();
    uint32_t cnt = 0;
    Ref ref;
    int32_t pt = 0;
    if (!r.get_prim_array_info(obj, st, name, cnt, ref, pt) || cnt > 4000000u) return false;
    if (pt != MT_UInt8 && pt != MT_Int8 && pt != MT_NormalUInt8 && pt != MT_BinormalInt8) return false;
    const uint8_t* p = r.ptr_at(ref.sec, ref.off, cnt);
    if (!p) return false;
    out.assign(p, p + cnt);
    return true;
}

template <typename T>
void unpack_d4n(const std::vector<T>& kc, uint16_t table_entries, float one_over_knot_scale,
                int bits, DecodedCurve& out) {
    if (kc.size() < 4u) return;
    const size_t knot_count = kc.size() / 4u;
    if (knot_count == 0) return;

    const float inv_knot_scale = (std::fabs(one_over_knot_scale) > 1e-12f)
                                     ? (1.0f / one_over_knot_scale)
                                     : 1.0f;
    const float inv_max_quant = (bits == 15) ? (1.0f / 32767.0f) : (1.0f / 127.0f);
    const uint32_t val_mask = (bits == 15) ? 0x7FFFu : 0x7Fu;
    const int sign_shift = bits; // 15 or 7

    float scales[4];
    float offsets[4];
    for (int k = 0; k < 4; ++k) {
        uint32_t idx = (static_cast<uint32_t>(table_entries) >> (k * 4)) & 0xFu;
        scales[k] = kD4nScaleOffsetTable[idx].scale * inv_max_quant;
        offsets[k] = kD4nScaleOffsetTable[idx].offset;
    }

    out.dim = 4;
    out.is_identity = false;
    out.is_constant = false;
    out.knots.resize(knot_count);
    out.controls.resize(knot_count * 4u);

    for (size_t i = 0; i < knot_count; ++i) {
        out.knots[i] = static_cast<float>(kc[i]) * inv_knot_scale;
    }

    const size_t ctrl_base = knot_count;
    for (size_t i = 0; i < knot_count; ++i) {
        uint32_t c0 = static_cast<uint32_t>(kc[ctrl_base + i * 3u + 0u]);
        uint32_t c1 = static_cast<uint32_t>(kc[ctrl_base + i * 3u + 1u]);
        uint32_t c2 = static_cast<uint32_t>(kc[ctrl_base + i * 3u + 2u]);

        uint32_t sign = (c0 >> sign_shift) & 1u;
        uint32_t sel = (((c1 >> sign_shift) & 1u) << 1) | ((c2 >> sign_shift) & 1u);

        uint32_t d0 = (sel + 1u) & 3u;
        uint32_t d1 = (sel + 2u) & 3u;
        uint32_t d2 = (sel + 3u) & 3u;

        float q[4] = {};
        q[d0] = static_cast<float>(c0 & val_mask) * scales[d0] + offsets[d0];
        q[d1] = static_cast<float>(c1 & val_mask) * scales[d1] + offsets[d1];
        q[d2] = static_cast<float>(c2 & val_mask) * scales[d2] + offsets[d2];

        float sum_sq = q[d0] * q[d0] + q[d1] * q[d1] + q[d2] * q[d2];
        float missing = std::sqrt(std::max(0.0f, 1.0f - sum_sq));
        if (sign != 0u) missing = -missing;
        q[sel] = missing;

        out.controls[i * 4u + 0u] = q[0];
        out.controls[i * 4u + 1u] = q[1];
        out.controls[i * 4u + 2u] = q[2];
        out.controls[i * 4u + 3u] = q[3];
    }
}

void decode_curve_data_variant(Gr2Reader& r, Ref obj, const StructType& st,
                               int expected_dim, float time_step, DecodedCurve& out) {
    // Read CurveDataHeader (Format, Degree) - first 2 bytes of every curve_data_* struct
    const uint8_t* hdr = r.ptr_at(obj, 2u);
    if (!hdr) return;
    uint8_t format = hdr[0];
    uint8_t degree = hdr[1];

    out.degree = static_cast<int>(degree);
    out.dim = expected_dim;

    switch (format) {
        case 0: { // DaKeyframes32f
            int32_t dim = r.get_int32(obj, st, "Dimension", expected_dim);
            if (dim <= 0 || dim > 16) dim = expected_dim;
            std::vector<float> ctrls;
            if (!read_f32_array(r, obj, st, "Controls", ctrls) || ctrls.empty()) return;
            size_t kcount = ctrls.size() / static_cast<size_t>(dim);
            if (kcount == 0) return;
            out.dim = dim;
            out.is_identity = false;
            out.knots.resize(kcount);
            float dt = (time_step > 1e-5f) ? time_step : (1.0f / 30.0f);
            for (size_t i = 0; i < kcount; ++i) out.knots[i] = static_cast<float>(i) * dt;
            out.controls.assign(ctrls.begin(), ctrls.begin() + static_cast<std::ptrdiff_t>(kcount * dim));
            break;
        }
        case 1: { // DaK32fC32f
            std::vector<float> knots, ctrls;
            if (!read_f32_array(r, obj, st, "Knots", knots) || knots.empty()) return;
            if (!read_f32_array(r, obj, st, "Controls", ctrls) || ctrls.empty()) return;
            int dim = static_cast<int>(ctrls.size() / knots.size());
            if (dim <= 0 || dim > 16) return;
            out.dim = dim;
            out.is_identity = false;
            out.knots = std::move(knots);
            out.controls.assign(ctrls.begin(), ctrls.begin() + static_cast<std::ptrdiff_t>(out.knots.size() * dim));
            break;
        }
        case 2: { // DaIdentity
            out.is_identity = true;
            out.is_constant = true;
            break;
        }
        case 3: { // DaConstant32f
            std::vector<float> ctrls;
            if (!read_f32_array(r, obj, st, "Controls", ctrls) || ctrls.empty()) return;
            out.dim = static_cast<int>(ctrls.size());
            out.is_identity = false;
            out.is_constant = true;
            out.controls = std::move(ctrls);
            break;
        }
        case 4: { // D3Constant32f
            float c[3] = {};
            if (!r.get_float_array(obj, st, "Controls", c, 3u)) return;
            out.dim = 3;
            out.is_identity = false;
            out.is_constant = true;
            out.controls.assign(c, c + 3);
            break;
        }
        case 5: { // D4Constant32f
            float c[4] = {};
            if (!r.get_float_array(obj, st, "Controls", c, 4u)) return;
            out.dim = 4;
            out.is_identity = false;
            out.is_constant = true;
            out.controls.assign(c, c + 4);
            break;
        }
        case 6: { // DaK16uC16u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            std::vector<float> so;
            std::vector<uint16_t> kc;
            if (!read_f32_array(r, obj, st, "ControlScaleOffsets", so) || so.size() < 2u) return;
            if (!read_u16_array(r, obj, st, "KnotsControls", kc) || kc.empty()) return;
            size_t dim = so.size() / 2u;
            size_t kcount = kc.size() / (1u + dim);
            if (kcount == 0) return;
            out.dim = static_cast<int>(dim);
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.resize(kcount * dim);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
            }
            for (size_t i = 0; i < kcount; ++i) {
                for (size_t d = 0; d < dim; ++d) {
                    out.controls[i * dim + d] =
                        static_cast<float>(kc[kcount + i * dim + d]) * so[d] + so[dim + d];
                }
            }
            break;
        }
        case 7: { // DaK8uC8u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            std::vector<float> so;
            std::vector<uint8_t> kc;
            if (!read_f32_array(r, obj, st, "ControlScaleOffsets", so) || so.size() < 2u) return;
            if (!read_u8_array(r, obj, st, "KnotsControls", kc) || kc.empty()) return;
            size_t dim = so.size() / 2u;
            size_t kcount = kc.size() / (1u + dim);
            if (kcount == 0) return;
            out.dim = static_cast<int>(dim);
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.resize(kcount * dim);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
            }
            for (size_t i = 0; i < kcount; ++i) {
                for (size_t d = 0; d < dim; ++d) {
                    out.controls[i * dim + d] =
                        static_cast<float>(kc[kcount + i * dim + d]) * so[d] + so[dim + d];
                }
            }
            break;
        }
        case 8: { // D4nK16uC15u
            uint16_t entries = static_cast<uint16_t>(r.get_uint32(obj, st, "ScaleOffsetTableEntries", 0));
            float ooks = r.get_float(obj, st, "OneOverKnotScale", 1.0f);
            std::vector<uint16_t> kc;
            if (!read_u16_array(r, obj, st, "KnotsControls", kc)) return;
            unpack_d4n(kc, entries, ooks, 15, out);
            break;
        }
        case 9: { // D4nK8uC7u
            uint16_t entries = static_cast<uint16_t>(r.get_uint32(obj, st, "ScaleOffsetTableEntries", 0));
            float ooks = r.get_float(obj, st, "OneOverKnotScale", 1.0f);
            std::vector<uint8_t> kc;
            if (!read_u8_array(r, obj, st, "KnotsControls", kc)) return;
            unpack_d4n(kc, entries, ooks, 7, out);
            break;
        }
        case 10: { // D3K16uC16u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            float sc[3] = {}, off[3] = {};
            if (!r.get_float_array(obj, st, "ControlScales", sc, 3u)) return;
            if (!r.get_float_array(obj, st, "ControlOffsets", off, 3u)) return;
            std::vector<uint16_t> kc;
            if (!read_u16_array(r, obj, st, "KnotsControls", kc) || kc.size() < 4u) return;
            size_t kcount = kc.size() / 4u;
            out.dim = 3;
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.resize(kcount * 3u);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
                for (int d = 0; d < 3; ++d) {
                    out.controls[i * 3u + d] = static_cast<float>(kc[kcount + i * 3u + d]) * sc[d] + off[d];
                }
            }
            break;
        }
        case 11: { // D3K8uC8u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            float sc[3] = {}, off[3] = {};
            if (!r.get_float_array(obj, st, "ControlScales", sc, 3u)) return;
            if (!r.get_float_array(obj, st, "ControlOffsets", off, 3u)) return;
            std::vector<uint8_t> kc;
            if (!read_u8_array(r, obj, st, "KnotsControls", kc) || kc.size() < 4u) return;
            size_t kcount = kc.size() / 4u;
            out.dim = 3;
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.resize(kcount * 3u);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
                for (int d = 0; d < 3; ++d) {
                    out.controls[i * 3u + d] = static_cast<float>(kc[kcount + i * 3u + d]) * sc[d] + off[d];
                }
            }
            break;
        }
        case 12: { // D9I1K16uC16u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            float sc = r.get_float(obj, st, "ControlScale", 1.0f);
            float off = r.get_float(obj, st, "ControlOffset", 0.0f);
            std::vector<uint16_t> kc;
            if (!read_u16_array(r, obj, st, "KnotsControls", kc) || kc.size() < 2u) return;
            size_t kcount = kc.size() / 2u;
            out.dim = 9;
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.assign(kcount * 9u, 0.0f);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
                float v = static_cast<float>(kc[kcount + i]) * sc + off;
                out.controls[i * 9u + 0u] = v;
                out.controls[i * 9u + 4u] = v;
                out.controls[i * 9u + 8u] = v;
            }
            break;
        }
        case 13: { // D9I3K16uC16u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            float sc[3] = {}, off[3] = {};
            if (!r.get_float_array(obj, st, "ControlScales", sc, 3u)) return;
            if (!r.get_float_array(obj, st, "ControlOffsets", off, 3u)) return;
            std::vector<uint16_t> kc;
            if (!read_u16_array(r, obj, st, "KnotsControls", kc) || kc.size() < 4u) return;
            size_t kcount = kc.size() / 4u;
            out.dim = 9;
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.assign(kcount * 9u, 0.0f);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
                out.controls[i * 9u + 0u] = static_cast<float>(kc[kcount + i * 3u + 0u]) * sc[0] + off[0];
                out.controls[i * 9u + 4u] = static_cast<float>(kc[kcount + i * 3u + 1u]) * sc[1] + off[1];
                out.controls[i * 9u + 8u] = static_cast<float>(kc[kcount + i * 3u + 2u]) * sc[2] + off[2];
            }
            break;
        }
        case 14: { // D9I1K8uC8u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            float sc = r.get_float(obj, st, "ControlScale", 1.0f);
            float off = r.get_float(obj, st, "ControlOffset", 0.0f);
            std::vector<uint8_t> kc;
            if (!read_u8_array(r, obj, st, "KnotsControls", kc) || kc.size() < 2u) return;
            size_t kcount = kc.size() / 2u;
            out.dim = 9;
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.assign(kcount * 9u, 0.0f);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
                float v = static_cast<float>(kc[kcount + i]) * sc + off;
                out.controls[i * 9u + 0u] = v;
                out.controls[i * 9u + 4u] = v;
                out.controls[i * 9u + 8u] = v;
            }
            break;
        }
        case 15: { // D9I3K8uC8u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            float sc[3] = {}, off[3] = {};
            if (!r.get_float_array(obj, st, "ControlScales", sc, 3u)) return;
            if (!r.get_float_array(obj, st, "ControlOffsets", off, 3u)) return;
            std::vector<uint8_t> kc;
            if (!read_u8_array(r, obj, st, "KnotsControls", kc) || kc.size() < 4u) return;
            size_t kcount = kc.size() / 4u;
            out.dim = 9;
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.assign(kcount * 9u, 0.0f);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
                out.controls[i * 9u + 0u] = static_cast<float>(kc[kcount + i * 3u + 0u]) * sc[0] + off[0];
                out.controls[i * 9u + 4u] = static_cast<float>(kc[kcount + i * 3u + 1u]) * sc[1] + off[1];
                out.controls[i * 9u + 8u] = static_cast<float>(kc[kcount + i * 3u + 2u]) * sc[2] + off[2];
            }
            break;
        }
        case 16: { // D3I1K32fC32f
            float sc[3] = {}, off[3] = {};
            if (!r.get_float_array(obj, st, "ControlScales", sc, 3u)) return;
            if (!r.get_float_array(obj, st, "ControlOffsets", off, 3u)) return;
            std::vector<float> kc;
            if (!read_f32_array(r, obj, st, "KnotsControls", kc) || kc.size() < 2u) return;
            size_t kcount = kc.size() / 2u;
            out.dim = 3;
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.resize(kcount * 3u);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = kc[i];
                float v = kc[kcount + i];
                for (int d = 0; d < 3; ++d) {
                    out.controls[i * 3u + d] = v * sc[d] + off[d];
                }
            }
            break;
        }
        case 17: { // D3I1K16uC16u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            float sc[3] = {}, off[3] = {};
            if (!r.get_float_array(obj, st, "ControlScales", sc, 3u)) return;
            if (!r.get_float_array(obj, st, "ControlOffsets", off, 3u)) return;
            std::vector<uint16_t> kc;
            if (!read_u16_array(r, obj, st, "KnotsControls", kc) || kc.size() < 2u) return;
            size_t kcount = kc.size() / 2u;
            out.dim = 3;
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.resize(kcount * 3u);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
                float v = static_cast<float>(kc[kcount + i]);
                for (int d = 0; d < 3; ++d) {
                    out.controls[i * 3u + d] = v * sc[d] + off[d];
                }
            }
            break;
        }
        case 18: { // D3I1K8uC8u
            uint16_t trunc = static_cast<uint16_t>(r.get_uint32(obj, st, "OneOverKnotScaleTrunc", 0));
            float ooks = u16_trunc_to_f32(trunc);
            float inv_ks = (std::fabs(ooks) > 1e-12f) ? (1.0f / ooks) : 1.0f;
            float sc[3] = {}, off[3] = {};
            if (!r.get_float_array(obj, st, "ControlScales", sc, 3u)) return;
            if (!r.get_float_array(obj, st, "ControlOffsets", off, 3u)) return;
            std::vector<uint8_t> kc;
            if (!read_u8_array(r, obj, st, "KnotsControls", kc) || kc.size() < 2u) return;
            size_t kcount = kc.size() / 2u;
            out.dim = 3;
            out.is_identity = false;
            out.knots.resize(kcount);
            out.controls.resize(kcount * 3u);
            for (size_t i = 0; i < kcount; ++i) {
                out.knots[i] = static_cast<float>(kc[i]) * inv_ks;
                float v = static_cast<float>(kc[kcount + i]);
                for (int d = 0; d < 3; ++d) {
                    out.controls[i * 3u + d] = v * sc[d] + off[d];
                }
            }
            break;
        }
        default:
            break;
    }
}

void decode_track_curve(Gr2Reader& r, Ref track_ref, const StructType& track_type,
                        const char* member_name, int expected_dim, float time_step, DecodedCurve& out) {
    out = DecodedCurve{};
    out.dim = expected_dim;
    out.is_identity = true;

    const MemberDef* m = track_type.find(member_name);
    if (!m) return;

    if (m->type == MT_VariantReference) {
        Ref var_obj;
        std::shared_ptr<StructType> var_type;
        if (r.get_variant(track_ref, track_type, member_name, var_obj, var_type) && var_type) {
            decode_curve_data_variant(r, var_obj, *var_type, expected_dim, time_step, out);
        }
        return;
    }

    if (m->type == MT_Inline) {
        auto curve_type = r.parse_type(m->ref_type);
        if (!curve_type) return;
        Ref curve_ref = {track_ref.sec, track_ref.off + m->byte_offset, true};

        // Case 1: Modern granny_curve2 { VariantReference CurveData; }
        if (curve_type->find("CurveData") != nullptr) {
            Ref var_obj;
            std::shared_ptr<StructType> var_type;
            if (r.get_variant(curve_ref, *curve_type, "CurveData", var_obj, var_type) && var_type) {
                decode_curve_data_variant(r, var_obj, *var_type, expected_dim, time_step, out);
            }
            return;
        }

        // Case 2: Legacy v6 granny_old_curve { int32 Degree; float* Knots; float* Controls; }
        std::vector<float> knots, ctrls;
        int32_t deg = r.get_int32(curve_ref, *curve_type, "Degree", 0);
        bool has_k = read_f32_array(r, curve_ref, *curve_type, "Knots", knots);
        bool has_c = read_f32_array(r, curve_ref, *curve_type, "Controls", ctrls);
        if (has_k && has_c && !knots.empty() && !ctrls.empty()) {
            int dim = static_cast<int>(ctrls.size() / knots.size());
            if (dim > 0 && dim <= 16) {
                out.degree = deg;
                out.dim = dim;
                out.is_identity = false;
                out.knots = std::move(knots);
                out.controls.assign(ctrls.begin(), ctrls.begin() + static_cast<std::ptrdiff_t>(out.knots.size() * dim));
            }
        } else if (has_c && !ctrls.empty() && ctrls.size() <= 16u) {
            out.degree = 0;
            out.dim = static_cast<int>(ctrls.size());
            out.is_identity = false;
            out.is_constant = true;
            out.controls = std::move(ctrls);
        }
    }
}

void evaluate_curve(const DecodedCurve& curve, float t, bool is_quat, float* out_vals, int out_dim) {
    // Fill identity default first
    for (int d = 0; d < out_dim; ++d) out_vals[d] = 0.0f;
    if (is_quat && out_dim == 4) {
        out_vals[3] = 1.0f;
    } else if (out_dim == 9) {
        out_vals[0] = out_vals[4] = out_vals[8] = 1.0f;
    } else if (!is_quat && out_dim == 3 && curve.is_identity) {
        // Position identity is {0,0,0}, already zeroed
    }

    if (curve.is_identity || curve.dim <= 0 || curve.controls.empty()) {
        return;
    }

    const int dim = std::min(curve.dim, out_dim);

    if (curve.is_constant || curve.knots.size() <= 1u) {
        for (int d = 0; d < dim; ++d) out_vals[d] = curve.controls[static_cast<size_t>(d)];
        return;
    }

    const int n = static_cast<int>(curve.knots.size());
    const float t_first = curve.knots.front();
    const float t_last = curve.knots.back();

    if (t <= t_first) {
        for (int d = 0; d < dim; ++d) out_vals[d] = curve.controls[static_cast<size_t>(d)];
        return;
    }
    if (t >= t_last) {
        const size_t base = static_cast<size_t>(n - 1) * static_cast<size_t>(curve.dim);
        for (int d = 0; d < dim; ++d) out_vals[d] = curve.controls[base + static_cast<size_t>(d)];
        return;
    }

    // Find smallest index i in [1, n-1] such that knots[i] > t
    auto it = std::upper_bound(curve.knots.begin(), curve.knots.end(), t);
    int i = static_cast<int>(it - curve.knots.begin());
    if (i < 1) i = 1;
    if (i >= n) i = n - 1;

    if (curve.degree <= 0) {
        const size_t base = static_cast<size_t>(i - 1) * static_cast<size_t>(curve.dim);
        for (int d = 0; d < dim; ++d) out_vals[d] = curve.controls[base + static_cast<size_t>(d)];
        return;
    }

    // Clamp degree safely (Granny2 curves are at most degree 3, allow up to 7)
    const int p = std::min(std::min(curve.degree, n - 1), 7);

    auto get_knot = [&](int idx) -> float {
        if (idx < 0) return curve.knots.front();
        if (idx >= n) return curve.knots.back();
        return curve.knots[static_cast<size_t>(idx)];
    };

    // Gather p+1 active control points: c[i-p .. i]
    float d_pts[8][16];
    for (int m = 0; m <= p; ++m) {
        int cidx = clamp_val(i - p + m, 0, n - 1);
        const size_t base = static_cast<size_t>(cidx) * static_cast<size_t>(curve.dim);
        for (int k = 0; k < dim; ++k) {
            d_pts[m][k] = curve.controls[base + static_cast<size_t>(k)];
        }
    }

    // Hemisphere continuity across active quaternion control points before B-spline blend
    if (is_quat && dim == 4) {
        for (int m = 1; m <= p; ++m) {
            float dot = d_pts[m - 1][0] * d_pts[m][0] +
                        d_pts[m - 1][1] * d_pts[m][1] +
                        d_pts[m - 1][2] * d_pts[m][2] +
                        d_pts[m - 1][3] * d_pts[m][3];
            if (dot < 0.0f) {
                for (int k = 0; k < 4; ++k) d_pts[m][k] = -d_pts[m][k];
            }
        }
    }

    // Cox-de Boor / De Boor recurrence
    for (int r = 1; r <= p; ++r) {
        for (int m = p; m >= r; --m) {
            int j = i - p + m;
            float k_lo = get_knot(j - 1);
            float k_hi = get_knot(j + p - r);
            float denom = k_hi - k_lo;
            float alpha = (denom > 1e-12f) ? ((t - k_lo) / denom) : 0.0f;
            alpha = clamp_val(alpha, 0.0f, 1.0f);
            float one_minus = 1.0f - alpha;
            for (int k = 0; k < dim; ++k) {
                d_pts[m][k] = one_minus * d_pts[m - 1][k] + alpha * d_pts[m][k];
            }
        }
    }

    for (int k = 0; k < dim; ++k) out_vals[k] = d_pts[p][k];
}

// ============================================================================
// Animation Extraction
// ============================================================================

void extract_animation(Gr2Reader& r, Ref anim_ref, const StructType& anim_type, Gr2Animation& out) {
    out.name = r.get_string(anim_ref, anim_type, "Name");
    out.duration = r.get_float(anim_ref, anim_type, "Duration", 0.0f);
    out.time_step = r.get_float(anim_ref, anim_type, "TimeStep", 1.0f / 30.0f);
    if (out.time_step <= 1e-5f || out.time_step > 1.0f) {
        out.time_step = 1.0f / 30.0f;
    }

    std::vector<Ref> tg_refs;
    std::shared_ptr<StructType> tg_type;
    if (!r.get_array_of_refs(anim_ref, anim_type, "TrackGroups", tg_refs, tg_type) ||
        tg_refs.empty() || !tg_type) {
        return;
    }

    // Extract TrackGroups[0] (standard Granny2/Metin2 layout)
    Ref tg_ref = tg_refs[0];
    if (!tg_ref.valid) return;

    uint32_t track_count = 0;
    Ref tracks_ref;
    std::shared_ptr<StructType> track_type;
    if (!r.get_ref_array(tg_ref, *tg_type, "TransformTracks", track_count, tracks_ref, track_type) ||
        !track_type || track_type->total_size == 0 || track_count > 4096u) {
        return;
    }

    out.tracks.reserve(track_count);
    for (uint32_t i = 0; i < track_count; ++i) {
        Ref tr_ref = {tracks_ref.sec, tracks_ref.off + i * track_type->total_size, true};
        if (!r.valid_range(tr_ref.sec, tr_ref.off, track_type->total_size)) break;

        Gr2AnimTrack track;
        track.bone_name = r.get_string(tr_ref, *track_type, "Name");

        DecodedCurve pos_c, ori_c, ss_c;
        decode_track_curve(r, tr_ref, *track_type, "PositionCurve", 3, out.time_step, pos_c);
        decode_track_curve(r, tr_ref, *track_type, "OrientationCurve", 4, out.time_step, ori_c);
        decode_track_curve(r, tr_ref, *track_type, "ScaleShearCurve", 9, out.time_step, ss_c);

        float duration = out.duration;
        if (duration <= 0.0f) {
            if (!pos_c.knots.empty()) duration = std::max(duration, pos_c.knots.back());
            if (!ori_c.knots.empty()) duration = std::max(duration, ori_c.knots.back());
            if (!ss_c.knots.empty()) duration = std::max(duration, ss_c.knots.back());
        }

        bool all_static = (pos_c.is_identity || pos_c.is_constant || pos_c.knots.size() <= 1u) &&
                          (ori_c.is_identity || ori_c.is_constant || ori_c.knots.size() <= 1u) &&
                          (ss_c.is_identity || ss_c.is_constant || ss_c.knots.size() <= 1u);

        std::vector<float> sample_times;
        if (all_static || duration <= 1e-6f) {
            sample_times.push_back(0.0f);
            if (duration > 1e-6f) sample_times.push_back(duration);
        } else {
            // Check if all non-static curves have degree <= 1 and share direct knot times
            bool all_linear = (pos_c.degree <= 1) && (ori_c.degree <= 1) && (ss_c.degree <= 1);
            size_t total_knots = pos_c.knots.size() + ori_c.knots.size() + ss_c.knots.size();
            if (all_linear && total_knots > 0 && total_knots <= 1024u) {
                sample_times.reserve(total_knots + 2u);
                sample_times.push_back(0.0f);
                for (float k : pos_c.knots) sample_times.push_back(clamp_val(k, 0.0f, duration));
                for (float k : ori_c.knots) sample_times.push_back(clamp_val(k, 0.0f, duration));
                for (float k : ss_c.knots) sample_times.push_back(clamp_val(k, 0.0f, duration));
                sample_times.push_back(duration);
                std::sort(sample_times.begin(), sample_times.end());
                std::vector<float> dedup;
                dedup.reserve(sample_times.size());
                for (float t : sample_times) {
                    if (dedup.empty() || (t - dedup.back()) > 1e-4f) {
                        dedup.push_back(t);
                    }
                }
                if (!dedup.empty()) dedup.back() = duration;
                sample_times = std::move(dedup);
            } else {
                // Uniform 30fps sampling across [0, duration]
                constexpr float kSampleDt = 1.0f / 30.0f;
                int steps = static_cast<int>(std::ceil(duration / kSampleDt - 1e-4f));
                steps = clamp_val(steps, 1, 10000);
                sample_times.reserve(static_cast<size_t>(steps) + 1u);
                for (int s = 0; s <= steps; ++s) {
                    float t = (s == steps) ? duration : (static_cast<float>(s) * kSampleDt);
                    sample_times.push_back(t);
                }
            }
        }

        const size_t n_samples = sample_times.size();
        track.times = std::move(sample_times);
        track.positions.reserve(n_samples);
        track.rotations.reserve(n_samples);
        track.scales.reserve(n_samples);

        Quat prev_q = {0.0f, 0.0f, 0.0f, 1.0f};
        for (size_t s = 0; s < n_samples; ++s) {
            float t = track.times[s];

            float pv[3] = {0.0f, 0.0f, 0.0f};
            evaluate_curve(pos_c, t, false, pv, 3);
            track.positions.push_back(m2_pos_to_godot(pv[0], pv[1], pv[2]));

            float qv[4] = {0.0f, 0.0f, 0.0f, 1.0f};
            evaluate_curve(ori_c, t, true, qv, 4);
            Quat q = normalize_quat(m2_quat_to_godot(qv[0], qv[1], qv[2], qv[3]));
            if (s > 0) {
                float dot = prev_q.x * q.x + prev_q.y * q.y + prev_q.z * q.z + prev_q.w * q.w;
                if (dot < 0.0f) {
                    q.x = -q.x;
                    q.y = -q.y;
                    q.z = -q.z;
                    q.w = -q.w;
                }
            }
            prev_q = q;
            track.rotations.push_back(q);

            Vec3 sc = {1.0f, 1.0f, 1.0f};
            if (!ss_c.is_identity) {
                if (ss_c.dim == 3) {
                    float sv[3] = {1.0f, 1.0f, 1.0f};
                    evaluate_curve(ss_c, t, false, sv, 3);
                    sc = {sv[0], sv[2], sv[1]};
                } else {
                    float sv[9] = {1.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 1.0f};
                    evaluate_curve(ss_c, t, false, sv, 9);
                    sc = {sv[0], sv[8], sv[4]};
                }
            }
            track.scales.push_back(sc);
        }

        out.tracks.push_back(std::move(track));
    }
}

} // namespace

// ============================================================================
// Public Entry Point
// ============================================================================

bool parse_gr2(const uint8_t* data, size_t len, Gr2File& out, std::string& err_msg) {
    out = Gr2File{};
    err_msg.clear();

    if (!data || len < 32u + 56u) {
        err_msg = "GR2 buffer too small for header";
        return false;
    }

    // 1. Identify magic signature -> pointer width & endianness
    const MagicInfo* magic = nullptr;
    for (const auto& m : kGr2Magics) {
        if (std::memcmp(data, m.bytes, 16) == 0) {
            magic = &m;
            break;
        }
    }
    if (!magic) {
        err_msg = "Unrecognized GR2 magic signature";
        return false;
    }

    // Bytes 16..31: header_size, header_format, reserved[2]
    uint32_t header_format = rd_u32(data + 20);
    if (header_format != 0u) {
        err_msg = "Compressed GR2 headers (header_format != 0) are not supported";
        return false;
    }

    // Info header at offset 32
    const uint8_t* info = data + 32;
    uint32_t version = rd_u32(info + 0);
    if (version != 6u && version != 7u) {
        err_msg = "Unsupported GR2 header version: " + std::to_string(version);
        return false;
    }

    uint32_t sections_offset = rd_u32(info + 12);
    uint32_t section_count = rd_u32(info + 16);
    uint32_t root_type_sec = rd_u32(info + 20);
    uint32_t root_type_off = rd_u32(info + 24);
    uint32_t root_obj_sec = rd_u32(info + 28);
    uint32_t root_obj_off = rd_u32(info + 32);

    if (section_count == 0u || section_count > 256u) {
        err_msg = "Invalid GR2 section count: " + std::to_string(section_count);
        return false;
    }

    const uint64_t sec_table_pos = 32ull + static_cast<uint64_t>(sections_offset);
    const uint64_t sec_table_end = sec_table_pos + static_cast<uint64_t>(section_count) * 44ull;
    if (sec_table_end > len) {
        err_msg = "GR2 section table extends past end of file";
        return false;
    }

    Gr2Reader reader;
    reader.ptr_size = magic->ptr_size;
    reader.sections.resize(section_count);

    // 2. Decompress all sections & build relocation lookup maps
    constexpr uint32_t kMaxSectionBytes = 256u * 1024u * 1024u;

    for (uint32_t s = 0; s < section_count; ++s) {
        const uint8_t* sh = data + sec_table_pos + static_cast<size_t>(s) * 44u;
        uint32_t comp_format = rd_u32(sh + 0);
        uint32_t data_offset = rd_u32(sh + 4);
        uint32_t data_size = rd_u32(sh + 8);
        uint32_t expanded_size = rd_u32(sh + 12);
        // uint32_t alignment = rd_u32(sh + 16);
        uint32_t first16_stop = rd_u32(sh + 20);
        uint32_t first8_stop = rd_u32(sh + 24);
        uint32_t reloc_offset = rd_u32(sh + 28);
        uint32_t reloc_count = rd_u32(sh + 32);
        // uint32_t marshall_offset = rd_u32(sh + 36);
        // uint32_t marshall_count = rd_u32(sh + 40);

        if (expanded_size > kMaxSectionBytes) {
            err_msg = "GR2 section expanded_size exceeds safety limit";
            return false;
        }

        auto& sb = reader.sections[s];
        sb.logical_size = expanded_size;

        if (expanded_size > 0u) {
            sb.data.assign(static_cast<size_t>(expanded_size) + 64u, 0u);

            if (data_size > 0u) {
                if (static_cast<uint64_t>(data_offset) + static_cast<uint64_t>(data_size) > len) {
                    err_msg = "GR2 section " + std::to_string(s) + " data out of file bounds";
                    return false;
                }

                const uint8_t* cbuf = data + data_offset;
                if (comp_format == 0u) {
                    uint32_t copy_n = std::min(data_size, expanded_size);
                    std::memcpy(sb.data.data(), cbuf, copy_n);
                } else if (comp_format == 1u || comp_format == 2u) {
                    if (!gr2_decompress_oodle1(cbuf, data_size, first16_stop, first8_stop,
                                               expanded_size, sb.data.data())) {
                        err_msg = "GR2 Oodle1 decompression failed on section " + std::to_string(s);
                        return false;
                    }
                } else if (comp_format == 4u) {
                    if (!gr2_decompress_bitknit(cbuf, data_size, expanded_size, sb.data.data())) {
                        err_msg = "GR2 BitKnit decompression failed on section " + std::to_string(s);
                        return false;
                    }
                } else {
                    err_msg = "Unsupported GR2 compression format " + std::to_string(comp_format) +
                              " on section " + std::to_string(s);
                    return false;
                }
            }
        }

        // 3. Relocations: (src_sec, src_off) -> (dst_sec, dst_off)
        if (reloc_count > 0u) {
            const uint64_t raw_reloc_bytes = static_cast<uint64_t>(reloc_count) * 12ull;
            if (raw_reloc_bytes > kMaxSectionBytes) {
                err_msg = "GR2 relocation table too large on section " + std::to_string(s);
                return false;
            }
            std::vector<uint8_t> reloc_decomp;
            const uint8_t* reloc_ptr = nullptr;

            // Granny 2.9+/2.11 BitKnit (comp_format == 4) also compresses relocation tables:
            // [uint32 compressed_size][BitKnit2 stream starting with 0x75B1] -> reloc_count * 12 bytes
            bool is_bitknit_reloc = false;
            if (comp_format == 4u && static_cast<uint64_t>(reloc_offset) + 6ull <= len) {
                uint32_t csz = rd_u32(data + reloc_offset);
                uint16_t bkmagic = rd_u16(data + reloc_offset + 4);
                if (bkmagic == 0x75B1u && csz >= 2u &&
                    static_cast<uint64_t>(reloc_offset) + 4ull + static_cast<uint64_t>(csz) <= len) {
                    is_bitknit_reloc = true;
                    reloc_decomp.assign(static_cast<size_t>(raw_reloc_bytes) + 64u, 0u);
                    if (!gr2_decompress_bitknit(data + reloc_offset + 4, csz,
                                                static_cast<uint32_t>(raw_reloc_bytes),
                                                reloc_decomp.data())) {
                        err_msg = "GR2 BitKnit relocation decompression failed on section " + std::to_string(s);
                        return false;
                    }
                    reloc_ptr = reloc_decomp.data();
                }
            }

            if (!is_bitknit_reloc) {
                uint64_t reloc_end = static_cast<uint64_t>(reloc_offset) + raw_reloc_bytes;
                if (reloc_end > len) {
                    err_msg = "GR2 relocation table out of file bounds on section " + std::to_string(s);
                    return false;
                }
                reloc_ptr = data + reloc_offset;
            }

            sb.relocs.reserve(reloc_count);
            for (uint32_t r = 0; r < reloc_count; ++r) {
                const uint8_t* rp = reloc_ptr + static_cast<size_t>(r) * 12u;
                uint32_t from_off = rd_u32(rp + 0);
                uint32_t to_sec = rd_u32(rp + 4);
                uint32_t to_off = rd_u32(rp + 8);
                if (to_sec < section_count) {
                    sb.relocs[from_off] = Ref{to_sec, to_off, true};
                }
            }
        }
    }

    // 4. Parse RootObjectTypeDefinition & RootObject (granny_file_info)
    if (root_type_sec >= section_count || root_obj_sec >= section_count) {
        err_msg = "Invalid GR2 root type/object section index";
        return false;
    }

    Ref root_type_ref{root_type_sec, root_type_off, true};
    Ref root_obj_ref{root_obj_sec, root_obj_off, true};

    reader.detect_64bit_packing(root_type_ref);

    auto root_type = reader.parse_type(root_type_ref);
    if (!root_type || root_type->members.empty()) {
        err_msg = "Failed to parse GR2 root type definition";
        return false;
    }

    // 5a. Skeletons
    {
        std::vector<Ref> skel_refs;
        std::shared_ptr<StructType> skel_type;
        if (reader.get_array_of_refs(root_obj_ref, *root_type, "Skeletons", skel_refs, skel_type) &&
            skel_type) {
            out.skeletons.reserve(skel_refs.size());
            for (const Ref& sr : skel_refs) {
                if (!sr.valid) continue;
                Gr2Skeleton sk;
                extract_skeleton(reader, sr, *skel_type, sk);
                out.skeletons.push_back(std::move(sk));
            }
        }
    }

    // 5b. Meshes
    {
        std::vector<Ref> mesh_refs;
        std::shared_ptr<StructType> mesh_type;
        if (reader.get_array_of_refs(root_obj_ref, *root_type, "Meshes", mesh_refs, mesh_type) &&
            mesh_type) {
            out.meshes.reserve(mesh_refs.size());
            for (const Ref& mr : mesh_refs) {
                if (!mr.valid) continue;
                Gr2Mesh gm;
                extract_mesh(reader, mr, *mesh_type, gm);
                out.meshes.push_back(std::move(gm));
            }
        }
    }

    // Fallback: if Skeletons or Meshes were empty, check Models[]
    if (out.skeletons.empty() || out.meshes.empty()) {
        std::vector<Ref> model_refs;
        std::shared_ptr<StructType> model_type;
        if (reader.get_array_of_refs(root_obj_ref, *root_type, "Models", model_refs, model_type) &&
            model_type) {
            std::unordered_set<uint64_t> seen_skels;
            std::unordered_set<uint64_t> seen_meshes;
            bool need_skels = out.skeletons.empty();
            bool need_meshes = out.meshes.empty();

            for (const Ref& mod_ref : model_refs) {
                if (!mod_ref.valid) continue;

                if (need_skels) {
                    Ref sr;
                    std::shared_ptr<StructType> st;
                    if (reader.get_ref(mod_ref, *model_type, "Skeleton", sr, st) && st &&
                        seen_skels.insert(sr.key()).second) {
                        Gr2Skeleton sk;
                        extract_skeleton(reader, sr, *st, sk);
                        out.skeletons.push_back(std::move(sk));
                    }
                }

                if (need_meshes) {
                    uint32_t mb_cnt = 0;
                    Ref mb_ref;
                    std::shared_ptr<StructType> mb_type;
                    if (reader.get_ref_array(mod_ref, *model_type, "MeshBindings", mb_cnt, mb_ref, mb_type) &&
                        mb_type && mb_type->total_size > 0 && mb_cnt <= 4096u) {
                        for (uint32_t i = 0; i < mb_cnt; ++i) {
                            Ref br = {mb_ref.sec, mb_ref.off + i * mb_type->total_size, true};
                            Ref mr;
                            std::shared_ptr<StructType> mt;
                            if (reader.get_ref(br, *mb_type, "Mesh", mr, mt) && mt &&
                                seen_meshes.insert(mr.key()).second) {
                                Gr2Mesh gm;
                                extract_mesh(reader, mr, *mt, gm);
                                out.meshes.push_back(std::move(gm));
                            }
                        }
                    }
                }
            }
        }
    }

    // 5c. Animations
    {
        std::vector<Ref> anim_refs;
        std::shared_ptr<StructType> anim_type;
        if (reader.get_array_of_refs(root_obj_ref, *root_type, "Animations", anim_refs, anim_type) &&
            anim_type) {
            out.animations.reserve(anim_refs.size());
            for (const Ref& ar : anim_refs) {
                if (!ar.valid) continue;
                Gr2Animation ga;
                extract_animation(reader, ar, *anim_type, ga);
                out.animations.push_back(std::move(ga));
            }
        }
    }

    return true;
}

} // namespace m2
