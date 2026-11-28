import app
import localeInfo
SERVER_IP	= "192.168.0.92" # locale
SERVER_1	= "|cffBFD9FFprodomo_serverfile|r"
SERVER_1_FREEBSD	= "|cffBFD9FFprodomo_bsd|r"
SERVER_1_WIN32	= "|cffBFD9FFprodomo_win32|r"
CH_1_NAME	= "CH1   "
CH_2_NAME	= "CH2   "
CH_3_NAME	= "CH3   "
CH_4_NAME	= "CH4   "
CH_1		= 30003
CH_2		= 30007
CH_3		= 30011
CH_4		= 30015
AUTH		= 30001
MARKADDR	= 30003

app.ServerName = None

STATE_NONE = "|cFFdadada" + "OFFLINE"

STATE_DICT = {
	0 : "OFFLINE|Eemoji/offline|e",
	1 : "ONLINE|Eemoji/online|e",
	2 : "BUSY|Eemoji/special|e",
	3 : "FULL|Eemoji/offline|e",
}


SERVER01_CHANNEL_DICT = {
	1:{'key':11,'name':CH_1_NAME,'ip':SERVER_IP,'tcp_port':CH_1,'udp_port':CH_1,'state':STATE_NONE,'count':0},
	2:{'key':12,'name':CH_2_NAME,'ip':SERVER_IP,'tcp_port':CH_2,'udp_port':CH_2,'state':STATE_NONE,'count':0},
	3:{'key':13,'name':CH_3_NAME,'ip':SERVER_IP,'tcp_port':CH_3,'udp_port':CH_3,'state':STATE_NONE,'count':0},
	4:{'key':14,'name':CH_4_NAME,'ip':SERVER_IP,'tcp_port':CH_4,'udp_port':CH_4,'state':STATE_NONE,'count':0},
}

SERVER02_CHANNEL_DICT = {
	1:{'key':11,'name':CH_1_NAME,'ip':SERVER_IP,'tcp_port':CH_1,'udp_port':CH_1,'state':STATE_NONE,'count':0},
}

REGION_NAME_DICT = {
	0 : "Romania",
}

REGION_AUTH_SERVER_DICT = {
	0 : {
		1 : { "ip":SERVER_IP, "port":AUTH, },
        2 : { "ip":SERVER_IP, "port":AUTH, },
	}
}

REGION_DICT = {
	0 : {
		1 : { "name" :SERVER_1_FREEBSD, "channel" : SERVER01_CHANNEL_DICT, },
        2 : { "name" :SERVER_1_WIN32, "channel" : SERVER02_CHANNEL_DICT, },
	},
}

MARKADDR_DICT = {
	10 : { "ip" : SERVER_IP, "tcp_port" : MARKADDR, "mark" : "10_0.tga", "symbol_path" : "0", },
}

