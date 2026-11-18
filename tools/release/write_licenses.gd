# Gera o texto de licenças de terceiros do próprio Godot (exigido pela licença MIT ao distribuir o jogo).
# Uso: godot --headless --path . --script res://tools/release/write_licenses.gd -- <arquivo de saída>
extends SceneTree


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var out_path: String = args[0] if not args.is_empty() else "LICENCAS_TERCEIROS.txt"
	var lines := PackedStringArray()
	lines.append("Ecos do Vale Verde usa o Godot Engine (https://godotengine.org).")
	lines.append("")
	lines.append("=== Godot Engine ===")
	lines.append(Engine.get_license_text())
	lines.append("")
	lines.append("=== Componentes de terceiros incluídos no Godot ===")
	for info: Dictionary in Engine.get_copyright_info():
		lines.append("")
		lines.append("- " + String(info["name"]))
		for part: Dictionary in info["parts"]:
			for owner: String in part["copyright"]:
				lines.append("  Copyright: " + owner)
			lines.append("  Licença: " + String(part["license"]))
	lines.append("")
	lines.append("=== Textos das licenças ===")
	var licenses := Engine.get_license_info()
	for license_name: String in licenses:
		lines.append("")
		lines.append("--- " + license_name + " ---")
		lines.append(String(licenses[license_name]))
	var file := FileAccess.open(out_path, FileAccess.WRITE)
	file.store_string("\n".join(lines))
	file.close()
	print("Licenças gravadas em ", out_path)
	quit()
