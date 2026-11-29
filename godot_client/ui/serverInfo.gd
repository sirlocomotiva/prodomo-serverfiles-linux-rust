class_name serverInfo
## Port of `client/root/serverinfo.py`, the whole module. Its tables are static variables in
## source order. `app.ServerName = None` (serverinfo.py:18) sets an attribute on the C++
## module, which a GDScript class cannot take; it is kept here as `app_ServerName`.

const SERVER_IP := "192.168.0.92" # serverinfo.py:3
const SERVER_1 := "|cffBFD9FFprodomo_serverfile|r"
const SERVER_1_FREEBSD := "|cffBFD9FFprodomo_bsd|r"
const SERVER_1_WIN32 := "|cffBFD9FFprodomo_win32|r"
const CH_1_NAME := "CH1   "
const CH_2_NAME := "CH2   "
const CH_3_NAME := "CH3   "
const CH_4_NAME := "CH4   "
const CH_1 := 30003
const CH_2 := 30007
const CH_3 := 30011
const CH_4 := 30015
const AUTH := 30001
const MARKADDR := 30003

static var app_ServerName: Variant = null # serverinfo.py:18

const STATE_NONE := "|cFFdadada" + "OFFLINE" # serverinfo.py:20

static var STATE_DICT := { # serverinfo.py:22
	0: "OFFLINE|Eemoji/offline|e",
	1: "ONLINE|Eemoji/online|e",
	2: "BUSY|Eemoji/special|e",
	3: "FULL|Eemoji/offline|e",
}

static var SERVER01_CHANNEL_DICT := { # serverinfo.py:30
	1: {"key": 11, "name": CH_1_NAME, "ip": SERVER_IP, "tcp_port": CH_1, "udp_port": CH_1, "state": STATE_NONE, "count": 0},
	2: {"key": 12, "name": CH_2_NAME, "ip": SERVER_IP, "tcp_port": CH_2, "udp_port": CH_2, "state": STATE_NONE, "count": 0},
	3: {"key": 13, "name": CH_3_NAME, "ip": SERVER_IP, "tcp_port": CH_3, "udp_port": CH_3, "state": STATE_NONE, "count": 0},
	4: {"key": 14, "name": CH_4_NAME, "ip": SERVER_IP, "tcp_port": CH_4, "udp_port": CH_4, "state": STATE_NONE, "count": 0},
}

static var SERVER02_CHANNEL_DICT := { # serverinfo.py:37
	1: {"key": 11, "name": CH_1_NAME, "ip": SERVER_IP, "tcp_port": CH_1, "udp_port": CH_1, "state": STATE_NONE, "count": 0},
}

static var REGION_NAME_DICT := {0: "Romania"} # serverinfo.py:41

static var REGION_AUTH_SERVER_DICT := { # serverinfo.py:45
	0: {
		1: {"ip": SERVER_IP, "port": AUTH},
		2: {"ip": SERVER_IP, "port": AUTH},
	},
}

static var REGION_DICT := { # serverinfo.py:52
	0: {
		1: {"name": SERVER_1_FREEBSD, "channel": SERVER01_CHANNEL_DICT},
		2: {"name": SERVER_1_WIN32, "channel": SERVER02_CHANNEL_DICT},
	},
}

static var MARKADDR_DICT := { # serverinfo.py:59
	10: {"ip": SERVER_IP, "tcp_port": MARKADDR, "mark": "10_0.tga", "symbol_path": "0"},
}
