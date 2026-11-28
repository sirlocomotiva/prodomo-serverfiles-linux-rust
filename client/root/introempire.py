import ui
import net
import wndMgr
import dbg
import app
import _weakref
import localeInfo
import uiScriptLocale

class SelectEmpireWindow(ui.ScriptWindow):
	def __init__(self, stream):
		ui.ScriptWindow.__init__(self)
		net.SetPhaseWindow(net.PHASE_WINDOW_EMPIRE, self)
		
		self.ActualEmpire = net.EMPIRE_A
		self.stream=stream

	def __del__(self):
		ui.ScriptWindow.__del__(self)
		net.SetPhaseWindow(net.PHASE_WINDOW_EMPIRE, 0)

	def Close(self):
		self.ClearDictionary()
		self.Hide()
		app.HideCursor()

	def Open(self):
		self.Show()	

		if not self.__LoadScript("UIScript/SelectEmpireWindow.py"):
			dbg.TraceError("SelectEmpireWindow.Open - __LoadScript Error")
			return

		app.ShowCursor()

	def __LoadScript(self, fileName):
		try:
			pyScrLoader = ui.PythonScriptLoader()
			pyScrLoader.LoadScriptFile(self, fileName)	
		except:
			import exception
			exception.Abort("SelectEmpireWindow.__LoadScript.LoadObject")

		try:
			self.__ExitButton = self.GetChild("ExitButton")
			self.__ExitButton.SetEvent(ui.__mem_func__(self.ClickExitButton))
			
			self.__SelectShinsoo = self.GetChild("SelectShinnso")
			self.__SelectShinsoo.SetEvent(ui.__mem_func__(self.__ChangeEmpire), net.EMPIRE_A)
			self.__DescriptionShinsoo = self.GetChild("ShinnsooDescription")
			self.__DescriptionShinsoo.SetMultiLine()
			self.__DescriptionShinsoo.SetLimitWidth(240)
			self.__DescriptionShinsoo.SetText(localeInfo.EMIPRE_DESC_SHINNSO)
			self.__TitleShinsoo = self.GetChild("ShinsooText")
			self.__TitleShinsoo.SetText(localeInfo.EMPIRE_A)
			
			self.__DescriptionJinno = self.GetChild("JinnoDescription")
			self.__DescriptionJinno.SetMultiLine()
			self.__DescriptionJinno.SetLimitWidth(240)
			self.__DescriptionJinno.SetText(localeInfo.EMIPRE_DESC_JINNO)
			self.__TitleJinno = self.GetChild("JinnoText")
			self.__TitleJinno.SetText(localeInfo.EMPIRE_C)
			self.__SelectJinno = self.GetChild("SelectJinno")
			self.__SelectJinno.SetEvent(ui.__mem_func__(self.__ChangeEmpire), net.EMPIRE_C)
			
		except:
			import exception
			exception.Abort("SelectEmpireWindow.__LoadScript.BindObject")					

		return True
	
	def __ChangeEmpire(self, index):
		self.ActualEmpire = index
		self.ClickSelectButton()
		
	def ClickSelectButton(self):
		net.SendSelectEmpirePacket(self.ActualEmpire)
		self.stream.SetSelectCharacterPhase()

	def ClickExitButton(self):
		self.stream.SetLoginPhase()

	def OnPressEscapeKey(self):
		self.ClickExitButton()
		return True

class ReselectEmpireWindow(SelectEmpireWindow):
	def ClickSelectButton(self):
		net.SendSelectEmpirePacket(self.ActualEmpire)
		self.stream.SetCreateCharacterPhase()

	def ClickExitButton(self):
		self.stream.SetSelectCharacterPhase()
