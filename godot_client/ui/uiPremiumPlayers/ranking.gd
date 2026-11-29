# Port of `client/root/uipremiumplayers.py` class `Ranking` (line 203).
extends "res://ui/ui/script_window.gd"

const MAX_LINE_COUNT = 10 # uipremiumplayers.py:204

var wndPremiumPlayers
var ranking_list_button
var ranking_list_pos
var ranking_list_name
var board
var rankingBoard
var scrollBar


# uipremiumplayers.py:206 Ranking.__init__
func _init():
	super._init()
	self.wndPremiumPlayers = null
	self.ranking_list_button = {}
	self.ranking_list_pos = {}
	self.ranking_list_name = {}


# uipremiumplayers.py:213 Ranking.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uipremiumplayers.py:216 Ranking.Destroy
func Destroy():
	self.ClearDictionary()


# uipremiumplayers.py:219 Ranking.LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/PremiumPlayersWindowRanking.py")

	self.board = self.GetChild("board")
	self.rankingBoard = self.GetChild("RankingBoard")
	self.scrollBar = self.GetChild("ScrollBar")

	self.board.SetCloseEvent(Callable(self, "Close"))


# uipremiumplayers.py:235 Ranking.__LoadRankingListSlot
func __LoadRankingListSlot():
	var total = constInfo.PREMIUM_PLAYERS_RANKING_LIST.size()
	for index in range(mini(MAX_LINE_COUNT, total)):
		self.__AppendRankingListSlot(index, self.rankingBoard, 5, 6 + (23 * index))

	if total <= MAX_LINE_COUNT:
		self.scrollBar.Hide()
	else:
		self.scrollBar.SetMiddleBarSize(float(MAX_LINE_COUNT) / float(total))
		self.scrollBar.Show()

	self.scrollBar.SetScrollEvent(Callable(self, "__OnScroll"))
	self.scrollBar.SetScrollStep(0.10)

	if total > MAX_LINE_COUNT:
		self.SetSize(205 + 5, self.GetHeight())
		self.board.SetSize(205 + 5, self.board.GetHeight())
		self.rankingBoard.SetSize(188 + 5, self.rankingBoard.GetHeight())


# uipremiumplayers.py:252 Ranking.__OnScroll
func __OnScroll():
	var slot_count = self.ranking_list_button.size()
	var pos = int(self.scrollBar.GetPos() * (constInfo.PREMIUM_PLAYERS_RANKING_LIST.size() - slot_count))

	self.ranking_list_button = {}
	self.ranking_list_pos = {}
	self.ranking_list_name = {}

	for index in range(mini(MAX_LINE_COUNT, slot_count)):
		var realPos = index + pos
		self.__AppendRankingListSlot(realPos, self.rankingBoard, 5, 6 + (23 * index))


# uipremiumplayers.py:264 Ranking.__AppendRankingListSlot
func __AppendRankingListSlot(index, parent, xPos, yPos):
	self.ranking_list_button[index] = ui.MakeButton(parent, xPos, yPos, "", "d:/ymir work/ui/premium_prodomo/btn/", "ranking_list_01.png", "ranking_list_02.png", "ranking_list_02.png")
	self.ranking_list_pos[index] = ui.MakeTextLineNewPP(self.ranking_list_button[index], 20, 3, constInfo.PREMIUM_PLAYERS_RANKING_LIST[index]["byPos"], 0xFF31A513)
	self.ranking_list_name[index] = ui.MakeTextLineNewPP(self.ranking_list_button[index], 112, 3, constInfo.PREMIUM_PLAYERS_RANKING_LIST[index]["szName"], 0xFF31DEA3)


# uipremiumplayers.py:268 Ranking.BindInterfaceClass
func BindInterfaceClass(p_wndPremiumPlayers):
	self.wndPremiumPlayers = p_wndPremiumPlayers


# uipremiumplayers.py:271 Ranking.AddRank
func AddRank(byPos, szName):
	constInfo.PREMIUM_PLAYERS_RANKING_LIST.append({"byPos": str(byPos), "szName": str(szName)})


# uipremiumplayers.py:274 Ranking.OnRunMouseWheel
func OnRunMouseWheel(nLen):
	if not self.scrollBar.IsShow():
		return

	if nLen > 0 and self.scrollBar:
		self.scrollBar.OnUp()
	else:
		self.scrollBar.OnDown()


# uipremiumplayers.py:283 Ranking.Open
func Open():
	var pos = self.wndPremiumPlayers.GetGlobalPosition()
	self.SetPosition(pos[0] + self.wndPremiumPlayers.GetWidth(), pos[1])
	self.Show()

	self.__LoadRankingListSlot()


# uipremiumplayers.py:290 Ranking.Close
func Close():
	self.Hide()


# uipremiumplayers.py:293 Ranking.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
