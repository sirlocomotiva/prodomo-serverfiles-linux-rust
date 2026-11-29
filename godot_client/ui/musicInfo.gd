class_name musicInfo
## Port of `client/root/musicinfo.py`. `old_open("BGM/lastplay.inf")` opened a file beside the
## client executable; the port keeps it at `user://BGM/lastplay.inf` (macOS has no writable
## folder beside the application bundle).

const METIN2THEMA := "M2BG.mp3" # musicinfo.py:1

static var loginMusic := "login_window.mp3" # musicinfo.py:3
static var createMusic := "characterselect.mp3" # musicinfo.py:4
static var selectMusic := "characterselect.mp3" # musicinfo.py:5
static var fieldMusic := METIN2THEMA # musicinfo.py:6

const LAST_PLAY_FILE := "user://BGM/lastplay.inf"


# musicinfo.py:8 SaveLastPlayFieldMusic: an IOError returns quietly.
static func SaveLastPlayFieldMusic() -> void:
	DirAccess.make_dir_recursive_absolute(LAST_PLAY_FILE.get_base_dir())
	var lastPlayFile := FileAccess.open(LAST_PLAY_FILE, FileAccess.WRITE)
	if lastPlayFile == null:
		return
	lastPlayFile.store_string(fieldMusic)


# musicinfo.py:19 LoadLastPlayFieldMusic: an IOError returns quietly.
static func LoadLastPlayFieldMusic() -> void:
	var lastPlayFile := FileAccess.open(LAST_PLAY_FILE, FileAccess.READ)
	if lastPlayFile == null:
		return
	fieldMusic = lastPlayFile.get_as_text()
