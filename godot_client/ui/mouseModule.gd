class_name mouseModule
## Port of `client/root/mousemodule.py` (godot_client/PORTING.md).


# mousemodule.py:20 CursorImage
class CursorImage extends RefCounted:
	var handle = 0

	# mousemodule.py:24 CursorImage.__init__
	func _init(imageName: String = "") -> void:
		self.handle = 0
		if not imageName.is_empty():
			self.LoadImage(imageName)

	# mousemodule.py:28 CursorImage.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			if self.handle:
				grpImage.Delete(self.handle)

	# mousemodule.py:31 CursorImage.LoadImage
	func LoadImage(imageName: String) -> void:
		self.handle = grpImage.Generate(imageName)
		if self.handle == null:
			self.handle = 0

	# mousemodule.py:40 CursorImage.DeleteImage
	func DeleteImage() -> void:
		if self.handle:
			grpImage.Delete(self.handle)

	# mousemodule.py:44 CursorImage.IsImage
	func IsImage() -> bool:
		return self.handle != null and (not (self.handle is int) or self.handle != 0)

	# mousemodule.py:50 CursorImage.SetPosition
	func SetPosition(x, y) -> void:
		if self.handle:
			grpImage.SetPosition(self.handle, x, y)

	# mousemodule.py:54 CursorImage.Render
	func Render() -> void:
		if self.handle:
			grpImage.Render(self.handle)


# mousemodule.py:58 CMouseController
class CMouseController extends RefCounted:
	var x = 0
	var y = 0

	var IsSoftwareCursor: bool = false
	var curCursorName = ""
	var curCursorNum = 0
	var curCursorImage = 0
	var cursorPosX = 0
	var cursorPosY = 0
	var cursorDict: Dictionary = {}
	var cursorPosDict: Dictionary = {}

	var AttachedIconHandle = 0
	var AttachedOwner = 0
	var AttachedFlag: bool = false
	var AttachedType: int = 0
	var AttachedSlotNumber: int = 0
	var RealAttachedSlotNumber: int = -1
	var AttachedItemIndex: int = -1
	var AttachedCount: int = 1
	var AttachedIconHalfWidth: int = 0
	var AttachedIconHalfHeight: int = 0
	var LastAttachedSlotNumber: int = 0

	var countNumberLine = null
	var callbackDict: Dictionary = {}
	var IsAttachedIconRender: bool = true

	# mousemodule.py:60 CMouseController.__init__
	func _init() -> void:
		self.DeattachObject()
		self.callbackDict = {}
		if app.ENABLE_FISH_EVENT:
			self.IsAttachedIconRender = true

	# mousemodule.py:90 CMouseController.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			if callbackDict is Dictionary:
				callbackDict.clear()

	# mousemodule.py:93 CMouseController.Create
	func Create() -> bool:
		self.IsSoftwareCursor = bool(systemSetting.IsSoftwareCursor())
		var a = app
		self.cursorDict = {
			a.NORMAL: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor.sub"),
			a.ATTACK: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_attack.sub"),
			a.TARGET: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_attack.sub"),
			a.TALK: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_talk.sub"),
			a.CANT_GO: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_no.sub"),
			a.PICK: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_pick.sub"),
			a.DOOR: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_door.sub"),
			a.CHAIR: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_chair.sub"),
			a.MAGIC: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_chair.sub"),
			a.BUY: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_buy.sub"),
			a.SELL: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_sell.sub"),
			a.CAMERA_ROTATE: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_camera_rotate.sub"),
			a.HSIZE: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_hsize.sub"),
			a.VSIZE: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_vsize.sub"),
			a.HVSIZE: CursorImage.new("D:/Ymir Work/UI/Cursor/cursor_hvsize.sub"),
		}
		self.cursorPosDict = {
			a.NORMAL: [0, 0],
			a.TARGET: [0, 0],
			a.ATTACK: [0, 0],
			a.TALK: [0, 0],
			a.CANT_GO: [0, 0],
			a.PICK: [0, 0],
			a.DOOR: [0, 0],
			a.CHAIR: [0, 0],
			a.MAGIC: [0, 0],
			a.BUY: [0, 0],
			a.SELL: [0, 0],
			a.CAMERA_ROTATE: [0, 0],
			a.HSIZE: [-16, -16],
			a.VSIZE: [-16, -16],
			a.HVSIZE: [-16, -16],
		}
		a.SetCursor(a.NORMAL)

		self.countNumberLine = ui.NumberLine.new("CURTAIN")
		self.countNumberLine.SetHorizontalAlignCenter()
		self.countNumberLine.Hide()
		return true

	# mousemodule.py:151 CMouseController.ChangeCursor
	func ChangeCursor(cursorNum) -> void:
		if self.cursorDict.has(cursorNum):
			self.curCursorNum = cursorNum
			self.curCursorImage = self.cursorDict[cursorNum]
			var pos: Array = self.cursorPosDict[cursorNum]
			self.cursorPosX = pos[0]
			self.cursorPosY = pos[1]
			if not self.curCursorImage.IsImage():
				self.curCursorNum = app.NORMAL
				self.curCursorImage = self.cursorDict[app.NORMAL]
		else:
			push_error("mouseModule.MouseController.SetCursor - invalid cursor [%s]" % str(cursorNum))
			self.curCursorName = app.NORMAL
			if self.cursorDict.has(app.NORMAL):
				self.curCursorImage = self.cursorDict[app.NORMAL]

	# mousemodule.py:167 CMouseController.AttachObject
	func AttachObject(Owner, Type, SlotNumber, ItemIndex, count = 0) -> void:
		self.LastAttachedSlotNumber = self.AttachedSlotNumber

		self.AttachedFlag = true
		self.AttachedOwner = Owner
		self.AttachedType = Type
		self.AttachedSlotNumber = SlotNumber
		self.AttachedItemIndex = ItemIndex
		self.AttachedCount = count
		if self.countNumberLine:
			self.countNumberLine.SetNumber("")
			self.countNumberLine.Hide()
			if count > 1:
				self.countNumberLine.SetNumber(str(count))
				self.countNumberLine.Show()

		var width = 1
		var height = 1
		var p = player
		# Defect (ADR-0008): SLOT_TYPE_SKILL_BOOK_INVENTORY / UPGRADE_ITEMS / STONE / GIFT_BOX
		# are never exported by PythonPlayerModule.cpp (ENABLE_SPECIAL_STORAGE disabled); custom
		# inventory uses SLOT_TYPE_INVENTORY (custom_inventory_window.gd:374).
		if Type == p.SLOT_TYPE_INVENTORY or \
			Type == p.SLOT_TYPE_PRIVATE_SHOP or \
			Type == p.SLOT_TYPE_SHOP or \
			Type == p.SLOT_TYPE_SAFEBOX or \
			Type == p.SLOT_TYPE_MALL or \
			Type == p.SLOT_TYPE_DRAGON_SOUL_INVENTORY or \
			Type == p.SLOT_TYPE_SWITCHBOT:
			item.SelectItem(self.AttachedItemIndex)
			self.AttachedIconHandle = item.GetIconInstance()
			if not self.AttachedIconHandle:
				self.AttachedIconHandle = 0
				self.DeattachObject()
				return
			var sz = item.GetItemSize()
			width = sz[0]
			height = sz[1]
		elif Type == p.SLOT_TYPE_SKILL:
			var skillGrade = p.GetSkillGrade(SlotNumber)
			self.AttachedIconHandle = skill.GetIconInstanceNew(self.AttachedItemIndex, skillGrade)
		elif Type == p.SLOT_TYPE_EMOTION:
			var image = p.GetEmotionIconImage(ItemIndex)
			self.AttachedIconHandle = grpImage.GenerateFromHandle(image)
		elif Type == p.SLOT_TYPE_QUICK_SLOT:
			var qs = p.GetGlobalQuickSlot(SlotNumber)
			var quickSlotType = qs[0]
			var position = qs[1]
			if quickSlotType == p.SLOT_TYPE_INVENTORY:
				var itemIndex = p.GetItemIndex(position)
				item.SelectItem(itemIndex)
				self.AttachedIconHandle = item.GetIconInstance()
				var sz = item.GetItemSize()
				width = sz[0]
				height = sz[1]
			elif quickSlotType == p.SLOT_TYPE_SKILL:
				var skillIndex = p.GetSkillIndex(position)
				var skillGrade = p.GetSkillGrade(position)
				self.AttachedIconHandle = skill.GetIconInstanceNew(skillIndex, skillGrade)
			elif quickSlotType == p.SLOT_TYPE_EMOTION:
				var image = p.GetEmotionIconImage(position)
				self.AttachedIconHandle = grpImage.GenerateFromHandle(image)

		if not self.AttachedIconHandle:
			self.DeattachObject()
			return

		self.AttachedIconHalfWidth = UiUtil.div(int(grpImage.GetWidth(self.AttachedIconHandle)), 2)
		self.AttachedIconHalfHeight = UiUtil.div(int(grpImage.GetHeight(self.AttachedIconHandle)), 2)
		wndMgr.AttachIcon(self.AttachedType, self.AttachedItemIndex, self.AttachedSlotNumber, width, height)

	# mousemodule.py:252 CMouseController.IsAttachedMoney
	func IsAttachedMoney() -> bool:
		if self.isAttached():
			if player.ITEM_MONEY == self.GetAttachedItemIndex():
				return true
		return false

	# mousemodule.py:259 CMouseController.GetAttachedMoneyAmount
	func GetAttachedMoneyAmount() -> int:
		if self.isAttached():
			if player.ITEM_MONEY == self.GetAttachedItemIndex():
				return self.GetAttachedItemCount()
		return 0

	# mousemodule.py:265 CMouseController.AttachMoney
	func AttachMoney(owner, attach_type, count) -> void:
		self.LastAttachedSlotNumber = self.AttachedSlotNumber
		self.AttachedFlag = true
		self.AttachedOwner = owner
		self.AttachedType = attach_type
		self.AttachedSlotNumber = -1
		self.AttachedItemIndex = player.ITEM_MONEY
		self.AttachedCount = count
		self.AttachedIconHandle = grpImage.Generate("icon/item/money.tga")
		self.AttachedIconHalfWidth = UiUtil.div(int(grpImage.GetWidth(self.AttachedIconHandle)), 2)
		self.AttachedIconHalfHeight = UiUtil.div(int(grpImage.GetHeight(self.AttachedIconHandle)), 2)
		wndMgr.AttachIcon(self.AttachedType, self.AttachedItemIndex, self.AttachedSlotNumber, 1, 1)
		if count > 1 and self.countNumberLine:
			self.countNumberLine.SetNumber(str(count))
			self.countNumberLine.Show()

	# mousemodule.py:285 CMouseController.DeattachObject
	func DeattachObject() -> void:
		self.ClearCallBack()
		self.LastAttachedSlotNumber = self.AttachedSlotNumber
		var p = player

		if self.AttachedIconHandle != null and (not (self.AttachedIconHandle is int) or self.AttachedIconHandle != 0):
			if self.AttachedType == p.SLOT_TYPE_INVENTORY or \
				self.AttachedType == p.SLOT_TYPE_PRIVATE_SHOP or \
				self.AttachedType == p.SLOT_TYPE_SHOP or \
				self.AttachedType == p.SLOT_TYPE_SAFEBOX or \
				self.AttachedType == p.SLOT_TYPE_MALL or \
				self.AttachedType == p.SLOT_TYPE_DRAGON_SOUL_INVENTORY or \
				self.AttachedType == p.SLOT_TYPE_SWITCHBOT:
				item.DeleteIconInstance(self.AttachedIconHandle)
			elif self.AttachedType == p.SLOT_TYPE_SKILL:
				skill.DeleteIconInstance(self.AttachedIconHandle)
			elif self.AttachedType == p.SLOT_TYPE_EMOTION:
				grpImage.Delete(self.AttachedIconHandle)

			if app.ENABLE_FISH_EVENT:
				if self.AttachedType == p.SLOT_TYPE_FISH_EVENT:
					self.AttachedOwner.DropQuestionDialog()
					return

		if app.ENABLE_FISH_EVENT:
			self.DeattachObjectPostProcess()
		else:
			self.AttachedFlag = false
			self.AttachedType = -1
			self.AttachedItemIndex = -1
			self.AttachedSlotNumber = -1
			self.RealAttachedSlotNumber = -1
			self.AttachedIconHandle = 0
			wndMgr.SetAttachingFlag(false)
			if self.countNumberLine:
				self.countNumberLine.Hide()

	# mousemodule.py:330 CMouseController.isAttached
	func isAttached() -> bool:
		return self.AttachedFlag

	# mousemodule.py:333 CMouseController.GetAttachedOwner
	func GetAttachedOwner():
		if not self.isAttached():
			return 0
		return self.AttachedOwner

	# mousemodule.py:340 CMouseController.GetAttachedType
	func GetAttachedType():
		if not self.isAttached():
			return player.SLOT_TYPE_NONE
		return self.AttachedType

	# mousemodule.py:347 CMouseController.GetAttachedSlotNumber
	func GetAttachedSlotNumber() -> int:
		if not self.isAttached():
			return 0
		return self.AttachedSlotNumber

	# mousemodule.py:354 CMouseController.GetRealAttachedSlotNumber
	func GetRealAttachedSlotNumber() -> int:
		if not self.isAttached():
			return 0
		if self.RealAttachedSlotNumber <= 0 and self.AttachedSlotNumber >= 0:
			return self.AttachedSlotNumber
		return self.RealAttachedSlotNumber

	# mousemodule.py:365 CMouseController.GetLastAttachedSlotNumber
	func GetLastAttachedSlotNumber() -> int:
		return self.LastAttachedSlotNumber

	# mousemodule.py:369 CMouseController.GetAttachedItemIndex
	func GetAttachedItemIndex() -> int:
		if not self.isAttached():
			return 0
		return self.AttachedItemIndex

	# mousemodule.py:376 CMouseController.GetAttachedItemCount
	func GetAttachedItemCount() -> int:
		if not self.isAttached():
			return 0
		return self.AttachedCount

	# mousemodule.py:384 CMouseController.Update
	func Update(px, py_pos) -> void:
		self.x = px
		self.y = py_pos
		if self.isAttached():
			if self.AttachedIconHandle != null and (not (self.AttachedIconHandle is int) or self.AttachedIconHandle != 0):
				if app.ENABLE_FISH_EVENT and player.SLOT_TYPE_FISH_EVENT == self.GetAttachedType():
					grpImage.SetDiffuseColor(self.AttachedIconHandle, 1.0, 1.0, 1.0, 1.0)
				else:
					grpImage.SetDiffuseColor(self.AttachedIconHandle, 1.0, 1.0, 1.0, 0.5)
				grpImage.SetPosition(self.AttachedIconHandle, self.x - self.AttachedIconHalfWidth, self.y - self.AttachedIconHalfHeight)
				if self.countNumberLine:
					self.countNumberLine.SetPosition(self.x, self.y - self.AttachedIconHalfHeight - 3)
		if self.IsSoftwareCursor:
			if self.curCursorImage is CursorImage:
				self.curCursorImage.SetPosition(self.x + self.cursorPosX, self.y + self.cursorPosY)

	# mousemodule.py:406 CMouseController.Render
	func Render() -> void:
		if self.isAttached():
			if self.AttachedIconHandle != null and (not (self.AttachedIconHandle is int) or self.AttachedIconHandle != 0):
				if app.ENABLE_FISH_EVENT:
					if self.IsAttachedIconRender:
						grpImage.Render(self.AttachedIconHandle)
				else:
					grpImage.Render(self.AttachedIconHandle)

		if self.IsSoftwareCursor:
			if app.IsShowCursor():
				if self.curCursorImage is CursorImage:
					self.curCursorImage.Render()
		else:
			if not app.IsShowCursor():
				if app.IsLiarCursorOn():
					if self.curCursorImage is CursorImage:
						self.curCursorImage.SetPosition(self.x + self.cursorPosX, self.y + self.cursorPosY)
						self.curCursorImage.Render()

	# mousemodule.py:427 CMouseController.SetCallBack
	func SetCallBack(cb_type, cb_event = Callable()) -> void:
		self.callbackDict[cb_type] = cb_event

	# mousemodule.py:430 CMouseController.RunCallBack
	func RunCallBack(cb_type, _arg = null, _arg2 = null) -> void:
		if not self.callbackDict.has(cb_type):
			self.DeattachObject()
			return
		var cb = self.callbackDict[cb_type]
		if cb is Callable and cb.is_valid():
			cb.call()

	# mousemodule.py:438 CMouseController.ClearCallBack
	func ClearCallBack() -> void:
		self.callbackDict = {}

	# mousemodule.py:442 CMouseController.AttachFishPiece (app.ENABLE_FISH_EVENT)
	func AttachFishPiece(owner, shape, img_handle, adjust_x, adjust_y, width, height) -> void:
		self.LastAttachedSlotNumber = self.AttachedSlotNumber
		if self.countNumberLine:
			self.countNumberLine.SetNumber("")
			self.countNumberLine.Hide()
		self.AttachedFlag = true
		self.AttachedOwner = owner
		self.AttachedType = player.SLOT_TYPE_FISH_EVENT
		self.AttachedSlotNumber = -1
		self.RealAttachedSlotNumber = -1
		self.AttachedItemIndex = shape
		self.AttachedCount = 0
		self.AttachedIconHandle = img_handle
		self.AttachedIconHalfWidth = UiUtil.div(int(grpImage.GetWidth(self.AttachedIconHandle)), 2) + adjust_x
		self.AttachedIconHalfHeight = UiUtil.div(int(grpImage.GetHeight(self.AttachedIconHandle)), 2) + adjust_y
		wndMgr.AttachIcon(self.AttachedType, self.AttachedItemIndex, self.AttachedSlotNumber, width, height)

	# mousemodule.py:459 CMouseController.DeattachObjectPostProcess (app.ENABLE_FISH_EVENT)
	func DeattachObjectPostProcess() -> void:
		self.AttachedOwner = 0
		self.AttachedFlag = false
		self.AttachedType = -1
		self.AttachedItemIndex = -1
		self.AttachedSlotNumber = -1
		self.RealAttachedSlotNumber = -1
		self.AttachedIconHandle = 0
		wndMgr.SetAttachingFlag(false)
		if self.countNumberLine:
			self.countNumberLine.Hide()
		app.ShowCursor()

	# mousemodule.py:474 CMouseController.SetAttachedIconRender (app.ENABLE_FISH_EVENT)
	func SetAttachedIconRender(flag: bool) -> void:
		self.IsAttachedIconRender = flag

	# mousemodule.py:477 CMouseController.GetAttachedIconRender (app.ENABLE_FISH_EVENT)
	func GetAttachedIconRender() -> bool:
		return self.IsAttachedIconRender


# mousemodule.py:480
static var mouseController: CMouseController = CMouseController.new()
