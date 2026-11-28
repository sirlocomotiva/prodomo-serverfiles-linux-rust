import ui
import item
import player
import uiToolTip
import net
import localeInfo
import chat

from _weakref import proxy

DEFAULT_SHAMAN_SKILLS_LEVEL = 20;
DEFAULT_SKILLS_TIME = 60*60*1;
DEFAULT_SKILL_PERCENTAGE = [1.3, 100, 1.3, 8.75, 0.3]
PREMIUM_SKILLS = [111, 110]

class ShamanSystemWindow(ui.ScriptWindow):

	def __init__(self):
		super(ShamanSystemWindow, self).__init__()
		self.__Slots = None
		self.__SkillToolTip = None
		self.__SkillDict = {}
		self.__IsPremium = False
		self.__LoadWindow()
	
	def __del__(self):
		super(ShamanSystemWindow, self).__del__()
		
	def __LoadWindow(self):
		try:
			pyScrLoader = ui.PythonScriptLoader()
			pyScrLoader.LoadScriptFile(self, "UIScript/ShamanSystem.py")
		except:
			import exception
			exception.Abort("ShamanSystemWindow.LoadWindow.LoadObject")
			
		try:
			self.GetChild("board").SetCloseEvent(ui.__mem_func__(self.Close))
			self.__Slots = self.GetChild("Slots")
			self.lockToolTipButton1 = self.GetChild("LockToolTipButton1")
			self.lockToolTipButton2 = self.GetChild("LockToolTipButton2")
			self.__Slots.SetOverInItemEvent(ui.__mem_func__(self.__OverInSlot))
			self.__Slots.SetOverOutItemEvent(ui.__mem_func__(self.__OverOutSlot))

		except:
			import exception
			exception.Abort("ShamanSystemWindow.LoadWindow.BindObject")

	def __OverInSlot(self, slot):
		if 0 == self.__SkillToolTip:
			return
		
		pList = self.__SkillDict.get(slot, None)
		if pList == None:
			return
		
		skillVnum = pList[0]
		skillLevel = pList[1]
		
		tGrade, tLevel = self.__GetSkillInformations(skillLevel)
		self.__SkillToolTip.SetSkillShaman(slot, skillVnum, tGrade, tLevel, skillLevel, DEFAULT_SKILL_PERCENTAGE[slot], DEFAULT_SKILLS_TIME)
		
	def __OverOutSlot(self):
		if self.__SkillToolTip:
			self.__SkillToolTip.HideToolTip()

	def __GetSkillInformations(self, skillLevel):
		if skillLevel >= 40:
			return (3, 1)
		elif skillLevel >= 30:
			return (2, skillLevel-29)
		else:
			return (1, skillLevel-19)
			
	def __Update(self):
		for i, (skillVnum, skillLevel) in self.__SkillDict.items():
			tGrade, tLevel = self.__GetSkillInformations(skillLevel)
			self.__Slots.ClearSlot(i)
			self.__Slots.SetCoverButton(i)
			self.__Slots.UnlockSlot(i)
			self.__Slots.SetSkillSlotNew(i, skillVnum, tGrade, tLevel)
			self.__Slots.SetSlotCountNew(i, tGrade, tLevel)
			if skillVnum in PREMIUM_SKILLS and self.__IsPremium == False:
				self.__Slots.DisableSlot(i)
				self.__Slots.LockSlot(i)
				
		self.__Slots.RefreshSlot()
	
	def Close(self):
		if self.__SkillToolTip:
			self.__SkillToolTip.Hide()
			
		self.Hide()
	
	def Destroy(self):
		self.ClearDictionary()
		self.__SkillDict = None
		self.__SkillToolTip = None
		self.__Slots = None
		self.Close()
		
	def SetSkillToolTip(self, toolTipSkill):
		self.__SkillToolTip = proxy(toolTipSkill)
	
	def SetPremium(self, premValue):
		self.__IsPremium = premValue
		self.__Update()
		
	def UpdateData(self, data):
		iCounter = 0
		for element in data.split(","):
			splitedData = str(element).split("|")
			if splitedData:
				self.__SkillDict[iCounter] = [int(splitedData[0]), int(splitedData[1])]
				iCounter += 1
		
		self.__Update()
		
	def OnPressEscapeKey(self):
		self.Close()
		return True
