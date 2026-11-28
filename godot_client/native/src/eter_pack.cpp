#include "metin2_types.h"

#include <algorithm>
#include <array>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace m2 {

namespace {

constexpr uint32_t FOURCC_MCOZ = 0x5A4F434Du; // 'M','C','O','Z' little-endian
constexpr uint32_t FOURCC_EPKD = 0x444B5045u; // 'E','P','K','D' little-endian
constexpr uint32_t EPKD_VERSION = 2u;
constexpr size_t EPKD_HEADER_SIZE = 12;
constexpr size_t EPKD_RECORD_SIZE = 192;
constexpr size_t MAX_MCOZ_REAL_SIZE = 512u * 1024u * 1024u;

constexpr uint32_t TEA_DELTA = 0x9E3779B9u;
constexpr uint32_t TEA_ROUNDS = 32u;
constexpr uint32_t TEA_DECRYPT_INIT_SUM = 0xC6EF3720u; // (TEA_DELTA * 32) mod 2^32

constexpr uint32_t ETERPACK_INDEX_KEY[4] = {
    45129401u, 92367215u, 681285731u, 1710201u
};

constexpr uint32_t ETERPACK_DATA_KEY[4] = {
    78952482u, 527348324u, 1632942u, 486274726u
};

constexpr std::array<uint32_t, 256> make_crc32_table() {
    std::array<uint32_t, 256> table{};
    for (uint32_t i = 0; i < 256u; ++i) {
        uint32_t c = i;
        for (int b = 0; b < 8; ++b) {
            c = (c & 1u) ? (0xEDB88320u ^ (c >> 1)) : (c >> 1);
        }
        table[i] = c;
    }
    return table;
}

constexpr std::array<uint32_t, 256> kCrc32Table = make_crc32_table();

inline uint32_t read_u32_le(const uint8_t* p) {
    return static_cast<uint32_t>(p[0]) |
           (static_cast<uint32_t>(p[1]) << 8) |
           (static_cast<uint32_t>(p[2]) << 16) |
           (static_cast<uint32_t>(p[3]) << 24);
}

inline int32_t read_i32_le(const uint8_t* p) {
    return static_cast<int32_t>(read_u32_le(p));
}

inline void write_u32_le(uint8_t* p, uint32_t v) {
    p[0] = static_cast<uint8_t>(v & 0xFFu);
    p[1] = static_cast<uint8_t>((v >> 8) & 0xFFu);
    p[2] = static_cast<uint8_t>((v >> 16) & 0xFFu);
    p[3] = static_cast<uint8_t>((v >> 24) & 0xFFu);
}

inline std::string ascii_lower(const std::string& s) {
    std::string out = s;
    for (char& ch : out) {
        auto c = static_cast<unsigned char>(ch);
        if (c >= 'A' && c <= 'Z') {
            ch = static_cast<char>(c - 'A' + 'a');
        }
    }
    return out;
}

inline std::string trim_line(const std::string& s) {
    size_t start = 0;
    while (start < s.size() && (s[start] == ' ' || s[start] == '\t' || s[start] == '\r' || s[start] == '\n')) {
        ++start;
    }
    size_t end = s.size();
    while (end > start && (s[end - 1] == ' ' || s[end - 1] == '\t' || s[end - 1] == '\r' || s[end - 1] == '\n')) {
        --end;
    }
    return s.substr(start, end - start);
}

inline bool read_disk_file(const std::string& full_path, std::vector<uint8_t>& out) {
    out.clear();
    std::ifstream ifs(full_path, std::ios::binary | std::ios::ate);
    if (!ifs.is_open()) {
        return false;
    }
    std::streampos sz = ifs.tellg();
    if (sz < 0) {
        return false;
    }
    auto byte_size = static_cast<size_t>(sz);
    ifs.seekg(0, std::ios::beg);
    out.resize(byte_size);
    if (byte_size > 0) {
        ifs.read(reinterpret_cast<char*>(out.data()), static_cast<std::streamsize>(byte_size));
        if (static_cast<size_t>(ifs.gcount()) != byte_size) {
            out.clear();
            return false;
        }
    }
    return true;
}

inline bool is_safe_relative_path(const std::string& norm) {
    if (norm.empty() || norm[0] == '/') {
        return false;
    }
    if (norm.find(':') != std::string::npos) {
        return false;
    }
    size_t pos = 0;
    while (pos < norm.size()) {
        size_t slash = norm.find('/', pos);
        size_t len = (slash == std::string::npos) ? (norm.size() - pos) : (slash - pos);
        if (len == 2 && norm[pos] == '.' && norm[pos + 1] == '.') {
            return false;
        }
        if (slash == std::string::npos) {
            break;
        }
        pos = slash + 1;
    }
    return true;
}

bool resolve_loose_file(const std::string& base_dir, const std::string& norm_rel, std::string& out_full_path) {
    if (base_dir.empty() || !is_safe_relative_path(norm_rel)) {
        return false;
    }
    namespace fs = std::filesystem;
    std::error_code ec;

    fs::path direct = fs::path(base_dir) / norm_rel;
    if (fs::is_regular_file(direct, ec) && !ec) {
        out_full_path = direct.string();
        return true;
    }

    // Case-insensitive component walk fallback for case-sensitive filesystems
    fs::path cur(base_dir);
    if (!fs::is_directory(cur, ec) || ec) {
        return false;
    }

    size_t pos = 0;
    while (pos < norm_rel.size()) {
        size_t slash = norm_rel.find('/', pos);
        std::string comp = (slash == std::string::npos)
            ? norm_rel.substr(pos)
            : norm_rel.substr(pos, slash - pos);
        bool is_last = (slash == std::string::npos);

        bool matched = false;
        for (const auto& entry : fs::directory_iterator(cur, ec)) {
            if (ec) {
                return false;
            }
            if (ascii_lower(entry.path().filename().string()) == comp) {
                cur = entry.path();
                matched = true;
                break;
            }
        }
        if (!matched) {
            return false;
        }
        if (is_last) {
            if (fs::is_regular_file(cur, ec) && !ec) {
                out_full_path = cur.string();
                return true;
            }
            return false;
        }
        if (!fs::is_directory(cur, ec) || ec) {
            return false;
        }
        pos = slash + 1;
    }
    return false;
}

const uint32_t* get_myevan_tea_key() {
    static const struct KeyHolder {
        uint32_t words[4] = {};
        KeyHolder() {
            // Exact GetKey_20050304Myevan() + 37 from Client/UserInterface/PythonPackModule.cpp
            uint32_t s_adwKey[1938] = {};
            uint32_t seed = 1491971513u;
            for (uint32_t i = 0; i < static_cast<uint32_t>(static_cast<uint8_t>(seed)); ++i) {
                seed ^= 2148941891u;
                seed += 3592385981u;
                s_adwKey[i] = seed;
            }
            auto byte_at = [&](size_t off) -> uint32_t {
                return (s_adwKey[off / 4] >> ((off % 4) * 8)) & 0xFFu;
            };
            for (size_t i = 0; i < 4; ++i) {
                size_t off = 37 + i * 4;
                words[i] = byte_at(off) |
                           (byte_at(off + 1) << 8) |
                           (byte_at(off + 2) << 16) |
                           (byte_at(off + 3) << 24);
            }
        }
    } holder;
    return holder.words;
}

struct VfsIndexImpl {
    // Normalized path (canonical or alias) -> index into EterPackVFS::entries_
    std::unordered_map<std::string, size_t> path_map;
    // Normalized path -> full disk path for loose files under <pack_dir>/root/
    std::unordered_map<std::string, std::string> loose_root_map;
    // Canonical normalized paths of loose files under <pack_dir>/root/ (for list_files)
    std::vector<std::string> loose_root_paths;
};

} // namespace

// ============================================================================
// LZO & TEA & CRC32
// ============================================================================

uint32_t crc32_buf(const uint8_t* data, size_t len) {
    uint32_t crc = 0xFFFFFFFFu;
    if (data) {
        for (size_t i = 0; i < len; ++i) {
            crc = kCrc32Table[(crc ^ data[i]) & 0xFFu] ^ (crc >> 8);
        }
    }
    return ~crc;
}

void tea_encrypt_buf(uint32_t* dest, const uint32_t* src, const uint32_t key[4], size_t size_bytes) {
    if (!dest || !src || !key || size_bytes < 8) {
        return;
    }
    const size_t blocks = size_bytes / 8;
    for (size_t i = 0; i < blocks; ++i) {
        uint32_t y = src[i * 2];
        uint32_t z = src[i * 2 + 1];
        uint32_t sum = 0;
        for (uint32_t r = 0; r < TEA_ROUNDS; ++r) {
            y += (((z << 4) ^ (z >> 5)) + z) ^ (sum + key[sum & 3u]);
            sum += TEA_DELTA;
            z += (((y << 4) ^ (y >> 5)) + y) ^ (sum + key[(sum >> 11) & 3u]);
        }
        dest[i * 2] = y;
        dest[i * 2 + 1] = z;
    }
}

void tea_decrypt_buf(uint32_t* dest, const uint32_t* src, const uint32_t key[4], size_t size_bytes) {
    if (!dest || !src || !key || size_bytes < 8) {
        return;
    }
    const size_t blocks = size_bytes / 8;
    for (size_t i = 0; i < blocks; ++i) {
        uint32_t y = src[i * 2];
        uint32_t z = src[i * 2 + 1];
        uint32_t sum = TEA_DECRYPT_INIT_SUM;
        for (uint32_t r = 0; r < TEA_ROUNDS; ++r) {
            z -= (((y << 4) ^ (y >> 5)) + y) ^ (sum + key[(sum >> 11) & 3u]);
            sum -= TEA_DELTA;
            y -= (((z << 4) ^ (z >> 5)) + z) ^ (sum + key[sum & 3u]);
        }
        dest[i * 2] = y;
        dest[i * 2 + 1] = z;
    }
}

void build_myevan_decrypt_key(const uint32_t client_key[4], uint32_t out_decrypt_key[4]) {
    if (!client_key || !out_decrypt_key) {
        return;
    }
    tea_encrypt_buf(out_decrypt_key, client_key, get_myevan_tea_key(), 16);
}

bool lzo1x_decompress_safe(const uint8_t* in, size_t in_len, uint8_t* out, size_t& out_len) {
    const size_t out_cap = out_len;
    out_len = 0;

    if (!in || in_len < 3) {
        return false;
    }
    if (!out && out_cap > 0) {
        return false;
    }

    size_t ip = 0;
    size_t op = 0;
    size_t t = 0;

    auto read_ext_len = [&](size_t base, size_t& res) -> bool {
        size_t val = base;
        while (true) {
            if (ip >= in_len) {
                return false;
            }
            uint8_t b = in[ip++];
            if (b != 0) {
                if (val > out_cap || static_cast<size_t>(b) > out_cap - val) {
                    return false;
                }
                res = val + static_cast<size_t>(b);
                return true;
            }
            if (val > out_cap || 255u > out_cap - val) {
                return false;
            }
            val += 255u;
        }
    };

    auto copy_literals = [&](size_t count) -> bool {
        if (count > in_len - ip || count > out_cap - op) {
            return false;
        }
        if (count > 0) {
            std::memcpy(out + op, in + ip, count);
            ip += count;
            op += count;
        }
        return true;
    };

    auto copy_match = [&](size_t dist, size_t m_len) -> bool {
        if (dist == 0 || dist > op || m_len > out_cap - op) {
            return false;
        }
        const size_t mp = op - dist;
        for (size_t i = 0; i < m_len; ++i) {
            out[op + i] = out[mp + i];
        }
        op += m_len;
        return true;
    };

    enum class State {
        Top,
        FirstLiteralRun,
        Match,
        MatchDone,
        MatchNext,
    };

    State state = State::Top;

    if (in[0] > 17) {
        t = static_cast<size_t>(in[ip++]) - 17;
        if (t < 4) {
            state = State::MatchNext;
        } else {
            if (!copy_literals(t)) {
                return false;
            }
            state = State::FirstLiteralRun;
        }
    }

    while (true) {
        switch (state) {
            case State::Top: {
                if (ip >= in_len) {
                    return false;
                }
                t = in[ip++];
                if (t >= 16) {
                    state = State::Match;
                    break;
                }
                if (t == 0) {
                    if (!read_ext_len(15, t)) {
                        return false;
                    }
                }
                if (!copy_literals(t + 3)) {
                    return false;
                }
                state = State::FirstLiteralRun;
                break;
            }

            case State::FirstLiteralRun: {
                if (ip >= in_len) {
                    return false;
                }
                t = in[ip++];
                if (t >= 16) {
                    state = State::Match;
                    break;
                }
                if (ip >= in_len) {
                    return false;
                }
                size_t dist = 1u + 0x0800u + (t >> 2) + (static_cast<size_t>(in[ip++]) << 2);
                if (!copy_match(dist, 3)) {
                    return false;
                }
                t &= 3u;
                state = State::MatchDone;
                break;
            }

            case State::Match: {
                size_t dist = 0;
                size_t m_len = 0;
                size_t trail = 0;

                if (t >= 64) {
                    if (ip >= in_len) {
                        return false;
                    }
                    dist = 1u + ((t >> 2) & 7u) + (static_cast<size_t>(in[ip++]) << 3);
                    m_len = (t >> 5) + 1u;
                    trail = t & 3u;
                } else if (t >= 32) {
                    t &= 31u;
                    if (t == 0) {
                        if (!read_ext_len(31, t)) {
                            return false;
                        }
                    }
                    if (in_len - ip < 2) {
                        return false;
                    }
                    uint8_t b0 = in[ip++];
                    uint8_t b1 = in[ip++];
                    dist = 1u + (static_cast<size_t>(b0) >> 2) + (static_cast<size_t>(b1) << 6);
                    m_len = t + 2u;
                    trail = b0 & 3u;
                } else if (t >= 16) {
                    size_t dist_hi = (t & 8u) << 11;
                    t &= 7u;
                    if (t == 0) {
                        if (!read_ext_len(7, t)) {
                            return false;
                        }
                    }
                    if (in_len - ip < 2) {
                        return false;
                    }
                    uint8_t b0 = in[ip++];
                    uint8_t b1 = in[ip++];
                    size_t dist_lo = (static_cast<size_t>(b0) >> 2) + (static_cast<size_t>(b1) << 6);
                    size_t dist_base = dist_hi + dist_lo;
                    if (dist_base == 0) {
                        if (t != 1) {
                            return false;
                        }
                        out_len = op;
                        return true;
                    }
                    dist = dist_base + 0x4000u;
                    m_len = t + 2u;
                    trail = b0 & 3u;
                } else {
                    if (ip >= in_len) {
                        return false;
                    }
                    dist = 1u + (t >> 2) + (static_cast<size_t>(in[ip++]) << 2);
                    m_len = 2u;
                    trail = t & 3u;
                }

                if (!copy_match(dist, m_len)) {
                    return false;
                }
                t = trail;
                state = State::MatchDone;
                break;
            }

            case State::MatchDone: {
                state = (t == 0) ? State::Top : State::MatchNext;
                break;
            }

            case State::MatchNext: {
                if (!copy_literals(t)) {
                    return false;
                }
                if (ip >= in_len) {
                    return false;
                }
                t = in[ip++];
                state = State::Match;
                break;
            }
        }
    }
}

bool decode_mcoz(const uint8_t* raw, size_t raw_len, const uint32_t key[4], std::vector<uint8_t>& out) {
    out.clear();
    if (!raw || raw_len < 20) {
        return false;
    }

    const uint32_t fourcc = read_u32_le(raw);
    const uint32_t enc_sz = read_u32_le(raw + 4);
    const uint32_t comp_sz = read_u32_le(raw + 8);
    const uint32_t real_sz = read_u32_le(raw + 12);

    if (fourcc != FOURCC_MCOZ || real_sz > MAX_MCOZ_REAL_SIZE) {
        return false;
    }

    if (enc_sz > 0) {
        if (!key) {
            return false;
        }
        if ((enc_sz & 7u) != 0 || enc_sz < 8 || static_cast<size_t>(enc_sz) > raw_len - 16) {
            return false;
        }
        if (static_cast<size_t>(comp_sz) > static_cast<size_t>(enc_sz) - 4) {
            return false;
        }

        const size_t word_count = static_cast<size_t>(enc_sz) / 4;
        std::vector<uint32_t> words(word_count);
        for (size_t i = 0; i < word_count; ++i) {
            words[i] = read_u32_le(raw + 16 + i * 4);
        }
        tea_decrypt_buf(words.data(), words.data(), key, enc_sz);

        std::vector<uint8_t> decrypted(enc_sz);
        for (size_t i = 0; i < word_count; ++i) {
            write_u32_le(decrypted.data() + i * 4, words[i]);
        }

        if (read_u32_le(decrypted.data()) != FOURCC_MCOZ) {
            return false;
        }

        out.resize(real_sz);
        size_t out_len = real_sz;
        if (!lzo1x_decompress_safe(decrypted.data() + 4, comp_sz, out.data(), out_len) || out_len != real_sz) {
            out.clear();
            return false;
        }
        return true;
    }

    if (read_u32_le(raw + 16) != FOURCC_MCOZ) {
        return false;
    }
    if (static_cast<size_t>(comp_sz) > raw_len - 20) {
        return false;
    }

    out.resize(real_sz);
    size_t out_len = real_sz;
    if (!lzo1x_decompress_safe(raw + 20, comp_sz, out.data(), out_len) || out_len != real_sz) {
        out.clear();
        return false;
    }
    return true;
}

// ============================================================================
// EterPack VFS
// ============================================================================

EterPackVFS::EterPackVFS() : index_impl_(new VfsIndexImpl()) {}

EterPackVFS::~EterPackVFS() {
    delete static_cast<VfsIndexImpl*>(index_impl_);
    index_impl_ = nullptr;
}

std::string EterPackVFS::normalize_path(const std::string& p) {
    std::string out;
    out.reserve(p.size());
    bool prev_slash = false;
    for (unsigned char c : p) {
        if (c == '\\') {
            c = '/';
        } else if (c >= 'A' && c <= 'Z') {
            c = static_cast<unsigned char>(c - 'A' + 'a');
        }
        if (c == '/') {
            if (prev_slash) {
                continue;
            }
            prev_slash = true;
        } else {
            prev_slash = false;
        }
        out.push_back(static_cast<char>(c));
    }

    size_t start = 0;
    while (start + 1 < out.size() && out[start] == '.' && out[start + 1] == '/') {
        start += 2;
    }
    if (start > 0) {
        out.erase(0, start);
    }
    return out;
}

int EterPackVFS::init_packs(const std::string& pack_dir) {
    namespace fs = std::filesystem;

    auto* impl = static_cast<VfsIndexImpl*>(index_impl_);
    if (!impl) {
        impl = new VfsIndexImpl();
        index_impl_ = impl;
    }

    packs_.clear();
    entries_.clear();
    impl->path_map.clear();
    impl->loose_root_map.clear();
    impl->loose_root_paths.clear();

    fs::path pdir = fs::path(pack_dir).lexically_normal();
    if (!pdir.has_filename() && pdir.has_parent_path()) {
        pdir = pdir.parent_path();
    }
    pack_dir_ = pdir.string();
    client_root_dir_ = pdir.has_parent_path() ? pdir.parent_path().string() : std::string(".");

    std::error_code ec;
    if (!fs::is_directory(pdir, ec) || ec) {
        return 0;
    }

    struct DiscoveredPack {
        std::string pd2_path;
        std::string data_path;
    };

    std::string index_file_path;
    std::string root_loose_dir;
    std::unordered_map<std::string, DiscoveredPack> discovered;

    for (const auto& dir_entry : fs::directory_iterator(pdir, ec)) {
        if (ec) {
            break;
        }
        const fs::path ep = dir_entry.path();
        const std::string fname_lower = ascii_lower(ep.filename().string());

        if (dir_entry.is_directory(ec) && !ec) {
            if (fname_lower == "root") {
                root_loose_dir = ep.string();
            }
            continue;
        }
        if (!dir_entry.is_regular_file(ec) || ec) {
            continue;
        }
        if (fname_lower == "index") {
            index_file_path = ep.string();
            continue;
        }
        if (fname_lower.size() > 4 && fname_lower.compare(fname_lower.size() - 4, 4, ".pd2") == 0) {
            std::string stem = fname_lower.substr(0, fname_lower.size() - 4);
            discovered[stem].pd2_path = ep.string();
        } else if (fname_lower.size() > 5 && fname_lower.compare(fname_lower.size() - 5, 5, ".data") == 0) {
            std::string stem = fname_lower.substr(0, fname_lower.size() - 5);
            discovered[stem].data_path = ep.string();
        }
    }

    // Parse <pack_dir>/index (case-insensitive) for load order and folder prefix mappings
    std::vector<std::string> load_order;
    std::unordered_set<std::string> load_order_set;
    std::unordered_map<std::string, std::vector<std::string>> pack_prefixes;

    if (!index_file_path.empty()) {
        std::ifstream ifs(index_file_path, std::ios::binary);
        std::vector<std::string> lines;
        std::string line;
        while (std::getline(ifs, line)) {
            lines.push_back(trim_line(line));
        }

        size_t start_line = 0;
        if (!lines.empty()) {
            std::string first_upper = ascii_lower(lines[0]);
            if (first_upper == "pack" || first_upper == "file") {
                start_line = 1;
            }
        }

        for (size_t i = start_line; i + 1 < lines.size(); i += 2) {
            const std::string folder_raw = lines[i];
            const std::string pack_name_raw = lines[i + 1];
            const std::string pack_stem = ascii_lower(pack_name_raw);
            if (pack_stem.empty()) {
                continue;
            }

            if (discovered.find(pack_stem) != discovered.end()) {
                if (load_order_set.insert(pack_stem).second) {
                    load_order.push_back(pack_stem);
                }
            }

            if (!folder_raw.empty() && folder_raw != "*") {
                std::string norm_prefix = normalize_path(folder_raw);
                if (!norm_prefix.empty()) {
                    if (norm_prefix.back() != '/') {
                        norm_prefix.push_back('/');
                    }
                    auto& plist = pack_prefixes[pack_stem];
                    if (std::find(plist.begin(), plist.end(), norm_prefix) == plist.end()) {
                        plist.push_back(norm_prefix);
                    }
                }
            }
        }
    }

    // Ensure "root" pack is included, plus every remaining *.pd2 in deterministic order
    if (discovered.find("root") != discovered.end() && load_order_set.insert("root").second) {
        load_order.push_back("root");
    }

    std::vector<std::string> remaining_stems;
    remaining_stems.reserve(discovered.size());
    for (const auto& kv : discovered) {
        if (load_order_set.find(kv.first) == load_order_set.end()) {
            remaining_stems.push_back(kv.first);
        }
    }
    std::sort(remaining_stems.begin(), remaining_stems.end());
    for (const auto& stem : remaining_stems) {
        load_order.push_back(stem);
    }

    // Load each pack's .pd2 index
    std::vector<uint8_t> raw_pd2;
    std::vector<uint8_t> epkd_buf;

    for (const std::string& stem : load_order) {
        const auto it = discovered.find(stem);
        if (it == discovered.end() || it->second.pd2_path.empty() || it->second.data_path.empty()) {
            continue;
        }

        if (!read_disk_file(it->second.pd2_path, raw_pd2) || raw_pd2.size() < EPKD_HEADER_SIZE) {
            continue;
        }

        const uint8_t* epkd_ptr = nullptr;
        size_t epkd_len = 0;

        const uint32_t magic = read_u32_le(raw_pd2.data());
        if (magic == FOURCC_MCOZ) {
            if (!decode_mcoz(raw_pd2.data(), raw_pd2.size(), ETERPACK_INDEX_KEY, epkd_buf)) {
                continue;
            }
            epkd_ptr = epkd_buf.data();
            epkd_len = epkd_buf.size();
        } else if (magic == FOURCC_EPKD) {
            epkd_ptr = raw_pd2.data();
            epkd_len = raw_pd2.size();
        } else {
            continue;
        }

        if (epkd_len < EPKD_HEADER_SIZE) {
            continue;
        }
        if (read_u32_le(epkd_ptr) != FOURCC_EPKD || read_u32_le(epkd_ptr + 4) != EPKD_VERSION) {
            continue;
        }

        const int32_t index_count = read_i32_le(epkd_ptr + 8);
        if (index_count < 0) {
            continue;
        }
        const size_t count = static_cast<size_t>(index_count);
        if (count > (epkd_len - EPKD_HEADER_SIZE) / EPKD_RECORD_SIZE) {
            continue;
        }
        const int pack_idx = static_cast<int>(packs_.size());
        packs_.push_back(PackFile{stem, it->second.data_path});

        const auto pref_it = pack_prefixes.find(stem);
        const std::vector<std::string>* prefixes = (pref_it != pack_prefixes.end()) ? &pref_it->second : nullptr;

        entries_.reserve(entries_.size() + count);
        for (size_t i = 0; i < count; ++i) {
            const uint8_t* rec = epkd_ptr + EPKD_HEADER_SIZE + i * EPKD_RECORD_SIZE;

            const uint32_t filename_crc = read_u32_le(rec + 168);
            if (filename_crc == 0) {
                continue; // Free/deleted slot
            }

            const int32_t real_data_size = read_i32_le(rec + 172);
            const int32_t data_size = read_i32_le(rec + 176);
            const int32_t data_position = read_i32_le(rec + 184);
            const uint8_t comp_type = rec[188];

            if (real_data_size < 0 || data_size < 0 || data_position < 0) {
                continue;
            }

            const char* name_raw = reinterpret_cast<const char*>(rec + 4);
            size_t name_len = 0;
            while (name_len < 161 && name_raw[name_len] != '\0') {
                ++name_len;
            }
            if (name_len == 0) {
                continue;
            }

            std::string norm = normalize_path(std::string(name_raw, name_len));
            if (norm.empty()) {
                continue;
            }

            const size_t entry_idx = entries_.size();
            entries_.push_back(PackEntry{
                pack_idx,
                static_cast<uint32_t>(data_position),
                static_cast<uint32_t>(data_size),
                static_cast<uint32_t>(real_data_size),
                comp_type,
                norm
            });

            // Register canonical path (first pack wins, matching CEterFileDict)
            impl->path_map.emplace(norm, entry_idx);

            // Register prefix-expanded and prefix-stripped aliases from pack/index
            if (prefixes) {
                for (const std::string& pref : *prefixes) {
                    if (norm.size() < pref.size() || norm.compare(0, pref.size(), pref) != 0) {
                        impl->path_map.emplace(pref + norm, entry_idx);
                    } else if (norm.size() > pref.size()) {
                        impl->path_map.emplace(norm.substr(pref.size()), entry_idx);
                    }
                }
            }

            // Register ymir work relative alias (d:/ymir work/... <-> ymir work/...)
            static constexpr const char kYmirPrefix[] = "d:/ymir work/";
            static constexpr size_t kYmirPrefixLen = sizeof(kYmirPrefix) - 1;
            if (norm.size() > kYmirPrefixLen && norm.compare(0, kYmirPrefixLen, kYmirPrefix) == 0) {
                impl->path_map.emplace(norm.substr(3), entry_idx);
            }
        }
    }

    // Index loose files under <pack_dir>/root/ if present (takes priority over packed root entries)
    if (!root_loose_dir.empty()) {
        fs::path root_base(root_loose_dir);
        for (const auto& entry : fs::recursive_directory_iterator(root_base, ec)) {
            if (ec) {
                break;
            }
            if (!entry.is_regular_file(ec) || ec) {
                continue;
            }
            fs::path rel = fs::relative(entry.path(), root_base, ec);
            if (ec) {
                continue;
            }
            std::string norm = normalize_path(rel.generic_string());
            if (norm.empty()) {
                continue;
            }
            std::string disk_path = entry.path().string();
            impl->loose_root_map[norm] = disk_path;
            impl->loose_root_paths.push_back(norm);

            // Also register prefix aliases mapped to "root" (e.g. uiscript/)
            auto root_pref_it = pack_prefixes.find("root");
            if (root_pref_it != pack_prefixes.end()) {
                for (const std::string& pref : root_pref_it->second) {
                    if (norm.size() < pref.size() || norm.compare(0, pref.size(), pref) != 0) {
                        impl->loose_root_map.emplace(pref + norm, disk_path);
                    } else if (norm.size() > pref.size()) {
                        impl->loose_root_map.emplace(norm.substr(pref.size()), disk_path);
                    }
                }
            }
        }
    }

    return static_cast<int>(entries_.size() + impl->loose_root_paths.size());
}

static bool decode_latin1_utf8_to_raw(const std::string& s, std::string& out) {
    out.clear();
    out.reserve(s.size());
    bool changed = false;
    for (size_t i = 0; i < s.size(); ) {
        uint8_t c = static_cast<uint8_t>(s[i]);
        if (c < 0x80) {
            out.push_back(static_cast<char>(c));
            ++i;
        } else if ((c == 0xC2 || c == 0xC3) && i + 1 < s.size() &&
                   (static_cast<uint8_t>(s[i + 1]) & 0xC0) == 0x80) {
            uint8_t raw_b = static_cast<uint8_t>(((c & 0x03) << 6) | (static_cast<uint8_t>(s[i + 1]) & 0x3F));
            out.push_back(static_cast<char>(raw_b));
            changed = true;
            i += 2;
        } else {
            return false;
        }
    }
    return changed;
}

bool EterPackVFS::file_exists(const std::string& path) const {
    const auto* impl = static_cast<const VfsIndexImpl*>(index_impl_);
    if (!impl || path.empty()) {
        return false;
    }

    std::string norm = normalize_path(path);
    if (norm.empty()) {
        return false;
    }

    auto check_maps = [&](const std::string& key) -> bool {
        if (impl->loose_root_map.find(key) != impl->loose_root_map.end()) {
            return true;
        }
        if (impl->path_map.find(key) != impl->path_map.end()) {
            return true;
        }
        return false;
    };

    if (check_maps(norm)) {
        return true;
    }
    std::string raw_norm;
    if (decode_latin1_utf8_to_raw(norm, raw_norm) && check_maps(raw_norm)) {
        return true;
    }

    // Try stripping leading '/' if present
    if (norm[0] == '/' && norm.size() > 1 && check_maps(norm.substr(1))) {
        return true;
    }

    // Try adding "d:/" for "ymir work/..." queries
    if (norm.size() > 10 && norm.compare(0, 10, "ymir work/") == 0) {
        if (check_maps("d:/" + norm)) {
            return true;
        }
    }

    std::string loose_disk;
    if (resolve_loose_file(client_root_dir_, norm, loose_disk)) {
        return true;
    }

    return false;
}

bool EterPackVFS::read_file(const std::string& path, std::vector<uint8_t>& out) const {
    out.clear();
    const auto* impl = static_cast<const VfsIndexImpl*>(index_impl_);
    if (!impl || path.empty()) {
        return false;
    }

    std::string norm = normalize_path(path);
    if (norm.empty()) {
        return false;
    }

    // Helper: check loose_root_map first (priority), then path_map
    auto try_read_indexed = [&](const std::string& key, bool& found) -> bool {
        auto lit = impl->loose_root_map.find(key);
        if (lit != impl->loose_root_map.end()) {
            if (read_disk_file(lit->second, out)) {
                found = true;
                return true;
            }
            out.clear();
        }

        auto pit = impl->path_map.find(key);
        if (pit == impl->path_map.end()) {
            return false;
        }
        found = true;

        const size_t idx = pit->second;
        if (idx >= entries_.size()) {
            return false;
        }
        const PackEntry& entry = entries_[idx];
        if (entry.pack_idx < 0 || static_cast<size_t>(entry.pack_idx) >= packs_.size()) {
            return false;
        }

        if (entry.data_size == 0) {
            return entry.comp_type == 0;
        }

        std::ifstream ifs(packs_[static_cast<size_t>(entry.pack_idx)].data_path, std::ios::binary);
        if (!ifs.is_open()) {
            return false;
        }
        ifs.seekg(static_cast<std::streamoff>(entry.data_pos), std::ios::beg);
        if (!ifs.good()) {
            return false;
        }

        std::vector<uint8_t> raw(entry.data_size);
        ifs.read(reinterpret_cast<char*>(raw.data()), static_cast<std::streamsize>(entry.data_size));
        if (static_cast<size_t>(ifs.gcount()) != entry.data_size) {
            return false;
        }

        switch (entry.comp_type) {
            case 0: // COMPRESSED_TYPE_NONE
                out = std::move(raw);
                return true;
            case 1: // COMPRESSED_TYPE_COMPRESS (MCOZ unencrypted)
                return decode_mcoz(raw.data(), raw.size(), nullptr, out);
            case 2: // COMPRESSED_TYPE_SECURITY (MCOZ TEA with Data Key)
                return decode_mcoz(raw.data(), raw.size(), ETERPACK_DATA_KEY, out);
            default:
                return false;
        }
    };

    bool found = false;
    if (try_read_indexed(norm, found)) {
        return true;
    }
    if (found) {
        out.clear();
        return false;
    }
    std::string raw_norm;
    if (decode_latin1_utf8_to_raw(norm, raw_norm)) {
        if (try_read_indexed(raw_norm, found)) {
            return true;
        }
        if (found) {
            out.clear();
            return false;
        }
    }

    if (norm[0] == '/' && norm.size() > 1) {
        if (try_read_indexed(norm.substr(1), found)) {
            return true;
        }
        if (found) {
            out.clear();
            return false;
        }
    }

    if (norm.size() > 10 && norm.compare(0, 10, "ymir work/") == 0) {
        if (try_read_indexed("d:/" + norm, found)) {
            return true;
        }
        if (found) {
            out.clear();
            return false;
        }
    }

    std::string loose_disk;
    if (resolve_loose_file(client_root_dir_, norm, loose_disk)) {
        return read_disk_file(loose_disk, out);
    }

    return false;
}

std::vector<std::string> EterPackVFS::list_files(const std::string& prefix, const std::string& ext) const {
    std::vector<std::string> results;
    const auto* impl = static_cast<const VfsIndexImpl*>(index_impl_);
    if (!impl) {
        return results;
    }

    const std::string norm_prefix = normalize_path(prefix);
    const std::string norm_ext = ascii_lower(ext);

    auto matches = [&](const std::string& p) -> bool {
        if (!norm_prefix.empty()) {
            if (p.size() < norm_prefix.size() || p.compare(0, norm_prefix.size(), norm_prefix) != 0) {
                return false;
            }
        }
        if (!norm_ext.empty()) {
            if (p.size() < norm_ext.size() || p.compare(p.size() - norm_ext.size(), norm_ext.size(), norm_ext) != 0) {
                return false;
            }
        }
        return true;
    };

    for (const PackEntry& e : entries_) {
        if (matches(e.canonical_path)) {
            results.push_back(e.canonical_path);
        }
    }
    for (const std::string& p : impl->loose_root_paths) {
        if (matches(p)) {
            results.push_back(p);
        }
    }

    std::sort(results.begin(), results.end());
    results.erase(std::unique(results.begin(), results.end()), results.end());
    return results;
}

} // namespace m2
