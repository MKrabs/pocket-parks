class_name Steps
extends RefCounted
# A short click-through sequence of lines: current() is the one showing, next() moves on and says when it's past the
# last. Used by FirstCatch for its bubbles.

var lines: Array[String] = []
var at := 0

func _init(l: Array[String] = []) -> void:
	lines = l

func current() -> String:
	return lines[at] if at < lines.size() else ""

func last() -> bool:
	return at >= lines.size() - 1

## Move on; true once every line has been shown (the click that closes).
func next() -> bool:
	at += 1
	return at >= lines.size()
