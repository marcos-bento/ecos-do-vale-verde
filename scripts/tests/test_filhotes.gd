# Filhotes e cria (20/12): bicho comprado chega filhote, cresce com 4 dias de comida E carinho; macho
# ou fêmea; maçã do amor (maçã, açúcar e erva-do-amor) num casal adulto dá um filhote em 3 dias.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_filhotes
extends Node

const TEST_DIR := "user://test_saves/filhotes/"

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	_test_growth()
	_test_love_apple()
	await _test_visuals()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fresh() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = 5
	GameState.weather_today = "sol"
	GameState.wallet = 50000
	GameState.upgrades["pasture"] = 3
	GameState.add_item("feed", 50)


func _care(animal_id: int, feed := true, pet := true) -> void:
	if feed:
		GameState.feed_animals()
	if pet:
		GameState.pet_animal(animal_id)


func _test_growth() -> void:
	_fresh()
	var hen := GameState.buy_animal("chicken")
	_check(GameState.is_young(hen) and hen["sex"] in ["m", "f"] and int(hen["care"]) == 0, "Comprada: chega filhote, macho ou fêmea")
	_care(hen["id"], true, false)
	GameState.end_day()
	_check(int(GameState.get_animal(hen["id"])["care"]) == 0, "Só comida não conta: precisa de carinho também")
	for i in 3:
		_care(hen["id"])
		GameState.end_day()
	var mid := GameState.get_animal(hen["id"])
	_check(GameState.is_young(mid) and int(mid["care"]) == 3 and mid["product"] == "", "3 dias cuidados: ainda filhote e sem ovo")
	_care(hen["id"])
	var report := GameState.end_day()
	var grown := GameState.get_animal(hen["id"])
	_check(not GameState.is_young(grown) and int(grown["grew"]) == GameState.day and report.get("grew", []).has(hen["name"]),
		"4º dia de cuidado: virou adulta (relatório da manhã)")
	_care(hen["id"])
	GameState.end_day()
	_check(GameState.get_animal(hen["id"])["product"] != "", "Adulta: começa a produzir")
	var labels := [AnimalController.label_of({"sex": "f", "kind": "cow"}), AnimalController.label_of({"sex": "m", "kind": "cow", "young": true, "care": 2})]
	_check(labels == ["fêmea", "macho, bezerro 2/4"], "Rótulo: sexo e fase (%s)" % [labels])


func _test_love_apple() -> void:
	_fresh()
	_check(GameState.knows_recipe(GameData.LOVE_APPLE) and GameData.CRAFT_RECIPES[GameData.LOVE_APPLE]["materials"] == {"maca": 1, "acucar": 1, "erva_do_amor": 1},
		"Receita da maçã do amor: maçã, açúcar e erva-do-amor (sabida desde o começo)")
	_check(GameData.get_item("maca").buy_price > 0 and GameData.get_item("acucar").buy_price > 0 and GameData.get_item("erva_do_amor").buy_price > 0
		and GameData.FORAGE["spring"].has("erva_do_amor") and GameData.is_hand_item(GameData.LOVE_APPLE),
		"Maçã e açúcar no Empório; a erva também se acha no mato; a maçã do amor vai na mão")
	GameState.buy_young = false
	var cow := GameState.buy_animal("cow")
	var bull := GameState.buy_animal("cow")
	GameState.buy_young = true
	for animal: Dictionary in GameState.animals:
		animal["sex"] = "f" if animal["id"] == cow["id"] else "m"
	_check(not GameState.give_love_apple(cow["id"])["ok"], "Sem a maçã na mochila, nada")
	GameState.add_item(GameData.LOVE_APPLE, 2)
	for animal: Dictionary in GameState.animals:
		animal["sex"] = "f"
	_check(GameState.give_love_apple(cow["id"])["reason"] == "partner", "Duas fêmeas: precisa de par do outro sexo")
	for animal: Dictionary in GameState.animals:
		animal["sex"] = "f" if animal["id"] == cow["id"] else "m"
	var result := GameState.give_love_apple(bull["id"])
	_check(result["ok"] and result["mother"] == cow["name"] and GameState.item_count(GameData.LOVE_APPLE) == 1
		and int(GameState.get_animal(cow["id"])["due"]) == GameState.day + GameData.BIRTH_DAYS, "Casal: a fêmea fica com a cria marcada")
	_check(GameState.give_love_apple(cow["id"])["reason"] == "due", "Não dá outra enquanto a cria não nasce")
	var count := GameState.animals.size()
	var born: Array = []
	for i in GameData.BIRTH_DAYS:
		GameState.feed_animals()
		born.append_array(GameState.end_day().get("born", []))
	_check(GameState.animals.size() == count + 1 and born.size() == 1 and String(born[0]).contains("bezerro"), "3 dias depois: nasce um bezerro (%s)" % [born])
	var baby: Dictionary = GameState.animals.back()
	_check(GameState.is_young(baby) and int(baby["born"]) == GameState.day and baby["coat"] in [cow["coat"], bull["coat"]],
		"O bezerro nasce filhote, com a pelagem da mãe ou do pai")
	var calf_label := AnimalController.label_of(GameState.get_animal(cow["id"]))
	_check(calf_label == "fêmea", "Depois do parto, a mãe sem marca de cria")


func _test_visuals() -> void:
	_fresh()
	GameState.give_animal("cow", "Mimosa", true, true)
	var cow: Dictionary = GameState.animals.back()
	cow["born"] = GameState.day
	cow["coat"] = "caramelo"
	GameState.upgrades["barn"] = 1
	GameState.minutes = 19 * 60 # dentro do abrigo, antes da hora de dormir
	await _main.change_map("curral", "porta", false, true)
	var node := (_main.current_map as ShelterMap).get_animals().get_animal_node(int(cow["id"]))
	_check(node != null and node.young and node._life_playing and node.sprite.texture.resource_path.ends_with("pelagens/caramelo/filhotes/vaca_nascimento.png")
		and node.sprite.hframes == 16, "Nasceu hoje: toca o nascimento na pelagem dela")
	await get_tree().create_timer(1.8).timeout
	_check(not node._life_playing and node.sprite.texture.resource_path.ends_with("vaca_filhote.png") and node.sprite.hframes == 4, "Depois: o bezerro com 4 quadros")
	node.pet(0.0)
	_check(not AnimalVisual.is_caring(node.sprite) and node.get_node_or_null("Sexo") != null, "Filhote: sem a folha de carinho adulta; mostra o sexo")
	_check(not node.sleep(true), "Filhote não usa o descanso dos adultos")
	cow["young"] = false
	cow["grew"] = GameState.day
	GameState.animals_changed.emit()
	await get_tree().process_frame
	_check(not node.young and node._life_playing and node.sprite.texture.resource_path.ends_with("vaca_crescimento.png"), "Cresceu: a nuvem dourada")
	await get_tree().create_timer(1.8).timeout
	_check(node.sprite.texture.resource_path.ends_with("pelagens/caramelo/vaca.png"), "E a vaca adulta caramelo")
	var all := true
	for kind: String in AnimalVisual.CARE_NAMES:
		for phase: String in ["filhote", "nascimento", "crescimento"]:
			all = all and ResourceLoader.exists(AnimalVisual.young_path(kind, phase))
	_check(all and ResourceLoader.exists(GameData.SEX_ICONS["m"]) and ResourceLoader.exists(GameData.SEX_ICONS["f"]), "Folhas dos 7 filhotes e ícones de sexo")


func _test_save() -> void:
	_fresh()
	var hen := GameState.buy_animal("chicken")
	_care(hen["id"])
	GameState.end_day()
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Carrega")
	var back := GameState.get_animal(hen["id"])
	_check(GameState.is_young(back) and int(back["care"]) == 1 and back["sex"] == hen["sex"], "Filhote, dias de cuidado e sexo voltam do save")
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_check(int(data["schema_version"]) >= 43, "Save v43 ou mais novo")
	data["schema_version"] = 42
	for animal: Dictionary in data["animals"]:
		for key in ["sex", "young", "care", "due", "born", "grew"]:
			animal.erase(key)
	file = FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and not GameState.is_young(GameState.get_animal(hen["id"]))
		and GameState.get_animal(hen["id"])["sex"] in ["m", "f"], "Save v42: os bichos que existiam são adultos, com sexo")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
