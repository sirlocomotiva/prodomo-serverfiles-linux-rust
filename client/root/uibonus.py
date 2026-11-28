import dbg
import ui
import wndMgr
import snd
import systemSetting
import net
import chat
import app
import localeInfo
import constInfo
import chrmgr
import player

class OptionDialog(ui.ScriptWindow):

	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.__Initialize()
		self.ExstaUpdate = 0
		self.__Load()
		self.ExstaBonus()

	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def __Initialize(self):
		self.tilingMode = 0
		self.titleBar = 0

	def OnUpdate(self): 
		self.ExstaUpdate+=1 
		if self.ExstaUpdate==25: 
			self.ExstaUpdate=0 
			self.ExstaBonus()

	def __Load_LoadScript(self, fileName):
		try:
			pyScriptLoader = ui.PythonScriptLoader()
			pyScriptLoader.LoadScriptFile(self, fileName)
		except:
			import exception
			exception.Abort("System.OptionDialog.__Load_LoadScript")

	def __Load_BindObject(self):
		try:
			GetObject = self.GetChild
			self.titleBar = GetObject("titlebar")

		except:
			import exception
			exception.Abort("OptionDialog.__Load_BindObject")

	def __Load(self):
		self.__Load_LoadScript("bonus.py")
		self.__Load_BindObject()

		self.SetCenterPosition()
		
		self.titleBar.SetCloseEvent(ui.__mem_func__(self.Close))

	def ExstaBonus(self):
		try:
			GetObject = self.GetChild
			self.titleBar = GetObject("titlebar")
			self.GetChild("Dif_spada_Value").SetText(str(self.Spada())) #Spada 29
			self.GetChild("Dif_spadone_Value").SetText(str(self.Spadone())) #Spadone 30
			self.GetChild("Dif_pugnale_Value").SetText(str(self.Pugnale())) #Pugnale 31
			self.GetChild("Res_magia_Value").SetText(str(self.ResMagia())) #Res Magia 37
			self.GetChild("Res_freccia_Value").SetText(str(self.Freccia())) #Freccia 34
			self.GetChild("Blocco_Value").SetText(str(self.Blocco())) #Res Veleno 41
			self.GetChild("Res_war_Value").SetText(str(self.ResWar())) #Res War 78
			self.GetChild("Res_Sura_Value").SetText(str(self.ResSura())) #Res Sura 80
			self.GetChild("Res_Ninja_Value").SetText(str(self.ResNinja())) #Res Ninja 79
			self.GetChild("Res_Shamy_Value").SetText(str(self.ResShamy())) #Res Shamy 81
			self.GetChild("Mezziuomini_Value").SetText(str(self.Mezzi()))#Mezzi 17
			self.GetChild("Danni_medi_Value").SetText(str(self.Medi()))#Medi 72
			self.GetChild("Danni_abi_Value").SetText(str(self.Abilita())) #Abi 71
			self.GetChild("Mostri_Value").SetText(str(self.Mostri())) # Vel Magia 9
			self.GetChild("Vs_zombie_Value").SetText(str(self.Zombie())) # Zombie 21
			self.GetChild("Critici_Value").SetText(str(self.Critici())) #Critici 15
			self.GetChild("Trafiggenti_Value").SetText(str(self.Trafi())) #Trafi 16
			self.GetChild("Rig_HP_Value").SetText(str(self.RigHP())) #Rig HP 10
			self.GetChild("Rig_MP_Value").SetText(str(self.RigMP())) #Rig MP 11
			self.GetChild("Veleno_Value").SetText(str(self.Avvelenamento())) #Avvelenamento 12

		except:
			import exception
			exception.Abort("Something is wrong")

	def Spada(self):
		exsta = 69
		return player.GetStatus(exsta)
		
	def Spadone(self):
		exsta = 70
		return player.GetStatus(exsta)	
		
	def Pugnale(self):
		exsta = 71
		return player.GetStatus(exsta)	
		
	def ResMagia(self):
		exsta = 77
		return player.GetStatus(exsta)	
		
	def Freccia(self):
		exsta = 74
		return player.GetStatus(exsta)	
		
	def Blocco(self):
		exsta = 81
		return player.GetStatus(exsta)	
		
	def ResWar(self):
		exsta = 59
		return player.GetStatus(exsta)
		
	def ResSura(self):
		exsta = 61
		return player.GetStatus(exsta)
		
	def ResNinja(self):
		exsta = 60
		return player.GetStatus(exsta)
		
	def ResShamy(self):
		exsta = 62
		return player.GetStatus(exsta)
	
	def Mezzi(self):
		exsta = 43
		return player.GetStatus(exsta)
		
	def Medi(self):
		exsta = 121
		return player.GetStatus(exsta)
		
	def Abilita(self):
		exsta = 122
		return player.GetStatus(exsta)
		
	def Mostri(self):
		exsta = 53
		return player.GetStatus(exsta)
		
	def Zombie(self):
		exsta = 47
		return player.GetStatus(exsta)	
		
	def Critici(self):
		exsta = 40
		return player.GetStatus(exsta)	
		
	def Trafi(self):
		exsta = 41
		return player.GetStatus(exsta)
		
	def RigHP(self):
		exsta = 32
		return player.GetStatus(exsta)
		
	def RigMP(self):
		exsta = 33
		return player.GetStatus(exsta)
		
	def Avvelenamento(self):
		exsta = 37
		return player.GetStatus(exsta)

	def OnCloseInputDialog(self):
		self.inputDialog.Close()
		self.inputDialog = None
		return True

	def OnCloseQuestionDialog(self):
		self.questionDialog.Close()
		self.questionDialog = None
		return True

	def OnPressEscapeKey(self):
		self.Close()
		return True
	
	def Show(self):
		ui.ScriptWindow.Show(self)

	def Close(self):
		self.Hide()

	def __NotifyChatLine(self, text):
		chat.AppendChat(chat.CHAT_TYPE_INFO, text)
		
