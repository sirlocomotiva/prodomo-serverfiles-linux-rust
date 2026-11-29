# Port of `client/root/ui.py` class `MarkBox` (line 1679).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"


# ui.py:1680 MarkBox.__init__
func _init(layer = "UI"):
	super(layer)

# ui.py:1683 MarkBox.__del__: Window's _notification already runs for every subclass.

# ui.py:1686 MarkBox.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterMarkBox(self, layer)

# ui.py:1689 MarkBox.Load
func Load():
	wndMgr.MarkBox_Load(self.hWnd)

# ui.py:1692 MarkBox.SetScale
func SetScale(scale):
	wndMgr.MarkBox_SetScale(self.hWnd, scale)

# ui.py:1695 MarkBox.SetIndex
func SetIndex(guildID):
	var MarkID
	MarkID = guild.GuildIDToMarkID(guildID)
	wndMgr.MarkBox_SetImageFilename(self.hWnd, guild.GetMarkImageFilenameByMarkID(MarkID))
	wndMgr.MarkBox_SetIndex(self.hWnd, guild.GetMarkIndexByMarkID(MarkID))

# ui.py:1700 MarkBox.SetAlpha
func SetAlpha(alpha):
	wndMgr.MarkBox_SetDiffuseColor(self.hWnd, 1.0, 1.0, 1.0, alpha)
