# Port of `client/root/uiguild.py` class `GuildWarScoreBoard` (line 388).
extends "res://ui/ui/thin_board.gd"


var allyGuildID = 0
var enemyGuildID = 0
var allyDataDict = {}
var enemyDataDict = {}


# uiguild.py:390 GuildWarScoreBoard.__init__
func _init():
	super._init()
	self.Initialize()


# uiguild.py:397 GuildWarScoreBoard.Initialize
func Initialize():
	self.allyGuildID = 0
	self.enemyGuildID = 0
	self.allyDataDict = {}
	self.enemyDataDict = {}


# uiguild.py:403 GuildWarScoreBoard.Open
func Open(ally_id, enemy_id):
	self.allyGuildID = ally_id
	self.enemyGuildID = enemy_id

	self.SetPosition(10, wndMgr.GetScreenHeight() - 100)

	var mark = ui.MarkBox.new()
	mark.SetParent(self)
	mark.SetIndex(ally_id)
	mark.SetPosition(10, 10 + 18 * 0)
	mark.Show()
	var scoreText = ui.TextLine_.new()
	scoreText.SetParent(self)
	scoreText.SetPosition(30, 10 + 18 * 0)
	scoreText.SetHorizontalAlignLeft()
	scoreText.Show()
	self.allyDataDict["NAME"] = guild.GetGuildName(ally_id)
	self.allyDataDict["SCORE"] = 0
	self.allyDataDict["MEMBER_COUNT"] = -1
	self.allyDataDict["MARK"] = mark
	self.allyDataDict["TEXT"] = scoreText

	mark = ui.MarkBox.new()
	mark.SetParent(self)
	mark.SetIndex(enemy_id)
	mark.SetPosition(10, 10 + 18 * 1)
	mark.Show()
	scoreText = ui.TextLine_.new()
	scoreText.SetParent(self)
	scoreText.SetPosition(30, 10 + 18 * 1)
	scoreText.SetHorizontalAlignLeft()
	scoreText.Show()
	self.enemyDataDict["NAME"] = guild.GetGuildName(enemy_id)
	self.enemyDataDict["SCORE"] = 0
	self.enemyDataDict["MEMBER_COUNT"] = -1
	self.enemyDataDict["MARK"] = mark
	self.enemyDataDict["TEXT"] = scoreText

	self.__RefreshName()
	self.Show()


# uiguild.py:445 GuildWarScoreBoard.__GetDataDict
func __GetDataDict(gid):
	if self.allyGuildID == gid:
		return self.allyDataDict
	if self.enemyGuildID == gid:
		return self.enemyDataDict
	return null


# uiguild.py:453 GuildWarScoreBoard.SetScore
func SetScore(gainGuildID, _opponetGuildID, point):
	var dataDict: Variant = self.__GetDataDict(gainGuildID)
	if not dataDict:
		return
	dataDict["SCORE"] = point
	self.__RefreshName()


# uiguild.py:460 GuildWarScoreBoard.UpdateMemberCount
func UpdateMemberCount(guildID1, memberCount1, guildID2, memberCount2):
	var dataDict1: Variant = self.__GetDataDict(guildID1)
	var dataDict2: Variant = self.__GetDataDict(guildID2)
	if dataDict1:
		dataDict1["MEMBER_COUNT"] = memberCount1
	if dataDict2:
		dataDict2["MEMBER_COUNT"] = memberCount2
	self.__RefreshName()


# uiguild.py:469 GuildWarScoreBoard.__RefreshName
func __RefreshName():
	var nameMaxLen = max(len(str(self.allyDataDict["NAME"])), len(str(self.enemyDataDict["NAME"])))

	if -1 == self.allyDataDict["MEMBER_COUNT"] or -1 == self.enemyDataDict["MEMBER_COUNT"]:
		self.SetSize(30 + nameMaxLen * 6 + 8 * 5, 50)
		self.allyDataDict["TEXT"].SetText("%s %d" % [self.allyDataDict["NAME"], self.allyDataDict["SCORE"]])
		self.enemyDataDict["TEXT"].SetText("%s %d" % [self.enemyDataDict["NAME"], self.enemyDataDict["SCORE"]])
	else:
		self.SetSize(30 + nameMaxLen * 6 + 8 * 5 + 15, 50)
		self.allyDataDict["TEXT"].SetText("%s(%d) %d" % [self.allyDataDict["NAME"], self.allyDataDict["MEMBER_COUNT"], self.allyDataDict["SCORE"]])
		self.enemyDataDict["TEXT"].SetText("%s(%d) %d" % [self.enemyDataDict["NAME"], self.enemyDataDict["MEMBER_COUNT"], self.enemyDataDict["SCORE"]])
