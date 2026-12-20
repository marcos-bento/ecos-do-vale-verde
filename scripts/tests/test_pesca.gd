# Testes headless da pesca com briga: dados dos peixes (raridade, tamanho, dificuldade, jeito de
# nadar), sorteio do tamanho, recordes, a briga (zona verde sobe segurando Usar, medidor enche com o
# peixe dentro e esvazia fora; cheio pesca, vazio escapa), cada espécie dá para pescar segurando
# certo, o HUD do peixe (ficha com espécie, raridade, tamanho escondido e recorde; resultado com o
# tamanho e "novo recorde") e o recorde no save (v19).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_pesca
extends Node

const TEST_DIR := "user://test_saves/pesca/"

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	_main.day_end.fade_time = 0.0

	_test_data()
	_test_sizes_and_records()
	_test_fight_rules()
	_test_every_fish_catchable()
	await _test_hud()
	_test_save()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	var ok := true
	for fish_id: String in GameData.FISH:
		var f: Dictionary = GameData.FISH[fish_id]
		ok = ok and int(f["rarity"]) >= 0 and int(f["rarity"]) < GameData.FISH_RARITY.size()
		ok = ok and int(f["size"][0]) >= 1 and int(f["size"][0]) < int(f["size"][1])
		ok = ok and float(f["difficulty"]) >= 0.0 and float(f["difficulty"]) <= 1.0
		ok = ok and String(f["motion"]) in ["calmo", "misto", "fundo", "saltador"]
		ok = ok and GameData.item_icon(fish_id) != null
	_check(ok, "Cada peixe tem raridade, tamanho, dificuldade, jeito de nadar e ícone")
	_check(int(GameData.FISH["tucunare"]["rarity"]) == 2 and int(GameData.FISH["lambari"]["rarity"]) == 0
		and float(GameData.FISH["tucunare"]["difficulty"]) > float(GameData.FISH["lambari"]["difficulty"]), "Tucunaré: raro e brabo; lambari: comum e manso")


func _test_sizes_and_records() -> void:
	GameState.new_game()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var inside := true
	var total := 0.0
	for i in 400:
		var cm := GameState.roll_fish_size("carpa", rng)
		inside = inside and cm >= 30 and cm <= 70
		total += cm
	_check(inside and total / 400.0 < 50.0, "Tamanho dentro da faixa, os grandes mais raros (média %.1f cm)" % (total / 400.0))
	_check(GameState.fish_record("carpa") == 0 and GameState.record_fish_size("carpa", 40), "Primeira carpa já é recorde")
	_check(not GameState.record_fish_size("carpa", 35) and GameState.fish_record("carpa") == 40, "Menor não muda o recorde")
	_check(GameState.record_fish_size("carpa", 52) and GameState.fish_record("carpa") == 52, "Maior bate o recorde")


func _test_fight_rules() -> void:
	GameState.new_game()
	var fishing: Fishing = _main.fishing
	fishing.rng.seed = 5
	fishing.cast(Vector2.ZERO)
	fishing.state = Fishing.State.BITE
	var hooked: Dictionary = fishing.reel()
	_check(bool(hooked.get("hooked", false)) and fishing.is_fighting() and GameData.FISH.has(fishing.fish_id), "Puxar na mordida fisga e começa a briga")
	var info := fishing.info()
	var size_range: Array = GameData.FISH[fishing.fish_id]["size"]
	_check(info["name"] == GameData.item_name(fishing.fish_id) and int(info["size"]) >= int(size_range[0]) and int(info["size"]) <= int(size_range[1]),
		"Ficha do peixe: nome e tamanho sorteado (%s, %d cm)" % [info["name"], info["size"]])
	_check(fishing.reel().get("ok") == false and fishing.is_fighting(), "Apertar de novo na briga não encerra")
	# Zona: sobe segurando, cai soltando.
	var start := fishing.zone_pos
	fishing.hold_override = true
	for i in 20:
		fishing.progress = 0.5
		fishing._fight(0.02)
	var up := fishing.zone_pos
	fishing.hold_override = false
	fishing.progress = 0.9
	for i in 100:
		fishing.progress = 0.5
		fishing._fight(0.02)
	_check(up > start and fishing.zone_pos < up, "Segurar Usar sobe a zona verde; soltar, ela cai")
	# Medidor: dentro enche, fora esvazia.
	fishing.cancel()
	fishing.state = Fishing.State.BITE
	fishing._hook("lambari")
	fishing.hold_override = false
	var before := fishing.progress
	fishing.fish_pos = fishing.zone_pos
	fishing.fish_target = fishing.zone_pos
	fishing._fish_timer = 5.0
	fishing._fight(0.1)
	var filled := fishing.progress
	fishing.fish_pos = 0.95
	fishing.fish_target = 0.95
	fishing._fight(0.1)
	_check(filled > before and fishing.progress < filled, "Peixe na zona enche o medidor; fora, esvazia")
	# Vazio: escapa, nada na mochila.
	var count := GameState.item_count("lambari")
	fishing.progress = 0.001
	fishing.fish_pos = 0.95
	fishing.fish_target = 0.95
	fishing._fight(0.1)
	_check(not fishing.is_active() and GameState.item_count("lambari") == count and _main.hud.message_label.text.contains("escapou"), "Medidor vazio: o peixe escapa")
	_main.player.set_physics_process(true)


## Um pescador atento (segura quando o peixe está acima da zona) pega todas as espécies;
## sem segurar nunca, o tucunaré escapa.
func _test_every_fish_catchable() -> void:
	GameState.new_game()
	var fishing: Fishing = _main.fishing
	var all_ok := true
	var times := []
	for fish_id: String in GameData.FISH:
		fishing.rng.seed = 17
		fishing.state = Fishing.State.BITE
		fishing._hook(fish_id)
		var t := 0.0
		while fishing.is_fighting() and t < 40.0:
			fishing.hold_override = fishing.fish_pos > fishing.zone_pos
			fishing._fight(1.0 / 30.0)
			t += 1.0 / 30.0
		all_ok = all_ok and GameState.item_count(fish_id) >= 1
		times.append("%s %.1fs" % [fish_id, t])
		GameState.remove_item(fish_id, GameState.item_count(fish_id)) # 18 espécies não cabem na mochila
		fishing.cancel()
	_check(all_ok, "Segurando certo, dá para pescar cada espécie (%s)" % ", ".join(times))
	fishing.rng.seed = 3
	fishing.state = Fishing.State.BITE
	fishing._hook("tucunare")
	var t := 0.0
	while fishing.is_fighting() and t < 60.0:
		fishing.hold_override = false
		fishing._fight(1.0 / 30.0)
		t += 1.0 / 30.0
	_check(not fishing.is_active() and GameState.item_count("tucunare") == 0, "Sem segurar, o tucunaré escapa")
	_main.player.set_physics_process(true)


func _test_hud() -> void:
	GameState.new_game()
	var fishing: Fishing = _main.fishing
	var hud: FishingHud = _main.fishing_hud
	fishing.rng.seed = 8
	fishing.state = Fishing.State.BITE
	fishing._hook("traira")
	await get_tree().process_frame
	_check(hud.is_bar_showing() and hud.name_label.text == GameData.item_name("traira"), "HUD: nome do peixe na ficha")
	_check(hud.rarity_label.text.contains("Incomum") and hud.rarity_label.text.begins_with("★★☆"), "HUD: raridade (%s)" % hud.rarity_label.text)
	_check(hud.size_label.text.contains("??") and hud.record_label.text.contains("ainda não"), "HUD: tamanho escondido e sem recorde (%s / %s)" % [hud.size_label.text, hud.record_label.text])
	var size := fishing.fish_size
	var result := fishing.land()
	await get_tree().process_frame
	_check(result["ok"] and hud.is_showing() and not hud.is_bar_showing() and hud.size_label.text == "Tamanho: %d cm" % size and hud.record_label.text.begins_with("Primeira vez!"),
		"Pescou: a ficha mostra o tamanho e que é o primeiro (%s / %s)" % [hud.size_label.text, hud.record_label.text])
	# Recorde batido.
	GameState.fish_records["traira"] = 1
	fishing.state = Fishing.State.BITE
	fishing._hook("traira")
	result = fishing.land()
	_check(result["record"] and hud.record_label.text.begins_with("Novo recorde!") and String(result["message"]).contains("Novo recorde"), "Bateu o recorde: avisa na ficha e na mensagem")
	# Sem bater.
	GameState.fish_records["traira"] = 999
	fishing.state = Fishing.State.BITE
	fishing._hook("traira")
	fishing.land()
	_check(hud.record_label.text == "Recorde: 999 cm", "Não bateu: mostra o recorde")
	hud._process(FishingHud.RESULT_TIME + 0.1)
	_check(not hud.is_showing(), "A ficha some sozinha depois do resultado")
	# Recolher a linha no meio da briga esconde o HUD.
	fishing.state = Fishing.State.BITE
	fishing._hook("lambari")
	hud._process(0.0)
	_main._stop_fishing()
	hud._process(0.0)
	_check(not hud.is_showing() and not fishing.is_active(), "Recolher a linha na briga esconde o HUD")
	_main.player.set_physics_process(true)


func _test_save() -> void:
	GameState.new_game()
	GameState.fish_records = {"tucunare": 61, "lambari": 9}
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com recordes")
	GameState.new_game()
	_check(GameState.fish_records.is_empty() and SaveManager.load_game() == SaveManager.Result.OK and GameState.fish_record("tucunare") == 61, "Recordes voltam do save")
	var data := GameState.to_dict()
	data["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 19 and SaveManager.validate_data(data.duplicate(true)), "Save v19 válido")
	var bad := data.duplicate(true)
	bad["fish_records"] = {"sereia": 3}
	var bad_size := data.duplicate(true)
	bad_size["fish_records"] = {"lambari": 0}
	_check(not SaveManager.validate_data(bad) and not SaveManager.validate_data(bad_size), "Recorde de peixe que não existe ou tamanho 0: save inválido")
	var old := data.duplicate(true)
	old.erase("fish_records")
	old["schema_version"] = 18
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	GameState.fish_records = {"lambari": 3}
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.fish_records.is_empty(), "Save v18 migra com os recordes vazios")


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
