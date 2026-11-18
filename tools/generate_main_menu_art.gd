## Salva o céu e as três faixas de gramado do menu (MainMenuArt) em res://assets/ui/main_menu/.
## Só cria o que falta; "-- --force" refaz tudo (sobrescreve a arte final!).
##   godot --headless --path . --script res://tools/generate_main_menu_art.gd [-- --force]
extends SceneTree

const DIR := "res://assets/ui/main_menu/"
const Art := preload("res://scripts/ui/main_menu_art.gd")


func _init() -> void:
	var force := "--force" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_save(Art.sky(), "bg_sky", force)
	for layer in Art.grass_count():
		_save(Art.grass(layer), Art.grass_name(layer), force)
	quit()


func _save(image: Image, name: String, force: bool) -> void:
	var path := DIR + name + ".png"
	if FileAccess.file_exists(path) and not force:
		return
	image.save_png(ProjectSettings.globalize_path(path))
	print("criado ", path)
