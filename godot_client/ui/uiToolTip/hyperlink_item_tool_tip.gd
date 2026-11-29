# Port of `client/root/uitooltip.py` class `HyperlinkItemToolTip` (line 4305).
extends "res://ui/uiToolTip/item_tool_tip.gd"

# uitooltip.py:4306 HyperlinkItemToolTip.__init__
func _init():
	super._init(TOOL_TIP_WIDTH, true)

# uitooltip.py:4309 HyperlinkItemToolTip.SetHyperlinkItem
func SetHyperlinkItem(tokens: Array):
	var minTokenCount: int = 3 + int(player.METIN_SOCKET_MAX_NUM)
	var maxTokenCount: int = minTokenCount + 2 * int(player.ATTRIBUTE_SLOT_MAX_NUM)
	if tokens.size() < minTokenCount or tokens.size() > maxTokenCount:
		return

	var head = tokens[0]
	var rest: Array = tokens.slice(1)
	if rest.is_empty():
		return

	var itemVnum: int = int(str(rest[0]).hex_to_int())
	var flag: int = int(str(rest[1]).hex_to_int()) if rest.size() > 1 else 0
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		var idx: int = 2 + i
		if idx < rest.size():
			metinSlot.append(int(str(rest[idx]).hex_to_int()))
		else:
			metinSlot.append(0)

	var attrSlot: Array = []
	var attrStart: int = 2 + int(player.METIN_SOCKET_MAX_NUM)
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		var idx: int = attrStart + i * 2
		if idx + 1 < rest.size():
			attrSlot.append([int(str(rest[idx]).hex_to_int()), int(str(rest[idx + 1]).hex_to_int())])
		else:
			attrSlot.append([0, 0])

	self.ClearToolTip()
	self.AddItemData(itemVnum, metinSlot, attrSlot, flag)
	self.ShowToolTip()

# uitooltip.py:4352 HyperlinkItemToolTip.OnUpdate
func OnUpdate():
	pass

# uitooltip.py:4355 HyperlinkItemToolTip.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	self.Hide()
