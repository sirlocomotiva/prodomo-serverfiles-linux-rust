class_name UILayouts
extends RefCounted
## Registry of all 143 compiled pure-GDScript UI layouts converted from
## client/root/uiscript/*.py and client/locale/common/ui/*.py (ADR-0011).
## Zero .py files are read or executed at run time.

const LAYOUT_SCRIPTS: Dictionary = {
	"locale/common/ui/createcharacterwindow": "res://ui/layouts/locale_common_ui/createcharacterwindow.gd",
	"locale/common/ui/dragonsoulrefinewindow": "res://ui/layouts/locale_common_ui/dragonsoulrefinewindow.gd",
	"locale/common/ui/dragonsoulwindow": "res://ui/layouts/locale_common_ui/dragonsoulwindow.gd",
	"locale/common/ui/energybar": "res://ui/layouts/locale_common_ui/energybar.gd",
	"locale/common/ui/expandedtaskbar": "res://ui/layouts/locale_common_ui/expandedtaskbar.gd",
	"locale/common/ui/giftbox": "res://ui/layouts/locale_common_ui/giftbox.gd",
	"locale/common/ui/passworddialog": "res://ui/layouts/locale_common_ui/passworddialog.gd",
	"locale/common/ui/selectcharacterwindow": "res://ui/layouts/locale_common_ui/selectcharacterwindow.gd",
	"locale/common/ui/selectempirewindow": "res://ui/layouts/locale_common_ui/selectempirewindow.gd",
	"locale/common/ui/specialinventorywindow": "res://ui/layouts/locale_common_ui/specialinventorywindow.gd",
	"locale/common/ui/systemdialog": "res://ui/layouts/locale_common_ui/systemdialog.gd",
	"locale/common/ui/taskbar": "res://ui/layouts/locale_common_ui/taskbar.gd",
	"locale/common/ui/taskbar_1": "res://ui/layouts/locale_common_ui/taskbar_1.gd",
	"locale/common/ui/taskbar_coin": "res://ui/layouts/locale_common_ui/taskbar_coin.gd",
	"locale/common/ui/taskbar_egg": "res://ui/layouts/locale_common_ui/taskbar_egg.gd",
	"locale/common/ui/taskbar_pumpkin": "res://ui/layouts/locale_common_ui/taskbar_pumpkin.gd",
	"locale/common/ui/webwindow": "res://ui/layouts/locale_common_ui/webwindow.gd",
	"uiscript/acceptguildwardialog": "res://ui/layouts/uiscript/acceptguildwardialog.gd",
	"uiscript/accountlistwindow": "res://ui/layouts/uiscript/accountlistwindow.gd",
	"uiscript/atlaswindow": "res://ui/layouts/uiscript/atlaswindow.gd",
	"uiscript/attachstonedialog": "res://ui/layouts/uiscript/attachstonedialog.gd",
	"uiscript/attr67adddialog": "res://ui/layouts/uiscript/attr67adddialog.gd",
	"uiscript/auraabsorbwindow": "res://ui/layouts/uiscript/auraabsorbwindow.gd",
	"uiscript/aurarefinewindow": "res://ui/layouts/uiscript/aurarefinewindow.gd",
	"uiscript/battlepasswindow": "res://ui/layouts/uiscript/battlepasswindow.gd",
	"uiscript/beltinventorywindow": "res://ui/layouts/uiscript/beltinventorywindow.gd",
	"uiscript/biologistwindowrenewal": "res://ui/layouts/uiscript/biologistwindowrenewal.gd",
	"uiscript/buildguildbuildingwindow": "res://ui/layouts/uiscript/buildguildbuildingwindow.gd",
	"uiscript/captchadialog": "res://ui/layouts/uiscript/captchadialog.gd",
	"uiscript/casketwindow": "res://ui/layouts/uiscript/casketwindow.gd",
	"uiscript/changegradenamedialog": "res://ui/layouts/uiscript/changegradenamedialog.gd",
	"uiscript/changelookwindow": "res://ui/layouts/uiscript/changelookwindow.gd",
	"uiscript/changepassworddialog": "res://ui/layouts/uiscript/changepassworddialog.gd",
	"uiscript/characterdetailswindow": "res://ui/layouts/uiscript/characterdetailswindow.gd",
	"uiscript/characterwindow": "res://ui/layouts/uiscript/characterwindow.gd",
	"uiscript/connectingdialog": "res://ui/layouts/uiscript/connectingdialog.gd",
	"uiscript/costumeequipmentdialog": "res://ui/layouts/uiscript/costumeequipmentdialog.gd",
	"uiscript/costumewindow": "res://ui/layouts/uiscript/costumewindow.gd",
	"uiscript/createcharacterwindow": "res://ui/layouts/uiscript/createcharacterwindow.gd",
	"uiscript/cuberenewalwindow": "res://ui/layouts/uiscript/cuberenewalwindow.gd",
	"uiscript/cuberesultwindow": "res://ui/layouts/uiscript/cuberesultwindow.gd",
	"uiscript/cubewindow": "res://ui/layouts/uiscript/cubewindow.gd",
	"uiscript/custominventorywindow": "res://ui/layouts/uiscript/custominventorywindow.gd",
	"uiscript/dailygiftwindow": "res://ui/layouts/uiscript/dailygiftwindow.gd",
	"uiscript/declareguildwardialog": "res://ui/layouts/uiscript/declareguildwardialog.gd",
	"uiscript/dragonsoulwindow": "res://ui/layouts/uiscript/dragonsoulwindow.gd",
	"uiscript/dschangeattrwindow": "res://ui/layouts/uiscript/dschangeattrwindow.gd",
	"uiscript/equipmentdialog": "res://ui/layouts/uiscript/equipmentdialog.gd",
	"uiscript/eventlitere": "res://ui/layouts/uiscript/eventlitere.gd",
	"uiscript/eventoverviewwindow": "res://ui/layouts/uiscript/eventoverviewwindow.gd",
	"uiscript/eventrewardlistwindow": "res://ui/layouts/uiscript/eventrewardlistwindow.gd",
	"uiscript/exchangedialog": "res://ui/layouts/uiscript/exchangedialog.gd",
	"uiscript/exchangedialog_new": "res://ui/layouts/uiscript/exchangedialog_new.gd",
	"uiscript/expandedmoneytaskbar": "res://ui/layouts/uiscript/expandedmoneytaskbar.gd",
	"uiscript/expandedtaskbar": "res://ui/layouts/uiscript/expandedtaskbar.gd",
	"uiscript/fishingwindow": "res://ui/layouts/uiscript/fishingwindow.gd",
	"uiscript/gameoptiondialog": "res://ui/layouts/uiscript/gameoptiondialog.gd",
	"uiscript/gamewindow": "res://ui/layouts/uiscript/gamewindow.gd",
	"uiscript/gemshopwindow": "res://ui/layouts/uiscript/gemshopwindow.gd",
	"uiscript/guildwindow": "res://ui/layouts/uiscript/guildwindow.gd",
	"uiscript/guildwindow_baseinfopage": "res://ui/layouts/uiscript/guildwindow_baseinfopage.gd",
	"uiscript/guildwindow_boardpage": "res://ui/layouts/uiscript/guildwindow_boardpage.gd",
	"uiscript/guildwindow_gradepage": "res://ui/layouts/uiscript/guildwindow_gradepage.gd",
	"uiscript/guildwindow_guilddragonlairranking": "res://ui/layouts/uiscript/guildwindow_guilddragonlairranking.gd",
	"uiscript/guildwindow_guildinfopage": "res://ui/layouts/uiscript/guildwindow_guildinfopage.gd",
	"uiscript/guildwindow_guildinfopage_eu": "res://ui/layouts/uiscript/guildwindow_guildinfopage_eu.gd",
	"uiscript/guildwindow_guildinfopage_jp": "res://ui/layouts/uiscript/guildwindow_guildinfopage_jp.gd",
	"uiscript/guildwindow_guildskillpage": "res://ui/layouts/uiscript/guildwindow_guildskillpage.gd",
	"uiscript/guildwindow_memberpage": "res://ui/layouts/uiscript/guildwindow_memberpage.gd",
	"uiscript/helpwindow": "res://ui/layouts/uiscript/helpwindow.gd",
	"uiscript/helpwindow2": "res://ui/layouts/uiscript/helpwindow2.gd",
	"uiscript/imekor": "res://ui/layouts/uiscript/imekor.gd",
	"uiscript/inputdialog": "res://ui/layouts/uiscript/inputdialog.gd",
	"uiscript/inputdialogwithdescription": "res://ui/layouts/uiscript/inputdialogwithdescription.gd",
	"uiscript/inputdialogwithdescription2": "res://ui/layouts/uiscript/inputdialogwithdescription2.gd",
	"uiscript/inventory_sidebar": "res://ui/layouts/uiscript/inventory_sidebar.gd",
	"uiscript/inventorymenu": "res://ui/layouts/uiscript/inventorymenu.gd",
	"uiscript/inventoryprotectedwindow": "res://ui/layouts/uiscript/inventoryprotectedwindow.gd",
	"uiscript/inventorywindow": "res://ui/layouts/uiscript/inventorywindow.gd",
	"uiscript/inventorywindowex": "res://ui/layouts/uiscript/inventorywindowex.gd",
	"uiscript/kingdomwarscoreboard": "res://ui/layouts/uiscript/kingdomwarscoreboard.gd",
	"uiscript/loadingwindow": "res://ui/layouts/uiscript/loadingwindow.gd",
	"uiscript/loginwindow": "res://ui/layouts/uiscript/loginwindow.gd",
	"uiscript/mallwindow": "res://ui/layouts/uiscript/mallwindow.gd",
	"uiscript/marklistwindow": "res://ui/layouts/uiscript/marklistwindow.gd",
	"uiscript/messengerwindow": "res://ui/layouts/uiscript/messengerwindow.gd",
	"uiscript/minigamedialog": "res://ui/layouts/uiscript/minigamedialog.gd",
	"uiscript/minigamefisheventwaitingpage": "res://ui/layouts/uiscript/minigamefisheventwaitingpage.gd",
	"uiscript/minigamefishgamepage": "res://ui/layouts/uiscript/minigamefishgamepage.gd",
	"uiscript/minigamerumigamepage": "res://ui/layouts/uiscript/minigamerumigamepage.gd",
	"uiscript/minigamerumiwaitingpage": "res://ui/layouts/uiscript/minigamerumiwaitingpage.gd",
	"uiscript/minigamewindow": "res://ui/layouts/uiscript/minigamewindow.gd",
	"uiscript/minigamewindowcards": "res://ui/layouts/uiscript/minigamewindowcards.gd",
	"uiscript/minimap": "res://ui/layouts/uiscript/minimap.gd",
	"uiscript/moneyinputdialog": "res://ui/layouts/uiscript/moneyinputdialog.gd",
	"uiscript/mousebuttonwindow": "res://ui/layouts/uiscript/mousebuttonwindow.gd",
	"uiscript/movechanneldialog": "res://ui/layouts/uiscript/movechanneldialog.gd",
	"uiscript/musiclistwindow": "res://ui/layouts/uiscript/musiclistwindow.gd",
	"uiscript/partymemberinfoboard": "res://ui/layouts/uiscript/partymemberinfoboard.gd",
	"uiscript/passworddialog": "res://ui/layouts/uiscript/passworddialog.gd",
	"uiscript/pickmoneydialog": "res://ui/layouts/uiscript/pickmoneydialog.gd",
	"uiscript/popupdialog": "res://ui/layouts/uiscript/popupdialog.gd",
	"uiscript/premiumplayerswindow": "res://ui/layouts/uiscript/premiumplayerswindow.gd",
	"uiscript/premiumplayerswindowranking": "res://ui/layouts/uiscript/premiumplayerswindowranking.gd",
	"uiscript/privateshopbuilder": "res://ui/layouts/uiscript/privateshopbuilder.gd",
	"uiscript/privateshopdecorationdialog": "res://ui/layouts/uiscript/privateshopdecorationdialog.gd",
	"uiscript/privateshoppriceinputdialog": "res://ui/layouts/uiscript/privateshoppriceinputdialog.gd",
	"uiscript/privateshopsalehistorydialog": "res://ui/layouts/uiscript/privateshopsalehistorydialog.gd",
	"uiscript/privateshopsearchfilterdialog": "res://ui/layouts/uiscript/privateshopsearchfilterdialog.gd",
	"uiscript/privateshopsearchfilterslot": "res://ui/layouts/uiscript/privateshopsearchfilterslot.gd",
	"uiscript/privateshopsearchwindow": "res://ui/layouts/uiscript/privateshopsearchwindow.gd",
	"uiscript/privateshopwindow": "res://ui/layouts/uiscript/privateshopwindow.gd",
	"uiscript/questdialog": "res://ui/layouts/uiscript/questdialog.gd",
	"uiscript/questiondialog": "res://ui/layouts/uiscript/questiondialog.gd",
	"uiscript/questiondialog2": "res://ui/layouts/uiscript/questiondialog2.gd",
	"uiscript/questiondialogitem": "res://ui/layouts/uiscript/questiondialogitem.gd",
	"uiscript/rankingwindow": "res://ui/layouts/uiscript/rankingwindow.gd",
	"uiscript/refinedialog": "res://ui/layouts/uiscript/refinedialog.gd",
	"uiscript/refineelementchange": "res://ui/layouts/uiscript/refineelementchange.gd",
	"uiscript/refineelementdialog": "res://ui/layouts/uiscript/refineelementdialog.gd",
	"uiscript/restartdialog": "res://ui/layouts/uiscript/restartdialog.gd",
	"uiscript/rightmousebuttonwindow": "res://ui/layouts/uiscript/rightmousebuttonwindow.gd",
	"uiscript/safeboxwindow": "res://ui/layouts/uiscript/safeboxwindow.gd",
	"uiscript/sash_absorbwindow": "res://ui/layouts/uiscript/sash_absorbwindow.gd",
	"uiscript/sash_combinewindow": "res://ui/layouts/uiscript/sash_combinewindow.gd",
	"uiscript/selectcharacterwindow": "res://ui/layouts/uiscript/selectcharacterwindow.gd",
	"uiscript/selectempirewindow": "res://ui/layouts/uiscript/selectempirewindow.gd",
	"uiscript/selectitemwindow": "res://ui/layouts/uiscript/selectitemwindow.gd",
	"uiscript/shamansystem": "res://ui/layouts/uiscript/shamansystem.gd",
	"uiscript/shopdialog": "res://ui/layouts/uiscript/shopdialog.gd",
	"uiscript/skillpointresetdialog": "res://ui/layouts/uiscript/skillpointresetdialog.gd",
	"uiscript/skillselectwindownew": "res://ui/layouts/uiscript/skillselectwindownew.gd",
	"uiscript/systemdialog": "res://ui/layouts/uiscript/systemdialog.gd",
	"uiscript/systemdialog_formall": "res://ui/layouts/uiscript/systemdialog_formall.gd",
	"uiscript/systemdialog_forportal": "res://ui/layouts/uiscript/systemdialog_forportal.gd",
	"uiscript/systemoptiondialog": "res://ui/layouts/uiscript/systemoptiondialog.gd",
	"uiscript/taskbar": "res://ui/layouts/uiscript/taskbar.gd",
	"uiscript/teleportwindow": "res://ui/layouts/uiscript/teleportwindow.gd",
	"uiscript/temt": "res://ui/layouts/uiscript/temt.gd",
	"uiscript/webwindow": "res://ui/layouts/uiscript/webwindow.gd",
	"uiscript/whisperdialog": "res://ui/layouts/uiscript/whisperdialog.gd",
	"uiscript/worldbossrankingwindow": "res://ui/layouts/uiscript/worldbossrankingwindow.gd",
	"uiscript/worldbosswindow": "res://ui/layouts/uiscript/worldbosswindow.gd",
	"scripts/prodomo_loading/prodomo_loading_ui": "res://ui/layouts/scripts/prodomo_loading/prodomo_loading_ui.gd",
}

static var _loaded_cache: Dictionary = {}


## Normalize a legacy layout path (e.g. 'UIScript/LoginWindow.py' or
## 'locale/common/ui/loginwindow.py') to a registry key without '.py'.
static func normalize_key(file_name: String) -> String:
	var key := file_name.replace("\\", "/").strip_edges().to_lower()
	while key.begins_with("./"):
		key = key.substr(2)
	if key.begins_with("client/root/"):
		key = key.substr(12)
	elif key.begins_with("client/"):
		key = key.substr(7)
	if key.ends_with(".py"):
		key = key.substr(0, key.length() - 3)
	return key


static func has_layout(file_name: String) -> bool:
	return LAYOUT_SCRIPTS.has(normalize_key(file_name))


## Build a layout window Dictionary in pure GDScript; returns {} if not found.
static func build(file_name: String, screen_width: int, screen_height: int,
		player_name_max_len: int, dragon_soul_equipment_slot_start: int,
		locale_path: String) -> Dictionary:
	var key := normalize_key(file_name)
	if not LAYOUT_SCRIPTS.has(key):
		return {}
	var script: Script = _loaded_cache.get(key, null)
	if script == null:
		script = load(String(LAYOUT_SCRIPTS[key]))
		if script == null:
			return {}
		_loaded_cache[key] = script
	var result: Variant = script.call("build", screen_width, screen_height,
		player_name_max_len, dragon_soul_equipment_slot_start, locale_path)
	return result if result is Dictionary else {}
