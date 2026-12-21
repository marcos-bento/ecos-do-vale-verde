# Pacote História 5: os Ecos da mina. O lampião do Dito (andar 7, Eco 5), o caderno do Bastião
# (andar 12, Eco 7, a Joana forja as juntas e ensina o Golem) e a Pedra-Mãe (Peixe-Eco no lago
# subterrâneo, andar 25, Eco 8, Pedra Luminosa rende mais no golem).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_historia5
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/historia5/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	_test_data()
	_test_relic_cells()
	await _test_dito()
	await _test_caderno()
	await _test_pedra_mae()
	await _test_champion_board()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _meet(npc_id: String) -> void:
	GameState._friend(npc_id)["met_day"] = 1


func _close_dialogue() -> void:
	while _main.dialogue.is_open():
		_main.dialogue.advance()
		await get_tree().process_frame
	_main._close_modal()


func _finish_eco() -> void:
	var guard := 0
	while _main.eco_scene.is_playing() and guard < 60:
		_main.eco_scene.advance()
		await get_tree().process_frame
		guard += 1
	_main._close_modal()


func _test_data() -> void:
	for quest_id: String in ["irmao_dito", "caderno_bastiao", "pedra_mae"]:
		_check(QuestBook.ORDER.has(quest_id) and QuestBook.QUESTS.has(quest_id), "Quest no livro: " + quest_id)
	_check(GameData.get_item("peixe_eco") != null and GameData.get_item("peixe_eco").icon != null, "Peixe-Eco: item com ícone")
	_check(int(GameData.FISH["peixe_eco"]["weight"]) == 0 and GameData.fish_of_water("lago_subterraneo").has("peixe_eco"), "Peixe-Eco: lendário do lago subterrâneo")
	for relic_id: String in GameData.MINE_RELICS:
		_check(load(String(GameData.MINE_RELICS[relic_id]["art"])) != null, "Arte do objeto da mina: " + relic_id)
	_check(GameData.MINE_RELICS["lampiao"]["floor"] == 7 and GameData.MINE_RELICS["caderno"]["floor"] == 12
		and GameData.MINE_RELICS["pedra_mae"]["floor"] == 25, "Andares 7, 12 e 25")
	_check(GameData.recipe_hint("golem").contains("Bastião"), "Dica da receita do Golem: o caderno do Bastião")


## A célula do objeto fica no chão do salão e dá para chegar nela a pé, vindo da chegada.
func _test_relic_cells() -> void:
	var ok := true
	for seed_value in [1, 7, 42, 1234, 99999]:
		for floor_number in [7, 12, 25]:
			var f := MineFloor.generate(seed_value, floor_number)
			var cell := f.relic_cell()
			if cell.x < 0 or f.rock.has(cell) or f.lake.has(cell) or f.deposits.has(cell):
				ok = false
				continue
			# Busca a pé (sem cavar) da chegada até a frente do objeto.
			var seen := {GameData.MINE_ARRIVAL: true}
			var queue: Array[Vector2i] = [GameData.MINE_ARRIVAL]
			var target := cell + Vector2i.DOWN
			var found := false
			while not queue.is_empty():
				var c: Vector2i = queue.pop_front()
				if c == target:
					found = true
					break
				for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					var n := c + d
					if seen.has(n) or n == cell or f.rock.has(n) or f.bedrock.has(n) or f.deposits.has(n) or f.lake.has(n):
						continue
					seen[n] = true
					queue.append(n)
			ok = ok and found
	_check(ok, "Objeto da mina no salão e alcançável a pé (5 sementes × 3 andares)")


func _test_dito() -> void:
	GameState.new_game()
	GameState.day = 3
	_meet("zeca")
	_check(GameState.quest_talk("zeca", "road").is_empty() or GameState.quest_talk("zeca", "road")["quest"] != "irmao_dito", "Antes do andar 5, o Zeca não fala do Dito")
	GameState.mine["deepest"] = 5
	var talk := GameState.quest_talk("zeca", "road")
	_check(not talk.is_empty() and talk["quest"] == "irmao_dito" and talk["kind"] == "start", "Com o andar 5: começa O irmão Dito")
	GameState.start_quest("irmao_dito")
	_check(GameState.mine_relic(7) == "lampiao" and GameState.mine_relic(6) == "", "O lampião está no andar 7")
	await _main.go_to_mine_floor(7)
	await _wait()
	var mine := _main.current_map as MineMap
	_check(mine != null and mine.relic != null and mine.relic.name == "Reliquia_lampiao", "No andar 7, o lampião no chão do salão")
	if mine == null or mine.relic == null:
		return
	var cell: Vector2i = mine.relic.cells[0]
	_check(mine.get_interactable(cell) == mine.relic and mine.is_blocked(cell), "Lampião: dá para usar e não dá para atravessar")
	_main._use_interactable(mine.relic)
	await _wait()
	_check(mine.relic == null and mine.get_interactable(cell) == null, "Pegou o lampião: some do chão")
	_check(int(GameState.quests["irmao_dito"]["step"]) == 1 and GameState.mine_relic(7) == "", "Passo seguinte: levar ao Zeca")
	talk = GameState.quest_talk("zeca", "road")
	_check(not talk.is_empty() and talk["kind"] == "report", "O Zeca recebe o lampião")
	var eco := GameState.advance_quest("irmao_dito")
	_check(eco == "lampiao" and GameState.quest_status("irmao_dito") == "done" and GameState.has_flag("zeca_mina"), "Eco 5 e o Zeca na mina às terças")
	# Terça seca: o Zeca vai à boca da mina; quarta, não.
	GameState.day = 3
	while GameData.weekday(GameState.day) != 2:
		GameState.day += 1
	var slot := GameData.npc_slot("zeca", 700, false)
	_check(slot["map"] == "quarry", "Terça seca às 11h40: Seu Zeca na Pedreira, na boca da mina")
	_check(GameData.npc_slot("zeca", 700, true)["map"] != "quarry", "Terça de chuva: não vai")
	GameState.day += 1
	_check(GameData.npc_slot("zeca", 700, false)["map"] != "quarry", "Quarta: no rancho, como sempre")
	_check(GameData.npc_door("zeca", "quarry", "road") != Vector2i(-1, -1) and GameData.npc_door("zeca", "road", "quarry") != Vector2i(-1, -1), "Zeca sabe o caminho da Pedreira")
	await _main.go_to_mine_floor(7)
	await _wait()
	_check((_main.current_map as MineMap).relic == null, "Depois de levado, o lampião não volta")


func _test_caderno() -> void:
	GameState.new_game()
	GameState.day = 3
	_meet("joana")
	_check(GameState.mine_relic(12) == "caderno", "O caderno do Bastião está no andar 12")
	await _main.go_to_mine_floor(12)
	await _wait()
	var mine := _main.current_map as MineMap
	_check(mine != null and mine.relic != null and mine.relic.name == "Reliquia_caderno", "No andar 12, o caderno no chão")
	if mine == null or mine.relic == null:
		return
	_check(not GameState.knows_recipe("golem"), "Chegar ao andar 12 não ensina o Golem sozinho")
	_main._use_interactable(mine.relic)
	await _wait()
	_check(GameState.has_flag("caderno_bastiao") and mine.relic == null, "Leu o caderno: guardado na mochila")
	_check(_main.eco_scene.is_playing(), "Eco 7 toca na hora")
	await _finish_eco()
	_check(GameState.eco_seen("caderno"), "Eco 7 visto")
	var talk := GameState.quest_talk("joana", "village")
	_check(not talk.is_empty() and talk["quest"] == "caderno_bastiao", "A Joana quer ver o caderno")
	GameState.start_quest("caderno_bastiao")
	talk = GameState.quest_talk("joana", "village")
	_check(talk.get("kind", "") == "remind", "Sem os lingotes: lembra o que falta")
	GameState.add_item("iron_ingot", 2)
	talk = GameState.quest_talk("joana", "village")
	_check(talk.get("kind", "") == "report", "Com 2 lingotes de ferro: forja as juntas")
	GameState.advance_quest("caderno_bastiao")
	_check(GameState.knows_recipe("golem") and GameState.item_count("iron_ingot") == 0 and GameState.quest_status("caderno_bastiao") == "done",
		"Juntas prontas: aprende o Golem na bancada")
	await _main.go_to_mine_floor(12)
	await _wait()
	_check((_main.current_map as MineMap).relic == null, "O caderno não volta para o chão")


func _test_pedra_mae() -> void:
	GameState.new_game()
	GameState.day = 3
	_meet("joana")
	GameState.quests["caderno_bastiao"] = {"step": 0, "started": 1, "done": 2, "base": 0, "events": []}
	GameState.set_flag("caderno_bastiao")
	GameState.add_friendship("joana", 3 * GameData.POINTS_PER_HEART)
	_check(GameState.quest_talk("joana", "village").is_empty(), "Antes do lago (andar 15), nada da Pedra-Mãe")
	GameState.mine["deepest"] = 15
	var talk := GameState.quest_talk("joana", "village")
	_check(talk.get("quest", "") == "pedra_mae" and talk.get("kind", "") == "start", "Com o andar 15: começa A Pedra-Mãe")
	var rng := RandomNumberGenerator.new()
	var before := 0
	for i in 200:
		rng.seed = i
		if GameState.roll_fish(rng, "", "mine") == "peixe_eco":
			before += 1
	_check(before == 0, "Sem a quest, o Peixe-Eco não morde")
	GameState.start_quest("pedra_mae")
	var during := 0
	var outside := 0
	for i in 200:
		rng.seed = i
		if GameState.roll_fish(rng, "", "mine") == "peixe_eco":
			during += 1
		rng.seed = i
		if GameState.roll_fish(rng, "", "quarry") == "peixe_eco":
			outside += 1
	_check(during >= 40 and outside == 0, "Com a quest: o Peixe-Eco morde no lago subterrâneo (%d/200) e só lá" % during)
	_check(GameState.quest_talk("joana", "village").get("kind", "") == "remind", "Sem o peixe: lembra")
	GameState.add_item("peixe_eco", 1)
	GameState.record("caught", "peixe_eco")
	_check(GameState.quest_talk("joana", "village").get("kind", "") == "report", "Pescou: mostra à Joana")
	GameState.advance_quest("pedra_mae")
	_check(int(GameState.quests["pedra_mae"]["step"]) == 1, "Passo seguinte: a Pedra-Mãe no andar 25")
	_check(GameState.mine_relic(25) == "pedra_mae", "A Pedra-Mãe está no andar 25")
	await _main.go_to_mine_floor(25)
	await _wait()
	var mine := _main.current_map as MineMap
	_check(mine != null and mine.relic != null and mine.relic.name == "Reliquia_pedra_mae", "No andar 25, a Pedra-Mãe")
	if mine == null or mine.relic == null:
		return
	var stones := GameState.count_any("glow_stone")
	_main._use_interactable(mine.relic)
	await _wait()
	_check(_main.eco_scene.is_playing(), "Eco 8 toca ao encostar a mão")
	await _finish_eco()
	_check(GameState.eco_seen("pedra_mae") and GameState.quest_status("pedra_mae") == "done" and GameState.has_flag("pedra_mae"), "A Pedra-Mãe: história concluída")
	_check(GameState.count_any("glow_stone") + GameState.chest_count("glow_stone") >= stones + 10, "Recompensa: 10 Pedras Luminosas")
	_check(mine.relic != null, "A Pedra-Mãe fica no andar")
	_check(GameState.golem_stone_charge() == GameData.GOLEM_STONE_CHARGE_MAE and GameData.GOLEM_STONE_CHARGE_MAE > GameData.GOLEM_STONE_CHARGE,
		"Golem: cada Pedra Luminosa carrega mais")
	_main._use_interactable(mine.relic)
	await _wait()
	_check(not _main.eco_scene.is_playing(), "Encostar de novo não repete o Eco")


## Quadro de campeões do Codex (20/12) na parede do Empório.
func _test_champion_board() -> void:
	GameState.new_game()
	GameState.player_name = "Ana"
	await _main.change_map("shop", "", false, true)
	await _wait()
	var board := _main.current_map.get_node_or_null("QuadroCampeoes") as Sprite2D
	_check(board != null and board.get_node_or_null("Nome") == null, "Quadro de campeões no Empório, vazio antes da vitória")
	GameState.festivals["lagoa_1"] = {"item": "tilapia", "place": 1}
	await _main.change_map("shop", "", false, true)
	await _wait()
	board = _main.current_map.get_node_or_null("QuadroCampeoes") as Sprite2D
	var label := board.get_node_or_null("Nome") as Label if board != null else null
	_check(label != null and label.text == "Ana", "Depois do 1º lugar: o nome do jogador no quadro")


func _test_save() -> void:
	GameState.new_game()
	GameState.quests["irmao_dito"] = {"step": 1, "started": 2, "done": 0, "base": 0, "events": ["lampiao"]}
	GameState.set_flag("caderno_bastiao")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and int(GameState.quests["irmao_dito"]["step"]) == 1
		and GameState.has_flag("caderno_bastiao") and GameState.mine_relic(7) == "" and GameState.mine_relic(12) == "", "Quests e objetos da mina voltam do save")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
