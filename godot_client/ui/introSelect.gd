class_name introSelect
## Port of `client/root/introselect.py`: the character select window.

const SelectCharacterWindow = preload("res://ui/introSelect/select_character_window.gd") # introselect.py:26

## introselect.py:21 `index = 0`: a module global Refresh reads (see SelectCharacterWindow.Refresh).
static var index = 0
const LEAVE_BUTTON_FOR_POTAL = false # introselect.py:22

const GRAPHIC_PATH = "d:/ymir work/ui/character_select/" # introselect.py:24
