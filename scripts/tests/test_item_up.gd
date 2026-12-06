# "Item Up" (pedido do Marcos, 29/11): item que entra na mochila aparece sobre a cabeça do personagem
# com "+N" e no canto da tela ("+N Nome" / "item adquirido"). O mesmo item seguido soma; mover o que
# já era do jogador (baú, caixa de envio, objeto recolhido) não avisa.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_item_up
extends Node

const TEST_DIR := "user://test_saves/item_up/"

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

	var up: ItemUp = _main.item_up
	var feed: ItemFeed = _main.item_feed
	_check(up != null and up.get_parent() == _main.player and feed != null and feed.get_parent() == _main.hud, "Item Up preso ao personagem e aviso no HUD")

	# Ganho simples: ícone e "+5" sobre a cabeça; linha no canto com o nome.
	var gained: Array = []
	GameState.item_gained.connect(func(id: String, n: int) -> void: gained.append([id, n]))
	GameState.add_item("potato", 5)
	await get_tree().process_frame
	var name := GameData.item_name("potato")
	_check(up.visible and up.icon.texture == GameData.item_icon("potato") and up.amount_label.text == "+5" and up.position.y < -30.0,
		"Sobre a cabeça: ícone da batata e \"+5\"")
	var row: Dictionary = feed.rows.get("potato", {})
	_check(not row.is_empty() and (row["label"] as Label).text == "+5 %s" % name and feed.get_child_count() == 1,
		"No canto: \"+5 %s\" / item adquirido" % name)
	_check(_main.player.motions.visible and _main.player.motions.texture == PlayerMotions.RAISE and _main.player.motions.hframes == 3,
		"O personagem ergue o item (pose levantar_item, 3 quadros)")
	await get_tree().create_timer(0.6).timeout
	_check(not _main.player.motions.visible and _main.player.sprite.visible, "A pose é curta e volta ao normal")

	# O mesmo item logo em seguida soma; outro item troca o que está sobre a cabeça e ganha outra linha.
	GameState.add_item("potato", 1)
	await get_tree().process_frame
	_check(up.amount_label.text == "+6" and (feed.rows["potato"]["label"] as Label).text == "+6 %s" % name and feed.get_child_count() == 1,
		"Mesmo item seguido soma (+6) na mesma linha")
	GameState.add_item("wood", 3)
	await get_tree().process_frame
	_check(up.item_id == "wood" and up.amount_label.text == "+3" and feed.get_child_count() == 2 and feed.get_child(1).name == "Aviso_wood",
		"Outro item: troca sobre a cabeça e entra embaixo no canto")

	# Mover o que já era do jogador não avisa.
	var before := gained.size()
	GameState.store_in_chest("wood", 3)
	GameState.take_from_chest("wood", 3)
	_check(gained.size() == before and GameState.item_count("wood") == 3, "Tirar do baú não conta como item adquirido")

	# No máximo 5 linhas; a mais antiga sai.
	for id: String in ["stone", "fiber", "copper_ore", "iron_ore", "acorn"]:
		if GameData.is_storable(id):
			GameState.add_item(id, 1)
	await get_tree().process_frame
	_check(feed.get_child_count() <= ItemFeed.MAX_ROWS and feed.rows.size() <= ItemFeed.MAX_ROWS, "Canto com no máximo %d linhas" % ItemFeed.MAX_ROWS)

	# Somem sozinhos.
	await get_tree().create_timer(ItemFeed.LIFE + ItemFeed.FADE + 0.3).timeout
	_check(not up.visible and feed.rows.is_empty(), "Item sobre a cabeça e avisos somem sozinhos")

	get_tree().paused = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
