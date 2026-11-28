import app, ui, localeInfo, background, net, chrmgr, constInfo, emotion,\
 chr, player, playerSettingModule, colorInfo, uiScriptLocale, wndMgr, exception, loading

####################################

def dummy_load():		
	## GuildList
	playerSettingModule.LoadGuildBuildingList(localeInfo.GUILD_BUILDING_LIST_TXT)	


class LoadingWindow(ui.ScriptWindow):
	def __init__(self, stream):
		ui.Window.__init__(self)
		dummy_load()
		net.SetPhaseWindow(net.PHASE_WINDOW_LOAD, self)
		self.stream = stream
		self.playerX, self.playerY = (0, 0)

	def __del__(self):
		net.SetPhaseWindow(net.PHASE_WINDOW_LOAD, 0)
		ui.Window.__del__(self)

	def Open(self):
		try: ui.PythonScriptLoader().LoadScriptFile(self, "scripts/prodomo_loading/prodomo_loading_ui.py")
		except: exception.Abort("LodingWindow.Open - LoadScriptFile Error")
		
		net.SendSelectCharacterPacket(self.stream.GetCharacterSlot())
		app.SetFrameSkip(0)
		self.Show()

	def Close(self):
		app.SetFrameSkip(1)
		self.Hide()

	def OnPressEscapeKey(self):
		app.SetFrameSkip(1)
		self.stream.SetLoginPhase()
		return True
	
	def LoadData(self, playerX, playerY):
		self.playerX = playerX
		self.playerY = playerY
		
		self.__StartGame()
	
	def __StartGame(self):
		if not net.GameAlreadyLoaded():
			background.Destroy()
			background.SetViewDistanceSet(background.DISTANCE0, 25600)
			background.SelectViewDistanceNum(background.DISTANCE0)
			app.SetGlobalCenterPosition(self.playerX, self.playerY)

		net.LoadFinishWarpingPlayer(self.playerX, self.playerY)
		
		# absData.InitSkill(net.GetMainActorRace(), net.GetMainActorSkillGroup(), net.GetMainActorEmpire())
		loading.RegisterSkill(net.GetMainActorRace(), net.GetMainActorSkillGroup(), net.GetMainActorEmpire())
		net.StartGame()

class WarpLoadingAnimation(ui.Bar):
	import grp
	BACKGROUND_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 0.6)
	
	def __init__(self, stream):
		self.coordinates = [0, 0]
		super(WarpLoadingAnimation, self).__init__("TOP_MOST")
		
		self.__Initialize(stream)
		self.__BuildLoadingBar()
		self.__BuildLoadingObjects()
	
	def __del__(self):
		super(WarpLoadingAnimation, self).__del__()
	
		#@Private Methods
	def __Initialize(self, stream):
		self.main_frame = None
		self.stream = stream
	
	def __BuildLoadingBar(self):
		self.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())
		self.SetColor(self.BACKGROUND_COLOR)
		self.Show()
	
	def __BuildLoadingObjects(self):
		self.main_frame = ui.AniImageBox()
		self.main_frame.SetParent(self)
		self.main_frame.SetPosition(-184, -180)
		self.main_frame.SetWindowHorizontalAlignCenter()
		self.main_frame.SetWindowVerticalAlignCenter()
		self.main_frame.SetDelay(5)
		for imageIdx in xrange(35): self.main_frame.AppendImage(\
			"d:/ymir work/ui/interface/intro_design/loading/loading{}.png".format(imageIdx))
		self.main_frame.Show()
	
	def __ResetCoordinatesInformation(self):
		self.coordinates = [0, 0]
	
		#@Public Methods
	def OnPressEscapeKey(self):
		if self.stream:
			return self.stream.ForceCloseWarpingPhase()
		return False

	def BindCoordinatesInformation(self, playerX, playerY):
		self.coordinates = [playerX, playerY]
	
	def GetPlayerCoordinates(self):
		return self.coordinates
	
	def Show(self):
		super(WarpLoadingAnimation, self).Show()
		self.SetCenterPosition()
	
	def Hide(self):
		super(WarpLoadingAnimation, self).Hide()
		self.__ResetCoordinatesInformation()
