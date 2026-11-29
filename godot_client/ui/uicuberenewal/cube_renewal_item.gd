# Port of `client/root/uicuberenewal.py` class `CubeRenewalItem` (line 35).
extends "res://ui/ui/window.gd"


var index: int = -1
var type: int = -1
var count_all: int = -1
var date_cube = null
var name: String = ""
var button = null
var image = null
var text = null
var count_total = null
var getParentEvent: Callable


# uicuberenewal.py:37 CubeRenewalItem.__init__
func _init(p_getParentEvent: Callable) -> void:
	super()
	self.SetParent(p_getParentEvent.call().GetBoard())

	self.index = -1
	self.type = -1
	self.count_all = -1
	self.date_cube = null

	self.button = ui.Button_.new()
	self.button.SetParent(self)
	self.button.SetEvent(self.Select)
	self.button.Show()

	self.image = ui.ImageBox.new()
	self.image.SetParent(self)
	self.image.SetPosition(7, 3)
	self.image.Show()

	self.text = ui.TextLine_.new()
	self.text.SetParent(self)
	self.text.SetPosition(40, 2)
	self.text.Show()

	self.count_total = ui.TextLine_.new()
	self.count_total.SetParent(self)
	self.count_total.SetPosition(16, 2)
	self.count_total.Hide()

	self.getParentEvent = p_getParentEvent
	self.SetSize(280, 17)


# uicuberenewal.py:74 CubeRenewalItem.SetName
func SetName(p_name: String) -> void:
	self.name = p_name
	self.text.SetText(p_name)


# uicuberenewal.py:78 CubeRenewalItem.SetCountTotal
func SetCountTotal(count: int) -> void:
	self.count_all = count
	if count <= 0:
		self.count_total.Hide()
		self.text.SetPosition(17, 2)
		return

	self.count_total.SetText("[%d]" % (count * int(self.GetCountReward())))
	self.count_total.SetPackedFontColor(grp.GenerateColor(0.5411, 0.7254, 0.5568, 1.0))
	self.count_total.Show()

	var ts = self.count_total.GetTextSize()
	self.text.SetPosition(int(ts[0]) + 20, 2)


# uicuberenewal.py:94 CubeRenewalItem.GetCount
func GetCount() -> int:
	return self.count_all


# uicuberenewal.py:97 CubeRenewalItem.SetType
func SetType(p_type: int) -> void:
	self.type = p_type


# uicuberenewal.py:100 CubeRenewalItem.AppendIndex
func AppendIndex(p_index: int) -> void:
	self.index = p_index


# uicuberenewal.py:103 CubeRenewalItem.GetIndex
func GetIndex() -> int:
	return self.index


# uicuberenewal.py:106 CubeRenewalItem.GetDates
func GetDates(key: String):
	return uicuberenewal.FReturnInfo(key, self.GetIndex())


# uicuberenewal.py:109 CubeRenewalItem.GetVnumReward
func GetVnumReward():
	return self.GetDates("vnum_reward")


# uicuberenewal.py:112 CubeRenewalItem.GetCountReward
func GetCountReward():
	return self.GetDates("count_reward")


# uicuberenewal.py:115 CubeRenewalItem.GetItemStackable
func GetItemStackable():
	return self.GetDates("item_reward_stackable")


# uicuberenewal.py:118 CubeRenewalItem.GetVnumMaterial
func GetVnumMaterial(idx: int):
	return self.GetDates("vnum_material_%d" % idx)


# uicuberenewal.py:121 CubeRenewalItem.GetCountMaterial
func GetCountMaterial(idx: int):
	return self.GetDates("count_material_%d" % idx)


# uicuberenewal.py:124 CubeRenewalItem.GetGold
func GetGold():
	return self.GetDates("gold")


# uicuberenewal.py:127 CubeRenewalItem.GetPorcentaje
func GetPorcentaje():
	return self.GetDates("percent")


# uicuberenewal.py:130 CubeRenewalItem.GetName
func GetName() -> String:
	return self.name


# uicuberenewal.py:133 CubeRenewalItem.GetType
func GetType() -> int:
	return self.type


# uicuberenewal.py:136 CubeRenewalItem.GetStepWidth
func GetStepWidth() -> int:
	return 0


# uicuberenewal.py:139 CubeRenewalItem.Select
func Select() -> void:
	self.getParentEvent.call().OnSelectItem(self)
