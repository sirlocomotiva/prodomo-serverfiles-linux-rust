class_name introLoading
## Port of `client/root/introloading.py`: the loading window and the Warp loading animation.

const LoadingWindow = preload("res://ui/introLoading/loading_window.gd") # introloading.py:11
const WarpLoadingAnimation = preload("res://ui/introLoading/warp_loading_animation.gd") # introloading.py:59


# introloading.py:6 dummy_load. When uiGuild is not ported yet, LoadGuildBuildingList traces the
# missing module and returns false; Python's `import uiGuild` would have raised out of
# LoadingWindow.__init__ instead.
static func dummy_load():
	## GuildList
	playerSettingModule.LoadGuildBuildingList(localeInfo.Get("GUILD_BUILDING_LIST_TXT"))
