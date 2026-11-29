# EterPythonLib/PythonGraphicImageModule.cpp: the `grpImage` module. Every function of its method
# table (PythonGraphicImageModule.cpp:290) is a static function here. An image handle is the
# CGraphicImageInstance object (the original returns the pointer as an int). A call whose
# arguments the original refuses (Py_BadArgument, Py_BuildException) reports the error with
# push_error and returns null, the GDScript form of the raised exception.
#
# Defect fix (ADR-0008): Generate, GenerateExpanded and SetFileName call IsType on the resource
# GetResourcePointer returns, which is null for a file type no loader is registered for; the
# original crashes there, the port raises "Resource is not an image".
class_name grpImage
extends grpImage_constants


static func _Exception(strFunc: String, strMsg: String = "bad arguments") -> Variant:
	push_error("grpImage.%s: %s" % [strFunc, strMsg])
	return null


# PythonGraphicImageModule.cpp:3 PyTuple_GetImageInstance: a null handle fails.
static func _GetImageInstance(handle: Variant) -> CGraphicImageInstance:
	if handle is CGraphicImageInstance:
		return handle
	return null


# PythonGraphicImageModule.cpp:17 PyTuple_GetExpandedImageInstance: the handle must be an
# expanded image instance (IsType).
static func _GetExpandedImageInstance(handle: Variant) -> CGraphicExpandedImageInstance:
	var p := _GetImageInstance(handle)
	if p == null:
		return null
	if not p.IsType(CGraphicExpandedImageInstance.Type()):
		return null
	return p as CGraphicExpandedImageInstance


static func _GetImage(strFunc: String, szFileName: String) -> CGraphicImage:
	var pResource := CResourceManager.Instance().GetResourcePointer(szFileName)
	if pResource == null or not pResource.IsType(CGraphicImage.Type()):
		_Exception(strFunc, "Resource is not an image (filename: %s)" % szFileName)
		return null
	return pResource as CGraphicImage


# PythonGraphicImageModule.cpp:35 grpImageGenerate
static func Generate(szFileName: String) -> Variant:
	if szFileName.is_empty():
		return 0
	var pImage := _GetImage("Generate", szFileName)
	if pImage == null:
		return null
	var pImageInstance := CGraphicImageInstance.New()
	pImageInstance.SetImagePointer(pImage)
	if pImageInstance.IsEmpty():
		return _Exception("Generate", "Cannot load image (filename: %s)" % szFileName)
	return pImageInstance


# PythonGraphicImageModule.cpp:59 grpImageGenerateExpanded
static func GenerateExpanded(szFileName: String) -> Variant:
	if szFileName.length() <= 0:
		return 0
	var pImage := _GetImage("GenerateExpanded", szFileName)
	if pImage == null:
		return null
	var pImageInstance := CGraphicExpandedImageInstance.New()
	pImageInstance.SetImagePointer(pImage)
	if pImageInstance.IsEmpty():
		return _Exception("GenerateExpanded", "Cannot load image (filename: %s)" % szFileName)
	return pImageInstance


# PythonGraphicImageModule.cpp:83 grpImageGenerateFromHandle: the handle is a CGraphicImage.
static func GenerateFromHandle(iHandle: Variant) -> Variant:
	var pImageInstance := CGraphicImageInstance.New()
	pImageInstance.SetImagePointer(iHandle as CGraphicImage if iHandle is CGraphicImage else null)
	return pImageInstance


# PythonGraphicImageModule.cpp:95 grpImageDelete
static func Delete(handle: Variant) -> Variant:
	var pImageInstance := _GetImageInstance(handle)
	if pImageInstance == null:
		return _Exception("Delete")
	CGraphicImageInstance.Delete(pImageInstance)
	return null


# PythonGraphicImageModule.cpp:110 grpImageDeleteExpanded
static func DeleteExpanded(handle: Variant) -> Variant:
	var pExpandedImageInstance := _GetExpandedImageInstance(handle)
	if pExpandedImageInstance == null:
		return _Exception("DeleteExpanded")
	CGraphicExpandedImageInstance.Delete(pExpandedImageInstance)
	return null


# PythonGraphicImageModule.cpp:120 grpImageSetFileName
static func SetFileName(handle: Variant, szFileName: String) -> Variant:
	var pImageInstance := _GetImageInstance(handle)
	if pImageInstance == null:
		return _Exception("SetFileName")
	var pImage := _GetImage("SetFileName", szFileName)
	if pImage == null:
		return null
	pImageInstance.SetImagePointer(pImage)
	return null


# PythonGraphicImageModule.cpp:138 grpImageRender
static func Render(handle: Variant) -> Variant:
	var pImageInstance := _GetImageInstance(handle)
	if pImageInstance == null:
		return _Exception("Render")
	pImageInstance.Render()
	return null


# PythonGraphicImageModule.cpp:148 grpSetImagePosition
static func SetPosition(handle: Variant, x: float, y: float) -> Variant:
	var pImageInstance := _GetImageInstance(handle)
	if pImageInstance == null:
		return _Exception("SetPosition")
	pImageInstance.SetPosition(x, y)
	return null


# PythonGraphicImageModule.cpp:166 grpSetImageOrigin
static func SetOrigin(handle: Variant, x: float, y: float) -> Variant:
	var pImageInstance := _GetExpandedImageInstance(handle)
	if pImageInstance == null:
		return _Exception("SetOrigin")
	pImageInstance.SetOrigin(x, y)
	return null


# PythonGraphicImageModule.cpp:183 grpSetImageRotation
static func SetRotation(handle: Variant, Degree: float) -> Variant:
	var pImageInstance := _GetExpandedImageInstance(handle)
	if pImageInstance == null:
		return _Exception("SetRotation")
	pImageInstance.SetRotation(Degree)
	return null


# PythonGraphicImageModule.cpp:197 grpSetImageScale
static func SetScale(handle: Variant, x: float, y: float) -> Variant:
	var pImageInstance := _GetExpandedImageInstance(handle)
	if pImageInstance == null:
		return _Exception("SetScale")
	pImageInstance.SetScale(x, y)
	return null


# PythonGraphicImageModule.cpp:214 grpSetRenderingRect
static func SetRenderingRect(handle: Variant, fLeft: float, fTop: float, fRight: float, fBottom: float) -> Variant:
	var pImageInstance := _GetExpandedImageInstance(handle)
	if pImageInstance == null:
		return _Exception("SetRenderingRect")
	pImageInstance.SetRenderingRect(fLeft, fTop, fRight, fBottom)
	return null


# PythonGraphicImageModule.cpp:237 grpSetImageDiffuseColor
static func SetDiffuseColor(handle: Variant, r: float, g: float, b: float, a: float) -> Variant:
	var pImageInstance := _GetImageInstance(handle)
	if pImageInstance == null:
		return _Exception("SetDiffuseColor")
	pImageInstance.SetDiffuseColor(r, g, b, a)
	return null


# PythonGraphicImageModule.cpp:260 grpGetWidth
static func GetWidth(handle: Variant) -> Variant:
	var pImageInstance := _GetImageInstance(handle)
	if pImageInstance == null:
		return _Exception("GetWidth")
	if pImageInstance.IsEmpty():
		return _Exception("GetWidth", "Image is empty")
	return pImageInstance.GetWidth()


# PythonGraphicImageModule.cpp:273 grpGetHeight
static func GetHeight(handle: Variant) -> Variant:
	var pImageInstance := _GetImageInstance(handle)
	if pImageInstance == null:
		return _Exception("GetHeight")
	if pImageInstance.IsEmpty():
		return _Exception("GetHeight", "Image is empty")
	return pImageInstance.GetHeight()
