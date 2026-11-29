class_name uiMiniMap
## Port of `client/root/uiminimap.py` (godot_client/PORTING.md).

const MapTextToolTip = preload("res://ui/uiMiniMap/map_text_tool_tip.gd") # uiminimap.py:17
const AtlasWindow = preload("res://ui/uiMiniMap/atlas_window.gd") # uiminimap.py:48
const MiniMap = preload("res://ui/uiMiniMap/mini_map.gd") # uiminimap.py:197


# uiminimap.py:194 __RegisterMiniMapColor
static func __RegisterMiniMapColor(_type, _rgb):
	# Defect (latent): `miniMap.RegisterColor` is undefined in Reference client (PythonMiniMapModule.cpp).
	dbg.TraceError("Defect (latent): miniMap.RegisterColor undefined in Reference client")
