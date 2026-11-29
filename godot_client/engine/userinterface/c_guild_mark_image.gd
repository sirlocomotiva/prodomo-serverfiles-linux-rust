## Port of CGuildMarkImage, SGuildMark, SGuildMarkBlock (client/source/UserInterface/MarkImage.h & .cpp).
## 512x512 BGRA8 guild mark atlas partitioned into 10x8 = 80 blocks of 4x4 marks (64x48 px per block,
## 16x12 px per mark, 1280 marks per image) with LZO1X block compression and IEEE CRC32 block diffing.
class_name CGuildMarkImage
extends RefCounted

# MarkImage.h:50 CGuildMarkImage::enum
const WIDTH := 512
const HEIGHT := 512
const MARK_WIDTH := 16
const MARK_HEIGHT := 12

const BLOCK_ROW_COUNT := 10 # HEIGHT / SGuildMarkBlock.HEIGHT (512 / 48)
const BLOCK_COL_COUNT := 8  # WIDTH / SGuildMarkBlock.WIDTH (512 / 64)
const BLOCK_TOTAL_COUNT := BLOCK_ROW_COUNT * BLOCK_COL_COUNT # 80

const MARK_ROW_COUNT := BLOCK_ROW_COUNT * 4 # 40
const MARK_COL_COUNT := BLOCK_COL_COUNT * 4 # 32
const MARK_TOTAL_COUNT := MARK_ROW_COUNT * MARK_COL_COUNT # 1280

const INVALID_MARK_POSITION := 0xFFFFFFFF
const BYTES_PER_PIXEL := 4


# MarkImage.h:8 SGuildMark
class SGuildMark:
	extends RefCounted

	const WIDTH := 16
	const HEIGHT := 12
	const SIZE := WIDTH * HEIGHT # 192 pixels
	const BYTE_SIZE := SIZE * 4  # 768 bytes BGRA

	var m_apxBuf: PackedByteArray = PackedByteArray()

	func _init() -> void:
		m_apxBuf.resize(BYTE_SIZE)
		m_apxBuf.fill(0)

	# MarkImage.cpp:259 SGuildMark::Clear
	func Clear() -> void:
		if m_apxBuf.size() != BYTE_SIZE:
			m_apxBuf.resize(BYTE_SIZE)
		for i in range(SIZE):
			var off: int = i * 4
			m_apxBuf[off + 0] = 0x00
			m_apxBuf[off + 1] = 0x00
			m_apxBuf[off + 2] = 0x00
			m_apxBuf[off + 3] = 0xFF

	# MarkImage.cpp:265 SGuildMark::IsEmpty
	func IsEmpty() -> bool:
		for b in m_apxBuf:
			if b != 0:
				return false
		return true


# MarkImage.h:24 SGuildMarkBlock
class SGuildMarkBlock:
	extends RefCounted

	const MARK_PER_BLOCK_WIDTH := 4
	const MARK_PER_BLOCK_HEIGHT := 4
	const WIDTH := SGuildMark.WIDTH * MARK_PER_BLOCK_WIDTH     # 64
	const HEIGHT := SGuildMark.HEIGHT * MARK_PER_BLOCK_HEIGHT  # 48
	const SIZE := WIDTH * HEIGHT                               # 3072 pixels
	const BYTE_SIZE := SIZE * 4                                # 12288 bytes
	const MAX_COMP_SIZE := BYTE_SIZE + (BYTE_SIZE >> 4) + 64 + 3

	var m_abCompBuf: PackedByteArray = PackedByteArray()
	var m_sizeCompBuf: int = 0
	var m_crc: int = 0

	# MarkImage.cpp:275 SGuildMarkBlock::GetCRC
	func GetCRC() -> int:
		return m_crc

	# MarkImage.cpp:280 SGuildMarkBlock::CopyFrom
	func CopyFrom(pbCompBuf: PackedByteArray, dwCompSize: int, crc: int) -> void:
		var clamped: int = mini(dwCompSize, pbCompBuf.size())
		if clamped > MAX_COMP_SIZE or clamped < 0:
			return
		m_sizeCompBuf = clamped
		m_abCompBuf = pbCompBuf.slice(0, clamped)
		m_crc = crc & 0xFFFFFFFF

	# MarkImage.cpp:292 SGuildMarkBlock::Compress
	func Compress(pxBuf: PackedByteArray) -> void:
		var raw: PackedByteArray = pxBuf
		if raw.size() != BYTE_SIZE:
			raw = pxBuf.duplicate()
			raw.resize(BYTE_SIZE)
		m_abCompBuf = CGuildMarkImage.Lzo1xCompress(raw)
		m_sizeCompBuf = m_abCompBuf.size()
		m_crc = CGuildMarkImage.CalcCRC32(raw)


var m_aakBlock: Array = [] # BLOCK_ROW_COUNT x BLOCK_COL_COUNT of SGuildMarkBlock
var m_abImage: PackedByteArray = PackedByteArray() # WIDTH * HEIGHT * 4 BGRA8
var m_bCreated: bool = false


# MarkImage.cpp:26 CGuildMarkImage::CGuildMarkImage
func _init() -> void:
	m_aakBlock = []
	for _r in range(BLOCK_ROW_COUNT):
		var row_arr: Array = []
		for _c in range(BLOCK_COL_COUNT):
			row_arr.append(SGuildMarkBlock.new())
		m_aakBlock.append(row_arr)
	Create()


# MarkImage.cpp:45 CGuildMarkImage::Create
func Create() -> void:
	if m_bCreated:
		return
	m_abImage = PackedByteArray()
	m_abImage.resize(WIDTH * HEIGHT * BYTES_PER_PIXEL)
	m_abImage.fill(0)
	m_bCreated = true


# MarkImage.cpp:36 CGuildMarkImage::Destroy
func Destroy() -> void:
	if not m_bCreated:
		return
	m_abImage = PackedByteArray()
	m_bCreated = false


# MarkImage.cpp:53 CGuildMarkImage::Save (writes uncompressed 32-bit BGRA TGA, top-left origin)
func Save(c_szFileName: String) -> bool:
	if not m_bCreated or m_abImage.size() != WIDTH * HEIGHT * BYTES_PER_PIXEL:
		return false
	var dir_path: String = c_szFileName.get_base_dir()
	if not dir_path.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	var f: FileAccess = FileAccess.open(c_szFileName, FileAccess.WRITE)
	if f == null:
		return false
	var header := PackedByteArray()
	header.resize(18)
	header.fill(0)
	header[2] = 2 # uncompressed true-color TGA
	header.encode_u16(12, WIDTH)
	header.encode_u16(14, HEIGHT)
	header[16] = 32 # 32-bit BGRA
	header[17] = 0x28 # top-left origin (bit 5) + 8 alpha bits
	f.store_buffer(header)
	f.store_buffer(m_abImage)
	f.close()
	return true


# MarkImage.cpp:64 CGuildMarkImage::Build
func Build(c_szFileName: String) -> bool:
	Destroy()
	Create()
	BuildAllBlocks()
	if not c_szFileName.is_empty():
		return Save(c_szFileName)
	return true


# MarkImage.cpp:91 CGuildMarkImage::Load
func Load(c_szFileName: String) -> bool:
	Destroy()
	Create()

	if not FileAccess.file_exists(c_szFileName):
		if not Build(c_szFileName):
			return false
		return true

	var raw: PackedByteArray = FileAccess.get_file_as_bytes(c_szFileName)
	if raw.size() >= 18 + WIDTH * HEIGHT * BYTES_PER_PIXEL and raw[2] == 2 and raw.decode_u16(12) == WIDTH and raw.decode_u16(14) == HEIGHT and raw[16] == 32:
		var id_len: int = raw[0]
		var data_off: int = 18 + id_len
		var pixel_bytes: int = WIDTH * HEIGHT * BYTES_PER_PIXEL
		if data_off + pixel_bytes <= raw.size():
			var top_origin: bool = (raw[17] & 0x20) != 0
			if top_origin:
				m_abImage = raw.slice(data_off, data_off + pixel_bytes)
			else:
				var row_bytes: int = WIDTH * BYTES_PER_PIXEL
				for y in range(HEIGHT):
					var src_row: int = data_off + (HEIGHT - 1 - y) * row_bytes
					var dst_row: int = y * row_bytes
					for x in range(row_bytes):
						m_abImage[dst_row + x] = raw[src_row + x]
			BuildAllBlocks()
			return true

	# Fallback: decode via Godot Image (TGA/PNG/BMP/JPG)
	var img := Image.new()
	var ext: String = c_szFileName.get_extension().to_lower()
	var err: Error = ERR_INVALID_DATA
	if ext == "tga":
		err = img.load_tga_from_buffer(raw)
	elif ext == "png":
		err = img.load_png_from_buffer(raw)
	elif ext == "bmp":
		err = img.load_bmp_from_buffer(raw)
	else:
		err = img.load_tga_from_buffer(raw)
	if err != OK or img.get_width() != WIDTH or img.get_height() != HEIGHT:
		return false
	img.convert(Image.FORMAT_RGBA8)
	var rgba: PackedByteArray = img.get_data()
	for i in range(WIDTH * HEIGHT):
		var off: int = i * 4
		m_abImage[off + 0] = rgba[off + 2] # B
		m_abImage[off + 1] = rgba[off + 1] # G
		m_abImage[off + 2] = rgba[off + 0] # R
		m_abImage[off + 3] = rgba[off + 3] # A
	BuildAllBlocks()
	return true


# MarkImage.cpp:128 CGuildMarkImage::PutData
func PutData(x: int, y: int, width: int, height: int, data: PackedByteArray) -> void:
	if not m_bCreated:
		Create()
	if x < 0 or y < 0 or width <= 0 or height <= 0:
		return
	if x + width > WIDTH or y + height > HEIGHT:
		return
	var row_bytes: int = width * BYTES_PER_PIXEL
	var needed: int = row_bytes * height
	if data.size() < needed:
		return
	for row in range(height):
		var dst_off: int = ((y + row) * WIDTH + x) * BYTES_PER_PIXEL
		var src_off: int = row * row_bytes
		for b in range(row_bytes):
			m_abImage[dst_off + b] = data[src_off + b]


# MarkImage.cpp:134 CGuildMarkImage::GetData
func GetData(x: int, y: int, width: int, height: int) -> PackedByteArray:
	var out := PackedByteArray()
	if not m_bCreated or x < 0 or y < 0 or width <= 0 or height <= 0:
		return out
	if x + width > WIDTH or y + height > HEIGHT:
		return out
	var row_bytes: int = width * BYTES_PER_PIXEL
	out.resize(row_bytes * height)
	for row in range(height):
		var src_off: int = ((y + row) * WIDTH + x) * BYTES_PER_PIXEL
		var dst_off: int = row * row_bytes
		for b in range(row_bytes):
			out[dst_off + b] = m_abImage[src_off + b]
	return out


# MarkImage.cpp:146 CGuildMarkImage::SaveMark
func SaveMark(posMark: int, pbImage: PackedByteArray) -> bool:
	if posMark < 0 or posMark >= MARK_TOTAL_COUNT:
		return false
	if pbImage.size() < SGuildMark.BYTE_SIZE:
		return false
	var colMark: int = posMark % MARK_COL_COUNT
	@warning_ignore("integer_division")
	var rowMark: int = posMark / MARK_COL_COUNT
	PutData(colMark * SGuildMark.WIDTH, rowMark * SGuildMark.HEIGHT, SGuildMark.WIDTH, SGuildMark.HEIGHT, pbImage)

	@warning_ignore("integer_division")
	var rowBlock: int = rowMark / SGuildMarkBlock.MARK_PER_BLOCK_HEIGHT
	@warning_ignore("integer_division")
	var colBlock: int = colMark / SGuildMarkBlock.MARK_PER_BLOCK_WIDTH
	var block_px: PackedByteArray = GetData(
		colBlock * SGuildMarkBlock.WIDTH,
		rowBlock * SGuildMarkBlock.HEIGHT,
		SGuildMarkBlock.WIDTH,
		SGuildMarkBlock.HEIGHT
	)
	var blk: SGuildMarkBlock = m_aakBlock[rowBlock][colBlock]
	blk.Compress(block_px)
	return true


# MarkImage.cpp:168 CGuildMarkImage::DeleteMark
func DeleteMark(posMark: int) -> bool:
	var empty := PackedByteArray()
	empty.resize(SGuildMark.BYTE_SIZE)
	empty.fill(0)
	return SaveMark(posMark, empty)


# MarkImage.cpp:176 CGuildMarkImage::SaveBlockFromCompressedData
func SaveBlockFromCompressedData(posBlock: int, pbComp: PackedByteArray, dwCompSize: int = -1) -> bool:
	if posBlock < 0 or posBlock >= BLOCK_TOTAL_COUNT:
		return false
	var comp_len: int = pbComp.size() if dwCompSize < 0 else mini(dwCompSize, pbComp.size())
	if comp_len <= 0:
		return false
	var comp_slice: PackedByteArray = pbComp if comp_len == pbComp.size() else pbComp.slice(0, comp_len)

	# 1) Standard Metin2 wire format: LZO1X compressed 64x48x4 block
	var decompressed: PackedByteArray = Lzo1xDecompress(comp_slice, SGuildMarkBlock.BYTE_SIZE)
	# 2) Fallback: raw uncompressed 12288-byte block
	if decompressed.size() != SGuildMarkBlock.BYTE_SIZE and comp_slice.size() == SGuildMarkBlock.BYTE_SIZE:
		decompressed = comp_slice.duplicate()
	# 3) Fallback: zlib/deflate compressed block
	if decompressed.size() != SGuildMarkBlock.BYTE_SIZE:
		var z_try: PackedByteArray = comp_slice.decompress(SGuildMarkBlock.BYTE_SIZE, FileAccess.COMPRESSION_DEFLATE)
		if z_try.size() == SGuildMarkBlock.BYTE_SIZE:
			decompressed = z_try
	if decompressed.size() != SGuildMarkBlock.BYTE_SIZE:
		push_error("CGuildMarkImage::SaveBlockFromCompressedData: decompression failed (comp_size=%d)" % comp_len)
		return false

	@warning_ignore("integer_division")
	var rowBlock: int = posBlock / BLOCK_COL_COUNT
	var colBlock: int = posBlock % BLOCK_COL_COUNT
	PutData(colBlock * SGuildMarkBlock.WIDTH, rowBlock * SGuildMarkBlock.HEIGHT, SGuildMarkBlock.WIDTH, SGuildMarkBlock.HEIGHT, decompressed)
	var blk: SGuildMarkBlock = m_aakBlock[rowBlock][colBlock]
	blk.CopyFrom(comp_slice, comp_slice.size(), CalcCRC32(decompressed))
	return true


# MarkImage.cpp:204 CGuildMarkImage::BuildAllBlocks
func BuildAllBlocks() -> void:
	for row in range(BLOCK_ROW_COUNT):
		for col in range(BLOCK_COL_COUNT):
			var px: PackedByteArray = GetData(
				col * SGuildMarkBlock.WIDTH,
				row * SGuildMarkBlock.HEIGHT,
				SGuildMarkBlock.WIDTH,
				SGuildMarkBlock.HEIGHT
			)
			var blk: SGuildMarkBlock = m_aakBlock[row][col]
			blk.Compress(px)


func BuildAllBlocksCRCList() -> Array:
	BuildAllBlocks()
	return GetBlockCRCList()


# MarkImage.cpp:217 CGuildMarkImage::GetEmptyPosition
func GetEmptyPosition() -> int:
	for row in range(MARK_ROW_COUNT):
		for col in range(MARK_COL_COUNT):
			var px: PackedByteArray = GetData(col * SGuildMark.WIDTH, row * SGuildMark.HEIGHT, SGuildMark.WIDTH, SGuildMark.HEIGHT)
			var empty := true
			for b in px:
				if b != 0:
					empty = false
					break
			if empty:
				return row * MARK_COL_COUNT + col
	return INVALID_MARK_POSITION


# MarkImage.cpp:234 CGuildMarkImage::GetDiffBlocks
func GetDiffBlocks(crcList: Array) -> Dictionary:
	var diff: Dictionary = {}
	var posBlock: int = 0
	for row in range(BLOCK_ROW_COUNT):
		for col in range(BLOCK_COL_COUNT):
			var blk: SGuildMarkBlock = m_aakBlock[row][col]
			var client_crc: int = int(crcList[posBlock]) & 0xFFFFFFFF if posBlock < crcList.size() else 0
			if blk.GetCRC() != client_crc:
				diff[posBlock] = blk
			posBlock += 1
	return diff


func DiffBlocks(crcList: Array) -> Dictionary:
	return GetDiffBlocks(crcList)


# MarkImage.cpp:251 CGuildMarkImage::GetBlockCRCList
func GetBlockCRCList() -> Array:
	var out: Array = []
	out.resize(BLOCK_TOTAL_COUNT)
	var idx: int = 0
	for row in range(BLOCK_ROW_COUNT):
		for col in range(BLOCK_COL_COUNT):
			var blk: SGuildMarkBlock = m_aakBlock[row][col]
			out[idx] = blk.GetCRC()
			idx += 1
	return out


func GetBlock(posBlock: int) -> SGuildMarkBlock:
	if posBlock < 0 or posBlock >= BLOCK_TOTAL_COUNT:
		return null
	@warning_ignore("integer_division")
	var rowBlock: int = posBlock / BLOCK_COL_COUNT
	var colBlock: int = posBlock % BLOCK_COL_COUNT
	return m_aakBlock[rowBlock][colBlock]


func ToImage() -> Image:
	if not m_bCreated or m_abImage.size() != WIDTH * HEIGHT * BYTES_PER_PIXEL:
		return null
	var rgba := PackedByteArray()
	rgba.resize(m_abImage.size())
	for i in range(WIDTH * HEIGHT):
		var off: int = i * 4
		rgba[off + 0] = m_abImage[off + 2]
		rgba[off + 1] = m_abImage[off + 1]
		rgba[off + 2] = m_abImage[off + 0]
		rgba[off + 3] = m_abImage[off + 3]
	return Image.create_from_data(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8, rgba)


# --- Standard IEEE 802.3 CRC32 (EterBase/CRC32.cpp) ---
static var _crc_table: PackedInt64Array = PackedInt64Array()


static func _ensure_crc_table() -> void:
	if _crc_table.size() == 256:
		return
	_crc_table.resize(256)
	for i in range(256):
		var c: int = i
		for _b in range(8):
			if (c & 1) != 0:
				c = (c >> 1) ^ 0xEDB88320
			else:
				c >>= 1
		_crc_table[i] = c & 0xFFFFFFFF


static func CalcCRC32(bytes: PackedByteArray) -> int:
	_ensure_crc_table()
	var crc: int = 0xFFFFFFFF
	for b in bytes:
		crc = (_crc_table[(crc ^ b) & 0xFF] ^ (crc >> 8)) & 0xFFFFFFFF
	return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF


# --- LZO1X block compression & safe decompression (matches crates/gamedata/src/lzo.rs & minilzo) ---

static func Lzo1xCompress(src: PackedByteArray) -> PackedByteArray:
	var n: int = src.size()
	var out := PackedByteArray()
	if n == 0:
		out.append(17)
		out.append(0)
		out.append(0)
		return out

	# Fast-path for uniform/all-zero blocks: 4 literals + M3 distance-1 RLE match
	if n >= 8:
		var first_b: int = src[0]
		var all_same := true
		for i in range(1, n):
			if src[i] != first_b:
				all_same = false
				break
		if all_same:
			# 4 literal bytes via first-byte encoding (17 + 4 = 21)
			out.append(21)
			for _k in range(4):
				out.append(first_b)
			# M3 match at distance 1 for remaining (n - 4) bytes
			var mlen: int = n - 4
			var rem: int = mlen - 2
			if rem <= 31:
				out.append(32 | rem)
			else:
				out.append(32)
				var ext: int = rem - 31
				while ext > 255:
					out.append(0)
					ext -= 255
				out.append(ext)
			# distance = 1 -> (distance - 1) << 2 = 0, trailing literals = 0
			out.append(0)
			out.append(0)
			# EOF marker: M4 with field 0
			out.append(17)
			out.append(0)
			out.append(0)
			return out

	# General valid LZO1X literal stream + EOF marker
	if n <= 3:
		out.append(17 + n)
		out.append_array(src)
	elif n <= 238:
		out.append(17 + n)
		out.append_array(src)
	else:
		# instruction(): byte 0 -> extended(15), literal count = t + 3
		var t: int = n - 3
		out.append(0)
		var ext: int = t - 15
		while ext > 255:
			out.append(0)
			ext -= 255
		out.append(ext)
		out.append_array(src)

	# EOF marker
	out.append(17)
	out.append(0)
	out.append(0)
	return out


## Safe LZO1X block decompressor (port of crates/gamedata/src/lzo.rs / lzo1x_decompress_safe).
## Returns empty PackedByteArray on stream fault.
static func Lzo1xDecompress(input: PackedByteArray, capacity: int) -> PackedByteArray:
	var in_len: int = input.size()
	if in_len < 3 or capacity < 0:
		return PackedByteArray()

	var out := PackedByteArray()
	out.resize(capacity)
	var out_pos: int = 0
	var at: int = 0

	# Step codes: 0=Instruction, 1=AfterLiterals, 2=Match, 3=Trailing, 4=End
	var step: int = 0
	var arg: int = 0

	# first()
	var first_byte: int = input[at]
	if first_byte > 17:
		at += 1
		var t0: int = first_byte - 17
		if t0 < 4:
			step = 3
			arg = t0
		else:
			if out_pos + t0 > capacity or in_len - at < t0 + 3:
				return PackedByteArray()
			for _i in range(t0):
				out[out_pos] = input[at]
				out_pos += 1
				at += 1
			step = 1
	else:
		step = 0

	while step != 4:
		if step == 0: # Instruction
			if in_len - at < 3:
				return PackedByteArray()
			var t: int = input[at]
			at += 1
			if t >= 16:
				step = 2
				arg = t
				continue
			if t == 0:
				var ext: int = 0
				while at < in_len and input[at] == 0:
					ext += 255
					at += 1
					if at >= in_len:
						return PackedByteArray()
				if at >= in_len:
					return PackedByteArray()
				t = ext + 15 + input[at]
				at += 1
			var lit_len: int = t + 3
			if out_pos + lit_len > capacity or in_len - at < lit_len + 3:
				return PackedByteArray()
			for _i in range(lit_len):
				out[out_pos] = input[at]
				out_pos += 1
				at += 1
			step = 1
		elif step == 1: # AfterLiterals
			if at >= in_len:
				return PackedByteArray()
			var t: int = input[at]
			at += 1
			if t >= 16:
				step = 2
				arg = t
				continue
			if at >= in_len:
				return PackedByteArray()
			var nb: int = input[at]
			at += 1
			var dist: int = 1 + 0x0800 + (t >> 2) + (nb << 2)
			if dist > out_pos or out_pos + 3 > capacity:
				return PackedByteArray()
			var from_idx: int = out_pos - dist
			for k in range(3):
				out[out_pos] = out[from_idx + k]
				out_pos += 1
			var trail: int = input[at - 2] & 3
			step = 0 if trail == 0 else 3
			arg = trail
		elif step == 2: # Match
			var t: int = arg
			var dist: int = 0
			var mlen: int = 0
			if t >= 64:
				if at >= in_len:
					return PackedByteArray()
				var nb: int = input[at]
				at += 1
				dist = 1 + ((t >> 2) & 7) + (nb << 3)
				mlen = (t >> 5) + 1
			elif t >= 32:
				var l: int = t & 31
				if l == 0:
					var ext: int = 0
					while at < in_len and input[at] == 0:
						ext += 255
						at += 1
						if at >= in_len:
							return PackedByteArray()
					if at >= in_len:
						return PackedByteArray()
					l = ext + 31 + input[at]
					at += 1
				if in_len - at < 2:
					return PackedByteArray()
				var le16: int = input[at] | (input[at + 1] << 8)
				at += 2
				dist = 1 + (le16 >> 2)
				mlen = l + 2
			elif t >= 16:
				var high: int = (t & 8) << 11
				var l: int = t & 7
				if l == 0:
					var ext: int = 0
					while at < in_len and input[at] == 0:
						ext += 255
						at += 1
						if at >= in_len:
							return PackedByteArray()
					if at >= in_len:
						return PackedByteArray()
					l = ext + 7 + input[at]
					at += 1
				if in_len - at < 2:
					return PackedByteArray()
				var le16: int = input[at] | (input[at + 1] << 8)
				at += 2
				var field: int = high + (le16 >> 2)
				if field == 0:
					step = 4
					continue
				dist = field + 0x4000
				mlen = l + 2
			else:
				if at >= in_len:
					return PackedByteArray()
				var nb: int = input[at]
				at += 1
				dist = 1 + (t >> 2) + (nb << 2)
				mlen = 2
			if dist > out_pos or out_pos + mlen > capacity:
				return PackedByteArray()
			var from_idx: int = out_pos - dist
			for k in range(mlen):
				out[out_pos] = out[from_idx + k]
				out_pos += 1
			var trail: int = input[at - 2] & 3
			step = 0 if trail == 0 else 3
			arg = trail
		elif step == 3: # Trailing
			var t: int = arg
			if out_pos + t > capacity or in_len - at < t + 3:
				return PackedByteArray()
			for _i in range(t):
				out[out_pos] = input[at]
				out_pos += 1
				at += 1
			if at >= in_len:
				return PackedByteArray()
			arg = input[at]
			at += 1
			step = 2

	if at != in_len:
		return PackedByteArray()
	out.resize(out_pos)
	return out
