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
	_check(lights.moons.size() == 1 and lights.moons[0].texture.resource_path.ends_with("janelas/fundo_casa_tiao_neutro.png"), "Luar do fundo certo")
	_check(lights.suns.size() == 1 and lights.suns[0].texture.resource_path.ends_with("sol/fundo_casa_tiao_neutro.png") and lights.suns[0].visible,
		"Sol pintado do fundo modular, aceso de dia")
	# Luzes modulares (Codex, 22/12): o móvel fica sempre apagado; aceso ganha halo, brilho e chama por cima.
	var kinds: Array = lights.modular.map(func(m: Dictionary) -> String: return m["kind"])
	_check(kinds.has("fogao_tiao") and kinds.has("lampiao_tiao") and kinds.has("velas_tiao") and lights.sources.is_empty(),
		"Fogão, lampião e velas modulares, sem as velas antigas do LIGHT_LAYOUT")
	var lamp: Dictionary = lights.modular.filter(func(m: Dictionary) -> bool: return m["kind"] == "lampiao_tiao")[0] if kinds.has("lampiao_tiao") else {}
	if lamp.is_empty():
		return
	var sprite: Sprite2D = lamp["sprite"]
	var halo: Sprite2D = lamp["halo"]
	var flame: Sprite2D = lamp["flame"]
	_check(sprite.texture.resource_path.ends_with("tiao/lampiao_banquinho_apagado.png") and not halo.visible and not flame.visible
		and lights.moons[0].modulate.a == 0.0, "De dia: só o lampião apagado, sem halo e sem luar")
	InteriorLights.debug_night = 1.0
	await _wait()
	_check(halo.visible and flame.visible and (lamp["glow"] as Sprite2D).visible and halo.modulate.a > 0.4
		and (halo.material as CanvasItemMaterial).light_mode == CanvasItemMaterial.LIGHT_MODE_UNSHADED, "De noite: halo, brilho e chama, sem a noite por cima")
	_check(sprite.texture.resource_path.ends_with("tiao/lampiao_banquinho_apagado.png") and flame.hframes == 8 and not lights.suns[0].visible,
		"O móvel continua o mesmo; a chama tem 8 quadros; sem sol")
	_check(lights.moons[0].modulate.a > 0.5, "Luar acende")
	var f0 := flame.frame
	await get_tree().create_timer(0.25).timeout
	_check(flame.frame != f0 and (lamp["glow"] as Sprite2D).frame == flame.frame, "A chama anima, com o brilho no mesmo quadro")
	GameState.weather_today = "tempestade"
	await _wait()
	_check(lights.moons[0].modulate.a < 0.3, "Tempestade apaga quase todo o luar")
	InteriorLights.debug_night = 0.0
	await _wait()
	_check(not halo.visible and not flame.visible, "Amanhece: apaga")
	# Peças do LIGHT_LAYOUT (lareira e lampião da casa do Seu Elias): a arte apagada troca pela folha acesa.
	InteriorLights.debug_night = 1.0
	await _main.change_map("casa_elias", "porta", false, true)
	await _wait()
	var elias := _main.current_map.get_node("InteriorLights") as InteriorLights
	var iron: Dictionary = elias.sources.filter(func(s: Dictionary) -> bool: return s["kind"] == "lampiao_ferro")[0]
	_check((iron["sprite"] as Sprite2D).hframes == 4 and (iron["sprite"] as Sprite2D).texture.resource_path.ends_with("acesos/lampiao_ferro_2x.png")
		and (iron["halo"] as Sprite2D).visible, "De noite: a folha acesa 4×4 com halo")
	# Halos sob medida do Codex (23/12): lampião e lareira do Elias com o halo próprio, no centro da tabela.
	var fundo := _main.current_map.get_node("Fundo") as Sprite2D
	var own_ok := true
	for spec: Array in [["lampiao_ferro", "elias/halo_lampiao", Vector2(859, 196)], ["lareira_pedra", "elias/halo_lareira", Vector2(302, 190)]]:
		var src: Dictionary = elias.sources.filter(func(s: Dictionary) -> bool: return s["kind"] == spec[0])[0]
		var own: Sprite2D = src["halo"]
		var at := fundo.to_local(own.to_global(Vector2.ZERO))
		own_ok = own_ok and own.texture.resource_path.ends_with(String(spec[1]) + ".png") and at.distance_to(spec[2]) < 0.6
	_check(own_ok, "Elias: halos próprios do lampião e da lareira, no centro da tabela")
	InteriorLights.debug_night = 0.0
	await _wait()
	_check((iron["sprite"] as Sprite2D).hframes == 1 and (iron["sprite"] as Sprite2D).texture.resource_path.ends_with("apagados/lampiao_ferro_2x.png"),
		"Amanhece: volta a arte apagada")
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
