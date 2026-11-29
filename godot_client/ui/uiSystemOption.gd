class_name uiSystemOption
## Part of `client/root/uisystemoption.py`: the module-level names `introLogin` reads
## (`LOCALE_LANG_DICT`, under `app.ENABLE_MULTI_LANGUAGE_SYSTEM`, which is 1). The option window
## (`OptionDialog`) and `ReloadModule` are not ported: the intro does not use them.

@warning_ignore("shadowed_global_identifier")
static var app = PyModules.find("app")

const MUSIC_FILENAME_MAX_LEN = 25 # uisystemoption.py:17

## uisystemoption.py:47 LOCALE_LANG_DICT: app.LOCALE_* -> name, locale, code page. Python 2
## iterates an int-keyed dict in key order (small ints hash to themselves), which this
## Dictionary keeps by being built in key order.
static var LOCALE_LANG_DICT := _BuildLocaleLangDict()


# uisystemoption.py:47-59
static func _BuildLocaleLangDict() -> Dictionary:
	var rows := [
		[app.LOCALE_EN, "LANGUAGE_EN", "en", 1252],
		[app.LOCALE_PT, "LANGUAGE_PT", "pt", 1252],
		[app.LOCALE_ES, "LANGUAGE_ES", "es", 1252],
		[app.LOCALE_FR, "LANGUAGE_FR", "fr", 1252],
		[app.LOCALE_DE, "LANGUAGE_DE", "de", 1252],
		[app.LOCALE_RO, "LANGUAGE_RO", "ro", 1250],
		[app.LOCALE_PL, "LANGUAGE_PL", "pl", 1250],
		[app.LOCALE_IT, "LANGUAGE_IT", "it", 1252],
		[app.LOCALE_CZ, "LANGUAGE_CZ", "cz", 1250],
		[app.LOCALE_HU, "LANGUAGE_HU", "hu", 1250],
		[app.LOCALE_TR, "LANGUAGE_TR", "tr", 1254],
	]
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var d := {}
	for row: Array in rows:
		d[row[0]] = {"name": uiScriptLocale.Get(row[1]), "locale": row[2], "code_page": row[3]}
	return d
