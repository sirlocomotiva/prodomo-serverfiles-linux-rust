class_name serverCommandParser
## Port of `client/root/servercommandparser.py` (godot_client/PORTING.md).


# servercommandparser.py:6 ServerCommandParser
class ServerCommandParser extends RefCounted:
	var serverCommander

	# servercommandparser.py:8 ServerCommandParser.__init__
	func _init() -> void:
		net.SetServerCommandParserWindow(self)
		self.__ServerCommand_Build()

	# servercommandparser.py:12 ServerCommandParser.__ServerCommand_Build
	func __ServerCommand_Build() -> void:
		var serverCommandList := {
			"DayMode": self.__DayMode_Update,
			"xmas_snow": self.__XMasSnow_Enable,
			"xmas_boom": self.__XMasBoom_Enable,
			"xmas_tree": self.__XMasTree_Enable,
			"newyear_boom": self.__XMasBoom_Enable,
			"item_mall": self.__ItemMall_Open,
		}
		self.serverCommander = stringCommander.Analyzer.new()
		for cmd_name in serverCommandList:
			self.serverCommander.SAFE_RegisterCallBack(cmd_name, serverCommandList[cmd_name])

	# servercommandparser.py:29 ServerCommandParser.BINARY_ServerCommand_Run
	func BINARY_ServerCommand_Run(line: String) -> int:
		print(" BINARY_ServerCommand_Reserve", line)
		return self.serverCommander.Run(line)

	# servercommandparser.py:38 ServerCommandParser.__PreserveCommand
	func __PreserveCommand(line: String) -> void:
		net.PreserveServerCommand(line)

	# servercommandparser.py:41 ServerCommandParser.__DayMode_Update
	func __DayMode_Update(mode: String) -> void:
		self.__PreserveCommand("PRESERVE_DayMode " + mode)

	# servercommandparser.py:44 ServerCommandParser.__ItemMall_Open
	func __ItemMall_Open() -> void:
		self.__PreserveCommand("item_mall")

	# servercommandparser.py:48 ServerCommandParser.__XMasBoom_Enable
	func __XMasBoom_Enable(mode: String) -> void:
		if "1" == mode:
			self.__PreserveCommand("PRESERVE_DayMode dark")
		else:
			self.__PreserveCommand("PRESERVE_DayMode light")

	# servercommandparser.py:53 ServerCommandParser.__XMasSnow_Enable
	func __XMasSnow_Enable(mode: String) -> void:
		self.__PreserveCommand("xmas_snow " + mode)

	# servercommandparser.py:55 ServerCommandParser.__XMasTree_Enable
	func __XMasTree_Enable(grade: String) -> void:
		self.__PreserveCommand("xmas_tree " + grade)


# servercommandparser.py:58
static var parserWnd: ServerCommandParser = null


static func GetParserWnd() -> ServerCommandParser:
	if parserWnd == null:
		parserWnd = ServerCommandParser.new()
	return parserWnd
