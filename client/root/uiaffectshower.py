import ui
import localeInfo
import chr
import item
import app
import skill
import player
import uiToolTip
import math
import net
import uiCommon
import constInfo
import uicommon
import localeinfo

# WEDDING
class LovePointImage(ui.ExpandedImageBox):

	FILE_PATH = "d:/ymir work/ui/pattern/LovePoint/"
	FILE_DICT = {
		0 : FILE_PATH + "01.dds",
		1 : FILE_PATH + "02.dds",
		2 : FILE_PATH + "02.dds",
		3 : FILE_PATH + "03.dds",
		4 : FILE_PATH + "04.dds",
		5 : FILE_PATH + "05.dds",
	}

	def __init__(self):
		ui.ExpandedImageBox.__init__(self)

		self.loverName = ""
		self.lovePoint = 0

		self.toolTip = uiToolTip.ToolTip(100)
		self.toolTip.HideToolTip()

	def __del__(self):
		ui.ExpandedImageBox.__del__(self)

	def SetLoverInfo(self, name, lovePoint):
		self.loverName = name
		self.lovePoint = lovePoint
		self.__Refresh()

	def OnUpdateLovePoint(self, lovePoint):
		self.lovePoint = lovePoint
		self.__Refresh()

	def __Refresh(self):
		self.lovePoint = max(0, self.lovePoint)
		self.lovePoint = min(100, self.lovePoint)

		if 0 == self.lovePoint:
			loveGrade = 0
		else:
			loveGrade = self.lovePoint / 25 + 1
		fileName = self.FILE_DICT.get(loveGrade, self.FILE_PATH+"00.dds")

		try:
			self.LoadImage(fileName)
		except:
			import dbg
			dbg.TraceError("LovePointImage.SetLoverInfo(lovePoint=%d) - LoadError %s" % (self.lovePoint, fileName))

		self.SetScale(0.9, 0.9)

		self.toolTip.ClearToolTip()
		self.toolTip.SetTitle(self.loverName)
		self.toolTip.AppendTextLine(localeInfo.AFF_LOVE_POINT % (self.lovePoint))
		self.toolTip.ResizeToolTip()

	def OnMouseOverIn(self):
		self.toolTip.ShowToolTip()

	def OnMouseOverOut(self):
		self.toolTip.HideToolTip()
# END_OF_WEDDING

if app.ENABLE_CONQUEROR_LEVEL:
	class SungMaAffectImage(ui.ExpandedImageBox):
		def __init__(self, str, hp, move, immune):
			ui.ExpandedImageBox.__init__(self)

			self.sungmaStr = str
			self.sungmaHp = hp
			self.sungmaMove = move
			self.sungmaImmune = immune

			self.toolTip = uiToolTip.ToolTip(100)
			self.toolTip.HideToolTip()

		def SetSungmaValue(self, str, hp, move, immune):
			self.sungmaStr = str
			self.sungmaHp = hp
			self.sungmaMove = move
			self.sungmaImmune = immune

			self.Refresh()

		def Refresh(self):
			fileName = "d:/ymir work/ui/skill/common/affect/sungma_buff.sub"
			try:
				self.LoadImage(fileName)
			except:
				import dbg
				dbg.TraceError("SungMaAffectImage.SetSungmaValue- LoadError %s" % (fileName))

			self.SetScale(0.9, 0.9)

			self.toolTip.ClearToolTip()

			self.toolTip.AppendSpace(5)
			self.toolTip.AutoAppendTextLine(localeInfo.TOOLTIP_AFFECT_SUNGMA_DESC, self.toolTip.TITLE_COLOR, False)
			self.toolTip.AutoAppendTextLine(localeInfo.TOOLTIP_AFFECT_SUNGMA_STR % (self.sungmaStr), self.toolTip.FONT_COLOR, False)
			self.toolTip.AutoAppendTextLine(localeInfo.TOOLTIP_AFFECT_SUNGMA_HP % (self.sungmaHp), self.toolTip.FONT_COLOR, False)
			self.toolTip.AutoAppendTextLine(localeInfo.TOOLTIP_AFFECT_SUNGMA_MOVE % (self.sungmaMove), self.toolTip.FONT_COLOR, False)
			self.toolTip.AutoAppendTextLine(localeInfo.TOOLTIP_AFFECT_SUNGMA_IMMUNE % (self.sungmaImmune), self.toolTip.FONT_COLOR, False)
			self.toolTip.ResizeToolTip()

		def OnMouseOverIn(self):
			self.toolTip.ShowToolTip()

		def OnMouseOverOut(self):
			self.toolTip.HideToolTip()

class HorseImage(ui.ExpandedImageBox):

	FILE_PATH = "d:/ymir work/ui/pattern/HorseState/"

	FILE_DICT = {
		00 : FILE_PATH+"00.dds",
		01 : FILE_PATH+"00.dds",
		02 : FILE_PATH+"00.dds",
		03 : FILE_PATH+"00.dds",
		10 : FILE_PATH+"10.dds",
		11 : FILE_PATH+"11.dds",
		12 : FILE_PATH+"12.dds",
		13 : FILE_PATH+"13.dds",
		20 : FILE_PATH+"20.dds",
		21 : FILE_PATH+"21.dds",
		22 : FILE_PATH+"22.dds",
		23 : FILE_PATH+"23.dds",
		30 : FILE_PATH+"30.dds",
		31 : FILE_PATH+"31.dds",
		32 : FILE_PATH+"32.dds",
		33 : FILE_PATH+"33.dds",
	}

	def __init__(self):
		ui.ExpandedImageBox.__init__(self)

		#self.textLineList = []
		self.toolTip = uiToolTip.ToolTip(100)
		self.toolTip.HideToolTip()

	def __GetHorseGrade(self, level):
		if 0 == level:
			return 0

		return (level-1)/10 + 1

	def SetState(self, level, health, battery):
		#self.textLineList=[]
		self.toolTip.ClearToolTip()

		if level>0:

			try:
				grade = self.__GetHorseGrade(level)
				self.__AppendText(localeInfo.LEVEL_LIST[grade])
			except IndexError:
				print "HorseImage.SetState(level=%d, health=%d, battery=%d) - Unknown Index" % (level, health, battery)
				return

			try:
				healthName=localeInfo.HEALTH_LIST[health]
				if len(healthName)>0:
					self.__AppendText(healthName)
			except IndexError:
				print "HorseImage.SetState(level=%d, health=%d, battery=%d) - Unknown Index" % (level, health, battery)
				return

			if health>0:
				if battery==0:
					self.__AppendText(localeInfo.NEEFD_REST)

			try:
				fileName=self.FILE_DICT[health*10+battery]
			except KeyError:
				print "HorseImage.SetState(level=%d, health=%d, battery=%d) - KeyError" % (level, health, battery)

			try:
				self.LoadImage(fileName)
			except:
				print "HorseImage.SetState(level=%d, health=%d, battery=%d) - LoadError %s" % (level, health, battery, fileName)

		self.SetScale(0.9, 0.9)

	def __AppendText(self, text):

		self.toolTip.AppendTextLine(text)
		self.toolTip.ResizeToolTip()

		#x=self.GetWidth()/2
		#textLine = ui.TextLine()
		#textLine.SetParent(self)
		#textLine.SetSize(0, 0)
		#textLine.SetOutline()
		#textLine.Hide()
		#textLine.SetPosition(x, 40+len(self.textLineList)*16)
		#textLine.SetText(text)
		#self.textLineList.append(textLine)

	def OnMouseOverIn(self):
		#for textLine in self.textLineList:
		#	textLine.Show()

		self.toolTip.ShowToolTip()

	def OnMouseOverOut(self):
		#for textLine in self.textLineList:
		#	textLine.Hide()

		self.toolTip.HideToolTip()


# AUTO_POTION
class AutoPotionImage(ui.ExpandedImageBox):

	FILE_PATH_HP = "d:/ymir work/ui/pattern/auto_hpgauge/"
	FILE_PATH_SP = "d:/ymir work/ui/pattern/auto_spgauge/"

	def __init__(self):
		ui.ExpandedImageBox.__init__(self)

		self.loverName = ""
		self.lovePoint = 0
		self.potionType = player.AUTO_POTION_TYPE_HP
		self.filePath = ""

		self.toolTip = uiToolTip.ToolTip(100)
		self.toolTip.HideToolTip()

	def __del__(self):
		ui.ExpandedImageBox.__del__(self)

	def SetPotionType(self, type):
		self.potionType = type

		if player.AUTO_POTION_TYPE_HP == type:
			self.filePath = self.FILE_PATH_HP
		elif player.AUTO_POTION_TYPE_SP == type:
			self.filePath = self.FILE_PATH_SP


	def OnUpdateAutoPotionImage(self):
		self.__Refresh()

	def __Refresh(self):
		print "__Refresh"

		isActivated, currentAmount, totalAmount, slotIndex = player.GetAutoPotionInfo(self.potionType)

		amountPercent = (float(currentAmount) / totalAmount) * 100.0
		grade = math.ceil(amountPercent / 20)

		if 5.0 > amountPercent:
			grade = 0

		if 80.0 < amountPercent:
			grade = 4
			if 90.0 < amountPercent:
				grade = 5

		fmt = self.filePath + "%.2d.dds"
		fileName = fmt % grade

		print self.potionType, amountPercent, fileName

		try:
			self.LoadImage(fileName)
		except:
			import dbg
			dbg.TraceError("AutoPotionImage.__Refresh(potionType=%d) - LoadError %s" % (self.potionType, fileName))

		self.SetScale(0.9, 0.9)

		self.toolTip.ClearToolTip()

		if player.AUTO_POTION_TYPE_HP == type:
			self.toolTip.SetTitle(localeInfo.TOOLTIP_AUTO_POTION_HP)
		else:
			self.toolTip.SetTitle(localeInfo.TOOLTIP_AUTO_POTION_SP)

		self.toolTip.AppendTextLine(localeInfo.TOOLTIP_AUTO_POTION_REST	% (amountPercent))
		self.toolTip.ResizeToolTip()

	def OnMouseOverIn(self):
		self.toolTip.ShowToolTip()

	def OnMouseOverOut(self):
		self.toolTip.HideToolTip()
# END_OF_AUTO_POTION


if app.ENABLE_MULTIFARM_BLOCK:
	class MultiFarmImage(ui.ExpandedImageBox):
		def __del__(self):
			ui.ExpandedImageBox.__del__(self)

		def Destroy(self):
			self.multiFarmStatus = 0
			self.players = []

		def __init__(self):
			ui.ExpandedImageBox.__init__(self)
			self.Destroy()

		def SetMultiFarmInfo(self, multiFarmStatus):
			self.multiFarmStatus = multiFarmStatus
			if multiFarmStatus:
				self.LoadImage("d:/ymir work/ui/game/farm/can_farm.tga")
			else:
				self.LoadImage("d:/ymir work/ui/game/farm/cant_farm.tga")

		def OnMouseOverIn(self):
			interface = constInfo.GetInterfaceInstance()
			if interface != None:
				if interface.tooltipItem:
					interface.tooltipItem.ClearToolTip()
					interface.tooltipItem.AutoAppendTextLine("|cffF1E6C0"+localeInfo.MULTI_FARM_TITLE, centerAlign = False)
					interface.tooltipItem.AppendSpace(5)
					interface.tooltipItem.AutoAppendTextLine(localeInfo.MULTI_FARM_TEXT, centerAlign = False)
					interface.tooltipItem.AppendSpace(5)
					for name in self.players:
						interface.tooltipItem.AutoAppendTextLine("|cffF1E6C0"+name, centerAlign = False)
						interface.tooltipItem.AppendSpace(5)
					interface.tooltipItem.ShowToolTip()

		def OnMouseOverOut(self):
			interface = constInfo.GetInterfaceInstance()
			if interface != None:
				if interface.tooltipItem:
					interface.tooltipItem.HideToolTip()




class AffectImage(ui.ExpandedImageBox):

	def __init__(self):
		ui.ExpandedImageBox.__init__(self)

		self.toolTip = uiToolTip.ToolTip()
		self.toolTip.HideToolTip()
		self.isSkillAffect = True
		self.description = None
		self.endTime = 0
		self.affect = None
		self.isClocked = True

	def SetAffect(self, affect):
		self.affect = affect

	def GetAffect(self):
		return self.affect

	def FormatTime(self, time):
		text = ""

		d = time // (24 * 3600)
		time = time % (24 * 3600)
		h = time // 3600
		time %= 3600
		m = time // 60
		time %= 60
		s = time

		if d:
			text += "%dz " % d
		if text or h:
			text += "%do " % h
		if text or m:
			text += "%dm " % m
		if text or s:
			text += "%ds " % s

		return text[:-1]

	def SetToolTipText(self, text, x = 0, y = -19):
		self.toolTip.ClearToolTip()
		self.toolTip.AppendSpace(-5)
		self.toolTip.AppendDescription(text, 26)

	def SetDescription(self, description):
		self.description = description
		self.__UpdateDescription2()

	def SetDuration(self, duration):
		self.endTime = 0
		if duration > 0:
			self.endTime = app.GetGlobalTimeStamp() + duration
			leftTime = self.FormatTime(self.endTime - app.GetGlobalTimeStamp())
			self.toolTip.AppendTextLine("(%s : %s)" % (localeInfo.LEFT_TIME, leftTime))
			self.toolTip.ResizeToolTip()

	def UpdateAutoPotionDescription(self):
		potionType = player.AUTO_POTION_TYPE_HP if self.affect == chr.NEW_AFFECT_AUTO_HP_RECOVERY\
			else player.AUTO_POTION_TYPE_SP
		isActivated, currentAmount, totalAmount, slotIndex = player.GetAutoPotionInfo(potionType)

		try:
			amountPercent = (float(currentAmount) / totalAmount) * 100.0
		except:
			amountPercent = 100.0

		self.toolTip.childrenList[-1].SetText(self.description % amountPercent)

	def SetClock(self, isClocked):
		self.isClocked = isClocked
		self.SetDescription(self.description)

	def UpdateDescription(self):
		if not self.isClocked:
			return
	
		if not self.description:
			return
			
		if self.endTime > 0:
			leftTime = self.FormatTime(self.endTime - app.GetGlobalTimeStamp())

			self.toolTip.childrenList[-1].SetText("(%s : %s)" % (localeInfo.LEFT_TIME, leftTime))

	def __UpdateDescription2(self):
		if not self.description:
			return

		toolTip = self.description
		self.SetToolTipText(toolTip, 0, 40)


	def SetSkillAffectFlag(self, flag):
		self.isSkillAffect = flag

	def IsSkillAffect(self):
		return self.isSkillAffect

	def OnMouseOverIn(self):
		self.toolTip.ShowToolTip()

	def OnMouseOverOut(self):
		self.toolTip.HideToolTip()

class AffectShower(ui.Window):

	MALL_DESC_IDX_START = 1000
	IMAGE_STEP = 25
	BLEND_IDX_START = 2000
	WATER_IDX_START = 2200
	AFFECT_MAX_NUM = 32

	INFINITE_AFFECT_DURATION = 0x1FFFFFFF
	
	if app.RENEWAL_PICKUP_AFFECT:
		pickupQuestionDialog = None

	AFFECT_DATA_DICT =	{
			chr.AFFECT_POISON : (localeInfo.SKILL_TOXICDIE, "d:/ymir work/ui/skill/common/affect/poison.sub"),
			chr.AFFECT_SLOW : (localeInfo.SKILL_SLOW, "d:/ymir work/ui/skill/common/affect/slow.sub"),
			chr.AFFECT_STUN : (localeInfo.SKILL_STUN, "d:/ymir work/ui/skill/common/affect/stun.sub"),
			chr.AFFECT_GEOMGYEONG : (localeInfo.SKILL_GEOMGYEONG, "d:/ymir work/ui/game/affshower/1_skill.tga",),
			chr.AFFECT_JEONGWI : (localeInfo.SKILL_JEONGWI, "d:/ymir work/ui/game/affshower/2_skill.tga",),
			chr.AFFECT_CHEONGEUN : (localeInfo.SKILL_CHEONGEUN, "d:/ymir work/ui/game/affshower/3_skill.tga",),
			chr.AFFECT_FALLEN_CHEONGEUN : (localeInfo.SKILL_CHEONGEUN, "d:/ymir work/ui/game/affshower/3_skill.tga",),
			chr.AFFECT_GYEONGGONG : (localeInfo.SKILL_GYEONGGONG, "d:/ymir work/ui/game/affshower/4_skill.tga",),
			chr.AFFECT_EUNHYEONG : (localeInfo.SKILL_EUNHYEONG, "d:/ymir work/ui/game/affshower/5_skill.tga",),
			chr.AFFECT_GONGPO : (localeInfo.SKILL_GONGPO, "d:/ymir work/ui/game/affshower/6_skill.tga",),
			chr.AFFECT_MUYEONG : (localeInfo.SKILL_MUYEONG, "d:/ymir work/ui/game/affshower/7_skill.tga",),
			chr.AFFECT_HEUKSIN : (localeInfo.SKILL_HEUKSIN, "d:/ymir work/ui/game/affshower/8_skill.tga",),
			chr.AFFECT_GWIGEOM : (localeInfo.SKILL_GWIGEOM, "d:/ymir work/ui/game/affshower/9_skill.tga",),
			chr.AFFECT_JUMAGAP : (localeInfo.SKILL_JUMAGAP, "d:/ymir work/ui/game/affshower/10_skill.tga",),
			chr.AFFECT_PABEOP : (localeInfo.SKILL_PABEOP, "d:/ymir work/ui/game/affshower/11_skill.tga",),
			chr.AFFECT_JEUNGRYEOK : (localeInfo.SKILL_JEUNGRYEOK, "d:/ymir work/ui/game/affshower/12_skill.tga",),
			chr.AFFECT_GICHEON : (localeInfo.SKILL_GICHEON, "d:/ymir work/ui/game/affshower/13_skill.tga",),
			chr.AFFECT_BOHO : (localeInfo.SKILL_BOHO, "d:/ymir work/ui/game/affshower/14_skill.tga",),
			chr.AFFECT_KWAESOK : (localeInfo.SKILL_KWAESOK, "d:/ymir work/ui/game/affshower/15_skill.tga",),
			chr.AFFECT_HOSIN : (localeInfo.SKILL_HOSIN, "d:/ymir work/ui/game/affshower/16_skill.tga",),
			28 : (localeInfo.SKILL_FIRE, "d:/ymir work/ui/skill/sura/hwayeom_03.sub",),
			chr.AFFECT_CHINA_FIREWORK : (localeInfo.SKILL_POWERFUL_STRIKE, "icon/item/50107.tga",),
			chr.AFFECT_ATT_SPEED_POTION : (localeInfo.SKILL_INC_ATKSPD, "d:/ymir work/ui/game/affshower/27102.tga"),
			chr.AFFECT_MOV_SPEED_POTION : (localeInfo.SKILL_INC_MOVSPD, "d:/ymir work/ui/game/affshower/27105.tga"),
			chr.AFFECT_FISH_MIND : (localeInfo.SKILL_FISHMIND, "d:/ymir work/ui/game/affshower/27610.tga"),
			chr.NEW_AFFECT_EXP_BONUS : (localeInfo.TOOLTIP_MALL_EXPBONUS_STATIC, "d:/ymir work/ui/game/affshower/70005.tga",),
			chr.NEW_AFFECT_ITEM_BONUS : (localeInfo.TOOLTIP_MALL_ITEMBONUS_STATIC, "d:/ymir work/ui/game/affshower/70043.tga",),
			chr.NEW_AFFECT_SAFEBOX : (localeInfo.TOOLTIP_MALL_SAFEBOX, "d:/ymir work/ui/game/affshower/71009.tga",),
			chr.NEW_AFFECT_AUTOLOOT : (localeInfo.TOOLTIP_MALL_AUTOLOOT, "d:/ymir work/ui/game/affshower/70002.tga",),
			chr.NEW_AFFECT_FISH_MIND : (localeInfo.TOOLTIP_MALL_FISH_MIND, "d:/ymir work/ui/game/affshower/27610.tga",),
			chr.NEW_AFFECT_MARRIAGE_FAST : (localeInfo.TOOLTIP_MALL_MARRIAGE_FAST, "d:/ymir work/ui/game/affshower/71068.tga",),
			chr.NEW_AFFECT_GOLD_BONUS : (localeInfo.TOOLTIP_MALL_GOLDBONUS_STATIC, "d:/ymir work/ui/game/affshower/71017.tga",),
			chr.NEW_AFFECT_NO_DEATH_PENALTY : (localeInfo.TOOLTIP_APPLY_NO_DEATH_PENALTY, "d:/ymir work/ui/game/affshower/71004.tga"),
			chr.NEW_AFFECT_SKILL_BOOK_BONUS : (localeInfo.TOOLTIP_APPLY_SKILL_BOOK_BONUS, "d:/ymir work/ui/game/affshower/71094.tga"),
			chr.NEW_AFFECT_SKILL_BOOK_NO_DELAY : (localeInfo.TOOLTIP_APPLY_SKILL_BOOK_NO_DELAY, "d:/ymir work/ui/game/affshower/71001.tga"),
			chr.NEW_AFFECT_AUTO_HP_RECOVERY : (localeInfo.TOOLTIP_AUTO_POTION_REST, "d:/ymir work/ui/game/affshower/72725.tga"),
			chr.NEW_AFFECT_AUTO_SP_RECOVERY : (localeInfo.TOOLTIP_AUTO_POTION_REST, "d:/ymir work/ui/game/affshower/72729.tga"),
			MALL_DESC_IDX_START+player.POINT_MALL_ATTBONUS : (localeInfo.TOOLTIP_MALL_ATTBONUS_STATIC, "d:/ymir work/ui/game/affshower/71028.tga",),
			MALL_DESC_IDX_START+player.POINT_MALL_DEFBONUS : (localeInfo.TOOLTIP_MALL_DEFBONUS_STATIC, "d:/ymir work/ui/game/affshower/71030.tga",),
			MALL_DESC_IDX_START+player.POINT_MALL_EXPBONUS : (localeInfo.TOOLTIP_MALL_EXPBONUS, "d:/ymir work/ui/game/affshower/70005.tga",),
			MALL_DESC_IDX_START+player.POINT_MALL_ITEMBONUS : (localeInfo.TOOLTIP_MALL_ITEMBONUS, "d:/ymir work/ui/game/affshower/70043.tga",),
			MALL_DESC_IDX_START+player.POINT_MALL_GOLDBONUS : (localeInfo.TOOLTIP_MALL_GOLDBONUS, "d:/ymir work/ui/game/affshower/71017.tga",),
			MALL_DESC_IDX_START+player.POINT_CRITICAL_PCT : (localeInfo.TOOLTIP_APPLY_CRITICAL_PCT,"d:/ymir work/ui/game/affshower/71044.tga"),
			MALL_DESC_IDX_START+player.POINT_PENETRATE_PCT : (localeInfo.TOOLTIP_APPLY_PENETRATE_PCT, "d:/ymir work/ui/game/affshower/71045.tga"),
			MALL_DESC_IDX_START+player.POINT_MAX_HP_PCT : (localeInfo.TOOLTIP_MAX_HP_PCT, "d:/ymir work/ui/game/affshower/71027.tga"),
			MALL_DESC_IDX_START+player.POINT_MAX_SP_PCT : (localeInfo.TOOLTIP_MAX_SP_PCT, "d:/ymir work/ui/game/affshower/71029.tga"),
			BLEND_IDX_START + 40 : ( localeInfo.TOOLTIP_APPLY_CRITICAL_PCT,	"d:/ymir work/ui/game/affshower/50821.tga",),
			BLEND_IDX_START + 41 : ( localeInfo.TOOLTIP_APPLY_PENETRATE_PCT,	"d:/ymir work/ui/game/affshower/50822.tga",),
			BLEND_IDX_START + 17 : ( localeInfo.TOOLTIP_ATT_SPEED,				"d:/ymir work/ui/game/affshower/50823.tga",),
			BLEND_IDX_START + 77 : ( localeInfo.TOOLTIP_RESIST_MAGIC,			"d:/ymir work/ui/game/affshower/50824.tga",),
			BLEND_IDX_START + 95 : ( localeInfo.TOOLTIP_ATT_GRADE,				"d:/ymir work/ui/game/affshower/50825.tga",),
			BLEND_IDX_START + 96 : ( localeInfo.TOOLTIP_DEF_GRADE,				"d:/ymir work/ui/game/affshower/50826.tga",),
			BLEND_IDX_START + 41 : ( localeInfo.TOOLTIP_APPLY_PENETRATE_PCT,	"d:/ymir work/ui/game/affshower/50822.tga",),
			WATER_IDX_START + 41 : ( localeInfo.TOOLTIP_APPLY_PENETRATE_PCT,	"d:/ymir work/ui/game/affshower/50813.tga",),
			WATER_IDX_START + 40 : ( localeInfo.TOOLTIP_APPLY_CRITICAL_PCT,		"d:/ymir work/ui/game/affshower/50814.tga",),
			WATER_IDX_START + 95 : ( localeInfo.TOOLTIP_ATT_GRADE,				"d:/ymir work/ui/game/affshower/50817.tga",),
			WATER_IDX_START + 96 : ( localeInfo.TOOLTIP_DEF_GRADE,				"d:/ymir work/ui/game/affshower/50818.tga",),
			WATER_IDX_START + 77 : ( localeInfo.TOOLTIP_MAGIC_DEF_GRADE,		"d:/ymir work/ui/game/affshower/50819.tga",),
			WATER_IDX_START + 17 : ( localeInfo.TOOLTIP_ATT_SPEED,				"d:/ymir work/ui/game/affshower/50820.tga",),
	}
	
	if app.RENEWAL_PICKUP_AFFECT:
		AFFECT_DATA_DICT[chr.NEW_AFFECT_PICKUP_ENABLE] =  (localeInfo.NEW_AFFECT_PICKUP_ENABLE, "icon/affectshower/pickup_active.tga")
		AFFECT_DATA_DICT[chr.NEW_AFFECT_PICKUP_DEACTIVE] =  (localeInfo.NEW_AFFECT_PICKUP_DEACTIVE, "icon/affectshower/pickup_deactive.tga")
	
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		AFFECT_DATA_DICT[chr.NEW_AFFECT_DRAGON_SOUL_DECK1] = (localeInfo.TOOLTIP_DRAGON_SOUL_DECK1, "d:/ymir work/ui/game/affshower/dragonsoul.tga")
		AFFECT_DATA_DICT[chr.NEW_AFFECT_DRAGON_SOUL_DECK2] = (localeInfo.TOOLTIP_DRAGON_SOUL_DECK2, "d:/ymir work/ui/game/affshower/dragonsoul.tga")

	if app.ENABLE_AFFECT_RENEWAL:
		AFFECT_DATA_DICT[chr.AFFECT_BLEND_POTION_1] = (localeInfo.TOOLTIP_AFFECT_BLEND_POTION_1, "d:/ymir work/ui/game/affshower/50821.tga")
		AFFECT_DATA_DICT[chr.AFFECT_BLEND_POTION_2] = (localeInfo.TOOLTIP_AFFECT_BLEND_POTION_2, "d:/ymir work/ui/game/affshower/50822.tga")
		AFFECT_DATA_DICT[chr.AFFECT_BLEND_POTION_3] = (localeInfo.TOOLTIP_AFFECT_BLEND_POTION_3, "d:/ymir work/ui/game/affshower/50823.tga")
		AFFECT_DATA_DICT[chr.AFFECT_BLEND_POTION_4] = (localeInfo.TOOLTIP_AFFECT_BLEND_POTION_4, "d:/ymir work/ui/game/affshower/50824.tga")
		AFFECT_DATA_DICT[chr.AFFECT_BLEND_POTION_5] = (localeInfo.TOOLTIP_AFFECT_BLEND_POTION_5, "d:/ymir work/ui/game/affshower/50825.tga")
		AFFECT_DATA_DICT[chr.AFFECT_BLEND_POTION_6] = (localeInfo.TOOLTIP_AFFECT_BLEND_POTION_6, "d:/ymir work/ui/game/affshower/50826.tga")
		AFFECT_DATA_DICT[chr.AFFECT_BLEND_POTION_7] = (localeInfo.TOOLTIP_AFFECT_BLEND_POTION_7, "d:/ymir work/ui/game/affshower/50831.tga")
		AFFECT_DATA_DICT[chr.AFFECT_ENERGY] = (localeInfo.TOOLTIP_AFFECT_ENERGY, "d:/ymir work/ui/game/affshower/energy.tga")

		AFFECT_DATA_DICT[chr.AFFECT_DRAGON_GOD_1] = (localeInfo.TOOLTIP_AFFECT_DRAGON_GOD_1, "d:/ymir work/ui/game/affshower/71027.tga")
		AFFECT_DATA_DICT[chr.AFFECT_DRAGON_GOD_2] = (localeInfo.TOOLTIP_AFFECT_DRAGON_GOD_2, "d:/ymir work/ui/game/affshower/71028.tga")
		AFFECT_DATA_DICT[chr.AFFECT_DRAGON_GOD_3] = (localeInfo.TOOLTIP_AFFECT_DRAGON_GOD_3, "d:/ymir work/ui/game/affshower/71029.tga")
		AFFECT_DATA_DICT[chr.AFFECT_DRAGON_GOD_4] = (localeInfo.TOOLTIP_AFFECT_DRAGON_GOD_4, "d:/ymir work/ui/game/affshower/71030.tga")
		AFFECT_DATA_DICT[chr.AFFECT_CRITICAL] = (localeInfo.TOOLTIP_AFFECT_CRITICAL, "d:/ymir work/ui/game/affshower/71044.tga")
		AFFECT_DATA_DICT[chr.AFFECT_PENETRATE] = (localeInfo.TOOLTIP_AFFECT_PENETRATE, "d:/ymir work/ui/game/affshower/71045.tga")
		AFFECT_DATA_DICT[chr.AFFECT_ATTACK_SPEED] = (localeInfo.TOOLTIP_AFFECT_ATTACK_SPEED, "d:/ymir work/ui/game/affshower/27102.tga")
		AFFECT_DATA_DICT[chr.AFFECT_MOVE_SPEED] = (localeInfo.TOOLTIP_AFFECT_MOVE_SPEED, "d:/ymir work/ui/game/affshower/27105.tga")
		AFFECT_DATA_DICT[chr.AFFECT_WIND_SHOES] = (localeInfo.TOOLTIP_AFFECT_WIND_SHOES, "d:/ymir work/ui/game/affshower/72701.tga")

	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		AFFECT_DATA_DICT[chr.NEW_AFFECT_PREMIUM_PRIVATE_SHOP] = (localeInfo.TOOLTIP_AFFECT_PREMIUM_PRIVATE_SHOP, "d:/ymir work/ui/skill/common/affect/premium_private_shop.sub")

	if app.ENABLE_MULTIFARM_BLOCK:
		AFFECT_DATA_DICT[chr.NEW_AFFECT_MULTI_FARM] =  (localeInfo.MULTI_FARM_PREMIUM_EFFECT, "d:/ymir work/ui/game/farm/can_farm_premimum.tga")

	if app.ENABLE_WORLD_BOSS_EVENT:
		AFFECT_DATA_DICT[chr.NEW_AFFECT_WORLD_BOSS_REWARD] = (localeInfo.TOOLTIP_AFFECT_WORLD_BOSS_REWARD, "d:/ymir work/ui/skill/common/affect/world_boss_reward_buff.sub")
		AFFECT_DATA_DICT[chr.NEW_AFFECT_WORLD_BOSS_DAILY_REWARD] = (localeInfo.TOOLTIP_AFFECT_WORLD_BOSS_DAILY_REWARD, "d:/ymir work/ui/skill/common/affect/world_boss_reward_buff.sub")

	def __init__(self):
		ui.Window.__init__(self)

		self.serverPlayTime=0
		self.clientPlayTime=0

		self.lastUpdateTime=0
		self.affectImageDict={}
		if app.ENABLE_CONQUEROR_LEVEL:
			self.sungmaImage = None
		if app.ENABLE_MULTIFARM_BLOCK:
			self.multiFarmBlockDialog=None
			self.farmStatusImage=None
		self.horseImage=None
		self.lovePointImage=None
		self.autoPotionImageHP = AutoPotionImage()
		self.autoPotionImageSP = AutoPotionImage()
		self.SetPosition(7, 10)
		self.Show()

		if app.__NEW_SET_BONUS__:
			self.setBonusImage=NewSetBonus(self)


	if app.__NEW_SET_BONUS__:
		def CheckSetBonus(self):
			if self.setBonusImage.IsCanShow():
				self.setBonusImage.Show()
			else:
				self.setBonusImage.Hide()


	def ClearAllAffects(self):
		self.horseImage=None
		self.lovePointImage=None
		if app.__NEW_SET_BONUS__:
			self.setBonusImage=None
		self.affectImageDict={}
		if app.ENABLE_CONQUEROR_LEVEL:
			self.sungmaImage = None
		if app.ENABLE_MULTIFARM_BLOCK:
			self.multiFarmBlockDialog=None
			self.farmStatusImage=None
		self.__ArrangeImageList()

	def ClearAffects(self): ## ��ų ����Ʈ�� ���۴ϴ�.
		self.living_affectImageDict={}
		for key, image in self.affectImageDict.items():
			if not image.IsSkillAffect():
				self.living_affectImageDict[key] = image
		self.affectImageDict = self.living_affectImageDict
		self.__ArrangeImageList()

	def BINARY_NEW_AddAffect(self, type, pointIdx, value, duration):

		print "BINARY_NEW_AddAffect", type, pointIdx, value, duration

		if app.ENABLE_AFFECT_RENEWAL:
			if type < 500 and\
				not type == chr.AFFECT_BLEND_POTION_1 and\
				not type == chr.AFFECT_BLEND_POTION_2 and\
				not type == chr.AFFECT_BLEND_POTION_3 and\
				not type == chr.AFFECT_BLEND_POTION_4 and\
				not type == chr.AFFECT_BLEND_POTION_5 and\
				not type == chr.AFFECT_BLEND_POTION_6 and\
				not type == chr.AFFECT_BLEND_POTION_7 and\
				not type == chr.AFFECT_ENERGY and\
				not type == chr.AFFECT_DRAGON_GOD_1 and\
				not type == chr.AFFECT_DRAGON_GOD_2 and\
				not type == chr.AFFECT_DRAGON_GOD_3 and\
				not type == chr.AFFECT_DRAGON_GOD_4 and\
				not type == chr.AFFECT_CRITICAL and\
				not type == chr.AFFECT_PENETRATE and\
				not type == chr.AFFECT_ATTACK_SPEED and\
				not type == chr.AFFECT_MOVE_SPEED and\
				not type == chr.AFFECT_WIND_SHOES:

				return
		else:
			if type < 500:
				return

		if type == chr.NEW_AFFECT_MALL:
			affect = self.MALL_DESC_IDX_START + pointIdx
		elif type == 531:
			affect = self.BLEND_IDX_START + pointIdx
		elif type == 516:
			affect = self.WATER_IDX_START + pointIdx
		else:
			affect = type

		if self.affectImageDict.has_key(affect):
			return

		if not self.AFFECT_DATA_DICT.has_key(affect):
			return

		## ����� ��ȣ, ������ ������ Duration �� 0 ���� �����Ѵ�.
		if affect == chr.NEW_AFFECT_NO_DEATH_PENALTY or\
		   affect == chr.NEW_AFFECT_SKILL_BOOK_BONUS or\
		   affect == chr.NEW_AFFECT_AUTO_SP_RECOVERY or\
		   affect == chr.NEW_AFFECT_AUTO_HP_RECOVERY or\
		   affect == chr.NEW_AFFECT_SKILL_BOOK_NO_DELAY:
			duration = 0

		affectData = self.AFFECT_DATA_DICT[affect]
		description = affectData[0]
		filename = affectData[1]

		if pointIdx == player.POINT_MALL_ITEMBONUS or\
		   pointIdx == player.POINT_MALL_GOLDBONUS:
			value = 1 + float(value) / 100.0

		trashValue = 123
		#if affect == chr.NEW_AFFECT_AUTO_SP_RECOVERY or affect == chr.NEW_AFFECT_AUTO_HP_RECOVERY:
		if trashValue == 1:
			try:
				#image = AutoPotionImage()
				#image.SetParent(self)
				image = None

				if affect == chr.NEW_AFFECT_AUTO_SP_RECOVERY:
					image.SetPotionType(player.AUTO_POTION_TYPE_SP)
					image = self.autoPotionImageSP
					#self.autoPotionImageSP = image;
				else:
					image.SetPotionType(player.AUTO_POTION_TYPE_HP)
					image = self.autoPotionImageHP
					#self.autoPotionImageHP = image;

				image.SetParent(self)
				image.Show()
				image.OnUpdateAutoPotionImage()

				self.affectImageDict[affect] = image
				self.__ArrangeImageList()

			except Exception, e:
				print "except Aff auto potion affect ", e
				pass

		else:
			if affect != chr.NEW_AFFECT_AUTO_SP_RECOVERY and affect != chr.NEW_AFFECT_AUTO_HP_RECOVERY:
				description = description(float(value))
				
			try:
				print "Add affect %s" % affect
				image = AffectImage()
				image.SetParent(self)
				image.LoadImage(filename)
				image.SetDescription(description)
				image.SetDuration(duration)
				image.SetAffect(affect)
				if affect == chr.NEW_AFFECT_EXP_BONUS_EURO_FREE or\
					affect == chr.NEW_AFFECT_EXP_BONUS_EURO_FREE_UNDER_15 or\
					self.INFINITE_AFFECT_DURATION < duration:
					image.SetClock(False)
					image.UpdateDescription()
				elif affect == chr.NEW_AFFECT_AUTO_SP_RECOVERY or affect == chr.NEW_AFFECT_AUTO_HP_RECOVERY:
					image.UpdateAutoPotionDescription()
				else:
					image.UpdateDescription()

				if affect == chr.NEW_AFFECT_DRAGON_SOUL_DECK1 or affect == chr.NEW_AFFECT_DRAGON_SOUL_DECK2:
					image.SetScale(0.9, 0.9)
				else:
					image.SetScale(0.9, 0.9)
				image.SetSkillAffectFlag(False)
				image.Show()
				self.affectImageDict[affect] = image
				self.__ArrangeImageList()
			except Exception, e:
				print "except Aff affect ", e
				pass
				
		if app.RENEWAL_PICKUP_AFFECT:
			if affect == chr.NEW_AFFECT_PICKUP_ENABLE or affect == chr.NEW_AFFECT_PICKUP_DEACTIVE:
				image.SetEvent(ui.__mem_func__(self.__OnClickPickup),"mouse_click", affect)
				

	if app.RENEWAL_PICKUP_AFFECT:
		def OnChangePickup(self, answer):
			if not self.pickupQuestionDialog:
				return
			if answer:
				net.SendChatPacket("/pickup_affect")
			self.pickupQuestionDialog.Close()
			self.pickupQuestionDialog = None
            
		def __OnClickPickup(self, emptyArg, affect):
			if self.pickupQuestionDialog:
				self.pickupQuestionDialog.Close()
			pickupQuestionDialog = uiCommon.QuestionDialog()

			if affect == chr.NEW_AFFECT_PICKUP_ENABLE:
				pickupQuestionDialog.SetText(localeInfo.PICKUP_DEACTIVE_DIALOG)
			elif affect == chr.NEW_AFFECT_PICKUP_DEACTIVE:
				pickupQuestionDialog.SetText(localeInfo.PICKUP_ACTIVE_DIALOG)

			pickupQuestionDialog.SetAcceptEvent(lambda arg = True: self.OnChangePickup(arg))
			pickupQuestionDialog.SetCancelEvent(lambda arg = False: self.OnChangePickup(arg))
			pickupQuestionDialog.Open()
			self.pickupQuestionDialog = pickupQuestionDialog




	def BINARY_NEW_RemoveAffect(self, type, pointIdx):
		if type == chr.NEW_AFFECT_MALL:
			affect = self.MALL_DESC_IDX_START + pointIdx
		elif type == 531:
			affect = self.BLEND_IDX_START + pointIdx
		elif type == 516:
			affect = self.WATER_IDX_START + pointIdx
		else:
			affect = type

		print "Remove Affect %s %s" % ( type , pointIdx )
		self.__RemoveAffect(affect)
		self.__ArrangeImageList()

	def SetAffect(self, affect):
		self.__AppendAffect(affect)
		self.__ArrangeImageList()

	def ResetAffect(self, affect):
		self.__RemoveAffect(affect)
		self.__ArrangeImageList()

	def SetLoverInfo(self, name, lovePoint):
		image = LovePointImage()
		image.SetParent(self)
		image.SetLoverInfo(name, lovePoint)
		self.lovePointImage = image
		self.__ArrangeImageList()


	if app.ENABLE_MULTIFARM_BLOCK:
		def SetMultiFarmPlayer(self, playerName):
			if self.farmStatusImage:
				self.farmStatusImage.players.append(playerName)

		def __OnClickMultiFarm(self, emptyArg):
			multiFarmBlockDialog = uicommon.QuestionDialog()
			if self.farmStatusImage.multiFarmStatus:
				multiFarmBlockDialog.SetText(localeinfo.MULTI_FARM_DEACTIVE_TEXT)
			else:
				multiFarmBlockDialog.SetText(localeinfo.MULTI_FARM_ACTIVE_TEXT)
			multiFarmBlockDialog.SetAcceptEvent(lambda arg = True: self.OnCloseMultiFarm(arg))
			multiFarmBlockDialog.SetCancelEvent(lambda arg = False: self.OnCloseMultiFarm(arg))
			multiFarmBlockDialog.Open()
			self.multiFarmBlockDialog = multiFarmBlockDialog

		def OnCloseMultiFarm(self, answer):
			if not self.multiFarmBlockDialog:
				return
			if answer:
				net.SendChatPacket("/multi_farm")
			self.multiFarmBlockDialog.Close()
			self.multiFarmBlockDialog = None

		def SetMultiFarmInfo(self, farmStatus):
			image = MultiFarmImage()
			image.SetParent(self)
			image.SetMultiFarmInfo(farmStatus)
			image.SetEvent(ui.__mem_func__(self.__OnClickMultiFarm),"mouse_click")
			image.Show()
			self.farmStatusImage = image
			self.__ArrangeImageList()



	def ShowLoverState(self):
		if self.lovePointImage:
			self.lovePointImage.Show()
			self.__ArrangeImageList()

	def HideLoverState(self):
		if self.lovePointImage:
			self.lovePointImage.Hide()
			self.__ArrangeImageList()

	def ClearLoverState(self):
		self.lovePointImage = None
		self.__ArrangeImageList()

	def OnUpdateLovePoint(self, lovePoint):
		if self.lovePointImage:
			self.lovePointImage.OnUpdateLovePoint(lovePoint)

	def SetHorseState(self, level, health, battery):
		if level==0:
			self.horseImage=None
		else:
			image = HorseImage()
			image.SetParent(self)
			image.SetState(level, health, battery)
			image.Show()

			self.horseImage=image
			self.__ArrangeImageList()

	def SetPlayTime(self, playTime):
		self.serverPlayTime = playTime
		self.clientPlayTime = app.GetTime()

		if localeInfo.IsVIETNAM():
			image = PlayTimeImage()
			image.SetParent(self)
			image.SetPlayTime(playTime)
			image.Show()

			self.playTimeImage=image
			self.__ArrangeImageList()

	if app.ENABLE_CONQUEROR_LEVEL:
		def SetSungMaAffectImage(self, str, hp, move, immune):
			image = SungMaAffectImage(str, hp, move, immune)
			image.SetParent(self)
			image.SetSungmaValue(str, hp, move, immune)
			image.Show()

			self.sungmaImage = image
			self.__ArrangeImageList()

	def __AppendAffect(self, affect):

		if self.affectImageDict.has_key(affect):
			return

		try:
			affectData = self.AFFECT_DATA_DICT[affect]
		except KeyError:
			return

		name = affectData[0]
		filename = affectData[1]

		skillIndex = player.AffectIndexToSkillIndex(affect)
		if 0 != skillIndex:
			name = skill.GetSkillName(skillIndex)

		image = AffectImage()
		image.SetParent(self)
		if skillIndex >= 94 and skillIndex <= 96 or skillIndex == 110 or skillIndex == 111:
			image.SetSkillAffectFlag(FALSE)
		else:
			image.SetSkillAffectFlag(TRUE)

		try:
			image.LoadImage(filename)
		except:
			pass

		image.SetToolTipText(name, 0, 40)
		image.SetScale(0.9, 0.9)
		image.Show()
		self.affectImageDict[affect] = image

	def __RemoveAffect(self, affect):
		"""
		if affect == chr.NEW_AFFECT_AUTO_SP_RECOVERY:
			self.autoPotionImageSP.Hide()

		if affect == chr.NEW_AFFECT_AUTO_HP_RECOVERY:
			self.autoPotionImageHP.Hide()
		"""

		if not self.affectImageDict.has_key(affect):
			print "__RemoveAffect %s ( No Affect )" % affect
			return

		print "__RemoveAffect %s ( Affect )" % affect
		del self.affectImageDict[affect]

		self.__ArrangeImageList()

	def __ArrangeImageList(self):
		xPos = 0
		yPos = 0

		xMax = 0

		countRow = 0

		if app.ENABLE_MULTIFARM_BLOCK:
			if self.setBonusImage:
				if self.setBonusImage.IsShow():
					self.setBonusImage.SetPosition(xPos, 0)
					xPos += self.IMAGE_STEP

		if self.lovePointImage:
			if self.lovePointImage.IsShow():
				self.lovePointImage.SetPosition(xPos, yPos)
				xPos += self.IMAGE_STEP
				countRow += 1

		if app.ENABLE_MULTIFARM_BLOCK:
			if self.farmStatusImage:
				if self.farmStatusImage.IsShow():
					self.farmStatusImage.SetPosition(xPos, 0)
					xPos += self.IMAGE_STEP

		if self.horseImage:
			self.horseImage.SetPosition(xPos, yPos)
			xPos += self.IMAGE_STEP
			countRow += 1


		if app.ENABLE_CONQUEROR_LEVEL:
			if self.sungmaImage:
				self.sungmaImage.SetPosition(xPos, 0)
				xPos += self.IMAGE_STEP
				countRow += 1

		for image in self.affectImageDict.values():
			image.SetPosition(xPos, yPos)
			xPos += self.IMAGE_STEP
			countRow += 1

			if xMax < xPos:
				xMax = xPos

			if countRow == 10:
				xPos = 0
				yPos += self.IMAGE_STEP
				countRow = 0

		self.SetSize(xMax, yPos + 26)

	def OnUpdate(self):
		try:
			if app.GetGlobalTime() - self.lastUpdateTime > 500:
			#if 0 < app.GetGlobalTime():
				self.lastUpdateTime = app.GetGlobalTime()

				for image in self.affectImageDict.values():
					if image.GetAffect() == chr.NEW_AFFECT_AUTO_HP_RECOVERY or image.GetAffect() == chr.NEW_AFFECT_AUTO_SP_RECOVERY:
						image.UpdateAutoPotionDescription()
						continue

					if not image.IsSkillAffect():
						image.UpdateDescription()
		except Exception, e:
			print "AffectShower::OnUpdate error : ", e


if app.__NEW_SET_BONUS__:
	import player, item
	class NewSetBonus(ui.ExpandedImageBox):
		def __init__(self, parent):
			ui.ExpandedImageBox.__init__(self)
			self.SetParent(parent)
			self.LoadImage("icon/affectshower/set_bonus.tga")
			self.SetScale(0.9, 0.9)

			self.bonusSetDataDict = {
				"Iteme ce folosesc la primul set bonus:" : {
					"slots" : {
						item.EQUIPMENT_WEAPON : 19,
						item.EQUIPMENT_BODY : 11209,
						item.EQUIPMENT_HEAD : 12209,
						item.EQUIPMENT_SHIELD : 13009,
						item.EQUIPMENT_WRIST : 14009,
						item.EQUIPMENT_SHOES : 15009,
						item.EQUIPMENT_NECK : 16009,
						item.EQUIPMENT_EAR : 17009,
					},
					"partCountToBonusCount" : {
						0 : 0,
						1 : 0,
						2 : 1,
						3 : 2,
						4 : 3,
						5 : 3,
						6 : 4,
						7 : 4,
						8 : 5,
					},
					"bonus" : {
						1 : [item.APPLY_MAX_HP, 500],
						2 : [item.APPLY_ATTBONUS_MONSTER, 3],
						3 : [item.APPLY_ATTBONUS_BOSS, 3],
						4 : [item.APPLY_ATTBONUS_BOSS, 3],
						5 : [item.APPLY_ATTBONUS_HUMAN, 3],
					},
				},
				"Iteme ce folosesc la al doilea set bonus:" : {
					"slots" : {
						item.EQUIPMENT_WEAPON : 3159,
						item.EQUIPMENT_BODY : 11299,
						item.EQUIPMENT_HEAD : 12249,
						item.EQUIPMENT_SHIELD : 13049,
						item.EQUIPMENT_WRIST : 14109,
						item.EQUIPMENT_SHOES : 15189,
						item.EQUIPMENT_NECK : 16109,
						item.EQUIPMENT_EAR : 17109,

					},
					"partCountToBonusCount" : {
						0 : 0,
						1 : 0,
						2 : 1,
						3 : 2,
						4 : 3,
						5 : 3,
						6 : 4,
						7 : 4,
						8 : 5,
					},
					"bonus" : {
						1 : [item.APPLY_MAX_HP, 3000],
						2 : [item.APPLY_ATTBONUS_MONSTER, 20],
						3 : [item.APPLY_ATTBONUS_BOSS, 20],
						4 : [item.APPLY_ATTBONUS_BOSS, 20],
						5 : [item.APPLY_ATTBONUS_HUMAN, 20],
					},
				},
			}

		def IsCanShow(self):
			bonusSetDataDict = self.bonusSetDataDict
			for setBonusName, setBonusData in bonusSetDataDict.items():
				for slotIdx, itemIdx in setBonusData["slots"].items():
					if player.GetItemIndex(slotIdx) == itemIdx:
						return True
			return False

		def OnMouseOverIn(self):
			interface = constInfo.GetInterfaceInstance()
			if interface:
				tooltipItem = interface.tooltipItem
				if tooltipItem:
					tooltipItem.ClearToolTip()

					bonusSetDataDict = self.bonusSetDataDict

					slotToItemName = {
						item.EQUIPMENT_WEAPON : localeInfo.TOOLTIP_WEAPON,
						item.EQUIPMENT_BODY : localeInfo.TOOLTIP_ARMOR,
						item.EQUIPMENT_HEAD : localeInfo.TOOLTIP_HELMET,
						item.EQUIPMENT_SHIELD : localeInfo.TOOLTIP_SHIELD,
						item.EQUIPMENT_WRIST : localeInfo.TOOLTIP_WRISTLET,
						item.EQUIPMENT_SHOES : localeInfo.TOOLTIP_SHOES,
						item.EQUIPMENT_NECK : localeInfo.TOOLTIP_NECK,
						item.EQUIPMENT_EAR : localeInfo.TOOLTIP_EAR,
					}

					isEmpty = True if len(bonusSetDataDict) == 0 else False

					tooltipItem.AutoAppendTextLine("Set Bonus", 0xFFF1E6C0)
					tooltipItem.AppendSpace(5)

					x = 0
					for setBonusName, setBonusData in bonusSetDataDict.items():
						partCount = 0
						partNames = []

						for slotIdx, itemIdx in setBonusData["slots"].items():
							if player.GetItemIndex(slotIdx) == itemIdx:
								partCount += 1
								partNames.append(slotToItemName[slotIdx])

						if not len(partNames):
							continue

						if x != 0:
							tooltipItem.AppendSpace(30)

						tooltipItem.AutoAppendTextLine(setBonusName, 0xFFF1E6C0, False)
						tooltipItem.AppendSpace(5)

						if not partCount:
							tooltipItem.AutoAppendTextLine("Nu ai echipat niciun item.", 0xFFE57875, False)
						else:
							for name in partNames:
								tooltipItem.AutoAppendTextLine(name, 0xFF89B88D, False)

						tooltipItem.AppendSpace(5)

						tooltipItem.AutoAppendTextLine("Bonus", 0xFFF1E6C0, False)
						tooltipItem.AppendSpace(5)

						bonusCount = setBonusData["partCountToBonusCount"][partCount]
						if bonusCount:
							for j in range(1, 6):
								if not bonusCount:
									break
								bonusData = setBonusData["bonus"][j]
								tooltipItem.AutoAppendTextLine(tooltipItem.AFFECT_DICT[bonusData[0]](bonusData[1]), 0xFFB0DFB4, False)
								bonusCount -= 1
						else:
							tooltipItem.AutoAppendTextLine("Nu primesti niciun bonus.", 0xFFE57875, False)
						x += 1
					if isEmpty:
						tooltipItem.AutoAppendTextLine("Nu detii niciun obiect pentru a activa set bonusul.")

					tooltipItem.ShowToolTip()
		def OnMouseOverOut(self):
			interface = constInfo.GetInterfaceInstance()
			if interface:
				if interface.tooltipItem:
					interface.tooltipItem.HideToolTip()

