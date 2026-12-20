# Luz da noite nos interiores e reflexos na água (Codex, 20/12).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_luz_reflexos
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/luz_reflexos/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	await _test_interior()
	await _test_reflections()

	InteriorLights.debug_night = -1.0
	WaterReflections.debug_night = -1.0
	WaterReflections.debug_season = ""
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _test_interior() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	InteriorLights.debug_night = 0.0
	await _main.change_map("casa_tiao", "porta", false, true)
	await _wait()
	var lights := _main.current_map.get_node_or_null("InteriorLights") as InteriorLights
	_check(lights != null, "Casa do Tião ganha a luz da noite")
	if lights == null:
		return
	_check(lights.moons.size() == 1 and lights.moons[0].texture.resource_path.ends_with("janelas/fundo_casa_tiao_v3_2x.png"), "Luar do fundo certo")
	var lamp: Dictionary = lights.sources.filter(func(s: Dictionary) -> bool: return s["kind"] == "lampiao_banquinho")[0] if not lights.sources.is_empty() else {}
	_check(not lamp.is_empty(), "Lampião no banquinho reconhecido")
	if lamp.is_empty():
		return
	var sprite: Sprite2D = lamp["sprite"]
	var halo: Sprite2D = lamp["halo"]
	_check(sprite.texture.resource_path == "res://assets/interior/lampiao_banquinho.png" and not halo.visible and lights.moons[0].modulate.a == 0.0,
		"De dia: arte original, sem halo e sem luar")
	InteriorLights.debug_night = 1.0
	await _wait()
	_check(sprite.hframes == 4 and sprite.vframes == 4 and sprite.texture.resource_path.ends_with("acesos/lampiao_banquinho_2x.png"), "De noite: a folha acesa 4×4")
	_check(halo.visible and halo.modulate.a > 0.2 and (halo.material as CanvasItemMaterial).blend_mode == CanvasItemMaterial.BLEND_MODE_ADD, "Halo somado e aceso")
	_check(lights.moons[0].modulate.a > 0.5, "Luar acende")
	var f0 := sprite.frame
	await get_tree().create_timer(0.25).timeout
	_check(sprite.frame != f0, "A chama anima")
	GameState.weather_today = "tempestade"
	await _wait()
	_check(lights.moons[0].modulate.a < 0.3, "Tempestade apaga quase todo o luar")
	InteriorLights.debug_night = 0.0
	await _wait()
	_check(sprite.hframes == 1 and sprite.texture.resource_path == "res://assets/interior/lampiao_banquinho.png", "Amanhece: volta a arte de antes")
	for kind: String in InteriorLights.SOURCES:
		_check(ResourceLoader.exists(InteriorLights.DIR + "acesos/%s_2x.png" % kind), "Folha acesa: " + kind)
	await _main.change_map("farm", "porta_casa", false, true)
	await _wait()
	_check(_main.current_map.get_node_or_null("InteriorLights") == null, "Lá fora não tem luz de interior")


func _test_reflections() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.weather_today = "sol"
	WaterReflections.debug_night = 0.0
	await _main.change_map("road", "saida_fazenda", false, true)
	await _wait()
	var refl: WaterReflections = _main.reflections
	_check(refl != null and refl.get_parent() == _main.current_map and refl.clip_children == CanvasItem.CLIP_CHILDREN_ONLY, "Estrada: camada de reflexos com recorte")
	if refl == null:
		return
	_check(refl.get_index() == _main.current_map.get_node("AguaFunda").get_index() + 1, "Logo acima da água")
	_check(refl.water_cells.size() > 50 and refl.items.size() > 5 and not refl.sparkles.is_empty(), "Miolo, objetos e brilhos (%d, %d, %d)" % [refl.water_cells.size(), refl.items.size(), refl.sparkles.size()])
	_check(refl.items.all(func(it: Dictionary) -> bool: return String((it["sprite"] as Sprite2D).texture.resource_path).contains("/primavera/") or String((it["sprite"] as Sprite2D).texture.resource_path).contains("construcoes")), "Plantas na arte da primavera")
	var item: Dictionary = refl.items[0]
	var sprite: Sprite2D = item["sprite"]
	var f0 := sprite.frame
	await get_tree().create_timer(0.3).timeout
	_check(sprite.frame != f0 and sprite.visible, "Reflexo ondula (4×4 a 8 fps)")
	(item["source"] as Sprite2D).visible = false
	await _wait()
	_check(not sprite.visible, "Objeto sumiu (árvore cortada): reflexo some")
	(item["source"] as Sprite2D).visible = true
	var a_sun := sprite.modulate.a
	GameState.weather_today = "tempestade"
	await _wait()
	_check(sprite.modulate.a < a_sun, "Tempestade apaga os reflexos")
	GameState.weather_today = "sol"
	WaterReflections.debug_night = 1.0
	await _wait(40)
	_check(refl.sparkle_kind() == "noite" and (refl.sparkles[0]["sprite"] as Sprite2D).texture.resource_path.contains("brilhos/noite_"), "Brilhos da noite")
	WaterReflections.debug_night = 0.0
	WaterReflections.debug_season = "winter"
	await _wait()
	_check(refl.season == "winter" and refl.items.all(func(it: Dictionary) -> bool: return not String((it["sprite"] as Sprite2D).texture.resource_path).contains("/primavera/")), "Virada de estação refaz os reflexos")
	WaterReflections.debug_season = ""
	_check(WaterReflections.plant_of(Rect2(380, 218, 128, 34), true) == "arvore_media" and WaterReflections.plant_of(Rect2(380, 120, 128, 98), true) == "", "Árvore: reflexo no tronco, não na copa")
	await _main.change_map("mine", "", false, true)
	await _wait()
	var mine_refl: WaterReflections = _main.current_map.get_node_or_null("Reflexos")
	_check(mine_refl == null or mine_refl.sparkles.is_empty(), "Mina: sem brilho de céu")
	await _main.change_map("house", "porta", false, true)
	await _wait()
	_check(_main.current_map.get_node_or_null("Reflexos") == null, "Sem água, sem camada")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
