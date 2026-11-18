# Lista as licenças de terceiros que o próprio Godot informa (para os créditos).
#   godot --headless --path . --script res://tools/qa/licenses_dump.gd
extends SceneTree


func _initialize() -> void:
	for info: Dictionary in Engine.get_copyright_info():
		var parts: Array = info.get("parts", [])
		var licenses := PackedStringArray()
		for part: Dictionary in parts:
			licenses.append(String(part.get("license", "")))
		print("%s | %s" % [info.get("name", ""), ", ".join(licenses)])
	quit()
