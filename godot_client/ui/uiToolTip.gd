class_name uiToolTip
## Port of `client/root/uitooltip.py`.

const ToolTip = preload("res://ui/uiToolTip/tool_tip.gd") # uitooltip.py:78
const ItemToolTip = preload("res://ui/uiToolTip/item_tool_tip.gd") # uitooltip.py:536
const HyperlinkItemToolTip = preload("res://ui/uiToolTip/hyperlink_item_tool_tip.gd") # uitooltip.py:4305
const SkillToolTip = preload("res://ui/uiToolTip/skill_tool_tip.gd") # uitooltip.py:4358

const WARP_SCROLLS: Array = [22011, 22000, 22010]

# uitooltip.py:27 percentage
static func percentage(part: float, whole: float) -> float:
	if whole == 0.0:
		return 0.0
	return 100.0 * part / whole

# uitooltip.py:42 chop
static func chop(n: float) -> float:
	return floorf(n * 10.0) / 10.0

# uitooltip.py:45 SplitDescription
static func SplitDescription(desc: String, limit: int) -> Array:
	var total_len: int = desc.length()
	if total_len == 0:
		return []
	var result: Array = []
	var cur: int = 0
	while cur < total_len:
		var end_idx: int = mini(cur + limit, total_len)
		result.append(desc.substr(cur, end_idx - cur))
		cur = end_idx
	return result
