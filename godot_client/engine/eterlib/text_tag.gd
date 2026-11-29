# EterLib/TextTag.cpp: the |c |r |H |h |E |e || tags of chat and tooltip text. The free functions
# are statics here; a `const wchar_t * src` is the String and the index it points at.
class_name TextTag
extends RefCounted

# TextTag.h:3
const TEXT_TAG_PLAIN := 0
const TEXT_TAG_TAG := 1
const TEXT_TAG_COLOR := 2
const TEXT_TAG_HYPERLINK_START := 3
const TEXT_TAG_HYPERLINK_END := 4
const TEXT_TAG_RESTORE_COLOR := 5
const TEXT_TAG_EMOJI_START := 6
const TEXT_TAG_EMOJI_END := 7


# TextTag.cpp:5 GetTextTag(src + at, maxLen, tagLen, extraInfo): returns [tag, tagLen, extraInfo].
static func GetTextTag(src: String, at: int, maxLen: int) -> Array:
	var tagLen := 1
	if maxLen < 2 or src[at] != "|":
		return [TEXT_TAG_PLAIN, tagLen, ""]
	var cur := src[at + 1]
	if cur == "c":
		if maxLen < 10:
			return [TEXT_TAG_PLAIN, tagLen, ""]
		return [TEXT_TAG_COLOR, 10, src.substr(at + 2, 8)]
	elif cur == "|":
		return [TEXT_TAG_TAG, 2, ""]
	elif cur == "r":
		return [TEXT_TAG_RESTORE_COLOR, 2, ""]
	elif cur == "H":
		return [TEXT_TAG_HYPERLINK_START, 2, ""]
	elif cur == "h":
		return [TEXT_TAG_HYPERLINK_END, 2, ""]
	elif cur == "E":
		return [TEXT_TAG_EMOJI_START, 2, ""]
	elif cur == "e":
		return [TEXT_TAG_EMOJI_END, 2, ""]
	return [TEXT_TAG_PLAIN, tagLen, ""]


# TextTag.cpp:58 GetTextTagOutputString
static func GetTextTagOutputString(src: String, src_len: int) -> String:
	var dst := ""
	var hyperlinkStep := 0
	var i := 0
	while i < src_len:
		var r := GetTextTag(src, i, src_len - i)
		var tag: int = r[0]
		if tag == TEXT_TAG_PLAIN or tag == TEXT_TAG_TAG:
			if hyperlinkStep == 0:
				dst += src[i]
		elif tag == TEXT_TAG_HYPERLINK_START:
			hyperlinkStep = 1
		elif tag == TEXT_TAG_HYPERLINK_END:
			hyperlinkStep = 0
		elif tag == TEXT_TAG_EMOJI_START:
			hyperlinkStep = 1
		elif tag == TEXT_TAG_EMOJI_END:
			hyperlinkStep = 0
		i += int(r[1])
	return dst


# TextTag.cpp:93 GetTextTagInternalPosFromRenderPos
static func GetTextTagInternalPosFromRenderPos(src: String, src_len: int, offset: int) -> int:
	var output_len := 0
	var hyperlinkStep := 0
	var color_tag := false
	var internal_offset := 0
	var i := 0
	while i < src_len:
		var r := GetTextTag(src, i, src_len - i)
		var tag: int = r[0]
		if tag == TEXT_TAG_COLOR:
			color_tag = true
			internal_offset = i
		elif tag == TEXT_TAG_RESTORE_COLOR:
			color_tag = false
		elif tag == TEXT_TAG_PLAIN or tag == TEXT_TAG_TAG:
			if hyperlinkStep == 0:
				if not color_tag:
					internal_offset = i
				if offset <= output_len:
					return internal_offset
				output_len += 1
		elif tag == TEXT_TAG_HYPERLINK_START:
			hyperlinkStep = 1
		elif tag == TEXT_TAG_HYPERLINK_END:
			hyperlinkStep = 0
		elif tag == TEXT_TAG_EMOJI_START:
			hyperlinkStep = 1
		elif tag == TEXT_TAG_EMOJI_END:
			hyperlinkStep = 0
		i += int(r[1])
	return internal_offset


# TextTag.cpp:145 GetTextTagOutputLen
static func GetTextTagOutputLen(src: String, src_len: int) -> int:
	var output_len := 0
	var hyperlinkStep := 0
	var i := 0
	while i < src_len:
		var r := GetTextTag(src, i, src_len - i)
		var tag: int = r[0]
		if tag == TEXT_TAG_PLAIN or tag == TEXT_TAG_TAG:
			if hyperlinkStep == 0:
				output_len += 1
		elif tag == TEXT_TAG_HYPERLINK_START:
			hyperlinkStep = 1
		elif tag == TEXT_TAG_HYPERLINK_END:
			hyperlinkStep = 0
		elif tag == TEXT_TAG_EMOJI_START:
			hyperlinkStep = 1
		elif tag == TEXT_TAG_EMOJI_END:
			hyperlinkStep = 0
		i += int(r[1])
	return output_len


static func _At(src: String, i: int) -> String:
	return src[i] if i >= 0 and i < src.length() else ""


# TextTag.cpp:173 FindColorTagStartPosition(src + at, src_len): looks backwards from `at`.
static func FindColorTagStartPosition(src: String, at: int, src_len: int) -> int:
	if src_len < 2:
		return 0
	var wcStarts := "c"
	var wcEnds := "r"
	if EterLibUtil.GetDefaultCodePage() == EterLibUtil.CP_ARABIC:
		wcStarts = "h"
		wcEnds = "h"
	var cur := at
	if _At(src, cur) == wcEnds and _At(src, cur - 1) == "|":
		var length := src_len
		if length >= 2 and _At(src, cur - 2) == "|":
			return 1
		cur -= 2
		length -= 2
		while length > 1:
			if _At(src, cur) == wcStarts and _At(src, cur - 1) == "|":
				return (at - cur) + 1
			cur -= 1
			length -= 1
		return src_len
	elif _At(src, cur) == "|" and _At(src, cur - 1) == "|":
		return 1
	return 0


# TextTag.cpp:219 FindColorTagEndPosition(src + at, src_len)
static func FindColorTagEndPosition(src: String, at: int, src_len: int) -> int:
	var wcStarts := "c"
	var wcEnds := "r"
	if EterLibUtil.GetDefaultCodePage() == EterLibUtil.CP_ARABIC:
		wcStarts = "h"
		wcEnds = "h"
	var cur := at
	if src_len >= 4 and _At(src, cur) == "|" and _At(src, cur + 1) == wcStarts:
		var left := src_len - 2
		cur += 2
		while left > 1:
			if _At(src, cur) == "|" and _At(src, cur + 1) == wcEnds:
				return (cur - at) + 1
			left -= 1
			cur += 1
	elif src_len >= 2 and _At(src, cur) == "|" and _At(src, cur + 1) == "|":
		return 1
	return 0
