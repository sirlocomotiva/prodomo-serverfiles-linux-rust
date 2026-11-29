# Port of `client/root/ui.py` class `SlotWindow` (line 2950).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var StartIndex
var eventSelectEmptySlot
var eventSelectItemSlot
var eventUnselectEmptySlot
var eventUnselectItemSlot
var eventUseSlot
var eventOverInItem
var eventOverOutItem
var eventPressedSlotButton
var eventOverInItem2
var eventOverInItem3
var eventOnOverInEmptySlot
var eventOnOverOutEmptySlot
var eventSelectEmptySlotWindow
var eventSelectItemSlotWindow
var eventUnselectItemSlotWindow
var eventOverInItemWindow

# ui.py:2952 SlotWindow.__init__
func _init():
	super()
	self.StartIndex = 0
	self.eventSelectEmptySlot = null
	self.eventSelectItemSlot = null
	self.eventUnselectEmptySlot = null
	self.eventUnselectItemSlot = null
	self.eventUseSlot = null
	self.eventOverInItem = null
	self.eventOverOutItem = null
	self.eventPressedSlotButton = null
	if app.ENABLE_FISH_EVENT:
		self.eventSelectEmptySlotWindow = null
		self.eventSelectItemSlotWindow = null
		self.eventUnselectItemSlotWindow = null
		self.eventOverInItemWindow = null
	self.eventOverInItem2 = null
	self.eventOverInItem3 = null
	self.eventOnOverInEmptySlot = null
	self.eventOnOverOutEmptySlot = null

# ui.py:2976 SlotWindow.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	eventSelectEmptySlot = null
	eventSelectItemSlot = null
	eventUnselectEmptySlot = null
	eventUnselectItemSlot = null
	eventUseSlot = null
	eventOverInItem = null
	eventOverOutItem = null
	eventPressedSlotButton = null
	if app.ENABLE_FISH_EVENT:
		eventSelectEmptySlotWindow = null
		eventSelectItemSlotWindow = null
		eventUnselectItemSlotWindow = null
		eventOverInItemWindow = null
	eventOverInItem2 = null
	eventOverInItem3 = null
	eventOnOverInEmptySlot = null
	eventOnOverOutEmptySlot = null

# ui.py:2997 SlotWindow.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterSlotWindow(self, layer)

# ui.py:3000 SlotWindow.SetSlotStyle
func SetSlotStyle(style):
	wndMgr.SetSlotStyle(self.hWnd, style)

# ui.py:3003 SlotWindow.HasSlot
func HasSlot(slotIndex):
	return wndMgr.HasSlot(self.hWnd, slotIndex)

# ui.py:3006 SlotWindow.SetSlotBaseImage
func SetSlotBaseImage(imageFileName, r, g, b, a):
	wndMgr.SetSlotBaseImage(self.hWnd, imageFileName, r, g, b, a)

# ui.py:3009 SlotWindow.SetCoverButton
func SetCoverButton(slotIndex, upName = "d:/ymir work/ui/public/slot_cover_button_01.sub", overName = "d:/ymir work/ui/public/slot_cover_button_02.sub", downName = "d:/ymir work/ui/public/slot_cover_button_03.sub", disableName = "d:/ymir work/ui/public/slot_cover_button_04.sub", LeftButtonEnable = false, RightButtonEnable = true):
	wndMgr.SetCoverButton(self.hWnd, slotIndex, upName, overName, downName, disableName, LeftButtonEnable, RightButtonEnable)

# ui.py:3019 SlotWindow.EnableCoverButton
func EnableCoverButton(slotIndex):
	wndMgr.EnableCoverButton(self.hWnd, slotIndex)

# ui.py:3022 SlotWindow.DisableCoverButton
func DisableCoverButton(slotIndex):
	wndMgr.DisableCoverButton(self.hWnd, slotIndex)

# ui.py:3026 SlotWindow.DeleteCoverButton (app.ENABLE_FISH_EVENT)
func DeleteCoverButton(slotIndex):
	wndMgr.DeleteCoverButton(self.hWnd, slotIndex)

# ui.py:3029 SlotWindow.SetAlwaysRenderCoverButton
func SetAlwaysRenderCoverButton(slotIndex, bAlwaysRender = true):
	wndMgr.SetAlwaysRenderCoverButton(self.hWnd, slotIndex, bAlwaysRender)

# ui.py:3032 SlotWindow.AppendSlotButton
func AppendSlotButton(upName, overName, downName):
	wndMgr.AppendSlotButton(self.hWnd, upName, overName, downName)

# ui.py:3035 SlotWindow.ShowSlotButton
func ShowSlotButton(slotNumber):
	wndMgr.ShowSlotButton(self.hWnd, slotNumber)

# ui.py:3038 SlotWindow.HideAllSlotButton
func HideAllSlotButton():
	wndMgr.HideAllSlotButton(self.hWnd)

# ui.py:3041 SlotWindow.AppendRequirementSignImage
func AppendRequirementSignImage(filename):
	wndMgr.AppendRequirementSignImage(self.hWnd, filename)

# ui.py:3044 SlotWindow.ShowRequirementSign
func ShowRequirementSign(slotNumber):
	wndMgr.ShowRequirementSign(self.hWnd, slotNumber)

# ui.py:3047 SlotWindow.HideRequirementSign
func HideRequirementSign(slotNumber):
	wndMgr.HideRequirementSign(self.hWnd, slotNumber)

# ui.py:3050 SlotWindow.ActivateEffectClickSlot
func ActivateEffectClickSlot(_slotNumber):
	# Defect (latent): `wndMgr.ActivateEffectClickSlot` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.ActivateEffectClickSlot undefined in Reference client")

# ui.py:3053 SlotWindow.DeactivateEffectClickSlot
func DeactivateEffectClickSlot(_slotNumber):
	# Defect (latent): `wndMgr.DeactivateEffectClickSlot` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.DeactivateEffectClickSlot undefined in Reference client")

# ui.py:3057 SlotWindow.ActivateSlot (app.ENABLE_SASH_SYSTEM)
func ActivateSlot(slotNumber, r = 1.0, g = 1.0, b = 1.0, a = 1.0):
	wndMgr.ActivateEffect(self.hWnd, slotNumber, r, g, b, a)

# ui.py:3060 SlotWindow.DeactivateSlot (app.ENABLE_SASH_SYSTEM)
func DeactivateSlot(slotNumber):
	wndMgr.DeactivateEffect(self.hWnd, slotNumber)

# ui.py:3070 SlotWindow.SetSlotDiffuseColor (app.BL_ENABLE_PICKUP_ITEM_EFFECT)
func SetSlotDiffuseColor(slotindex, colortype):
	wndMgr.SetSlotDiffuseColor(self.hWnd, slotindex, colortype)

# ui.py:3073 SlotWindow.SetSlotFlashEffect (app.BL_ENABLE_PICKUP_ITEM_EFFECT)
func SetSlotFlashEffect(slotindex, active):
	wndMgr.SetSlotFlashEffect(self.hWnd, slotindex, active)

# ui.py:3076 SlotWindow.ActivateSlotOld
func ActivateSlotOld(slotNumber):
	wndMgr.ActivateSlot(self.hWnd, slotNumber)

# ui.py:3079 SlotWindow.DeactivateSlotOld
func DeactivateSlotOld(slotNumber):
	wndMgr.DeactivateSlot(self.hWnd, slotNumber)

# ui.py:3082 SlotWindow.ShowSlotBaseImage
func ShowSlotBaseImage(slotNumber):
	wndMgr.ShowSlotBaseImage(self.hWnd, slotNumber)

# ui.py:3085 SlotWindow.HideSlotBaseImage
func HideSlotBaseImage(slotNumber):
	wndMgr.HideSlotBaseImage(self.hWnd, slotNumber)

# ui.py:3088 SlotWindow.SAFE_SetButtonEvent
func SAFE_SetButtonEvent(button, state, event):
	if (UiUtil.eq("LEFT", button)):
		if (UiUtil.eq("EMPTY", state)):
			self.eventSelectEmptySlot = event
		elif (UiUtil.eq("EXIST", state)):
			self.eventSelectItemSlot = event
		elif (UiUtil.eq("ALWAYS", state)):
			self.eventSelectEmptySlot = event
			self.eventSelectItemSlot = event
	elif (UiUtil.eq("RIGHT", button)):
		if (UiUtil.eq("EMPTY", state)):
			self.eventUnselectEmptySlot = event
		elif (UiUtil.eq("EXIST", state)):
			self.eventUnselectItemSlot = event
		elif (UiUtil.eq("ALWAYS", state)):
			self.eventUnselectEmptySlot = event
			self.eventUnselectItemSlot = event

# ui.py:3107 SlotWindow.SetSelectEmptySlotEvent (app.ENABLE_FISH_EVENT)
func SetSelectEmptySlotEvent(empty, window = null):
	self.eventSelectEmptySlot = empty
	self.eventSelectEmptySlotWindow = window

# ui.py:3111 SlotWindow.SetSelectItemSlotEvent (app.ENABLE_FISH_EVENT)
func SetSelectItemSlotEvent(item, window = null):
	self.eventSelectItemSlot = item
	self.eventSelectItemSlotWindow = window

# ui.py:3121 SlotWindow.SetUnselectEmptySlotEvent
func SetUnselectEmptySlotEvent(empty):
	self.eventUnselectEmptySlot = empty

# ui.py:3125 SlotWindow.SetUnselectItemSlotEvent (app.ENABLE_FISH_EVENT)
func SetUnselectItemSlotEvent(item, window = null):
	self.eventUnselectItemSlot = item
	self.eventUnselectItemSlotWindow = window

# ui.py:3132 SlotWindow.SetUseSlotEvent
func SetUseSlotEvent(use):
	self.eventUseSlot = use

# ui.py:3136 SlotWindow.SetOverInItemEvent (app.ENABLE_FISH_EVENT)
func SetOverInItemEvent(event, window = null):
	self.eventOverInItem = event
	self.eventOverInItemWindow = window

# ui.py:3143 SlotWindow.SetOverOutItemEvent
func SetOverOutItemEvent(event):
	self.eventOverOutItem = event

# ui.py:3146 SlotWindow.SetPressedSlotButtonEvent
func SetPressedSlotButtonEvent(event):
	self.eventPressedSlotButton = event

# ui.py:3149 SlotWindow.GetSlotCount
func GetSlotCount():
	return wndMgr.GetSlotCount(self.hWnd)

# ui.py:3152 SlotWindow.SetUseMode
func SetUseMode(flag):
	# True??? ItemToItem ? ???? ????
	wndMgr.SetUseMode(self.hWnd, flag)

# ui.py:3156 SlotWindow.SetUsableItem
func SetUsableItem(flag):
	# True? ?? ??? ???? ItemToItem ?? ????
	wndMgr.SetUsableItem(self.hWnd, flag)

# ui.py:3161 SlotWindow.SetCanMouseEventSlot (app.WJ_ENABLE_TRADABLE_ICON)
func SetCanMouseEventSlot(slotIndex):
	wndMgr.SetCanMouseEventSlot(self.hWnd, slotIndex)

# ui.py:3164 SlotWindow.SetCantMouseEventSlot (app.WJ_ENABLE_TRADABLE_ICON)
func SetCantMouseEventSlot(slotIndex):
	wndMgr.SetCantMouseEventSlot(self.hWnd, slotIndex)

# ui.py:3167 SlotWindow.SetUsableSlotOnTopWnd (app.WJ_ENABLE_TRADABLE_ICON)
func SetUsableSlotOnTopWnd(slotIndex):
	wndMgr.SetUsableSlotOnTopWnd(self.hWnd, slotIndex)

# ui.py:3170 SlotWindow.SetUnusableSlotOnTopWnd (app.WJ_ENABLE_TRADABLE_ICON)
func SetUnusableSlotOnTopWnd(slotIndex):
	wndMgr.SetUnusableSlotOnTopWnd(self.hWnd, slotIndex)

# ui.py:3174 SlotWindow.SetSlotCoolTime
func SetSlotCoolTime(slotIndex, coolTime, elapsedTime = 0.0):
	wndMgr.SetSlotCoolTime(self.hWnd, slotIndex, coolTime, elapsedTime)

# ui.py:3177 SlotWindow.DisableSlot
func DisableSlot(slotIndex):
	wndMgr.DisableSlot(self.hWnd, slotIndex)

# ui.py:3180 SlotWindow.EnableSlot
func EnableSlot(slotIndex):
	wndMgr.EnableSlot(self.hWnd, slotIndex)

# ui.py:3183 SlotWindow.LockSlot
func LockSlot(slotIndex):
	wndMgr.LockSlot(self.hWnd, slotIndex)

# ui.py:3186 SlotWindow.UnlockSlot
func UnlockSlot(slotIndex):
	wndMgr.UnlockSlot(self.hWnd, slotIndex)

# ui.py:3189 SlotWindow.RefreshSlot
func RefreshSlot():
	wndMgr.RefreshSlot(self.hWnd)

# ui.py:3192 SlotWindow.ClearSlot
func ClearSlot(slotNumber):
	wndMgr.ClearSlot(self.hWnd, slotNumber)

# ui.py:3195 SlotWindow.ClearAllSlot
func ClearAllSlot():
	wndMgr.ClearAllSlot(self.hWnd)

# ui.py:3198 SlotWindow.AppendSlot
func AppendSlot(index, x, y, width, height):
	wndMgr.AppendSlot(self.hWnd, index, x, y, width, height)

# ui.py:3201 SlotWindow.SetSlot
func SetSlot(slotIndex, itemIndex, width, height, icon, diffuseColor = [1.0, 1.0, 1.0, 1.0]):
	wndMgr.SetSlot(self.hWnd, slotIndex, itemIndex, width, height, icon, diffuseColor)

# ui.py:3204 SlotWindow.GetItemIndex
func GetItemIndex(slotNumber):
	return wndMgr.GetItemIndex(self.hWnd, slotNumber)

# ui.py:3208 SlotWindow.SetGridSpecial
func SetGridSpecial(_w, _h):
	# Defect (latent): `wndMgr.SetGridSpecial` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.SetGridSpecial undefined in Reference client")

# ui.py:3211 SlotWindow.GetEmptyGrid
func GetEmptyGrid(_item_size):
	# Defect (latent): `wndMgr.GetEmptyGrid` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.GetEmptyGrid undefined in Reference client")
	return -1

# ui.py:3214 SlotWindow.ClearGrid
func ClearGrid():
	# Defect (latent): `wndMgr.ClearGrid` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.ClearGrid undefined in Reference client")

# ui.py:3217 SlotWindow.PutItemGrid
func PutItemGrid(_pos, _size):
	# Defect (latent): `wndMgr.PutItemGrid` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.PutItemGrid undefined in Reference client")

# ui.py:3220 SlotWindow.ClearItemGrid
func ClearItemGrid(_pos, _size):
	# Defect (latent): `wndMgr.ClearItemGrid` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.ClearItemGrid undefined in Reference client")

# ui.py:3223 SlotWindow.SetSlotCount
func SetSlotCount(slotNumber, count):
	wndMgr.SetSlotCount(self.hWnd, slotNumber, count)

# ui.py:3226 SlotWindow.SetSlotCountNew
func SetSlotCountNew(slotNumber, grade, count):
	wndMgr.SetSlotCountNew(self.hWnd, slotNumber, grade, count)

# ui.py:3229 SlotWindow.SetCardSlot
func SetCardSlot(renderingSlotNumber, CardIndex, cardIcon, diffuseColor = [1.0, 1.0, 1.0, 1.0]):
	var width
	var height
	if (UiUtil.eq(0, CardIndex)) or (null == CardIndex):
		wndMgr.ClearSlot(self.hWnd, renderingSlotNumber)
		return null
	item.SelectItem(CardIndex)
	var _t1 = item.GetItemSize()
	width = _t1[0]
	height = _t1[1]
	wndMgr.SetCardSlot(self.hWnd, renderingSlotNumber, CardIndex, width, height, cardIcon, diffuseColor)

# ui.py:3239 SlotWindow.SetOverInItemEvent2
func SetOverInItemEvent2(event):
	self.eventOverInItem2 = event

# ui.py:3242 SlotWindow.SetOverInItemEvent3
func SetOverInItemEvent3(event):
	self.eventOverInItem3 = event

# ui.py:3245 SlotWindow.SetItemSlot
func SetItemSlot(renderingSlotNumber, ItemIndex, ItemCount = 0, diffuseColor = [1.0, 1.0, 1.0, 1.0], id = 0):
	var itemIcon
	var width
	var height
	if (UiUtil.eq(0, ItemIndex)) or (null == ItemIndex):
		wndMgr.ClearSlot(self.hWnd, renderingSlotNumber)
		return null
	item.SelectItem(ItemIndex)
	itemIcon = item.GetIconImage()
	item.SelectItem(ItemIndex)
	var _t1 = item.GetItemSize()
	width = _t1[0]
	height = _t1[1]
	wndMgr.SetSlot(self.hWnd, renderingSlotNumber, ItemIndex, width, height, itemIcon, diffuseColor)
	wndMgr.SetSlotCount(self.hWnd, renderingSlotNumber, ItemCount)
	wndMgr.SetSlotID(self.hWnd, renderingSlotNumber, id)
	if app.ENABLE_CHANGELOOK_SYSTEM:
		wndMgr.SetCoverButton(self.hWnd, renderingSlotNumber, "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/game/quest/slot_button_00.sub", "icon/item/ingame_convert_mark.tga", false, false)

# ui.py:3264 SlotWindow.SetSkillSlot
func SetSkillSlot(renderingSlotNumber, skillIndex, skillLevel):
	var skillIcon
	skillIcon = skill.GetIconImage(skillIndex)
	if (UiUtil.eq(0, skillIcon)):
		wndMgr.ClearSlot(self.hWnd, renderingSlotNumber)
		return null
	wndMgr.SetSlot(self.hWnd, renderingSlotNumber, skillIndex, 1, 1, skillIcon)
	wndMgr.SetSlotCount(self.hWnd, renderingSlotNumber, skillLevel)

# ui.py:3275 SlotWindow.SetSkillSlotNew
func SetSkillSlotNew(renderingSlotNumber, skillIndex, skillGrade, skillLevel):
	var skillIcon
	skillIcon = skill.GetIconImageNew(skillIndex, skillGrade)
	if (UiUtil.eq(0, skillIcon)):
		wndMgr.ClearSlot(self.hWnd, renderingSlotNumber)
		return null
	wndMgr.SetSlot(self.hWnd, renderingSlotNumber, skillIndex, 1, 1, skillIcon)

# ui.py:3285 SlotWindow.SetEmotionSlot
func SetEmotionSlot(renderingSlotNumber, emotionIndex):
	var icon
	# import player
	icon = player.GetEmotionIconImage(emotionIndex)
	if (UiUtil.eq(0, icon)):
		wndMgr.ClearSlot(self.hWnd, renderingSlotNumber)
		return null
	wndMgr.SetSlot(self.hWnd, renderingSlotNumber, emotionIndex, 1, 1, icon)

# ui.py:3297 SlotWindow.OnSelectEmptySlot (app.ENABLE_FISH_EVENT)
func OnSelectEmptySlot(slotNumber):
	if self.eventSelectEmptySlot:
		if self.eventSelectEmptySlotWindow:
			self.eventSelectEmptySlot.call(slotNumber, self.eventSelectEmptySlotWindow)
		else:
			self.eventSelectEmptySlot.call(slotNumber)

# ui.py:3304 SlotWindow.OnSelectItemSlot (app.ENABLE_FISH_EVENT)
func OnSelectItemSlot(slotNumber):
	if self.eventSelectItemSlot:
		if self.eventSelectItemSlotWindow:
			self.eventSelectItemSlot.call(slotNumber, self.eventSelectItemSlotWindow)
		else:
			self.eventSelectItemSlot.call(slotNumber)

# ui.py:3319 SlotWindow.OnUnselectEmptySlot
func OnUnselectEmptySlot(slotNumber):
	if self.eventUnselectEmptySlot:
		self.eventUnselectEmptySlot.call(slotNumber)

# ui.py:3324 SlotWindow.OnUnselectItemSlot (app.ENABLE_FISH_EVENT)
func OnUnselectItemSlot(slotNumber):
	if self.eventUnselectItemSlot:
		if self.eventUnselectItemSlotWindow:
			self.eventUnselectItemSlot.call(slotNumber, self.eventUnselectItemSlotWindow)
		else:
			self.eventUnselectItemSlot.call(slotNumber)

# ui.py:3335 SlotWindow.OnUseSlot
func OnUseSlot(slotNumber):
	if self.eventUseSlot:
		self.eventUseSlot.call(slotNumber)

# ui.py:3340 SlotWindow.OnOverInItem (app.ENABLE_FISH_EVENT)
func OnOverInItem(slotNumber, vnum = 0, itemID = 0):
	if self.eventOverInItem:
		if self.eventOverInItemWindow:
			self.eventOverInItem.call(slotNumber, self.eventOverInItemWindow)
		else:
			self.eventOverInItem.call(slotNumber)
	if self.eventOverInItem2 and (vnum > 0):
		self.eventOverInItem2.call(vnum)
	if self.eventOverInItem3 and (itemID > 0):
		self.eventOverInItem3.call(itemID)

# ui.py:3359 SlotWindow.OnOverOutItem
func OnOverOutItem():
	if self.eventOverOutItem:
		self.eventOverOutItem.call()

# ui.py:3363 SlotWindow.OnPressedSlotButton
func OnPressedSlotButton(slotNumber):
	if self.eventPressedSlotButton:
		self.eventPressedSlotButton.call(slotNumber)

# ui.py:3367 SlotWindow.GetStartIndex
func GetStartIndex():
	return 0

# ui.py:3370 SlotWindow.SetOverInEmptySlotEvent
func SetOverInEmptySlotEvent(event):
	self.eventOnOverInEmptySlot = event

# ui.py:3373 SlotWindow.OnOverInEmptySlot
func OnOverInEmptySlot(slotNumber):
	if self.eventOnOverInEmptySlot:
		self.eventOnOverInEmptySlot.call(slotNumber)
	elif self.eventOverOutItem:
		self.eventOverOutItem.call(slotNumber)

# ui.py:3379 SlotWindow.SetOverOutEmptySlotEvent
func SetOverOutEmptySlotEvent(event):
	self.eventOnOverOutEmptySlot = event

# ui.py:3382 SlotWindow.OnOverOutEmptySlot
func OnOverOutEmptySlot(slotNumber):
	if self.eventOnOverOutEmptySlot:
		self.eventOnOverOutEmptySlot.call(slotNumber)
	elif self.eventOverOutItem:
		self.eventOverOutItem.call(slotNumber)

# ui.py:3389 SlotWindow.SetPickedAreaRender (app.ENABLE_FISH_EVENT)
func SetPickedAreaRender(flag):
	wndMgr.SetPickedAreaRender(self.hWnd, flag)

# ui.py:3393 SlotWindow.AppendHighLightImage (app.ENABLE_HIGH_LIGHT_IMAGE or app.ENABLE_DAILY_GIFT_SYSTEM)
func AppendHighLightImage(index, fileName, alphaSpeed = 0.0, rotationSpeed = 0.0, curAlpha = 1.0, diffuse = 4294967295):
	wndMgr.AppendHighLightImage(self.hWnd, index, fileName, alphaSpeed, rotationSpeed, curAlpha, diffuse)

# ui.py:3396 SlotWindow.EnableHighLightImage (app.ENABLE_HIGH_LIGHT_IMAGE or app.ENABLE_DAILY_GIFT_SYSTEM)
func EnableHighLightImage(slotIndex):
	wndMgr.EnableHighLightImage(self.hWnd, slotIndex)

# ui.py:3399 SlotWindow.DisableHighLightImage (app.ENABLE_HIGH_LIGHT_IMAGE or app.ENABLE_DAILY_GIFT_SYSTEM)
func DisableHighLightImage(slotIndex):
	wndMgr.DisableHighLightImage(self.hWnd, slotIndex)
