class_name ScriptStyle
extends RefCounted
## Finds what is wrong with the form of a script: header, length and types.

const LONGEST := 250
## The header comes right after class_name and extends.
const HEADER := "\\A(@tool\\n|@icon.*\\n|class_name .*\\n|extends .*\\n)*## \\S"
const UNTYPED_VARIABLE := "(?m)^[ \\t]*(?:@.*[ \\t])?(?:static )?var \\w+(?:[ \\t]*=.*)?$"
## The name, the parameters (which may hold brackets of their own) and the arrow.
const FUNCTION := "(?m)^[^\"#\\n]*?\\bfunc\\b *(\\w*)\\(((?:[^()]|\\((?:[^()]|\\([^()]*\\))*\\))*)\\)( ->)?"

var _header := RegEx.create_from_string(HEADER)
var _untyped_variable := RegEx.create_from_string(UNTYPED_VARIABLE)
var _function := RegEx.create_from_string(FUNCTION)


func problems_in(text: String) -> Array[String]:
	var problems: Array[String] = []
	var source := text.replace("\r\n", "\n")
	if _header.search(source) == null:
		problems.append("has no ## line at the top that says what it is for")
	var length := source.count("\n")
	if length >= LONGEST:
		problems.append("has %d lines; the most is %d" % [length, LONGEST - 1])
	for found in _untyped_variable.search_all(source):
		problems.append("has a variable without a type: " + found.get_string().strip_edges())
	for found in _function.search_all(source):
		if found.get_string(3) == "":
			problems.append("has a function without a return type: " + found.get_string(1))
		for parameter in _split(found.get_string(2)):
			if ":" not in parameter:
				problems.append("has a parameter without a type: " + parameter)
	return problems


## Splits at the commas that are not inside brackets.
func _split(parameters: String) -> Array[String]:
	var parts: Array[String] = [""]
	var depth := 0
	for letter in parameters:
		if letter in "([{":
			depth += 1
		elif letter in ")]}":
			depth -= 1
		if letter == "," and depth == 0:
			parts.append("")
		else:
			parts[-1] += letter
	var trimmed: Array[String] = []
	for part in parts:
		if part.strip_edges() != "":
			trimmed.append(part.strip_edges())
	return trimmed
