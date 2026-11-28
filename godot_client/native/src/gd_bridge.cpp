#include <cstring>
#include <string>
#include <utility>
#include <vector>

#include "metin2_types.h"
#include "modern_aead.h"
#include "../include/gdextension_interface.h"

namespace {

// Godot 4.7.2 (64-bit, single-precision) opaque builtin storage sizes (verified via --dump-extension-api)
struct alignas(8) OpaqueString { uint8_t d[8]; };
struct alignas(8) OpaqueStringName { uint8_t d[8]; };
struct alignas(8) OpaqueVariant { uint8_t d[24]; };
struct alignas(8) OpaqueArray { uint8_t d[8]; };
struct alignas(8) OpaqueDictionary { uint8_t d[8]; };
struct alignas(8) OpaquePackedByteArray { uint8_t d[16]; };
struct alignas(8) OpaquePackedInt32Array { uint8_t d[16]; };
struct alignas(8) OpaquePackedFloat32Array { uint8_t d[16]; };
struct alignas(8) OpaquePackedVector2Array { uint8_t d[16]; };
struct alignas(8) OpaquePackedVector3Array { uint8_t d[16]; };
struct alignas(8) OpaquePackedStringArray { uint8_t d[16]; };
struct alignas(4) GDVec2 { float x, y; };
struct alignas(4) GDVec3 { float x, y, z; };
struct alignas(4) GDQuat { float x, y, z, w; };

struct GDAPI {
    GDExtensionInterfaceGetVariantFromTypeConstructor get_variant_from_type = nullptr;
    GDExtensionInterfaceGetVariantToTypeConstructor get_variant_to_type = nullptr;
    GDExtensionInterfaceVariantNewNil variant_new_nil = nullptr;
    GDExtensionInterfaceVariantDestroy variant_destroy = nullptr;
    GDExtensionInterfaceVariantGetPtrConstructor get_ptr_ctor = nullptr;
    GDExtensionInterfaceVariantGetPtrDestructor get_ptr_dtor = nullptr;
    GDExtensionInterfaceVariantGetPtrBuiltinMethod get_ptr_method = nullptr;

    GDExtensionInterfaceStringNewWithUtf8CharsAndLen str_new_utf8_len = nullptr;
    GDExtensionInterfaceStringToUtf8Chars str_to_utf8 = nullptr;
    GDExtensionInterfaceStringNameNewWithLatin1Chars sn_new_latin1 = nullptr;

    GDExtensionInterfacePackedByteArrayOperatorIndex pba_index = nullptr;
    GDExtensionInterfacePackedByteArrayOperatorIndexConst pba_index_const = nullptr;
    GDExtensionInterfacePackedInt32ArrayOperatorIndex pi32_index = nullptr;
    GDExtensionInterfacePackedInt32ArrayOperatorIndexConst pi32_index_const = nullptr;
    GDExtensionInterfacePackedFloat32ArrayOperatorIndex pf32_index = nullptr;
    GDExtensionInterfacePackedVector2ArrayOperatorIndex pv2_index = nullptr;
    GDExtensionInterfacePackedVector3ArrayOperatorIndex pv3_index = nullptr;
    GDExtensionInterfacePackedStringArrayOperatorIndex pstr_index = nullptr;
    GDExtensionInterfaceArrayOperatorIndex arr_index = nullptr;
    GDExtensionInterfaceDictionaryOperatorIndex dict_index = nullptr;

    GDExtensionInterfaceClassdbRegisterExtensionClass6 register_class6 = nullptr;
    GDExtensionInterfaceClassdbRegisterExtensionClassMethod register_method = nullptr;
    GDExtensionInterfaceClassdbConstructObject3 construct_obj3 = nullptr;
    GDExtensionInterfaceObjectSetInstance object_set_instance = nullptr;
    GDExtensionInterfaceObjectMethodBindCall object_method_bind_call = nullptr;
    GDExtensionInterfaceClassdbGetMethodBind get_method_bind = nullptr;

    GDExtensionVariantFromTypeConstructorFunc to_var[GDEXTENSION_VARIANT_TYPE_VARIANT_MAX] = {};
    GDExtensionTypeFromVariantConstructorFunc from_var[GDEXTENSION_VARIANT_TYPE_VARIANT_MAX] = {};
    GDExtensionPtrConstructor default_ctor[GDEXTENSION_VARIANT_TYPE_VARIANT_MAX] = {};
    GDExtensionPtrDestructor dtor[GDEXTENSION_VARIANT_TYPE_VARIANT_MAX] = {};

    GDExtensionPtrBuiltInMethod pba_size = nullptr, pba_resize = nullptr;
    GDExtensionPtrBuiltInMethod pi32_size = nullptr, pi32_resize = nullptr;
    GDExtensionPtrBuiltInMethod pf32_resize = nullptr;
    GDExtensionPtrBuiltInMethod pv2_resize = nullptr;
    GDExtensionPtrBuiltInMethod pv3_resize = nullptr;
    GDExtensionPtrBuiltInMethod pstr_resize = nullptr;
    GDExtensionPtrBuiltInMethod arr_resize = nullptr;
    GDExtensionMethodBindPtr obj_notification_bind = nullptr;
};

static GDAPI g_api;
static GDExtensionClassLibraryPtr g_library = nullptr;

struct StrName {
    OpaqueStringName raw{};
    explicit StrName(const char* s, bool is_static = false) {
        g_api.sn_new_latin1(&raw, s, is_static ? 1 : 0);
    }
    ~StrName() { g_api.dtor[GDEXTENSION_VARIANT_TYPE_STRING_NAME](&raw); }
    GDExtensionStringNamePtr ptr() { return &raw; }
    GDExtensionConstStringNamePtr cptr() const { return &raw; }
};

static std::string ensure_valid_utf8(const std::string& s) {
    // Fast check: pure ASCII or valid UTF-8 passes through unchanged
    bool valid = true;
    size_t i = 0;
    const size_t n = s.size();
    while (i < n) {
        uint8_t c = static_cast<uint8_t>(s[i]);
        if (c < 0x80) { ++i; continue; }
        if ((c & 0xE0) == 0xC0 && c >= 0xC2 && i + 1 < n &&
            (static_cast<uint8_t>(s[i + 1]) & 0xC0) == 0x80) { i += 2; continue; }
        if ((c & 0xF0) == 0xE0 && i + 2 < n &&
            (static_cast<uint8_t>(s[i + 1]) & 0xC0) == 0x80 &&
            (static_cast<uint8_t>(s[i + 2]) & 0xC0) == 0x80) {
            uint32_t cp = ((c & 0x0F) << 12) | ((static_cast<uint8_t>(s[i + 1]) & 0x3F) << 6) | (static_cast<uint8_t>(s[i + 2]) & 0x3F);
            if (cp >= 0x800 && !(cp >= 0xD800 && cp <= 0xDFFF)) { i += 3; continue; }
        }
        if ((c & 0xF8) == 0xF0 && c <= 0xF4 && i + 3 < n &&
            (static_cast<uint8_t>(s[i + 1]) & 0xC0) == 0x80 &&
            (static_cast<uint8_t>(s[i + 2]) & 0xC0) == 0x80 &&
            (static_cast<uint8_t>(s[i + 3]) & 0xC0) == 0x80) {
            uint32_t cp = ((c & 0x07) << 18) | ((static_cast<uint8_t>(s[i + 1]) & 0x3F) << 12) |
                          ((static_cast<uint8_t>(s[i + 2]) & 0x3F) << 6) | (static_cast<uint8_t>(s[i + 3]) & 0x3F);
            if (cp >= 0x10000 && cp <= 0x10FFFF) { i += 4; continue; }
        }
        valid = false;
        break;
    }
    if (valid) return s;
    // Lossless Latin-1 (U+0080..U+00FF) UTF-8 encoding for raw EUC-KR / CP949 legacy bytes
    std::string out;
    out.reserve(n * 2);
    for (uint8_t b : s) {
        if (b < 0x80) {
            out.push_back(static_cast<char>(b));
        } else {
            out.push_back(static_cast<char>(0xC0 | (b >> 6)));
            out.push_back(static_cast<char>(0x80 | (b & 0x3F)));
        }
    }
    return out;
}

struct GDStr {
    OpaqueString raw{};
    GDStr() { g_api.default_ctor[GDEXTENSION_VARIANT_TYPE_STRING](&raw, nullptr); }
    explicit GDStr(const std::string& s) {
        std::string safe = ensure_valid_utf8(s);
        g_api.str_new_utf8_len(&raw, safe.c_str(), static_cast<GDExtensionInt>(safe.size()));
    }
    explicit GDStr(const char* s) {
        std::string safe = ensure_valid_utf8(s ? std::string(s) : std::string());
        g_api.str_new_utf8_len(&raw, safe.c_str(), static_cast<GDExtensionInt>(safe.size()));
    }
    ~GDStr() { g_api.dtor[GDEXTENSION_VARIANT_TYPE_STRING](&raw); }
    std::string to_std() const {
        GDExtensionInt n = g_api.str_to_utf8(&raw, nullptr, 0);
        if (n <= 0) return {};
        std::string out(static_cast<size_t>(n), '\0');
        g_api.str_to_utf8(&raw, &out[0], n);
        return out;
    }
    GDExtensionStringPtr ptr() { return &raw; }
};

struct GDVar {
    OpaqueVariant raw{};
    GDVar() { g_api.variant_new_nil(&raw); }
    ~GDVar() { g_api.variant_destroy(&raw); }
    GDVar(const GDVar&) = delete;
    GDVar& operator=(const GDVar&) = delete;

    static void set_bool(GDExtensionVariantPtr dst, bool v) {
        g_api.variant_destroy(dst);
        GDExtensionBool b = v ? 1 : 0;
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_BOOL](dst, &b);
    }
    static void set_int(GDExtensionVariantPtr dst, int64_t v) {
        g_api.variant_destroy(dst);
        GDExtensionInt i = v;
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_INT](dst, &i);
    }
    static void set_float(GDExtensionVariantPtr dst, double v) {
        g_api.variant_destroy(dst);
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_FLOAT](dst, &v);
    }
    static void set_str(GDExtensionVariantPtr dst, const std::string& s) {
        g_api.variant_destroy(dst);
        GDStr gs(s);
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_STRING](dst, &gs.raw);
    }
    static void set_vec3(GDExtensionVariantPtr dst, const m2::Vec3& v) {
        g_api.variant_destroy(dst);
        GDVec3 gv{v.x, v.y, v.z};
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_VECTOR3](dst, &gv);
    }
    static void set_quat(GDExtensionVariantPtr dst, const m2::Quat& q) {
        g_api.variant_destroy(dst);
        GDQuat gq{q.x, q.y, q.z, q.w};
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_QUATERNION](dst, &gq);
    }
};

std::string arg_to_str(GDExtensionConstVariantPtr v) {
    GDStr gs;
    g_api.dtor[GDEXTENSION_VARIANT_TYPE_STRING](&gs.raw);
    g_api.from_var[GDEXTENSION_VARIANT_TYPE_STRING](&gs.raw, const_cast<GDExtensionVariantPtr>(v));
    return gs.to_std();
}

int64_t arg_to_int(GDExtensionConstVariantPtr v) {
    GDExtensionInt val = 0;
    g_api.from_var[GDEXTENSION_VARIANT_TYPE_INT](&val, const_cast<GDExtensionVariantPtr>(v));
    return val;
}

double arg_to_float(GDExtensionConstVariantPtr v) {
    double val = 0.0;
    g_api.from_var[GDEXTENSION_VARIANT_TYPE_FLOAT](&val, const_cast<GDExtensionVariantPtr>(v));
    return val;
}

bool arg_to_bool(GDExtensionConstVariantPtr v) {
    GDExtensionBool val = 0;
    g_api.from_var[GDEXTENSION_VARIANT_TYPE_BOOL](&val, const_cast<GDExtensionVariantPtr>(v));
    return val != 0;
}

std::vector<uint8_t> arg_to_bytes(GDExtensionConstVariantPtr v) {
    OpaquePackedByteArray arr{};
    g_api.from_var[GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY](&arr, const_cast<GDExtensionVariantPtr>(v));
    GDExtensionInt sz = 0;
    g_api.pba_size(&arr, nullptr, &sz, 0);
    std::vector<uint8_t> out;
    if (sz > 0) {
        out.resize(static_cast<size_t>(sz));
        const uint8_t* p = g_api.pba_index_const(&arr, 0);
        if (p) std::memcpy(out.data(), p, static_cast<size_t>(sz));
    }
    g_api.dtor[GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY](&arr);
    return out;
}

std::vector<int32_t> arg_to_i32s(GDExtensionConstVariantPtr v) {
    OpaquePackedInt32Array arr{};
    g_api.from_var[GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY](&arr, const_cast<GDExtensionVariantPtr>(v));
    GDExtensionInt sz = 0;
    g_api.pi32_size(&arr, nullptr, &sz, 0);
    std::vector<int32_t> out;
    if (sz > 0) {
        out.resize(static_cast<size_t>(sz));
        const int32_t* p = g_api.pi32_index_const(&arr, 0);
        if (p) std::memcpy(out.data(), p, static_cast<size_t>(sz) * sizeof(int32_t));
    }
    g_api.dtor[GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY](&arr);
    return out;
}

void assign_pba(GDExtensionVariantPtr dst, const uint8_t* data, size_t n) {
    g_api.variant_destroy(dst);
    OpaquePackedByteArray arr{};
    g_api.default_ctor[GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY](&arr, nullptr);
    if (n > 0) {
        GDExtensionInt sz = static_cast<GDExtensionInt>(n);
        const void* args[1] = { &sz };
        GDExtensionInt ret = 0;
        g_api.pba_resize(&arr, args, &ret, 1);
        uint8_t* p = g_api.pba_index(&arr, 0);
        if (p) std::memcpy(p, data, n);
    }
    g_api.to_var[GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY](dst, &arr);
    g_api.dtor[GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY](&arr);
}

void assign_pi32(GDExtensionVariantPtr dst, const int32_t* data, size_t n) {
    g_api.variant_destroy(dst);
    OpaquePackedInt32Array arr{};
    g_api.default_ctor[GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY](&arr, nullptr);
    if (n > 0) {
        GDExtensionInt sz = static_cast<GDExtensionInt>(n);
        const void* args[1] = { &sz };
        GDExtensionInt ret = 0;
        g_api.pi32_resize(&arr, args, &ret, 1);
        int32_t* p = g_api.pi32_index(&arr, 0);
        if (p) std::memcpy(p, data, n * sizeof(int32_t));
    }
    g_api.to_var[GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY](dst, &arr);
    g_api.dtor[GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY](&arr);
}

void assign_pf32(GDExtensionVariantPtr dst, const float* data, size_t n) {
    g_api.variant_destroy(dst);
    OpaquePackedFloat32Array arr{};
    g_api.default_ctor[GDEXTENSION_VARIANT_TYPE_PACKED_FLOAT32_ARRAY](&arr, nullptr);
    if (n > 0) {
        GDExtensionInt sz = static_cast<GDExtensionInt>(n);
        const void* args[1] = { &sz };
        GDExtensionInt ret = 0;
        g_api.pf32_resize(&arr, args, &ret, 1);
        float* p = g_api.pf32_index(&arr, 0);
        if (p) std::memcpy(p, data, n * sizeof(float));
    }
    g_api.to_var[GDEXTENSION_VARIANT_TYPE_PACKED_FLOAT32_ARRAY](dst, &arr);
    g_api.dtor[GDEXTENSION_VARIANT_TYPE_PACKED_FLOAT32_ARRAY](&arr);
}

void assign_pv2(GDExtensionVariantPtr dst, const std::vector<m2::Vec2>& v) {
    g_api.variant_destroy(dst);
    OpaquePackedVector2Array arr{};
    g_api.default_ctor[GDEXTENSION_VARIANT_TYPE_PACKED_VECTOR2_ARRAY](&arr, nullptr);
    if (!v.empty()) {
        GDExtensionInt sz = static_cast<GDExtensionInt>(v.size());
        const void* args[1] = { &sz };
        GDExtensionInt ret = 0;
        g_api.pv2_resize(&arr, args, &ret, 1);
        auto* p = static_cast<GDVec2*>(g_api.pv2_index(&arr, 0));
        if (p) {
            for (size_t i = 0; i < v.size(); ++i) p[i] = {v[i].x, v[i].y};
        }
    }
    g_api.to_var[GDEXTENSION_VARIANT_TYPE_PACKED_VECTOR2_ARRAY](dst, &arr);
    g_api.dtor[GDEXTENSION_VARIANT_TYPE_PACKED_VECTOR2_ARRAY](&arr);
}

void assign_pv3(GDExtensionVariantPtr dst, const std::vector<m2::Vec3>& v) {
    g_api.variant_destroy(dst);
    OpaquePackedVector3Array arr{};
    g_api.default_ctor[GDEXTENSION_VARIANT_TYPE_PACKED_VECTOR3_ARRAY](&arr, nullptr);
    if (!v.empty()) {
        GDExtensionInt sz = static_cast<GDExtensionInt>(v.size());
        const void* args[1] = { &sz };
        GDExtensionInt ret = 0;
        g_api.pv3_resize(&arr, args, &ret, 1);
        auto* p = static_cast<GDVec3*>(g_api.pv3_index(&arr, 0));
        if (p) {
            for (size_t i = 0; i < v.size(); ++i) p[i] = {v[i].x, v[i].y, v[i].z};
        }
    }
    g_api.to_var[GDEXTENSION_VARIANT_TYPE_PACKED_VECTOR3_ARRAY](dst, &arr);
    g_api.dtor[GDEXTENSION_VARIANT_TYPE_PACKED_VECTOR3_ARRAY](&arr);
}

void assign_pstr(GDExtensionVariantPtr dst, const std::vector<std::string>& v) {
    g_api.variant_destroy(dst);
    OpaquePackedStringArray arr{};
    g_api.default_ctor[GDEXTENSION_VARIANT_TYPE_PACKED_STRING_ARRAY](&arr, nullptr);
    if (!v.empty()) {
        GDExtensionInt sz = static_cast<GDExtensionInt>(v.size());
        const void* args[1] = { &sz };
        GDExtensionInt ret = 0;
        g_api.pstr_resize(&arr, args, &ret, 1);
        for (size_t i = 0; i < v.size(); ++i) {
            GDExtensionStringPtr sp = g_api.pstr_index(&arr, static_cast<GDExtensionInt>(i));
            g_api.dtor[GDEXTENSION_VARIANT_TYPE_STRING](sp);
            std::string safe = ensure_valid_utf8(v[i]);
            g_api.str_new_utf8_len(sp, safe.c_str(), static_cast<GDExtensionInt>(safe.size()));
        }
    }
    g_api.to_var[GDEXTENSION_VARIANT_TYPE_PACKED_STRING_ARRAY](dst, &arr);
    g_api.dtor[GDEXTENSION_VARIANT_TYPE_PACKED_STRING_ARRAY](&arr);
}

struct GDDict {
    OpaqueDictionary raw{};
    GDDict() { g_api.default_ctor[GDEXTENSION_VARIANT_TYPE_DICTIONARY](&raw, nullptr); }
    ~GDDict() { g_api.dtor[GDEXTENSION_VARIANT_TYPE_DICTIONARY](&raw); }
    GDExtensionVariantPtr slot(const char* key) {
        GDVar k;
        GDVar::set_str(&k.raw, key);
        return g_api.dict_index(&raw, &k.raw);
    }
    void set_bool(const char* k, bool v) { GDVar::set_bool(slot(k), v); }
    void set_int(const char* k, int64_t v) { GDVar::set_int(slot(k), v); }
    void set_float(const char* k, double v) { GDVar::set_float(slot(k), v); }
    void set_str(const char* k, const std::string& v) { GDVar::set_str(slot(k), v); }
    void set_vec3(const char* k, const m2::Vec3& v) { GDVar::set_vec3(slot(k), v); }
    void set_quat(const char* k, const m2::Quat& v) { GDVar::set_quat(slot(k), v); }
    void set_pba(const char* k, const std::vector<uint8_t>& v) { assign_pba(slot(k), v.data(), v.size()); }
    void set_pi32(const char* k, const int32_t* p, size_t n) { assign_pi32(slot(k), p, n); }
    void set_pf32(const char* k, const float* p, size_t n) { assign_pf32(slot(k), p, n); }
    void set_pv2(const char* k, const std::vector<m2::Vec2>& v) { assign_pv2(slot(k), v); }
    void set_pv3(const char* k, const std::vector<m2::Vec3>& v) { assign_pv3(slot(k), v); }
    void set_pstr(const char* k, const std::vector<std::string>& v) { assign_pstr(slot(k), v); }
    void set_dict(const char* k, GDDict& d) {
        auto* s = slot(k);
        g_api.variant_destroy(s);
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_DICTIONARY](s, &d.raw);
    }
    void move_to_variant(GDExtensionVariantPtr dst) {
        g_api.variant_destroy(dst);
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_DICTIONARY](dst, &raw);
    }
};

struct GDArray {
    OpaqueArray raw{};
    explicit GDArray(size_t n = 0) {
        g_api.default_ctor[GDEXTENSION_VARIANT_TYPE_ARRAY](&raw, nullptr);
        if (n > 0) resize(n);
    }
    ~GDArray() { g_api.dtor[GDEXTENSION_VARIANT_TYPE_ARRAY](&raw); }
    void resize(size_t n) {
        GDExtensionInt sz = static_cast<GDExtensionInt>(n);
        const void* args[1] = { &sz };
        GDExtensionInt ret = 0;
        g_api.arr_resize(&raw, args, &ret, 1);
    }
    GDExtensionVariantPtr slot(size_t i) {
        return g_api.arr_index(&raw, static_cast<GDExtensionInt>(i));
    }
    void set_dict(size_t i, GDDict& d) {
        auto* s = slot(i);
        g_api.variant_destroy(s);
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_DICTIONARY](s, &d.raw);
    }
    void move_to_dict(GDDict& dst, const char* k) {
        auto* s = dst.slot(k);
        g_api.variant_destroy(s);
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_ARRAY](s, &raw);
    }
    void move_to_variant(GDExtensionVariantPtr dst) {
        g_api.variant_destroy(dst);
        g_api.to_var[GDEXTENSION_VARIANT_TYPE_ARRAY](dst, &raw);
    }
};

void pack_simple_mesh(GDDict& dst, const char* key, const m2::SimpleMesh& m) {
    GDDict md;
    md.set_pv3("positions", m.positions);
    md.set_pv3("normals", m.normals);
    md.set_pv2("uvs", m.uvs);
    md.set_pi32("indices", m.indices.data(), m.indices.size());
    if (!m.colors.empty()) md.set_pba("colors", m.colors);
    dst.set_dict(key, md);
}

struct Metin2NativeInstance {
    m2::EterPackVFS vfs;
};

static GDExtensionObjectPtr m2_create_instance(void* /*userdata*/, GDExtensionBool notify_postinit) {
    StrName parent("RefCounted");
    StrName cls("Metin2Native");
    GDExtensionObjectPtr obj = g_api.construct_obj3(parent.cptr());
    auto* inst = new Metin2NativeInstance();
    g_api.object_set_instance(obj, cls.cptr(), inst);
    if (notify_postinit && g_api.obj_notification_bind) {
        GDVar a0, a1, ret;
        GDVar::set_int(&a0.raw, 0);
        GDVar::set_bool(&a1.raw, false);
        GDExtensionConstVariantPtr args[2] = { &a0.raw, &a1.raw };
        GDExtensionCallError err{};
        g_api.object_method_bind_call(g_api.obj_notification_bind, obj, args, 2, &ret.raw, &err);
    }
    return obj;
}

static void m2_free_instance(void* /*userdata*/, GDExtensionClassInstancePtr instance) {
    delete static_cast<Metin2NativeInstance*>(instance);
}

#define M2_METHOD(name) \
static void name(void*, GDExtensionClassInstancePtr p_inst, const GDExtensionConstVariantPtr* p_args, GDExtensionInt p_argc, GDExtensionVariantPtr r_ret, GDExtensionCallError* r_err)

M2_METHOD(fn_init_packs) {
    auto* self = static_cast<Metin2NativeInstance*>(p_inst);
    std::string dir = (p_argc >= 1) ? arg_to_str(p_args[0]) : "";
    int count = self->vfs.init_packs(dir);
    GDVar::set_int(r_ret, count);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_file_exists) {
    auto* self = static_cast<Metin2NativeInstance*>(p_inst);
    std::string path = (p_argc >= 1) ? arg_to_str(p_args[0]) : "";
    GDVar::set_bool(r_ret, self->vfs.file_exists(path));
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_read_file) {
    auto* self = static_cast<Metin2NativeInstance*>(p_inst);
    std::string path = (p_argc >= 1) ? arg_to_str(p_args[0]) : "";
    std::vector<uint8_t> buf;
    self->vfs.read_file(path, buf);
    assign_pba(r_ret, buf.data(), buf.size());
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_list_files) {
    auto* self = static_cast<Metin2NativeInstance*>(p_inst);
    std::string prefix = (p_argc >= 1) ? arg_to_str(p_args[0]) : "";
    std::string ext = (p_argc >= 2) ? arg_to_str(p_args[1]) : "";
    auto files = self->vfs.list_files(prefix, ext);
    assign_pstr(r_ret, files);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_tea_encrypt) {
    auto data = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    auto kv = (p_argc >= 2) ? arg_to_i32s(p_args[1]) : std::vector<int32_t>{};
    uint32_t key[4] = {};
    for (size_t i = 0; i < 4 && i < kv.size(); ++i) key[i] = static_cast<uint32_t>(kv[i]);
    size_t padded = (data.size() + 7) & ~size_t(7);
    data.resize(padded, 0);
    std::vector<uint8_t> out(padded, 0);
    if (padded > 0) {
        m2::tea_encrypt_buf(reinterpret_cast<uint32_t*>(out.data()),
                            reinterpret_cast<const uint32_t*>(data.data()), key, padded);
    }
    assign_pba(r_ret, out.data(), out.size());
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_tea_decrypt) {
    auto data = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    auto kv = (p_argc >= 2) ? arg_to_i32s(p_args[1]) : std::vector<int32_t>{};
    uint32_t key[4] = {};
    for (size_t i = 0; i < 4 && i < kv.size(); ++i) key[i] = static_cast<uint32_t>(kv[i]);
    size_t aligned = data.size() & ~size_t(7);
    std::vector<uint8_t> out(aligned, 0);
    if (aligned > 0) {
        m2::tea_decrypt_buf(reinterpret_cast<uint32_t*>(out.data()),
                            reinterpret_cast<const uint32_t*>(data.data()), key, aligned);
    }
    assign_pba(r_ret, out.data(), out.size());
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_build_myevan_key) {
    auto kv = (p_argc >= 1) ? arg_to_i32s(p_args[0]) : std::vector<int32_t>{};
    uint32_t ck[4] = {}, dk[4] = {};
    for (size_t i = 0; i < 4 && i < kv.size(); ++i) ck[i] = static_cast<uint32_t>(kv[i]);
    m2::build_myevan_decrypt_key(ck, dk);
    int32_t out[4];
    for (int i = 0; i < 4; ++i) out[i] = static_cast<int32_t>(dk[i]);
    assign_pi32(r_ret, out, 4);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_pm2v1_keygen) {
    std::array<uint8_t, 32> sk{}, pk{};
    bool ok = m2::pm2v1_keygen(sk, pk);
    GDDict d;
    d.set_bool("ok", ok);
    if (ok) {
        assign_pba(d.slot("secret"), sk.data(), sk.size());
        assign_pba(d.slot("public"), pk.data(), pk.size());
    }
    d.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_pm2v1_derive_keys) {
    int64_t tok = (p_argc >= 1) ? arg_to_int(p_args[0]) : 0;
    auto sk = (p_argc >= 2) ? arg_to_bytes(p_args[1]) : std::vector<uint8_t>{};
    auto cpk = (p_argc >= 3) ? arg_to_bytes(p_args[2]) : std::vector<uint8_t>{};
    auto spk = (p_argc >= 4) ? arg_to_bytes(p_args[3]) : std::vector<uint8_t>{};
    GDDict d;
    if (sk.size() != 32 || cpk.size() != 32 || spk.size() != 32) {
        d.set_bool("ok", false);
    } else {
        std::array<uint8_t, 32> c2s{}, s2c{};
        bool ok = m2::pm2v1_derive_keys(static_cast<uint32_t>(tok), sk.data(), cpk.data(), spk.data(), c2s, s2c);
        d.set_bool("ok", ok);
        if (ok) {
            assign_pba(d.slot("c2s"), c2s.data(), c2s.size());
            assign_pba(d.slot("s2c"), s2c.data(), s2c.size());
        }
    }
    d.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_pm2v1_seal) {
    auto key = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    int64_t seq = (p_argc >= 2) ? arg_to_int(p_args[1]) : 0;
    auto pt = (p_argc >= 3) ? arg_to_bytes(p_args[2]) : std::vector<uint8_t>{};
    if (key.size() != 32 || seq < 0) {
        assign_pba(r_ret, nullptr, 0);
    } else {
        auto out = m2::pm2v1_seal_frame(key.data(), static_cast<uint64_t>(seq), pt.data(), pt.size());
        assign_pba(r_ret, out.data(), out.size());
    }
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_pm2v1_open) {
    auto key = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    int64_t seq = (p_argc >= 2) ? arg_to_int(p_args[1]) : 0;
    auto frame = (p_argc >= 3) ? arg_to_bytes(p_args[2]) : std::vector<uint8_t>{};
    GDDict d;
    if (key.size() != 32 || seq < 0) {
        d.set_bool("ok", false);
    } else {
        std::vector<uint8_t> pt;
        bool ok = m2::pm2v1_open_frame(key.data(), static_cast<uint64_t>(seq), frame.data(), frame.size(), pt);
        d.set_bool("ok", ok);
        if (ok) {
            d.set_pba("data", pt);
        }
    }
    d.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_pm2v1_self_test) {
    GDVar::set_bool(r_ret, m2::pm2v1_self_test());
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_load_item_proto) {
    auto data = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    std::vector<m2::ItemProtoEntry> items;
    m2::parse_item_proto(data.data(), data.size(), items);
    GDArray arr(items.size());
    for (size_t i = 0; i < items.size(); ++i) {
        const auto& it = items[i];
        GDDict d;
        d.set_int("vnum", it.vnum);
        d.set_int("vnum_range", it.vnum_range);
        d.set_str("name", it.name);
        d.set_str("locale_name", it.locale_name);
        d.set_int("type", it.type);
        d.set_int("subtype", it.subtype);
        d.set_int("weight", it.weight);
        d.set_int("size", it.size);
        d.set_int("antiflags", it.antiflags);
        d.set_int("flags", it.flags);
        d.set_int("wearflags", it.wearflags);
        d.set_int("immuneflag", it.immuneflag);
        d.set_int("buy_price", it.buy_price);
        d.set_int("sell_price", it.sell_price);
        int32_t lim[4] = { it.limit_types[0], it.limit_values[0], it.limit_types[1], it.limit_values[1] };
        d.set_pi32("limits", lim, 4);
        int32_t app[6] = { it.apply_types[0], it.apply_values[0], it.apply_types[1], it.apply_values[1], it.apply_types[2], it.apply_values[2] };
        d.set_pi32("applies", app, 6);
        d.set_pi32("values", it.values, 6);
        d.set_pi32("sockets", it.sockets, 3);
        d.set_int("refined_vnum", it.refined_vnum);
        d.set_int("refine_set", it.refine_set);
        d.set_int("magic_pct", it.magic_pct);
        d.set_int("specular", it.specular);
        d.set_int("gain_socket_pct", it.gain_socket_pct);
        arr.set_dict(i, d);
    }
    arr.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_load_mob_proto) {
    auto data = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    std::vector<m2::MobProtoEntry> mobs;
    m2::parse_mob_proto(data.data(), data.size(), mobs);
    GDArray arr(mobs.size());
    for (size_t i = 0; i < mobs.size(); ++i) {
        const auto& m = mobs[i];
        GDDict d;
        d.set_int("vnum", m.vnum);
        d.set_str("name", m.name);
        d.set_str("locale_name", m.locale_name);
        d.set_int("type", m.type);
        d.set_int("rank", m.rank);
        d.set_int("battle_type", m.battle_type);
        d.set_int("level", m.level);
        d.set_int("size", m.size);
        d.set_int("gold_min", m.gold_min);
        d.set_int("gold_max", m.gold_max);
        d.set_int("exp", m.exp);
        d.set_int("max_hp", m.max_hp);
        d.set_int("def", m.def);
        d.set_int("ai_flag", m.ai_flag);
        d.set_int("race_flag", m.race_flag);
        d.set_int("immune_flag", m.immune_flag);
        d.set_int("st", m.st);
        d.set_int("dx", m.dx);
        d.set_int("ht", m.ht);
        d.set_int("iq", m.iq);
        d.set_int("damage_min", m.damage_min);
        d.set_int("damage_max", m.damage_max);
        d.set_int("attack_speed", m.attack_speed);
        d.set_int("move_speed", m.move_speed);
        d.set_int("aggressive_hp_pct", m.aggressive_hp_pct);
        d.set_int("aggressive_sight", m.aggressive_sight);
        d.set_int("attack_range", m.attack_range);
        d.set_int("drop_item_vnum", m.drop_item_vnum);
        d.set_int("mount_capacity", m.mount_capacity);
        d.set_int("on_click", m.on_click);
        d.set_int("empire", m.empire);
        d.set_str("folder", m.folder);
        d.set_float("dam_multiply", m.dam_multiply);
        arr.set_dict(i, d);
    }
    arr.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_decode_image_rgba) {
    auto data = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    std::string ext = (p_argc >= 2) ? arg_to_str(p_args[1]) : "";
    bool ckey = (p_argc >= 3) ? arg_to_bool(p_args[2]) : false;
    m2::DecodedImage img;
    bool ok = m2::decode_image_rgba(data.data(), data.size(), ext, ckey, img);
    GDDict d;
    d.set_bool("ok", ok);
    d.set_int("width", img.width);
    d.set_int("height", img.height);
    if (ok) d.set_pba("rgba", img.rgba);
    d.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_load_gr2) {
    auto data = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    m2::Gr2File gr2;
    std::string err;
    bool ok = m2::parse_gr2(data.data(), data.size(), gr2, err);
    GDDict root;
    root.set_bool("ok", ok);
    if (!err.empty()) root.set_str("error", err);

    GDArray skels(gr2.skeletons.size());
    for (size_t i = 0; i < gr2.skeletons.size(); ++i) {
        const auto& sk = gr2.skeletons[i];
        GDDict sd;
        sd.set_str("name", sk.name);
        GDArray bones(sk.bones.size());
        for (size_t b = 0; b < sk.bones.size(); ++b) {
            const auto& bn = sk.bones[b];
            GDDict bd;
            bd.set_str("name", bn.name);
            bd.set_int("parent_index", bn.parent_index);
            bd.set_vec3("pos", bn.pos);
            bd.set_quat("rot", bn.rot);
            bd.set_vec3("scale", bn.scale);
            bd.set_pf32("inv_world", bn.inv_world, 16);
            bones.set_dict(b, bd);
        }
        bones.move_to_dict(sd, "bones");
        skels.set_dict(i, sd);
    }
    skels.move_to_dict(root, "skeletons");

    GDArray meshes(gr2.meshes.size());
    for (size_t i = 0; i < gr2.meshes.size(); ++i) {
        const auto& m = gr2.meshes[i];
        GDDict md;
        md.set_str("name", m.name);
        md.set_bool("is_rigid", m.is_rigid);
        md.set_bool("two_sided", m.two_sided);
        md.set_pv3("positions", m.positions);
        md.set_pv3("normals", m.normals);
        md.set_pv2("uvs", m.uvs);
        if (!m.bone_indices.empty()) md.set_pi32("bone_indices", m.bone_indices.data(), m.bone_indices.size());
        if (!m.bone_weights.empty()) md.set_pf32("bone_weights", m.bone_weights.data(), m.bone_weights.size());
        md.set_pi32("indices", m.indices.data(), m.indices.size());
        md.set_pstr("bone_names", m.bone_names);

        GDArray groups(m.groups.size());
        for (size_t g = 0; g < m.groups.size(); ++g) {
            GDDict gd;
            gd.set_int("material_index", m.groups[g].material_index);
            gd.set_int("tri_first", m.groups[g].tri_first);
            gd.set_int("tri_count", m.groups[g].tri_count);
            groups.set_dict(g, gd);
        }
        groups.move_to_dict(md, "groups");

        GDArray mats(m.materials.size());
        for (size_t mt = 0; mt < m.materials.size(); ++mt) {
            GDDict mtd;
            mtd.set_str("name", m.materials[mt].name);
            mtd.set_str("diffuse_texture", m.materials[mt].diffuse_texture);
            mtd.set_str("opacity_texture", m.materials[mt].opacity_texture);
            mtd.set_bool("two_sided", m.materials[mt].two_sided);
            mtd.set_bool("is_blend", m.materials[mt].is_blend);
            mats.set_dict(mt, mtd);
        }
        mats.move_to_dict(md, "materials");
        meshes.set_dict(i, md);
    }
    meshes.move_to_dict(root, "meshes");

    GDArray anims(gr2.animations.size());
    for (size_t i = 0; i < gr2.animations.size(); ++i) {
        const auto& a = gr2.animations[i];
        GDDict ad;
        ad.set_str("name", a.name);
        ad.set_float("duration", a.duration);
        ad.set_float("time_step", a.time_step);
        GDArray tracks(a.tracks.size());
        for (size_t t = 0; t < a.tracks.size(); ++t) {
            const auto& tr = a.tracks[t];
            GDDict td;
            td.set_str("bone_name", tr.bone_name);
            td.set_pf32("times", tr.times.data(), tr.times.size());
            td.set_pv3("positions", tr.positions);
            std::vector<float> qf;
            qf.reserve(tr.rotations.size() * 4);
            for (const auto& q : tr.rotations) {
                qf.push_back(q.x); qf.push_back(q.y); qf.push_back(q.z); qf.push_back(q.w);
            }
            td.set_pf32("rotations", qf.data(), qf.size());
            td.set_pv3("scales", tr.scales);
            tracks.set_dict(t, td);
        }
        tracks.move_to_dict(ad, "tracks");
        anims.set_dict(i, ad);
    }
    anims.move_to_dict(root, "animations");

    root.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_load_spt) {
    auto data = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    std::string base_dir = (p_argc >= 2) ? arg_to_str(p_args[1]) : "";
    m2::SptTreeData spt;
    bool ok = m2::parse_spt(data.data(), data.size(), base_dir, spt);
    GDDict d;
    d.set_bool("ok", ok);
    d.set_str("branch_texture", spt.branch_texture);
    d.set_str("composite_texture", spt.composite_texture);
    d.set_float("height_m", spt.height_m);
    d.set_float("radius_m", spt.radius_m);
    pack_simple_mesh(d, "branch_mesh", spt.branch_mesh);
    pack_simple_mesh(d, "leaf_mesh", spt.leaf_mesh);
    d.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_load_mde) {
    auto data = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    m2::MdeData mde;
    bool ok = m2::parse_mde(data.data(), data.size(), mde);
    GDDict d;
    d.set_bool("ok", ok);
    d.set_int("frame_count", mde.frame_count);
    GDArray geoms(mde.geoms.size());
    for (size_t i = 0; i < mde.geoms.size(); ++i) {
        GDDict gd;
        gd.set_str("object_name", mde.geoms[i].object_name);
        gd.set_str("diffuse_map", mde.geoms[i].diffuse_map);
        GDArray frames(mde.geoms[i].frames.size());
        for (size_t f = 0; f < mde.geoms[i].frames.size(); ++f) {
            const auto& fr = mde.geoms[i].frames[f];
            GDDict fd;
            fd.set_float("visibility", fr.visibility);
            fd.set_pv3("positions", fr.positions);
            fd.set_pv2("uvs", fr.uvs);
            fd.set_pi32("indices", fr.indices.data(), fr.indices.size());
            frames.set_dict(f, fd);
        }
        frames.move_to_dict(gd, "frames");
        geoms.set_dict(i, gd);
    }
    geoms.move_to_dict(d, "geoms");
    d.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_load_mdatr) {
    auto data = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    m2::MdatrData mdatr;
    bool ok = m2::parse_mdatr(data.data(), data.size(), mdatr);
    GDDict d;
    d.set_bool("ok", ok);
    GDArray cols(mdatr.collisions.size());
    for (size_t i = 0; i < mdatr.collisions.size(); ++i) {
        const auto& c = mdatr.collisions[i];
        GDDict cd;
        cd.set_int("type", c.type);
        cd.set_vec3("position", c.position);
        cd.set_vec3("dimensions", c.dimensions);
        cd.set_quat("rotation", c.rotation);
        cd.set_float("radius", c.radius);
        cols.set_dict(i, cd);
    }
    cols.move_to_dict(d, "collisions");
    d.set_pv3("height_verts", mdatr.height_verts);
    d.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

static void pack_terrain_chunk_dict(bool ok, const m2::TerrainChunkData& chunk, GDDict& d) {
    d.set_bool("ok", ok);
    d.set_int("cx", chunk.cx);
    d.set_int("cy", chunk.cy);
    d.set_pf32("heights", chunk.heights.data(), chunk.heights.size());
    d.set_pba("attrs", chunk.attrs);
    d.set_pi32("active_layers", chunk.active_layers.data(), chunk.active_layers.size());
    d.set_pba("splat_indices_rgba", chunk.splat_indices_rgba);
    d.set_pba("splat_weights_rgba", chunk.splat_weights_rgba);
    pack_simple_mesh(d, "terrain_mesh", chunk.terrain_mesh);
    pack_simple_mesh(d, "water_mesh", chunk.water_mesh);
    d.set_pf32("water_heights", chunk.water_heights.data(), chunk.water_heights.size());
}

M2_METHOD(fn_load_terrain_chunk) {
    auto hraw = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    auto traw = (p_argc >= 2) ? arg_to_bytes(p_args[1]) : std::vector<uint8_t>{};
    auto araw = (p_argc >= 3) ? arg_to_bytes(p_args[2]) : std::vector<uint8_t>{};
    auto wraw = (p_argc >= 4) ? arg_to_bytes(p_args[3]) : std::vector<uint8_t>{};
    auto sraw = (p_argc >= 5) ? arg_to_bytes(p_args[4]) : std::vector<uint8_t>{};
    float hscale = (p_argc >= 6) ? static_cast<float>(arg_to_float(p_args[5])) : 0.5f;
    int cx = (p_argc >= 7) ? static_cast<int>(arg_to_int(p_args[6])) : 0;
    int cy = (p_argc >= 8) ? static_cast<int>(arg_to_int(p_args[7])) : 0;

    m2::TerrainChunkData chunk;
    bool ok = m2::build_terrain_chunk(
        hraw.data(), hraw.size(),
        traw.data(), traw.size(),
        araw.data(), araw.size(),
        wraw.data(), wraw.size(),
        sraw.data(), sraw.size(),
        hscale, cx, cy, chunk);

    GDDict d;
    pack_terrain_chunk_dict(ok, chunk, d);
    d.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

M2_METHOD(fn_build_terrain_chunk_modern) {
    auto hpng = (p_argc >= 1) ? arg_to_bytes(p_args[0]) : std::vector<uint8_t>{};
    auto tpng = (p_argc >= 2) ? arg_to_bytes(p_args[1]) : std::vector<uint8_t>{};
    auto apng = (p_argc >= 3) ? arg_to_bytes(p_args[2]) : std::vector<uint8_t>{};
    auto wpng = (p_argc >= 4) ? arg_to_bytes(p_args[3]) : std::vector<uint8_t>{};
    auto wheights = (p_argc >= 5) ? arg_to_i32s(p_args[4]) : std::vector<int32_t>{};
    auto spng = (p_argc >= 6) ? arg_to_bytes(p_args[5]) : std::vector<uint8_t>{};
    float hscale = (p_argc >= 7) ? static_cast<float>(arg_to_float(p_args[6])) : 0.5f;
    int32_t cx = (p_argc >= 8) ? static_cast<int32_t>(arg_to_int(p_args[7])) : 0;
    int32_t cy = (p_argc >= 9) ? static_cast<int32_t>(arg_to_int(p_args[8])) : 0;

    m2::TerrainChunkData chunk;
    bool ok = m2::build_terrain_chunk_modern(
        hpng.data(), hpng.size(),
        tpng.data(), tpng.size(),
        apng.data(), apng.size(),
        wpng.data(), wpng.size(),
        wheights,
        spng.data(), spng.size(),
        hscale, cx, cy, chunk);

    GDDict d;
    pack_terrain_chunk_dict(ok, chunk, d);
    d.move_to_variant(r_ret);
    r_err->error = GDEXTENSION_CALL_OK;
}

static void reg_method(const char* cls_name, const char* method_name, GDExtensionClassMethodCall fn,
                       GDExtensionVariantType ret_type, const std::vector<std::pair<const char*, GDExtensionVariantType>>& args) {
    StrName cls(cls_name);
    StrName mname(method_name);
    StrName empty_sn("");
    GDStr empty_s("");

    GDExtensionPropertyInfo ret_info{};
    ret_info.type = ret_type;
    ret_info.name = empty_sn.ptr();
    ret_info.class_name = empty_sn.ptr();
    ret_info.hint = 0;
    ret_info.hint_string = empty_s.ptr();
    ret_info.usage = 6;

    std::vector<StrName> arg_names;
    arg_names.reserve(args.size());
    std::vector<GDExtensionPropertyInfo> arg_infos(args.size());
    std::vector<GDExtensionClassMethodArgumentMetadata> arg_meta(args.size(), GDEXTENSION_METHOD_ARGUMENT_METADATA_NONE);
    for (size_t i = 0; i < args.size(); ++i) {
        arg_names.emplace_back(args[i].first);
        arg_infos[i].type = args[i].second;
        arg_infos[i].name = arg_names.back().ptr();
        arg_infos[i].class_name = empty_sn.ptr();
        arg_infos[i].hint = 0;
        arg_infos[i].hint_string = empty_s.ptr();
        arg_infos[i].usage = 6;
    }

    GDExtensionClassMethodInfo mi{};
    mi.name = mname.ptr();
    mi.method_userdata = nullptr;
    mi.call_func = fn;
    mi.ptrcall_func = nullptr;
    mi.method_flags = GDEXTENSION_METHOD_FLAGS_DEFAULT;
    mi.has_return_value = (ret_type != GDEXTENSION_VARIANT_TYPE_NIL) ? 1 : 0;
    mi.return_value_info = &ret_info;
    mi.return_value_metadata = GDEXTENSION_METHOD_ARGUMENT_METADATA_NONE;
    mi.argument_count = static_cast<uint32_t>(args.size());
    mi.arguments_info = arg_infos.empty() ? nullptr : arg_infos.data();
    mi.arguments_metadata = arg_meta.empty() ? nullptr : arg_meta.data();
    mi.default_argument_count = 0;
    mi.default_arguments = nullptr;

    g_api.register_method(g_library, cls.cptr(), &mi);
}

static void initialize_metin2_module(void* /*userdata*/, GDExtensionInitializationLevel level) {
    if (level != GDEXTENSION_INITIALIZATION_SCENE) return;

    StrName cls("Metin2Native");
    StrName parent("RefCounted");

    GDExtensionClassCreationInfo6 info{};
    info.is_virtual = 0;
    info.is_abstract = 0;
    info.is_exposed = 1;
    info.is_runtime = 0;
    info.create_instance_func = m2_create_instance;
    info.free_instance_func = m2_free_instance;
    g_api.register_class6(g_library, cls.cptr(), parent.cptr(), &info);

    reg_method("Metin2Native", "init_packs", fn_init_packs, GDEXTENSION_VARIANT_TYPE_INT,
               {{"pack_dir", GDEXTENSION_VARIANT_TYPE_STRING}});
    reg_method("Metin2Native", "file_exists", fn_file_exists, GDEXTENSION_VARIANT_TYPE_BOOL,
               {{"path", GDEXTENSION_VARIANT_TYPE_STRING}});
    reg_method("Metin2Native", "read_file", fn_read_file, GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY,
               {{"path", GDEXTENSION_VARIANT_TYPE_STRING}});
    reg_method("Metin2Native", "list_files", fn_list_files, GDEXTENSION_VARIANT_TYPE_PACKED_STRING_ARRAY,
               {{"prefix", GDEXTENSION_VARIANT_TYPE_STRING}, {"ext", GDEXTENSION_VARIANT_TYPE_STRING}});
    reg_method("Metin2Native", "tea_encrypt", fn_tea_encrypt, GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY,
               {{"data", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}, {"key", GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY}});
    reg_method("Metin2Native", "tea_decrypt", fn_tea_decrypt, GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY,
               {{"data", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}, {"key", GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY}});
    reg_method("Metin2Native", "build_myevan_decrypt_key", fn_build_myevan_key, GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY,
               {{"client_key", GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY}});
    reg_method("Metin2Native", "pm2v1_keygen", fn_pm2v1_keygen, GDEXTENSION_VARIANT_TYPE_DICTIONARY, {});
    reg_method("Metin2Native", "pm2v1_derive_keys", fn_pm2v1_derive_keys, GDEXTENSION_VARIANT_TYPE_DICTIONARY,
               {{"handshake_token", GDEXTENSION_VARIANT_TYPE_INT},
                {"secret", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"client_pub", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"server_pub", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}});
    reg_method("Metin2Native", "pm2v1_seal", fn_pm2v1_seal, GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY,
               {{"key", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"seq", GDEXTENSION_VARIANT_TYPE_INT},
                {"plaintext", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}});
    reg_method("Metin2Native", "pm2v1_open", fn_pm2v1_open, GDEXTENSION_VARIANT_TYPE_DICTIONARY,
               {{"key", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"seq", GDEXTENSION_VARIANT_TYPE_INT},
                {"frame", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}});
    reg_method("Metin2Native", "pm2v1_self_test", fn_pm2v1_self_test, GDEXTENSION_VARIANT_TYPE_BOOL, {});
    reg_method("Metin2Native", "load_item_proto", fn_load_item_proto, GDEXTENSION_VARIANT_TYPE_ARRAY,
               {{"data", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}});
    reg_method("Metin2Native", "load_mob_proto", fn_load_mob_proto, GDEXTENSION_VARIANT_TYPE_ARRAY,
               {{"data", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}});
    reg_method("Metin2Native", "decode_image_rgba", fn_decode_image_rgba, GDEXTENSION_VARIANT_TYPE_DICTIONARY,
               {{"data", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}, {"ext", GDEXTENSION_VARIANT_TYPE_STRING}, {"color_key_magenta", GDEXTENSION_VARIANT_TYPE_BOOL}});
    reg_method("Metin2Native", "load_gr2", fn_load_gr2, GDEXTENSION_VARIANT_TYPE_DICTIONARY,
               {{"data", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}});
    reg_method("Metin2Native", "load_spt", fn_load_spt, GDEXTENSION_VARIANT_TYPE_DICTIONARY,
               {{"data", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}, {"base_dir", GDEXTENSION_VARIANT_TYPE_STRING}});
    reg_method("Metin2Native", "load_mde", fn_load_mde, GDEXTENSION_VARIANT_TYPE_DICTIONARY,
               {{"data", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}});
    reg_method("Metin2Native", "load_mdatr", fn_load_mdatr, GDEXTENSION_VARIANT_TYPE_DICTIONARY,
               {{"data", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY}});
    reg_method("Metin2Native", "load_terrain_chunk", fn_load_terrain_chunk, GDEXTENSION_VARIANT_TYPE_DICTIONARY,
               {{"height_raw", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"tile_raw", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"attr_raw", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"water_raw", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"shadow_raw", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"height_scale", GDEXTENSION_VARIANT_TYPE_FLOAT},
                {"cx", GDEXTENSION_VARIANT_TYPE_INT},
                {"cy", GDEXTENSION_VARIANT_TYPE_INT}});
    reg_method("Metin2Native", "build_terrain_chunk_modern", fn_build_terrain_chunk_modern, GDEXTENSION_VARIANT_TYPE_DICTIONARY,
               {{"height_png", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"tile_png", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"attr_png", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"water_png", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"water_heights_raw", GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY},
                {"shadow_png", GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY},
                {"height_scale", GDEXTENSION_VARIANT_TYPE_FLOAT},
                {"cx", GDEXTENSION_VARIANT_TYPE_INT},
                {"cy", GDEXTENSION_VARIANT_TYPE_INT}});
}

static void deinitialize_metin2_module(void* /*userdata*/, GDExtensionInitializationLevel /*level*/) {}

} // namespace

extern "C" {

GDExtensionBool metin2_native_init(
    GDExtensionInterfaceGetProcAddress p_get_proc_address,
    GDExtensionClassLibraryPtr p_library,
    GDExtensionInitialization* r_initialization)
{
    g_library = p_library;

    #define LOAD_FN(field, type, name) g_api.field = reinterpret_cast<type>(p_get_proc_address(name))
    LOAD_FN(get_variant_from_type, GDExtensionInterfaceGetVariantFromTypeConstructor, "get_variant_from_type_constructor");
    LOAD_FN(get_variant_to_type, GDExtensionInterfaceGetVariantToTypeConstructor, "get_variant_to_type_constructor");
    LOAD_FN(variant_new_nil, GDExtensionInterfaceVariantNewNil, "variant_new_nil");
    LOAD_FN(variant_destroy, GDExtensionInterfaceVariantDestroy, "variant_destroy");
    LOAD_FN(get_ptr_ctor, GDExtensionInterfaceVariantGetPtrConstructor, "variant_get_ptr_constructor");
    LOAD_FN(get_ptr_dtor, GDExtensionInterfaceVariantGetPtrDestructor, "variant_get_ptr_destructor");
    LOAD_FN(get_ptr_method, GDExtensionInterfaceVariantGetPtrBuiltinMethod, "variant_get_ptr_builtin_method");

    LOAD_FN(str_new_utf8_len, GDExtensionInterfaceStringNewWithUtf8CharsAndLen, "string_new_with_utf8_chars_and_len");
    LOAD_FN(str_to_utf8, GDExtensionInterfaceStringToUtf8Chars, "string_to_utf8_chars");
    LOAD_FN(sn_new_latin1, GDExtensionInterfaceStringNameNewWithLatin1Chars, "string_name_new_with_latin1_chars");

    LOAD_FN(pba_index, GDExtensionInterfacePackedByteArrayOperatorIndex, "packed_byte_array_operator_index");
    LOAD_FN(pba_index_const, GDExtensionInterfacePackedByteArrayOperatorIndexConst, "packed_byte_array_operator_index_const");
    LOAD_FN(pi32_index, GDExtensionInterfacePackedInt32ArrayOperatorIndex, "packed_int32_array_operator_index");
    LOAD_FN(pi32_index_const, GDExtensionInterfacePackedInt32ArrayOperatorIndexConst, "packed_int32_array_operator_index_const");
    LOAD_FN(pf32_index, GDExtensionInterfacePackedFloat32ArrayOperatorIndex, "packed_float32_array_operator_index");
    LOAD_FN(pv2_index, GDExtensionInterfacePackedVector2ArrayOperatorIndex, "packed_vector2_array_operator_index");
    LOAD_FN(pv3_index, GDExtensionInterfacePackedVector3ArrayOperatorIndex, "packed_vector3_array_operator_index");
    LOAD_FN(pstr_index, GDExtensionInterfacePackedStringArrayOperatorIndex, "packed_string_array_operator_index");
    LOAD_FN(arr_index, GDExtensionInterfaceArrayOperatorIndex, "array_operator_index");
    LOAD_FN(dict_index, GDExtensionInterfaceDictionaryOperatorIndex, "dictionary_operator_index");

    LOAD_FN(register_class6, GDExtensionInterfaceClassdbRegisterExtensionClass6, "classdb_register_extension_class6");
    LOAD_FN(register_method, GDExtensionInterfaceClassdbRegisterExtensionClassMethod, "classdb_register_extension_class_method");
    LOAD_FN(construct_obj3, GDExtensionInterfaceClassdbConstructObject3, "classdb_construct_object3");
    LOAD_FN(object_set_instance, GDExtensionInterfaceObjectSetInstance, "object_set_instance");
    LOAD_FN(object_method_bind_call, GDExtensionInterfaceObjectMethodBindCall, "object_method_bind_call");
    LOAD_FN(get_method_bind, GDExtensionInterfaceClassdbGetMethodBind, "classdb_get_method_bind");
    #undef LOAD_FN

    for (int t = 1; t < GDEXTENSION_VARIANT_TYPE_VARIANT_MAX; ++t) {
        auto vt = static_cast<GDExtensionVariantType>(t);
        g_api.to_var[t] = g_api.get_variant_from_type(vt);
        g_api.from_var[t] = g_api.get_variant_to_type(vt);
        g_api.default_ctor[t] = g_api.get_ptr_ctor(vt, 0);
        g_api.dtor[t] = g_api.get_ptr_dtor(vt);
    }

    {
        StrName sn_size("size");
        StrName sn_resize("resize");
        g_api.pba_size = g_api.get_ptr_method(GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY, sn_size.cptr(), 3173160232);
        g_api.pba_resize = g_api.get_ptr_method(GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY, sn_resize.cptr(), 848867239);
        g_api.pi32_size = g_api.get_ptr_method(GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY, sn_size.cptr(), 3173160232);
        g_api.pi32_resize = g_api.get_ptr_method(GDEXTENSION_VARIANT_TYPE_PACKED_INT32_ARRAY, sn_resize.cptr(), 848867239);
        g_api.pf32_resize = g_api.get_ptr_method(GDEXTENSION_VARIANT_TYPE_PACKED_FLOAT32_ARRAY, sn_resize.cptr(), 848867239);
        g_api.pv2_resize = g_api.get_ptr_method(GDEXTENSION_VARIANT_TYPE_PACKED_VECTOR2_ARRAY, sn_resize.cptr(), 848867239);
        g_api.pv3_resize = g_api.get_ptr_method(GDEXTENSION_VARIANT_TYPE_PACKED_VECTOR3_ARRAY, sn_resize.cptr(), 848867239);
        g_api.pstr_resize = g_api.get_ptr_method(GDEXTENSION_VARIANT_TYPE_PACKED_STRING_ARRAY, sn_resize.cptr(), 848867239);
        g_api.arr_resize = g_api.get_ptr_method(GDEXTENSION_VARIANT_TYPE_ARRAY, sn_resize.cptr(), 848867239);

        StrName sn_obj("Object");
        StrName sn_notif("notification");
        g_api.obj_notification_bind = g_api.get_method_bind(sn_obj.cptr(), sn_notif.cptr(), 4023243586);
    }

    r_initialization->initialize = initialize_metin2_module;
    r_initialization->deinitialize = deinitialize_metin2_module;
    r_initialization->minimum_initialization_level = GDEXTENSION_INITIALIZATION_SCENE;
    return 1;
}

} // extern "C"
