# Simulação de economia (F5-02/F5-03): várias estratégias jogando N dias com as regras reais
# (FarmingController e GameState: energia, compra, caixa de envio, crescimento por dia regado).
# Não conta o tempo de andar; a energia é o limite do dia. Usa save próprio (user://qa_saves/).
# Rodar:  godot --headless --path . res://tools/qa/economy.tscn -- --days=20
extends Node

const QA_DIR := "user://qa_saves/"
## Estratégias: semente comprada a cada dia. "misto" começa no nabo e passa à cenoura com caixa >= 400.
const STRATEGIES := ["nabo", "batata", "cenoura", "misto", "sem_regar_metade"]
const SEED_OF := {"nabo": "turnip_seed", "batata": "potato_seed", "cenoura": "carrot_seed"}

var _days := 20
var _main: Node
var _farming: FarmingController
var _cells: Array[Vector2i] = []


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--days="):
			_days = int(arg.trim_prefix("--days="))
	SaveManager.save_dir = QA_DIR
	Sfx.muted = true
	Music.muted = true
	_run.call_deferred()


func _run() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	GameState.boot_request = "new"
	add_child(_main)
	await get_tree().process_frame
	_farming = _main.current_map.get_farming()
	for cell: Vector2i in _main.current_map.ground.get_used_cells():
		if _main.current_map.is_plantable(cell):
			_cells.append(cell)
	_cells.sort()
	print("Células cultiváveis: %d · energia/dia %d · custos arar %d, plantar %d, regar %d, colher %d" % [
		_cells.size(), GameState.START_MAX_ENERGY, _farming.till_energy_cost, _farming.plant_energy_cost,
		_farming.water_energy_cost, _farming.harvest_energy_cost])
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		var seed_price := GameData.get_item(crop.seed_item_id).buy_price
		var sell := GameData.get_item(crop.harvest_item_id).sell_price
		var days := crop.growth_days_required
		var energy := _farming.plant_energy_cost + days * _farming.water_energy_cost + _farming.harvest_energy_cost
		print("  %-8s %d dias · lucro %d/colheita · %.1f moedas/célula/dia · %.1f moedas/energia · retorno %.0f%%/dia sobre a semente" % [
			crop.display_name, days, sell - seed_price, float(sell - seed_price) / days,
			float(sell - seed_price) / energy, 100.0 * (sell - seed_price) / seed_price / days])
	print("")
	var header := "%-18s" % "estratégia"
	for d in [3, 5, 7, 10, 15, _days]:
		header += " dia%-5d" % d
	print("Vendas acumuladas (moedas recebidas pela caixa até o dia):")
	print(header + " células  energia_sobra  renda_noite carteira sem_saída")
	for strategy: String in STRATEGIES:
		_simulate(strategy)
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(QA_DIR.path_join(SaveManager.SLOT_FILE + suffix))
	get_tree().quit()


func _simulate(strategy: String) -> void:
	GameState.new_game()
	var checkpoints := {}
	var max_cells := 0
	var leftover_energy := 0
	var stuck_day := 0
	var earned_total := 0
	var last_income := 0
	for day in range(1, _days + 1):
		# 1. Colher o que está maduro e mandar tudo pela caixa.
		for cell in _cells:
			var tile := GameState.get_tile("farm", cell)
			if tile.has("crop_id") and GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"]):
				_farming.try_harvest(cell)
		for item_id: String in GameData.ITEMS:
			if GameData.get_item(item_id).sell_price > 0 and GameState.item_count(item_id) > 0:
				GameState.ship_item(item_id, GameState.item_count(item_id))
		# 2. Regar o que já está plantado (na estratégia preguiçosa, só metade das células).
		var planted := 0
		for cell in _cells:
			if GameState.get_tile("farm", cell).has("crop_id"):
				planted += 1
				if strategy != "sem_regar_metade" or planted % 2 == 0:
					_farming.try_water(cell)
		# 3. Comprar sementes com o dinheiro do dia e plantar nas células livres enquanto houver energia.
		var seed_id := _seed_for(strategy)
		var price := GameData.get_item(seed_id).buy_price
		var free_cells := _cells.filter(func(c: Vector2i) -> bool: return not GameState.get_tile("farm", c).has("crop_id"))
		# Replanta primeiro o solo já arado (mais barato) e conta a energia célula a célula.
		free_cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return GameState.is_tilled("farm", a) and not GameState.is_tilled("farm", b))
		var budget := GameState.energy
		var fits := 0
		for cell: Vector2i in free_cells:
			var cost := _farming.plant_energy_cost + _farming.water_energy_cost + (0 if GameState.is_tilled("farm", cell) else _farming.till_energy_cost)
			if cost > budget:
				break
			budget -= cost
			fits += 1
		var want := fits - GameState.item_count(seed_id)
		if want > 0:
			GameState.buy_item(seed_id, mini(want, GameState.wallet / price))
		for cell: Vector2i in free_cells:
			if GameState.item_count(seed_id) <= 0:
				break
			if not GameState.is_tilled("farm", cell) and _farming.try_till(cell) != FarmingController.Outcome.TILLED:
				break
			if _farming.try_plant(cell, GameData.crop_for_seed(seed_id)) != FarmingController.Outcome.PLANTED:
				break
			_farming.try_water(cell)
		planted = _cells.filter(func(c: Vector2i) -> bool: return GameState.get_tile("farm", c).has("crop_id")).size()
		max_cells = maxi(max_cells, planted)
		leftover_energy = GameState.energy
		# Sem saída: nada plantado, nada na caixa, sem sementes e sem dinheiro para comprar a mais barata.
		if stuck_day == 0 and planted == 0 and GameState.shipping_bin.is_empty() \
				and _seed_count() == 0 and GameState.wallet < _cheapest_seed():
			stuck_day = day
		var report := GameState.end_day()
		earned_total += int(report["earned"])
		last_income = int(report["earned"])
		checkpoints[day] = earned_total
	var line := "%-18s" % strategy
	for d in [3, 5, 7, 10, 15, _days]:
		line += " %-8d" % int(checkpoints.get(d, 0))
	print(line + " %-7d  %-13d  %-10d %-8d %s" % [max_cells, leftover_energy, last_income, GameState.wallet, "dia %d" % stuck_day if stuck_day > 0 else "nunca"])


func _seed_for(strategy: String) -> String:
	if SEED_OF.has(strategy):
		return SEED_OF[strategy]
	if strategy == "misto":
		return "carrot_seed" if GameState.wallet >= 400 else "turnip_seed"
	return "potato_seed"


func _seed_count() -> int:
	var total := 0
	for crop_id: String in GameData.CROPS:
		total += GameState.item_count(GameData.get_crop(crop_id).seed_item_id)
	return total


func _cheapest_seed() -> int:
	var cheapest := 1 << 30
	for crop_id: String in GameData.CROPS:
		cheapest = mini(cheapest, GameData.get_item(GameData.get_crop(crop_id).seed_item_id).buy_price)
	return cheapest
