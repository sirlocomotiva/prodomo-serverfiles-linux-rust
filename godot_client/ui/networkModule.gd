class_name networkModule
## Port of `client/root/networkmodule.py`: the popup dialog the intro windows share, the main
## stream that the network stream calls to change phase, and the layout debug window.
## `networkModule.MainStream.new()` as Python's `networkModule.MainStream()`.

const PopupDialog = preload("res://ui/networkModule/popup_dialog.gd") # networkmodule.py:21
const MainStream = preload("res://ui/networkModule/main_stream.gd") # networkmodule.py:80
const DebugWindow = preload("res://ui/networkModule/debug_window.gd") # networkmodule.py:443
