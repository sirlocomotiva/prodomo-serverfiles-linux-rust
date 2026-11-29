## Port of the "loading" module (source/UserInterface/PythonLoading.cpp).
class_name loading
extends loading_constants


# PythonLoading.cpp:1255 loadingRegisterSkill
static func RegisterSkill(bRace: int, bSkillGroup: int, bEmpire: int) -> void:
	CPythonLoading.Instance().RegisterSkills(CPythonLoading.RaceToJob(bRace), bSkillGroup, bEmpire)
