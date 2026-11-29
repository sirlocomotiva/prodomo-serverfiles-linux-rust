# Port of `client/root/introempire.py` class `ReselectEmpireWindow` (line 87).
extends "res://ui/introEmpire/select_empire_window.gd"


# introempire.py:88 ReselectEmpireWindow.ClickSelectButton
func ClickSelectButton():
	net.SendSelectEmpirePacket(self.ActualEmpire)
	self.stream.SetCreateCharacterPhase()


# introempire.py:92 ReselectEmpireWindow.ClickExitButton
func ClickExitButton():
	self.stream.SetSelectCharacterPhase()
