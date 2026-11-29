# Port of `client/root/uiskillselectnew.py` class `SkillSelectWindowNew` (line 58).
extends "res://ui/ui/script_window.gd"


var thinboard_0_image: Array = []
var thinboard_1_image: Array = []
var job = null
var skill_group_confirm = null

# uiskillselectnew.py:59 SkillSelectWindowNew.__init__
func _init():
	super._init()
	self.thinboard_0_image = []
	self.thinboard_1_image = []
	self.job = null

# uiskillselectnew.py:65 SkillSelectWindowNew.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uiskillselectnew.py:68 SkillSelectWindowNew.Destroy
func Destroy():
	self.ClearDictionary()
	self.thinboard_0_image = []
	self.thinboard_1_image = []
	self.job = null

# uiskillselectnew.py:74 SkillSelectWindowNew.LoadWindow
func LoadWindow():
	var python_script_loader = ui.UILayoutLoader.new()
	python_script_loader.LoadScriptFile(self, "uiscript/skillselectwindownew.py")

	for i in range(4):
		self.thinboard_0_image.append(self.GetChild("thinboard_0_image%d" % i))
		self.thinboard_0_image[i].Hide()
		self.thinboard_1_image.append(self.GetChild("thinboard_1_image%d" % i))
		self.thinboard_1_image[i].Hide()

	for i in range(2):
		self.GetChild("slot_%d_bg_6" % i).Hide()
		self.GetChild("slot_%d_6" % i).Hide()
		self.GetChild("slot_%d_bg_5" % i).Hide()
		self.GetChild("slot_%d_5" % i).Hide()
		self.GetChild("confirm_%d" % i).SAFE_SetEvent(Callable(self, "OnClickConfirmButton"), i)

# uiskillselectnew.py:98 SkillSelectWindowNew.OnClickConfirmButton
func OnClickConfirmButton(index: int):
	var dlg = uiCommon.QuestionDialog.new()
	dlg.SetText(localeInfo.Get("ADVANCE_SKILL_SELECT_FINAL_ANSWER"))
	dlg.SetAcceptEvent(Callable(self, "RequestConfirmButtonFinaly").bind(true, index))
	dlg.SetCancelEvent(Callable(self, "RequestConfirmButtonFinaly").bind(false, index))
	dlg.Open()
	self.skill_group_confirm = dlg

# uiskillselectnew.py:106 SkillSelectWindowNew.RequestConfirmButtonFinaly
func RequestConfirmButtonFinaly(answer: bool, index: int):
	if not self.skill_group_confirm:
		return
	if answer:
		var jd = uiSkillSelectNew.job_dict
		chat.AppendChat(chat.CHAT_TYPE_INFO, "Competenta aleasa: %s" % jd[self.job]["desc"]["header_title"][index])
		net.SendChatPacket("/advance_skill_select %s" % str(index + 1))
		self.Close()
	self.skill_group_confirm.Close()
	self.skill_group_confirm = null

# uiskillselectnew.py:117 SkillSelectWindowNew.Open
func Open(job_key):
	self.job = job_key
	var jd = uiSkillSelectNew.job_dict
	var thinboard_image_index: int = int(jd[job_key]["position"]["thinboard_image_index"])
	var slot_count: int = int(jd[job_key]["position"]["slot_count"])
	var slot_skill_first_index_job0: int = int(jd[job_key]["position"]["slot_skill_first_index"][0])
	var slot_skill_first_index_job1: int = int(jd[job_key]["position"]["slot_skill_first_index"][1])

	self.thinboard_0_image[thinboard_image_index].Show()
	self.thinboard_1_image[thinboard_image_index].Show()
	self.GetChild("slot_0_bg_%d" % slot_count).Show()
	self.GetChild("slot_0_%d" % slot_count).Show()
	self.GetChild("slot_1_bg_%d" % slot_count).Show()
	self.GetChild("slot_1_%d" % slot_count).Show()

	for i in range(slot_count):
		var s0 = self.GetChild("slot_0_%d" % slot_count)
		s0.SetSkillSlotNew(i, i + slot_skill_first_index_job0, 3, 40)
		s0.SetCoverButton(i)
		s0.DisableCoverButton(i)

		var s1 = self.GetChild("slot_1_%d" % slot_count)
		s1.SetSkillSlotNew(i, i + slot_skill_first_index_job1, 3, 40)
		s1.SetCoverButton(i)
		s1.DisableCoverButton(i)

	for i in range(2):
		self.GetChild("title_%d_value" % i).SetText(jd[job_key]["desc"]["header_title"][i])
		self.GetChild("thinboard_circle%d_desc0" % i).SetText(jd[job_key]["desc"]["footer_title"][i])
		self.GetChild("thinboard_circle%d_desc1" % i).SetText(jd[job_key]["desc"]["footer_desc"][i])

	self.Show()
	self.SetTop()

# uiskillselectnew.py:148 SkillSelectWindowNew.Close
func Close():
	self.Hide()

# uiskillselectnew.py:151 SkillSelectWindowNew.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
