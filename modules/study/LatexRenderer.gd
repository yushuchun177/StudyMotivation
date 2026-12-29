class_name LatexRenderer
extends RefCounted
## 内嵌 LaTeX 子集编译器：把小学常用数学公式编译为 RichTextLabel BBCode。
## 纯 GDScript 实现，不依赖任何外部字体、图片或插件。

const SYMBOLS: Dictionary = {
	"\\times": "×", "\\div": "÷", "\\pm": "±", "\\mp": "∓",
	"\\leq": "≤", "\\ge": "≥", "\\geq": "≥", "\\neq": "≠", "\\approx": "≈",
	"\\angle": "∠", "\\triangle": "△", "\\circ": "°", "\\pi": "π",
	"\\cdot": "·", "\\percent": "%", "\\left": "", "\\right": "",
	"\\quad": "  ", "\\qquad": "    ", "\\,": " ", "\\;": " ", "\\ ": " "
}

## 主接口：输入 LaTeX 字符串，输出 RichTextLabel BBCode 文本。
static func render(formula: String) -> String:
	var s: String = _compile(formula)
	if s.is_empty():
		return ""
	return "[center][color=#f2c14e]" + s + "[/color][/center]"

## 编译为纯文本，供 Button 等不支持 BBCode 的控件使用。
static func to_plain(formula: String) -> String:
	return _compile(formula).replace("[sup]", "^").replace("[/sup]", "").replace("[sub]", "_").replace("[/sub]", "")

static func _compile(formula: String) -> String:
	var s: String = formula.strip_edges()
	if s.is_empty():
		return ""
	s = _expand_group_command(s, "\\frac", "frac")
	s = _expand_group_command(s, "\\sqrt", "sqrt")
	s = _expand_braced_command(s, "\\text")
	s = _expand_scripts(s)
	for key in SYMBOLS.keys():
		s = s.replace(key, str(SYMBOLS[key]))
	return s.replace("{", "").replace("}", "")

static func _expand_group_command(s: String, cmd: String, kind: String) -> String:
	var out: String = ""
	var pos: int = 0
	while true:
		var idx: int = s.find(cmd, pos)
		if idx < 0:
			out += s.substr(pos)
			break
		out += s.substr(pos, idx - pos)
		var p1: int = s.find("{", idx + cmd.length())
		if p1 < 0:
			out += s.substr(idx)
			break
		var p2: int = _balanced_end(s, p1)
		if p2 < 0:
			out += s.substr(idx)
			break
		var arg1: String = s.substr(p1 + 1, p2 - p1 - 1)
		var p3: int = s.find("{", p2 + 1)
		if kind == "frac" and p3 >= 0:
			var p4: int = _balanced_end(s, p3)
			if p4 >= 0:
				var arg2: String = s.substr(p3 + 1, p4 - p3 - 1)
				out += "(" + arg1 + ")÷(" + arg2 + ")"
				pos = p4 + 1
				continue
		out += ("√(" + arg1 + ")") if kind == "sqrt" else arg1
		pos = p2 + 1
	return out

static func _expand_braced_command(s: String, cmd: String) -> String:
	var out: String = ""
	var pos: int = 0
	while true:
		var idx: int = s.find(cmd, pos)
		if idx < 0:
			out += s.substr(pos)
			break
		out += s.substr(pos, idx - pos)
		var p1: int = s.find("{", idx + cmd.length())
		if p1 < 0:
			out += s.substr(idx)
			break
		var p2: int = _balanced_end(s, p1)
		if p2 < 0:
			out += s.substr(idx)
			break
		out += s.substr(p1 + 1, p2 - p1 - 1)
		pos = p2 + 1
	return out

static func _expand_scripts(s: String) -> String:
	var out: String = ""
	var i: int = 0
	while i < s.length():
		var ch: String = s[i]
		if (ch == "^" or ch == "_") and i + 1 < s.length():
			var tag: String = "sup" if ch == "^" else "sub"
			var next_ch: String = s[i + 1]
			if next_ch == "{":
				var end: int = _balanced_end(s, i + 1)
				if end > i + 2:
					out += "[%s]%s[/%s]" % [tag, s.substr(i + 2, end - i - 2), tag]
					i = end + 1
					continue
			elif next_ch.is_valid_identifier() or next_ch.is_valid_int():
				out += "[%s]%s[/%s]" % [tag, next_ch, tag]
				i += 2
				continue
		out += ch
		i += 1
	return out

static func _balanced_end(s: String, open_idx: int) -> int:
	if open_idx < 0 or open_idx >= s.length() or s[open_idx] != "{":
		return -1
	var depth: int = 0
	for i in range(open_idx, s.length()):
		if s[i] == "{":
			depth += 1
		elif s[i] == "}":
			depth -= 1
			if depth == 0:
				return i
	return -1
