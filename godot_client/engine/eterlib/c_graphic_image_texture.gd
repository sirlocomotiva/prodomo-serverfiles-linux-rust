# EterLib/GrpImageTexture.cpp: CGraphicImageTexture, a texture made from an image file's bytes
# or created blank (font pages, text bars) and written through Lock/Unlock.
#
# The VFS serves the converted assets: a .dds or .tga name resolves to its converted PNG, so the
# decoder looks at the bytes' magic, not the name. D3DX loads a non-DDS file with the colour key
# 0xffff00ff (opaque magenta becomes transparent black); the key is applied to every file whose
# bytes are not DDS. The texture-memory down-conversions (A4R4G4B4, A1R5G5B5, half size) are for
# low-memory cards and are not ported.
class_name CGraphicImageTexture
extends CGraphicTexture

var m_stFileName: String = ""
var m_d3dFmt: int = 0
var m_dwFilter: int = 0
## The pixels of a created texture, as the locked surface (Lock/Unlock).
var m_image: Image = null


# GrpImageTexture.cpp:322 CGraphicImageTexture::CGraphicImageTexture
func _init() -> void:
	Initialize()


# GrpImageTexture.cpp:22 CGraphicImageTexture::Initialize
func Initialize() -> void:
	super.Initialize()
	m_stFileName = ""
	m_d3dFmt = 0
	m_dwFilter = 0
	m_image = null


# GrpImageTexture.cpp:32 CGraphicImageTexture::Destroy
func Destroy() -> void:
	super.Destroy()
	Initialize()


# GrpImageTexture.cpp:6 CGraphicImageTexture::Lock: the surface to write (RGBA8).
func Lock() -> Image:
	return m_image


# GrpImageTexture.cpp:17 CGraphicImageTexture::Unlock: uploads the surface.
func Unlock() -> void:
	if m_image == null:
		return
	if m_lpd3dTexture == null:
		m_lpd3dTexture = ImageTexture.create_from_image(m_image)
	else:
		(m_lpd3dTexture as ImageTexture).update(m_image)


# GrpImageTexture.cpp:39 CGraphicImageTexture::CreateDeviceObjects
func CreateDeviceObjects() -> bool:
	if m_stFileName.is_empty():
		m_image = Image.create_empty(maxi(m_width, 1), maxi(m_height, 1), false, Image.FORMAT_RGBA8)
		m_lpd3dTexture = ImageTexture.create_from_image(m_image)
	else:
		if not CResourceManager.Instance().IsFileExist(m_stFileName):
			return false
		var data := CResourceManager._ReadFile(m_stFileName)
		if not CreateFromMemoryFile(data.size(), data, m_d3dFmt, m_dwFilter):
			push_error("CGraphicImageTexture::CreateDeviceObjects: CreateFromMemoryFile: texture not found(%s)" % m_stFileName)
			return false
		return true
	m_bEmpty = false
	return true


# GrpImageTexture.cpp:71 CGraphicImageTexture::Create
func Create(width: int, height: int, d3dFmt: int = 0, dwFilter: int = 0) -> bool:
	Destroy()
	m_width = width
	m_height = height
	m_d3dFmt = d3dFmt
	m_dwFilter = dwFilter
	return CreateDeviceObjects()


# GrpImageTexture.cpp:84 CGraphicImageTexture::CreateFromTexturePointer
func CreateFromTexturePointer(c_pSrcTexture: CGraphicTexture) -> void:
	m_width = c_pSrcTexture.GetWidth()
	m_height = c_pSrcTexture.GetHeight()
	m_lpd3dTexture = c_pSrcTexture.GetD3DTexture()
	m_bEmpty = false


static func _DecodeImage(data: PackedByteArray) -> Image:
	var img := Image.new()
	var err := ERR_FILE_UNRECOGNIZED
	if data.size() >= 8 and data[0] == 0x89 and data[1] == 0x50 and data[2] == 0x4e and data[3] == 0x47:
		err = img.load_png_from_buffer(data)
	elif data.size() >= 3 and data[0] == 0xff and data[1] == 0xd8 and data[2] == 0xff:
		err = img.load_jpg_from_buffer(data)
	elif data.size() >= 4 and data[0] == 0x44 and data[1] == 0x44 and data[2] == 0x53 and data[3] == 0x20:
		err = img.load_dds_from_buffer(data)
	elif data.size() >= 2 and data[0] == 0x42 and data[1] == 0x4d:
		err = img.load_bmp_from_buffer(data)
	elif data.size() >= 18:
		err = img.load_tga_from_buffer(data)
	if err != OK or img.is_empty():
		return null
	return img


# GrpImageTexture.cpp:205 CGraphicImageTexture::CreateFromMemoryFile
func CreateFromMemoryFile(bufSize: int, c_pvBuf: Variant, _d3dFmt: int = 0, _dwFilter: int = 0) -> bool:
	if c_pvBuf == null or bufSize <= 0:
		push_error("CreateFromMemoryFile: Cannot create texture")
		return false
	var data: PackedByteArray = c_pvBuf
	var isDDS := data.size() >= 4 and data[0] == 0x44 and data[1] == 0x44 and data[2] == 0x53 and data[3] == 0x20
	var img := _DecodeImage(data)
	if img == null:
		push_error("CreateFromMemoryFile: Cannot create texture")
		return false
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	if not isDDS:
		# D3DXCreateTextureFromFileInMemoryEx(..., ColorKey 0xffff00ff, ...)
		var px := img.get_data().to_int32_array()
		const MAGENTA := -65281  # bytes ff 00 ff ff
		if px.has(MAGENTA):
			for i in px.size():
				if px[i] == MAGENTA:
					px[i] = 0
			img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, px.to_byte_array())
	m_lpd3dTexture = ImageTexture.create_from_image(img)
	m_width = img.get_width()
	m_height = img.get_height()
	m_bEmpty = false
	return true


# GrpImageTexture.cpp:306 CGraphicImageTexture::SetFileName
func SetFileName(c_szFileName: String) -> void:
	m_stFileName = c_szFileName


# GrpImageTexture.cpp:311 CGraphicImageTexture::CreateFromDiskFile
func CreateFromDiskFile(c_szFileName: String, d3dFmt: int = 0, dwFilter: int = 0) -> bool:
	Destroy()
	SetFileName(c_szFileName)
	m_d3dFmt = d3dFmt
	m_dwFilter = dwFilter
	return CreateDeviceObjects()
