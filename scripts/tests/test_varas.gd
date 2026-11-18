# C4: varas de pesca com nível (rancho do Zeca) e iscas novas. A vara melhor alarga a zona verde e
# segura o peixe; a isca só funciona do nível 2 em diante e é gasta a cada peixe.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_varas
extends Node

const TEST_DIR := "user://test_saves/varas/"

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

	_test_data()
	_test_bait_rules()
	_test_rare_bait()
	_test_easier_fight()
	await _test_shop()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	var ok := true
	for level in range(2, 5):
		ok = ok and float(GameData.ROD_LEVELS[level]["zone"]) > float(GameData.ROD_LEVELS[level - 1]["zone"]) \
			and float(GameData.ROD_LEVELS[level]["drain"]) < float(GameData.ROD_LEVELS[level - 1]["drain"])
	_check(ok and not GameData.ROD_LEVELS[1]["bait"] and GameData.ROD_LEVELS[2]["bait"], "Cada nível alarga a zona e segura mais; isca a partir do nível 2")
	_check(GameData.UPGRADE_MAX["fishing_rod"] == 4 and GameData.upgrade_shop_for("fishing_rod").id == "rancho", "3 varas novas, vendidas no rancho do Zeca")


func _test_bait_rules() -> void:
	GameState.new_game()
	GameState.set_flag("fishing_rod")
	GameState.add_item("bait", 3)
	GameState.add_item("isca_riacho", 2)
	_check(GameState.active_bait("farm") == "", "Vara de nível 1: a isca não funciona")
	var fishing: Fishing = _main.fishing
	fishing.rng.seed = 5
	fishing.cast(Vector2.ZERO, "farm")
	fishing.state = Fishing.State.BITE
	fishing.reel()
	fishing.land()
	_check(GameState.item_count("bait") == 3, "Nível 1: pescou sem gastar isca")
	GameState.upgrades["fishing_rod"] = 2
	_check(GameState.active_bait("farm") == "bait" and GameState.active_bait("road") == "isca_riacho", "Nível 2: isca comum na lagoa, isca de riacho na Estrada")
	fishing.rng.seed = 5
	fishing.cast(Vector2.ZERO, "road")
	_check(fishing.bait_id == "isca_riacho" and fishing.timer <= GameData.FISH_WAIT_MAX * 0.35 + 0.001, "Isca de riacho: mordida bem mais rápida na Estrada")
	fishing.state = Fishing.State.BITE
	fishing.reel()
	var result := fishing.land()
	_check(GameState.item_count("isca_riacho") == 1 and String(result["message"]).contains("isca de riacho"), "A isca é gasta (e o aviso diz qual)")
	fishing.cancel()


func _rare_share(bait_id: String) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var rare := 0
	for i in 2000:
		var fish := GameState.roll_fish(rng, bait_id)
		if int(GameData.FISH[fish]["weight"]) <= GameData.RARE_FISH_WEIGHT:
			rare += 1
	return rare / 2000.0


func _test_rare_bait() -> void:
	GameState.new_game()
	GameState.day = GameData.DAYS_PER_SEASON + 1 # verão: mais peixes no sorteio
	GameState.minutes = 1100
	var none := _rare_share("")
	var common := _rare_share("bait")
	var rare := _rare_share("isca_rara")
	_check(rare > common and common > none, "Isca para peixe raro: mais raros que a comum, que já dá mais que nenhuma (%.2f > %.2f > %.2f)" % [rare, common, none])


## Briga simulada: jogador comum, que só olha a barra a cada 0,4 s e decide segurar ou soltar até a
## próxima olhada (segura se o peixe estava acima do meio da zona).
func _wins(rod: int, fish_id: String, tries: int) -> int:
	GameState.upgrades["fishing_rod"] = rod
	var fishing: Fishing = _main.fishing
	var wins := 0
	for t in tries:
		fishing.rng.seed = 100 + t
		fishing.cast(Vector2.ZERO, "farm")
		fishing._hook(fish_id)
		var steps := 0
		while fishing.state == Fishing.State.FIGHT and steps < 60 * 30:
			if steps % 12 == 0:
				fishing.hold_override = fishing.fish_pos > fishing.zone_pos + 0.03
			fishing._bob += 1.0 / 30.0
			fishing._fight(1.0 / 30.0)
			steps += 1
		if fishing.progress >= 1.0:
			wins += 1
		fishing.cancel()
	fishing.hold_override = null
	return wins


func _test_easier_fight() -> void:
	GameState.new_game()
	var fishing: Fishing = _main.fishing
	GameState.upgrades["fishing_rod"] = 1
	fishing.cast(Vector2.ZERO, "farm")
	fishing._hook("tucunare")
	var small := fishing.zone_size
	fishing.cancel()
	GameState.upgrades["fishing_rod"] = 4
	fishing.cast(Vector2.ZERO, "farm")
	fishing._hook("tucunare")
	_check(fishing.zone_size > small + 0.1, "Vara do mestre: zona verde bem maior no tucunaré")
	fishing.cancel()
	var weak := _wins(1, "tucunare", 20)
	var strong := _wins(4, "tucunare", 20)
	_check(strong > weak, "Briga simulada com o tucunaré: vara 1 pesca %d de 20, vara 4 pesca %d de 20" % [weak, strong])


func _test_shop() -> void:
	GameState.new_game()
	GameState.wallet = 3000
	_main.open_npc_shop("rancho")
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons("upgrade:fishing_rod_2").is_empty() and _main.trade.get_row_buttons("isca_rara").has("Comprar"),
		"Sem vara: o Zeca ainda não oferece a de bambu; iscas novas à venda")
	_main.trade.close()
	_main._close_modal()
	GameState.set_flag("fishing_rod")
	GameState.add_item("copper_ore", 3)
	_main.open_npc_shop("rancho")
	await get_tree().process_frame
	var row: Dictionary = _main.trade.get_row_buttons("upgrade:fishing_rod_2")
	(row["Comprar"] as Button).pressed.emit()
	await get_tree().process_frame
	_check(GameState.upgrade_level("fishing_rod") == 2 and _main.trade.get_row_buttons("upgrade:fishing_rod_3").has("Comprar"), "Compra a vara de bambu na hora; aparece a de fibra")
	_main.trade.close()
	_main._close_modal()
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons("upgrade:fishing_rod_3").is_empty(), "O Empório não vende varas")
	_main.trade.close()
	_main._close_modal()


func _test_save() -> void:
	GameState.new_game()
	GameState.upgrades["fishing_rod"] = 3
	SaveManager.slot = 1
	SaveManager.save_game()
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.upgrade_level("fishing_rod") == 3, "Nível da vara volta do save")
	var old := GameState.to_dict()
	(old["upgrades"] as Dictionary).erase("fishing_rod")
	old["schema_version"] = 31
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.upgrade_level("fishing_rod") == 1, "Save v31: vara no nível 1")


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
