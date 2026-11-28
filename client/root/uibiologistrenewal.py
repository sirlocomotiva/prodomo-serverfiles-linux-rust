import ui
import chat
import mouseModule
import item
import player
import localeInfo
import constInfo
import uiToolTip
import uiUtils
import grp
import nonplayer
import biologist
import uiScriptLocale
import uiCommon
import app

dictFlowers = {
	0: 15,
	1: 45, 
}

def CalculateTimeLeft(seconds):
	m, s = divmod(seconds, 60)
	h, m = divmod(m, 60)
	
	if h > 0:
		return "{}h {}m {}s".format(h, m, s)
	else:
		return "{}h {}m {}s".format(h, m, s)

class BiologistWindow(ui.ScriptWindow):
	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.dialog_question = uiCommon.QuestionDialog()
		self.popup_dialog = uiCommon.PopupDialog()
		self.tooltip_item = uiToolTip.ItemToolTip()
		self.tooltip_item.Hide()
		self.reward_value = []
		self.buttonSlot = []
		self.buttonFlowers = []
		
		self.time_out = 0;
		self.LoadWindow()
		
	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def Destroy(self):
		self.ClearDictionary()

	def LoadWindow(self):
		try:
			pyScrLoader = ui.PythonScriptLoader()
			pyScrLoader.LoadScriptFile(self, "uiscript/biologistwindowrenewal.py")
			
			self.board = self.GetChild('board')
			self.attachedBoard = self.GetChild('AttachedBoard')
			self.wndItem = self.GetChild('ItemSlot')
			self.objectNameValue = self.GetChild('ObjectNameValue')
			self.rewardTitle = self.GetChild('RewardTitle')
			self.timeOutValue = self.GetChild('TimeOutValue')
			self.rewardTitle = self.GetChild('RewardTitle')
			self.attachedTimeControl = self.GetChild('AttachedTimeControl')
			self.boardTimeControl = self.GetChild('BoardTimeControl')
			self.boardTimeControl.Hide()
			
			for i in xrange(3):
				self.reward_value.append(self.GetChild('RewardValue{}'.format(i)))
		except:
			import exception
			exception.Abort("<BiologistWindow> failed to load!")
		
		self.GetChild('board').SetCloseEvent(self.Close)
		self.GetChild('AcceptButton').SetEvent(ui.__mem_func__(self.__OnClickAcceptButton))
		self.GetChild('TimeButton').SetEvent(ui.__mem_func__(self.__OnClickTimeButtonButton))
		
		self.wndItem.SetOverInItemEvent(ui.__mem_func__(self.__OnOverInItem))
		self.wndItem.SetOverOutItemEvent(ui.__mem_func__(self.__OnOverOutItem))
		
		yPos = 0
		for i in range(0, 3):
			yPos = 200 + i * 22
			buttonSlot = ui.MakeButton(self, 25, yPos, "", "d:/ymir work/ui/public/biologist_system/", "btn_reward_default.png", "btn_reward_over.png", "btn_reward_default.png")
			buttonSlot.Hide()
			buttonSlot.SetEvent(ui.__mem_func__(self.__OnClickSelectAffect), i)
			self.buttonSlot.append(buttonSlot)
		
		yPos = 0
		for i in range(0, 2):
			yPos = 59 + i * 61
			buttonFlowers = ui.MakeButton(self.attachedTimeControl, 4, yPos, "", "d:/ymir work/ui/public/biologist_system/", "flowers_btn_01.png", "flowers_btn_02.png", "flowers_btn_01.png")
			buttonFlowers.Hide()
			buttonFlowers.SetEvent(ui.__mem_func__(self.__OnClickFlowersButton), i)
			self.buttonFlowers.append(buttonFlowers)
		
		self.checkBoxChance = ui.CheckBoxBiologist()
		self.checkBoxChance.SetParent(self.attachedBoard)
		self.checkBoxChance.SetPosition(89, 50)
		self.checkBoxChance.SetEvent(ui.__mem_func__(self.__CheckBoxChance), "ON_CHECK", True)
		self.checkBoxChance.SetEvent(ui.__mem_func__(self.__CheckBoxChance), "ON_UNCKECK", False)
		self.checkBoxChance.SetCheckStatus(constInfo.BIOLOGIST_CHECKBOX_ELIXIR)
		self.checkBoxChance.Show()
		
		self.checkBoxBookTime = ui.CheckBoxBiologist()
		self.checkBoxBookTime.SetParent(self.attachedBoard)
		self.checkBoxBookTime.SetPosition(143, 50)
		self.checkBoxBookTime.SetEvent(ui.__mem_func__(self.__CheckBoxBookTime), "ON_CHECK", True)
		self.checkBoxBookTime.SetEvent(ui.__mem_func__(self.__CheckBoxBookTime), "ON_UNCKECK", False)
		self.checkBoxBookTime.SetCheckStatus(constInfo.BIOLOGIST_CHECKBOX_BOOK_TIME)
		self.checkBoxBookTime.Show()
		
		# self.Refresh()
		# self.CreateSelectiveAffect()
	
	def __CheckBoxChance(self, checkType, autoFlag):
		constInfo.BIOLOGIST_CHECKBOX_ELIXIR = autoFlag
		
	def __CheckBoxBookTime(self, checkType, autoFlag):
		constInfo.BIOLOGIST_CHECKBOX_BOOK_TIME = autoFlag
	
	def __OnClickFlowersButton(self, index):
		self.dialog_question.SetWidth(320)
		self.dialog_question.SetText(uiScriptLocale.BIOLOGIST_REMOVE_TIME % dictFlowers[index])
		self.dialog_question.SetAcceptEvent(lambda arg=index: self.__OnAcceptFlowers(arg))
		self.dialog_question.SetCancelEvent(lambda arg=index: self.__OnDeclineFlowers(arg))
		self.dialog_question.Open()	
	
	def __OnAcceptFlowers(self, arg):
		biologist.SendDecreaseTimePacket(arg)
		if self.dialog_question:
			self.dialog_question.Hide()
	
	def __OnDeclineFlowers(self, arg):
		if self.dialog_question:
			self.dialog_question.Hide()
	
	def __OnClickAcceptButton(self):
		biologist.SendProvidesMaterialRequest(constInfo.BIOLOGIST_CHECKBOX_ELIXIR, constInfo.BIOLOGIST_CHECKBOX_BOOK_TIME)

	def __OnClickTimeButtonButton(self):
		if self.boardTimeControl.IsShow() == False:
			self.SetSize(330+84, 270+33)
			self.board.SetSize(330+84, 270+33)
			self.boardTimeControl.Show()
			for i in xrange(3):
				self.buttonFlowers[i].Show()
		else:
			self.SetSize(330, 270+33)
			self.board.SetSize(330, 270+33)
			self.boardTimeControl.Hide()
			for i in xrange(3):
				self.buttonFlowers[i].Hide()
			
	def __OnOverInItem(self, slot_index):
		self.tooltip_item.ClearToolTip()
		szName, dwLevelLimit, dwItemReq, dwItemReqCount, dwItemIncreaseRate, dwItemForgetTime = biologist.GetElements()
		if slot_index == 0:
			self.tooltip_item.AddItemData(dwItemReq, 0, 0, 0, player.INVENTORY)
			self.tooltip_item.ResizeToolTip()
			
		elif slot_index == 1:
			self.tooltip_item.AddItemData(dwItemIncreaseRate, 0, 0, 0, player.INVENTORY)
		elif slot_index == 2:
			self.tooltip_item.AddItemData(dwItemForgetTime, 0, 0, 0, player.INVENTORY)
		
	def __OnOverOutItem(self):
		self.tooltip_item.Hide()
	
	def Open(self):
		self.Show()
		self.SetCenterPosition()
		self.SetTop()
		self.Refresh()
		
	def CreateSelectiveAffect(self, arg):
		for i in xrange(3):
			if arg == 1:
				self.buttonSlot[i].Show()
				self.rewardTitle.SetText(uiScriptLocale.BIOLOGIST_REWARD_TITLE_SELECT)
			else:
				self.buttonSlot[i].Hide()
				self.rewardTitle.SetText(uiScriptLocale.BIOLOGIST_REWARD_TITLE)
	
	def __OnClickSelectAffect(self, index):
		self.dialog_question.SetWidth(320)
		self.dialog_question.SetText(uiScriptLocale.BIOLOGIST_YOU_WILL_GET_THE_FOLLOWING_AFFECT % self.reward_value[index].GetText())
		self.dialog_question.SetAcceptEvent(lambda arg=index: self.__OnAccept(arg))
		self.dialog_question.SetCancelEvent(lambda arg=index: self.__OnDecline(arg))
		self.dialog_question.Open()	
		
	def __OnAccept(self, index):
		biologist.SendChosenAffectPacket(index)
		if self.dialog_question:
			self.dialog_question.Close()
	
	def __OnDecline(self, index):
		if self.dialog_question:
			self.dialog_question.Close()
		
	def Refresh(self):
		szName, dwLevelLimit, dwItemReq, dwItemReqCount, dwItemIncreaseRate, dwItemForgetTime = biologist.GetElements()
		self.objectNameValue.SetText('{} ({}/{})'.format(szName, biologist.GetItemsTaken(), dwItemReqCount))
		self.board.SetTitleName(uiScriptLocale.BIOLOGIST_WINDOW_TITLE % dwLevelLimit)
		
		dwRewardBonusVnum0, dwRewardBonusVnum1, dwRewardBonusVnum2, dwRewardBonusValue0, dwRewardBonusValue1, dwRewardBonusValue2 = biologist.GetRewardPoints()
		self.reward_value[0].SetText(self.tooltip_item.GetAffectString(dwRewardBonusVnum0, dwRewardBonusValue0))
		self.reward_value[1].SetText(self.tooltip_item.GetAffectString(dwRewardBonusVnum1, dwRewardBonusValue1))
		self.reward_value[2].SetText(self.tooltip_item.GetAffectString(dwRewardBonusVnum2, dwRewardBonusValue2))
		
		self.wndItem.SetItemSlot(0, dwItemReq)
		self.wndItem.SetItemSlot(1, dwItemIncreaseRate)
		self.wndItem.SetItemSlot(2, dwItemForgetTime)
		
		self.time_out = biologist.GetTime() + app.GetGlobalTimeStamp()
		
	def __SetTime(self, time_out):
		timeout = time_out - app.GetGlobalTimeStamp()
		if timeout <= 0:
			self.timeOutValue.SetText(uiScriptLocale.BIOLOGIST_NO_LIMIT_TIME)
		else:
			self.timeOutValue.SetText(uiScriptLocale.BIOLOGIST_LIMIT_TIME % (CalculateTimeLeft(timeout)))
	
	def ProvidesMaterialSuccesfully(self):
		self.popup_dialog.SetText(uiScriptLocale.BIOLOGIST_PROVIDES_MATERIAL_SUCCESFULLY)
		self.popup_dialog.SetWidth(320)
		self.popup_dialog.SetButtonName('OK')
		self.popup_dialog.Open()
		
	def ProvidesMaterialFailed(self):
		self.popup_dialog.SetText(uiScriptLocale.BIOLOGIST_PROVIDES_MATERIAL_FAILED)
		self.popup_dialog.SetWidth(320)
		self.popup_dialog.SetButtonName('OK')
		self.popup_dialog.Open()
	
	def OnUpdate(self):
		szName, dwLevelLimit, dwItemReq, dwItemReqCount, dwItemIncreaseRate, dwItemForgetTime = biologist.GetElements()
		self.objectNameValue.SetText('{} ({}/{})'.format(szName, biologist.GetItemsTaken(), dwItemReqCount))
		self.__SetTime(self.time_out)
		
	def Close(self):
		self.Hide()

	def OnPressEscapeKey(self):
		self.Close()
		return True

		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		