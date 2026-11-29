extends "res://ui/ui/expanded_image_box.gd"
## Port of `NewSetBonus` from `client/root/uiaffectshower.py:1018`.


var bonusSetDataDict = {}


# uiaffectshower.py:1019 __init__
func _init(parent = null) -> void:
	super._init()
	if parent != null:
		SetParent(parent)
	LoadImage("icon/affectshower/set_bonus.tga")
	SetScale(0.9, 0.9)

	bonusSetDataDict = {
		"Iteme ce folosesc la primul set bonus:": {
			"slots": {
				item.EQUIPMENT_WEAPON: 19,
				item.EQUIPMENT_BODY: 11209,
				item.EQUIPMENT_HEAD: 12209,
				item.EQUIPMENT_SHIELD: 13009,
				item.EQUIPMENT_WRIST: 14009,
				item.EQUIPMENT_SHOES: 15009,
				item.EQUIPMENT_NECK: 16009,
				item.EQUIPMENT_EAR: 17009,
			},
			"partCountToBonusCount": {0: 0, 1: 0, 2: 1, 3: 2, 4: 3, 5: 3, 6: 4, 7: 4, 8: 5},
			"bonus": {
				1: [item.APPLY_MAX_HP, 500],
				2: [item.APPLY_ATTBONUS_MONSTER, 3],
				3: [item.APPLY_ATTBONUS_BOSS, 3],
				4: [item.APPLY_ATTBONUS_BOSS, 3],
				5: [item.APPLY_ATTBONUS_HUMAN, 3],
			},
		},
		"Iteme ce folosesc la al doilea set bonus:": {
			"slots": {
				item.EQUIPMENT_WEAPON: 3159,
				item.EQUIPMENT_BODY: 11299,
				item.EQUIPMENT_HEAD: 12249,
				item.EQUIPMENT_SHIELD: 13049,
				item.EQUIPMENT_WRIST: 14109,
				item.EQUIPMENT_SHOES: 15189,
				item.EQUIPMENT_NECK: 16109,
				item.EQUIPMENT_EAR: 17109,
			},
			"partCountToBonusCount": {0: 0, 1: 0, 2: 1, 3: 2, 4: 3, 5: 3, 6: 4, 7: 4, 8: 5},
			"bonus": {
				1: [item.APPLY_MAX_HP, 3000],
				2: [item.APPLY_ATTBONUS_MONSTER, 20],
				3: [item.APPLY_ATTBONUS_BOSS, 20],
				4: [item.APPLY_ATTBONUS_BOSS, 20],
				5: [item.APPLY_ATTBONUS_HUMAN, 20],
			},
		},
	}


# uiaffectshower.py:1089 IsCanShow
func IsCanShow():
	for setBonusName in bonusSetDataDict:
		var setBonusData = bonusSetDataDict[setBonusName]
		for slotIdx in setBonusData["slots"]:
			if player.GetItemIndex(slotIdx) == setBonusData["slots"][slotIdx]:
				return true
	return false


# uiaffectshower.py:1097 OnMouseOverIn
func OnMouseOverIn():
	var iface = constInfo.GetInterfaceInstance()
	if iface == null or iface.tooltipItem == null:
		return
	var tooltipItem = iface.tooltipItem
	tooltipItem.ClearToolTip()

	var slotToItemName = {
		item.EQUIPMENT_WEAPON: localeInfo.Get("TOOLTIP_WEAPON"),
		item.EQUIPMENT_BODY: localeInfo.Get("TOOLTIP_ARMOR"),
		item.EQUIPMENT_HEAD: localeInfo.Get("TOOLTIP_HELMET"),
		item.EQUIPMENT_SHIELD: localeInfo.Get("TOOLTIP_SHIELD"),
		item.EQUIPMENT_WRIST: localeInfo.Get("TOOLTIP_WRISTLET"),
		item.EQUIPMENT_SHOES: localeInfo.Get("TOOLTIP_SHOES"),
		item.EQUIPMENT_NECK: localeInfo.Get("TOOLTIP_NECK"),
		item.EQUIPMENT_EAR: localeInfo.Get("TOOLTIP_EAR"),
	}

	var isEmpty = len(bonusSetDataDict) == 0
	tooltipItem.AutoAppendTextLine("Set Bonus", 0xFFF1E6C0)
	tooltipItem.AppendSpace(5)

	var x = 0
	for setBonusName in bonusSetDataDict:
		var setBonusData = bonusSetDataDict[setBonusName]
		var partCount = 0
		var partNames = []
		for slotIdx in setBonusData["slots"]:
			if player.GetItemIndex(slotIdx) == setBonusData["slots"][slotIdx]:
				partCount += 1
				partNames.append(slotToItemName[slotIdx])
		if len(partNames) == 0:
			continue
		if x != 0:
			tooltipItem.AppendSpace(30)
		tooltipItem.AutoAppendTextLine(setBonusName, 0xFFF1E6C0, false)
		tooltipItem.AppendSpace(5)
		if partCount == 0:
			tooltipItem.AutoAppendTextLine("Nu ai echipat niciun item.", 0xFFE57875, false)
		else:
			for pName in partNames:
				tooltipItem.AutoAppendTextLine(pName, 0xFF89B88D, false)
		tooltipItem.AppendSpace(5)
		tooltipItem.AutoAppendTextLine("Bonus", 0xFFF1E6C0, false)
		tooltipItem.AppendSpace(5)
		var bonusCount = setBonusData["partCountToBonusCount"][partCount]
		if bonusCount:
			for j in range(1, 6):
				if not bonusCount:
					break
				var bonusData = setBonusData["bonus"][j]
				var fn = tooltipItem.AFFECT_DICT[bonusData[0]]
				tooltipItem.AutoAppendTextLine(fn.call(bonusData[1]), 0xFFB0DFB4, false)
				bonusCount -= 1
		else:
			tooltipItem.AutoAppendTextLine("Nu primesti niciun bonus.", 0xFFE57875, false)
		x += 1

	if isEmpty:
		tooltipItem.AutoAppendTextLine("Nu detii niciun obiect pentru a activa set bonusul.")
	tooltipItem.ShowToolTip()


# uiaffectshower.py:1167 OnMouseOverOut
func OnMouseOverOut():
	var iface = constInfo.GetInterfaceInstance()
	if iface != null and iface.tooltipItem != null:
		iface.tooltipItem.HideToolTip()
