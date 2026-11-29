extends "res://ui/ui/button.gd"
## Port of `WhisperButton` from `client/root/uiwhisper.py:14`.


# uiwhisper.py:15 __init__
func _init() -> void:
	super._init("TOP_MOST")


# uiwhisper.py:21 SetToolTipText
func SetToolTipText(text, x = 0, y = 32):
	super.SetToolTipText(text, x, y)
	ToolTipText.Show()


# uiwhisper.py:25 SetToolTipTextWithColor
func SetToolTipTextWithColor(text, color, x = 0, y = 32):
	super.SetToolTipText(text, x, y)
	ToolTipText.SetPackedFontColor(color)
	ToolTipText.Show()


# uiwhisper.py:30 ShowToolTip
func ShowToolTip():
	if not UiUtil.eq(0, ToolTipText) and ToolTipText != null:
		ToolTipText.Show()


# uiwhisper.py:34 HideToolTip
func HideToolTip():
	if not UiUtil.eq(0, ToolTipText) and ToolTipText != null:
		ToolTipText.Show()
