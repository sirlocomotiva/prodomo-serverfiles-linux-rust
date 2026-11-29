class_name uiShamanSystem
## Port of `client/root/uishamansystem.py` (godot_client/PORTING.md).

const DEFAULT_SHAMAN_SKILLS_LEVEL = 20 # uishamansystem.py:11
const DEFAULT_SKILLS_TIME = 60 * 60 * 1 # uishamansystem.py:12
const DEFAULT_SKILL_PERCENTAGE = [1.3, 100, 1.3, 8.75, 0.3] # uishamansystem.py:13
const PREMIUM_SKILLS = [111, 110] # uishamansystem.py:14


# uishamansystem.py:16 ShamanSystemWindow
class ShamanSystemWindow extends ui.ScriptWindow:
	var __Slots
	var __SkillToolTip
	var __SkillDict
	var __IsPremium
	var lockToolTipButton1
	var lockToolTipButton2

	# uishamansystem.py:18 ShamanSystemWindow.__init__
	func _init():
		super._init()
		self.__Slots = null
		self.__SkillToolTip = null
		self.__SkillDict = {}
		self.__IsPremium = false
		self.__LoadWindow()

	# uishamansystem.py:26 ShamanSystemWindow.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uishamansystem.py:29 ShamanSystemWindow.__LoadWindow
	func __LoadWindow():
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/ShamanSystem.py")

		self.GetChild("board").SetCloseEvent(Callable(self, "Close"))
		self.__Slots = self.GetChild("Slots")
		self.lockToolTipButton1 = self.GetChild("LockToolTipButton1")
		self.lockToolTipButton2 = self.GetChild("LockToolTipButton2")
		self.__Slots.SetOverInItemEvent(Callable(self, "__OverInSlot"))
		self.__Slots.SetOverOutItemEvent(Callable(self, "__OverOutSlot"))

	# uishamansystem.py:49 ShamanSystemWindow.__OverInSlot
	func __OverInSlot(slot):
		# Defect: reference checks `0 == self.__SkillToolTip` while __init__ sets None.
		if self.__SkillToolTip == null or UiUtil.eq(0, self.__SkillToolTip):
			return
		var tip = self.__SkillToolTip.get_ref() if self.__SkillToolTip is WeakRef else self.__SkillToolTip
		if tip == null:
			return

		var pList = self.__SkillDict.get(slot, null)
		if pList == null:
			return

		var skillVnum = pList[0]
		var skillLevel = pList[1]

		var info = self.__GetSkillInformations(skillLevel)
		var tGrade = info[0]
		var tLevel = info[1]
		tip.SetSkillShaman(slot, skillVnum, tGrade, tLevel, skillLevel, uiShamanSystem.DEFAULT_SKILL_PERCENTAGE[slot], uiShamanSystem.DEFAULT_SKILLS_TIME)

	# uishamansystem.py:63 ShamanSystemWindow.__OverOutSlot
	func __OverOutSlot():
		if self.__SkillToolTip:
			var tip = self.__SkillToolTip.get_ref() if self.__SkillToolTip is WeakRef else self.__SkillToolTip
			if tip:
				tip.HideToolTip()

	# uishamansystem.py:67 ShamanSystemWindow.__GetSkillInformations
	func __GetSkillInformations(skillLevel):
		if skillLevel >= 40:
			return [3, 1]
		elif skillLevel >= 30:
			return [2, skillLevel - 29]
		else:
			return [1, skillLevel - 19]

	# uishamansystem.py:75 ShamanSystemWindow.__Update
	func __Update():
		for i in self.__SkillDict.keys():
			var pair = self.__SkillDict[i]
			var skillVnum = pair[0]
			var skillLevel = pair[1]
			var info = self.__GetSkillInformations(skillLevel)
			var tGrade = info[0]
			var tLevel = info[1]
			self.__Slots.ClearSlot(i)
			self.__Slots.SetCoverButton(i)
			self.__Slots.UnlockSlot(i)
			self.__Slots.SetSkillSlotNew(i, skillVnum, tGrade, tLevel)
			self.__Slots.SetSlotCountNew(i, tGrade, tLevel)
			if (skillVnum in uiShamanSystem.PREMIUM_SKILLS) and UiUtil.eq(self.__IsPremium, false):
				self.__Slots.DisableSlot(i)
				self.__Slots.LockSlot(i)

		self.__Slots.RefreshSlot()

	# uishamansystem.py:89 ShamanSystemWindow.Close
	func Close():
		if self.__SkillToolTip:
			var tip = self.__SkillToolTip.get_ref() if self.__SkillToolTip is WeakRef else self.__SkillToolTip
			if tip:
				tip.Hide()

		self.Hide()

	# uishamansystem.py:95 ShamanSystemWindow.Destroy
	func Destroy():
		self.ClearDictionary()
		self.__SkillDict = null
		self.__SkillToolTip = null
		self.__Slots = null
		self.Close()

	# uishamansystem.py:102 ShamanSystemWindow.SetSkillToolTip
	func SetSkillToolTip(toolTipSkill):
		self.__SkillToolTip = weakref(toolTipSkill) if toolTipSkill != null else null

	# uishamansystem.py:105 ShamanSystemWindow.SetPremium
	func SetPremium(premValue):
		self.__IsPremium = premValue
		self.__Update()

	# uishamansystem.py:109 ShamanSystemWindow.UpdateData
	func UpdateData(data):
		var iCounter = 0
		for element in str(data).split(","):
			var splitedData = str(element).split("|")
			if splitedData.size() >= 2:
				self.__SkillDict[iCounter] = [int(splitedData[0]), int(splitedData[1])]
				iCounter += 1

		self.__Update()

	# uishamansystem.py:119 ShamanSystemWindow.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true
