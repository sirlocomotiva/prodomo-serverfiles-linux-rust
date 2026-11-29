class_name uidragonlairranking
## Port of `client/root/uidragonlairranking.py` (godot_client/PORTING.md).
## `Window` is a Godot native class, so the ported class is named `Window_` per PORTING.md.


# uidragonlairranking.py:5 Window (`Window` is a Godot class)
class Window_ extends ui.ScriptWindow:
	var isLoaded: int = 0
	var PositionOut: int = 0
	var PositionStartX = 0
	var PositionStartY = 0
	var titleBar = null
	var scrollBar = null
	var rankLine = null
	var rankDataBackground = null
	var rankData = null

	# uidragonlairranking.py:6 Window.__init__
	func _init():
		super._init()
		self.isLoaded = 0
		self.PositionOut = 0
		self.PositionStartX = 0
		self.PositionStartY = 0
		self.titleBar = null
		self.scrollBar = null
		self.rankLine = null
		self.rankDataBackground = null
		self.rankData = null

	# uidragonlairranking.py:18 Window.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uidragonlairranking.py:21 Window.Destroy
	func Destroy():
		self.ClearDictionary()
		self.PositionOut = 0
		self.PositionStartX = 0
		self.PositionStartY = 0
		self.titleBar = null
		self.scrollBar = null
		self.rankLine = null
		self.rankDataBackground = null
		self.rankData = null

	# uidragonlairranking.py:32 Window.LoadWindow
	func LoadWindow():
		if self.isLoaded:
			return

		self.isLoaded = 1

		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "uiscript/guildwindow_guilddragonlairranking.py")

		self.titleBar = self.GetChild("TitleBar")
		self.scrollBar = self.GetChild("GuildDragonLairScrollBar")

		self.rankLine = []
		self.rankData = {
			"ID": [],
			"NAME": [],
			"MEMBERS": [],
			"TIME": [],
		}

		self.rankDataBackground = {
			"ID": [],
			"NAME": [],
			"MEMBERS": [],
			"TIME": [],
		}

		for i in range(6):
			var lineStep = 24
			var yPos = i * lineStep + 64
			if i == 5:
				yPos = i * lineStep + 75

			var line = ui.MakeImageBox(self, "d:/ymir work/ui/game/guild/dragonlairranking/line_down.sub", 22, yPos)
			self.rankLine.append(line)

			var ID_BACKGROUND = ui.Bar.new("TOP_MOST")
			ID_BACKGROUND.SetParent(self.rankLine[i])
			ID_BACKGROUND.SetPosition(6, 2)
			ID_BACKGROUND.SetSize(31, 16)
			ID_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			ID_BACKGROUND.Show()
			self.rankDataBackground["ID"].append(ID_BACKGROUND)

			var NAME_BACKGROUND = ui.Bar.new("TOP_MOST")
			NAME_BACKGROUND.SetParent(self.rankLine[i])
			NAME_BACKGROUND.SetPosition(55, 2)
			NAME_BACKGROUND.SetSize(114, 16)
			NAME_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			NAME_BACKGROUND.Show()
			self.rankDataBackground["NAME"].append(NAME_BACKGROUND)

			var MEMBERS_BACKGROUND = ui.Bar.new("TOP_MOST")
			MEMBERS_BACKGROUND.SetParent(self.rankLine[i])
			MEMBERS_BACKGROUND.SetPosition(192, 2)
			MEMBERS_BACKGROUND.SetSize(22, 16)
			MEMBERS_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			MEMBERS_BACKGROUND.Show()
			self.rankDataBackground["MEMBERS"].append(MEMBERS_BACKGROUND)

			var TIME_BACKGROUND = ui.Bar.new("TOP_MOST")
			TIME_BACKGROUND.SetParent(self.rankLine[i])
			TIME_BACKGROUND.SetPosition(237, 2)
			TIME_BACKGROUND.SetSize(61, 16)
			TIME_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			TIME_BACKGROUND.Show()
			self.rankDataBackground["TIME"].append(TIME_BACKGROUND)

			var ID = ui.MakeTextLine(self.rankDataBackground["ID"][i])
			var NAME = ui.MakeTextLine(self.rankDataBackground["NAME"][i])
			var MEMBERS = ui.MakeTextLine(self.rankDataBackground["MEMBERS"][i])
			var TIME = ui.MakeTextLine(self.rankDataBackground["TIME"][i])
			self.rankData["ID"].append(ID)
			self.rankData["NAME"].append(NAME)
			self.rankData["MEMBERS"].append(MEMBERS)
			self.rankData["TIME"].append(TIME)

		self.AddRank(5, "-", "-", "-", "-")
		self.scrollBar.SetMiddleBarSize(0.95)
		self.titleBar.SetCloseEvent(Callable(self, "Close"))

	# uidragonlairranking.py:126 Window.AddRank
	func AddRank(line, name, members, time, last = null):
		if self.rankData != null:
			if self.rankData["ID"][line]:
				if last != null:
					self.rankData["ID"][line].SetText(str(last))
				else:
					self.rankData["ID"][line].SetText(str(line + 1))

				self.rankData["NAME"][line].SetText(str(name))
				self.rankData["MEMBERS"][line].SetText(str(members))
				self.rankData["TIME"][line].SetText(str(time))

				if player.GetGuildName() == str(name):
					self.rankLine[line].LoadImage("d:/ymir work/ui/game/guild/dragonlairranking/line_up.sub")
				else:
					self.rankLine[line].LoadImage("d:/ymir work/ui/game/guild/dragonlairranking/line_down.sub")

	# uidragonlairranking.py:143 Window.IsOpened
	func IsOpened():
		if self.IsShow() and self.isLoaded:
			return true

		return false

	# uidragonlairranking.py:149 Window.Open
	func Open():
		if self.IsOpened():
			return

		for i in range(5):
			self.AddRank(i, "", "", "", "")

		self.PositionOut = 0
		var pos = player.GetMainCharacterPosition()
		self.PositionStartX = pos[0]
		self.PositionStartY = pos[1]
		self.Show()

	# uidragonlairranking.py:160 Window.Close
	func Close():
		self.Hide()

	# uidragonlairranking.py:163 Window.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true

	# uidragonlairranking.py:167 Window.OnUpdate
	func OnUpdate():
		var LIMIT_RANGE = 1000
		var pos = player.GetMainCharacterPosition()
		var x = pos[0]
		var y = pos[1]
		if abs(x - self.PositionStartX) >= LIMIT_RANGE or abs(y - self.PositionStartY) >= LIMIT_RANGE:
			if not self.PositionOut:
				self.PositionOut += 1
				self.Close()
