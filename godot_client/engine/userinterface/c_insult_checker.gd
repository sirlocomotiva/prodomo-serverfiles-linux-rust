## Port of CInsultChecker (client/source/UserInterface/InsultChecker.h/.cpp).
class_name CInsultChecker
extends RefCounted

const INSULT_FILTER_CHAR: String = "*"

static var _instance: CInsultChecker = null

var m_kList_stInsult: Array[String] = []


# InsultChecker.cpp:4 CInsultChecker::GetSingleton
static func GetSingleton() -> CInsultChecker:
	if _instance == null:
		_instance = CInsultChecker.new()
	return _instance


static func Instance() -> CInsultChecker:
	return GetSingleton()


# InsultChecker.cpp:10 CInsultChecker::CInsultChecker
func _init() -> void:
	m_kList_stInsult = []


# InsultChecker.cpp:18 CInsultChecker::Clear
func Clear() -> void:
	m_kList_stInsult.clear()


# InsultChecker.cpp:23 CInsultChecker::AppendInsult
func AppendInsult(c_rstInsult: String) -> void:
	if c_rstInsult.length() > 0:
		m_kList_stInsult.append(c_rstInsult)


# InsultChecker.cpp:29 CInsultChecker::__GetInsultLength
func __GetInsultLength(c_szWord: String) -> int:
	var word_lower: String = c_szWord.to_lower()
	for i in range(m_kList_stInsult.size()):
		var rstInsult: String = m_kList_stInsult[i]
		var insult_len: int = rstInsult.length()
		if insult_len <= word_lower.length():
			if word_lower.substr(0, insult_len) == rstInsult.to_lower():
				return insult_len
	return 0


# InsultChecker.cpp:47 CInsultChecker::__IsInsult
func __IsInsult(c_szWord: String) -> bool:
	return __GetInsultLength(c_szWord) > 0


# InsultChecker.cpp:53 CInsultChecker::FilterInsult
func FilterInsult(szLine: String, uLineLen: int = -1) -> String:
	var limit: int = szLine.length() if uLineLen < 0 else mini(uLineLen, szLine.length())
	var out: String = ""
	var uPos: int = 0
	while uPos < limit:
		var insult_len: int = __GetInsultLength(szLine.substr(uPos, limit - uPos))
		if insult_len > 0:
			# Defect: guard against insult_len exceeding limit - uPos.
			var mask_len: int = mini(insult_len, limit - uPos)
			out += INSULT_FILTER_CHAR.repeat(mask_len)
			uPos += mask_len
		else:
			out += szLine.substr(uPos, 1)
			uPos += 1
	if limit < szLine.length():
		out += szLine.substr(limit)
	return out


# InsultChecker.cpp:75 CInsultChecker::IsInsultIn
func IsInsultIn(c_szLine: String, uLineLen: int = -1) -> bool:
	var limit: int = c_szLine.length() if uLineLen < 0 else mini(uLineLen, c_szLine.length())
	var uPos: int = 0
	while uPos < limit:
		if __IsInsult(c_szLine.substr(uPos, limit - uPos)):
			return true
		uPos += 1
	return false
