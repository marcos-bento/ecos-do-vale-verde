# Testes headless dos preços escondidos: o valor de venda de um item aparece como "??" (caixa de
# envio, mochila, Empório) até ele ser vendido uma vez; o pagamento ao dormir revela o preço e o
# resumo da manhã avisa ("preço descoberto"); o total da caixa só soma o que é conhecido; o save
# guarda os preços descobertos (v21).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_precos
extends Node

const TEST_DIR := "user://test_saves/precos/"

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

	await _test_hidden_until_sold()
	_test_save()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_hidden_until_sold() -> void:
	GameState.new_game()
	GameState.add_item("turnip", 3)
	GameState.add_item("potato", 2)
	_check(not GameState.price_known("turnip") and GameState.price_text("turnip") == "??", "Jogo novo: preço do nabo desconhecido")
	var trade: TradeScreen = _main.trade
	_main.open_trade(TradeScreen.Mode.SHIPPING)
	await get_tree().process_frame
	trade.tile("left", "turnip").grab_focus()
	await get_tree().process_frame
	_check(trade.detail_sub.text.begins_with("Vale ??") and trade.tile("left", "turnip").has_meta("price_unknown"), "Caixa: 'Vale ??' e um '?' no quadradinho")
	trade.move("left", "turnip", 2)
	await get_tree().process_frame
	_check(trade.wallet_label.text == "Na caixa: ?? moedas (pago ao dormir)", "Total da caixa escondido: %s" % trade.wallet_label.text)
	trade.close()
	_check(_main.inventory_screen._describe("potato").contains("?? moedas"), "Mochila: preço da batata '??'")
	# Dormir: paga e revela.
	var report := GameState.end_day()
	var sale: Dictionary = report["sold"][0]
	_check(sale["item_id"] == "turnip" and bool(sale["discovered"]) and int(sale["price"]) == GameData.get_item("turnip").sell_price, "Ao dormir, a venda revela o preço")
	_check(GameState.price_known("turnip") and GameState.price_text("turnip") == str(GameData.get_item("turnip").sell_price) and not GameState.price_known("potato"),
		"Nabo conhecido, batata ainda não")
	_main.day_end.show_summary(report, true, "")
	_check(_main.day_end.sales_label.text.contains("preço descoberto: %d cada!" % GameData.get_item("turnip").sell_price), "Resumo da manhã avisa o preço descoberto")
	_check(_main.inventory_screen._describe("turnip").contains("Vende por %d moedas" % GameData.get_item("turnip").sell_price), "Mochila: preço do nabo revelado")
	_main.day_end.summary_panel.visible = false
	# Segunda venda: sem aviso; total da caixa com parte conhecida.
	GameState.ship_item("turnip", 1)
	GameState.ship_item("potato", 1)
	var known := GameState.shipping_value_known()
	_check(int(known["value"]) == GameData.get_item("turnip").sell_price and bool(known["unknown"]), "Caixa: soma só o conhecido e marca o resto")
	_main.open_trade(TradeScreen.Mode.SHIPPING)
	await get_tree().process_frame
	_check(trade.wallet_label.text == "Na caixa: %d + ?? moedas (pago ao dormir)" % GameData.get_item("turnip").sell_price, "Total parcial: %s" % trade.wallet_label.text)
	trade.close()
	report = GameState.end_day()
	var again := false
	for entry: Dictionary in report["sold"]:
		if entry["item_id"] == "turnip":
			again = bool(entry["discovered"])
	_check(not again and GameState.price_known("potato"), "Vender de novo não avisa; a batata foi descoberta")


func _test_save() -> void:
	GameState.new_game()
	GameState.known_prices = {"turnip": true, "egg": true}
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com preços descobertos")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.price_known("egg") and GameState.price_known("turnip") and not GameState.price_known("potato"),
		"Preços descobertos voltam do save")
	var data := GameState.to_dict()
	data["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 21 and SaveManager.validate_data(data.duplicate(true)), "Save v21 válido")
	var bad := data.duplicate(true)
	bad["known_prices"] = ["hoe"]
	_check(not SaveManager.validate_data(bad), "Preço de item que não se vende: save inválido")
	var old := data.duplicate(true)
	old.erase("known_prices")
	old["schema_version"] = 20
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.known_prices.is_empty(), "Save v20 migra sem preços conhecidos")


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
