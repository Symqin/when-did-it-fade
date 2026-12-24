class_name Check
extends RefCounted
## Collects what a test finds out.

var failures: Array[String] = []
var count := 0


func is_true(value: bool, description: String) -> void:
	count += 1
	if not value:
		failures.append(description)


func are_equal(actual: Variant, expected: Variant, description: String) -> void:
	is_true(is_same(typeof(actual), typeof(expected)) and actual == expected,
			"%s: expected %s, got %s" % [description, expected, actual])
