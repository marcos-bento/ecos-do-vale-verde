# Interiores modulares do Codex (22/12): fundos "_neutro" com vidros transparentes, móveis com a sombra
# de contato no PNG, vista da estação (a primavera explícita), sol e luar pintados e as luzes modulares
# (halo, brilho e chama por cima do móvel apagado, cada uma com o seu interruptor).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_interiores_modulares
extends Node

var _failures := 0
var _main: Node

## Mapa -> luzes modulares esperadas (tipo -> quantas).
const LIGHTS := {
	"posto_saude": {"lampiao_posto": 2}, "escola": {"lampiao_escola": 2}, "cooperativa": {"lampiao_cooperativa": 2},
	"casa_rosa": {"fogao_rosa": 1, "leitura_rosa": 1, "lampiao_banquinho": 1}, "casa_tonho": {"fogao_tonho": 1, "lampiao_banquinho": 1},
	"pousada": {"forno_padaria": 1, "arandela_pousada": 2}, "pousada_quartos": {"abajur_pousada": 3},
	"casa_marina": {"aquario": 1}, "casa_cida": {"fogao_cida": 1}, "casa_tiao": {"fogao_tiao": 1, "lampiao_tiao": 1, "velas_tiao": 1},
	"greenhouse": {"lampiao_estufa": 3},
	"carpintaria": {}, "casa_rafa": {}, "casa_elias": {}, "galinheiro": {}, "curral": {},
	# 23/12: cabana (sem o fogão, que vem com a melhoria) e Empório.
	"house": {}, "shop": {},
}


func run() -> int:
	SaveManager.save_dir = "user://test_saves/interiores_modulares/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.new_game()
	GameState.clock_enabled = false

	_test_layout_data()
	await _test_rooms()
	await _test_switches()
	await _test_shelters()
	_test_spring_view()
	await _test_cabin_and_forge()

	InteriorLights.debug_night = -1.0
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


## Toda peça existe, e a parte útil (sem a margem da sombra) cabe no fundo de 16×11 células.
func _test_layout_data() -> void:
	for id: String in ResidentHomeMap.LAYOUTS:
		var layout: Dictionary = ResidentHomeMap.LAYOUTS[id]
		# A oficina da Joana (22/12) tem fundo e peças próprios, sem margem de sombra: teste à parte.
		if id == "oficina_joana":
			continue
		var ok := String(layout["backdrop"]).ends_with("_neutro.png") and int(layout.get("margin", 0)) == 8
		for prop: Array in layout["props"]:
			var path := ResidentHomeMap.ART + String(prop[0])
			if not ResourceLoader.exists(path):
				ok = false
				print("    (falta %s)" % path)
				continue
			var size := (load(path) as Texture2D).get_size() - Vector2(16, 10)
			var corner: Vector2 = prop[1]
			ok = ok and corner.x >= 0 and corner.y >= 0 and corner.x + size.x <= 1024 and corner.y + size.y <= 704
		_check(ok, "%s: fundo modular e peças dentro da sala" % id)
	for id: String in ["casa_tiao", "casa_cida"]:
		var spec: Dictionary = GameData.HOMES[id]
		var ok := String(spec["backdrop"]).ends_with("_neutro.png") and int(spec["shadow_px"]) == 10
		for piece: Array in spec["furniture"]:
			ok = ok and ResourceLoader.exists("res://assets/interior/%s.png" % piece[0])
		_check(ok, "%s: fundo modular e móveis de %s" % [id, "tiao/" if id == "casa_tiao" else "casa_cida/"])


func _test_rooms() -> void:
	InteriorLights.debug_night = 0.0
	for id: String in LIGHTS:
		await _main.change_map(id, "", false, true)
		await _wait()
		var map: GameMap = _main.current_map
		var lights := map.get_node_or_null("InteriorLights") as InteriorLights
		_check(lights != null and lights.suns.size() == 1 and lights.moons.size() == 1, "%s: sol e luar pintados" % id)
		if lights == null:
			continue
		var count := {}
		for m: Dictionary in lights.modular:
			count[m["kind"]] = int(count.get(m["kind"], 0)) + 1
		_check(count == LIGHTS[id], "%s: luzes modulares %s" % [id, str(LIGHTS[id])])
		# De dia: as chamas de noite estão apagadas (o forno e a água do aquário ficam o dia todo).
		var day_ok := true
		for m: Dictionary in lights.modular:
			var flame_should: bool = m["always"]
			day_ok = day_ok and (m["halo"] as Sprite2D).visible == (m["always"] and not m["night_glow"])
			if m["flame"] != null:
				day_ok = day_ok and (m["flame"] as Sprite2D).visible == flame_should
		_check(day_ok and lights.suns[0].visible, "%s: de dia, sol aceso e só o que fica sempre aceso" % id)
		var view := map.get_node_or_null("WindowView") as WindowView
		if not ["galinheiro", "curral"].has(id):
			_check(view != null and view.beams.is_empty() and not view.overlays.is_empty(), "%s: vista nas janelas, sem feixes por cima do sol pintado" % id)
		var entry := map.get_entry("porta")
		_check(entry != null and not map.is_blocked(map.world_to_cell(entry.global_position)), "%s: a entrada continua livre" % id)


func _test_switches() -> void:
	InteriorLights.debug_night = 1.0
	await _main.change_map("posto_saude", "", false, true)
	await _wait()
	var lights := _main.current_map.get_node("InteriorLights") as InteriorLights
	var lit := lights.modular.all(func(m: Dictionary) -> bool: return (m["halo"] as Sprite2D).visible and (m["flame"] as Sprite2D).visible)
	_check(lit and not lights.suns[0].visible, "Posto à noite: os dois lampiões acesos, sem sol")
	await get_tree().create_timer(0.2).timeout
	var a: Dictionary = lights.modular[0]
	var b: Dictionary = lights.modular[1]
	_check((a["flame"] as Sprite2D).frame != (b["flame"] as Sprite2D).frame and (a["glow"] as Sprite2D).frame == (a["flame"] as Sprite2D).frame,
		"Os dois lampiões fora de fase; brilho e chama do mesmo lampião juntos")
	_check((a["sprite"] as Sprite2D).texture.resource_path.ends_with("lampiao_posto_apagado.png"), "O lampião continua com a arte apagada por baixo")
	# Halo no lugar da tabela do Codex: canto (246,24) na arte 2× do fundo.
	var halo: Sprite2D = a["halo"]
	var fundo := _main.current_map.get_node("Fundo") as Sprite2D
	var at := fundo.to_local(halo.to_global(Vector2.ZERO))
	_check(at.distance_to(Vector2(246, 24)) < 0.6, "Halo do lampião esquerdo no canto da tabela (%s)" % str(at))
	# Casa do Rafa: a luz vermelha liga e desliga por conta própria, de dia ou de noite.
	await _main.change_map("casa_rafa", "", false, true)
	await _wait()
	var rafa := _main.current_map as ResidentHomeMap
	_check(rafa.darkroom != null and not rafa.darkroom.visible, "Casa do Rafa: luz vermelha começa desligada")
	rafa.set_darkroom(true)
	_check(rafa.darkroom.visible, "Casa do Rafa: luz vermelha liga")
	# Marina: o aquário anima sempre; a luz e o halo atrás só à noite.
	await _main.change_map("casa_marina", "", false, true)
	await _wait()
	var marina := _main.current_map.get_node("InteriorLights") as InteriorLights
	var tank: Dictionary = marina.modular[0]
	_check((tank["flame"] as Sprite2D).visible and (tank["glow"] as Sprite2D).visible and (tank["halo"] as Sprite2D).show_behind_parent,
		"Aquário à noite: água, luz e halo atrás do móvel")
	InteriorLights.debug_night = 0.0
	await _wait()
	_check((tank["flame"] as Sprite2D).visible and not (tank["glow"] as Sprite2D).visible, "Aquário de dia: a água anima, a luz apaga")


func _test_shelters() -> void:
	await _main.change_map("curral", "", false, true)
	await _wait()
	var map := _main.current_map as ShelterMap
	var left := map.get_node("Props/CochoEsquerdo") as Sprite2D
	var bottom := left.position.y
	map._show_trough(true)
	_check(left.texture == ShelterMap.COCHO_FULL and left.position.y == bottom and left.offset == Vector2(-8, -56), "Curral: cocho cheio sem sair do lugar")
	map._show_trough(false)
	_check(left.texture == ShelterMap.COCHO_EMPTY and left.offset == Vector2(-8, -56), "Curral: cocho vazio no mesmo lugar")
	await _main.change_map("galinheiro", "", false, true)
	await _wait()
	var nest := _main.current_map.get_node_or_null("Props/ninhos_galinheiro") as Sprite2D
	_check(nest != null and nest.get_child_count() == 4 and (nest.get_child(0) as Sprite2D).texture.resource_path.contains("galinheiro/ovos_"),
		"Galinheiro: quatro ovos nos ninhos novos")


func _test_spring_view() -> void:
	var pair := WindowView.view_for("res://assets/interior/fundo_escola_neutro.png", "spring")
	_check((pair[0] as Texture2D).resource_path.ends_with("vistas/fundo_escola_neutro_primavera.png")
		and (pair[1] as Texture2D).resource_path.ends_with("vistas/fundo_escola_neutro_primavera_janelas.png"), "Primavera explícita no fundo modular")
	var old := WindowView.view_for("res://assets/interior/fundo_quarto.png", "spring")
	_check((old[0] as Texture2D).resource_path == "res://assets/interior/fundo_quarto.png", "Fundo antigo continua com a própria paisagem na primavera")


## Cabana com o fogão modular, oficina da Joana (forja acesa no horário dela) e as noites de revelação.
func _test_cabin_and_forge() -> void:
	InteriorLights.debug_night = -1.0
	GameState.new_game()
	GameState.upgrades["house"] = 3
	GameState.clock_enabled = false
	await _main.change_map("house", "porta", false, true)
	await _wait()
	var map: GameMap = _main.current_map
	var lights := map.get_node_or_null("InteriorLights") as InteriorLights
	var stove: Array = lights.modular.filter(func(m: Dictionary) -> bool: return m["kind"] == "fogao_cabana") if lights != null else []
	_check(stove.size() == 1 and (stove[0]["flame"] as Sprite2D).visible and (stove[0]["sprite"] as Sprite2D).texture.resource_path.ends_with("fogao_cabana_apagado.png"),
		"Cabana: fogão modular com o fogo aceso por cima do fogão apagado")
	_check(map.find_child("EstanteQuarto", true, false) != null and map.find_child("Utensilios", true, false) != null
		and map.find_child("TV", true, false) != null, "Cabana nível 3: cômoda, utensílios e TV com a arte nova")
	var tv_screen := map.find_child("Tela", true, false) as Sprite2D
	_check(tv_screen != null and tv_screen.offset.is_equal_approx(Vector2(-80 + 80, -80) + HouseExtras.TV_SCREEN_SHIFT + Vector2(TvSet.SCREEN_RECT.position)),
		"TV: a tela no vidro da TV nova (%s)" % (str(tv_screen.offset) if tv_screen else "-"))
	await _main.change_map("oficina_joana", "porta", false, true)
	await _wait()
	map = _main.current_map
	lights = map.get_node_or_null("InteriorLights") as InteriorLights
	var forge: Array = lights.modular.filter(func(m: Dictionary) -> bool: return m["kind"] == "forja_joana") if lights != null else []
	_check(forge.size() == 1 and lights.suns.size() == 1, "Oficina: forja com brasas e sol pintado")
	var door := map.get_interactable(Vector2i(4, 7))
	_check(door != null and door.target_map == "village" and door.target_entry == "porta_ferraria", "Oficina: porta de volta à ferraria")
	var counter := map.get_interactable(Vector2i(2, 3))
	_check(counter != null and counter.shop_id == "ferraria", "Oficina: o balcão da ferraria na bancada")
	var entry := map.get_entry("porta")
	_check(entry != null and not map.is_blocked(map.world_to_cell(entry.global_position)) and not map.is_blocked(GameData.JOANA_FORGE_CELL),
		"Oficina: entrada e lugar da Joana livres")
	if forge.size() == 1:
		GameState.clock_enabled = true
		GameState.set_minutes(600)
		lights._apply(true)
		var lit_day: bool = (forge[0]["flame"] as Sprite2D).visible and (forge[0]["halo"] as Sprite2D).visible
		GameState.set_minutes(1300)
		lights._apply(true)
		_check(lit_day and not (forge[0]["flame"] as Sprite2D).visible, "Forja: brasas acesas no horário da Joana, apagadas à noite")
		GameState.clock_enabled = false
	_check(GameData.npc_slot("joana", 600, false).get("map", "") == "oficina_joana", "Joana trabalha dentro da oficina")
	_check(ResidentHomeMap.darkroom_lit(2, 1200) and not ResidentHomeMap.darkroom_lit(2, 1000) and not ResidentHomeMap.darkroom_lit(3, 1200)
		and ResidentHomeMap.darkroom_lit(5, 1260), "Rafa revela os filmes às terças e sextas, das 19h às 22h")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
