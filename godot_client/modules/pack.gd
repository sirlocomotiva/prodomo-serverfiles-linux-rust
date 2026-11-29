## Port of the "pack" module (source/UserInterface/PythonPackModule.cpp).
class_name pack
extends pack_constants


static func _vfs() -> Object:
	var tree: MainLoop = Engine.get_main_loop()
	if tree is SceneTree and tree.root != null:
		return tree.root.get_node_or_null("VFS")
	return null


# PythonPackModule.cpp:45 packExist
static func Exist(strFileName: String) -> int:
	var vfs_node: Object = _vfs()
	if vfs_node != null and vfs_node.has_method("file_exists"):
		return 1 if bool(vfs_node.call("file_exists", strFileName)) else 0
	return 1 if FileAccess.file_exists(strFileName) else 0


# PythonPackModule.cpp:54 packGet
static func Get(strFileName: String) -> String:
	var dot_idx: int = strFileName.rfind(".")
	if dot_idx < 0:
		return ""
	var vfs_node: Object = _vfs()
	if vfs_node != null and vfs_node.has_method("read_text"):
		return str(vfs_node.call("read_text", strFileName))
	if FileAccess.file_exists(strFileName):
		var f: FileAccess = FileAccess.open(strFileName, FileAccess.READ)
		if f != null:
			var text: String = f.get_as_text()
			f.close()
			return text
	return ""
