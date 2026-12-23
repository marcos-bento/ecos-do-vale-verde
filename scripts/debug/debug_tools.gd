## Ações da sala de debug (painel): mexem direto no GameState para testar qualquer parte do jogo
## sem jogar até lá. Só existem em builds de depuração (a sala some no export de release).
## Cada ação é [rótulo do botão, Callable]; o painel (TradeScreen.Mode.DEBUG) monta uma linha por grupo.
class_name DebugTools
extends RefCounted

## Sala de debug ligada: editor, testes e exports de depuração. Some no export de release.
static func enabled() -> bool:
	return OS.is_debug_build()


## Grupos do painel: [título, detalhe, [[rótulo, Callable], ...]]. Os de "Ir para" são tratados
## pela tela (pedem troca de mapa à cena principal).
static func groups() -> Array:
	return [
		["Dinheiro", "moedas na carteira", [["+1.000", add_money.bind(1000)], ["+10.000", add_money.bind(10000)]]],
		["Energia", "barra de energia", [["Encher", fill_energy], ["Quase zero", set_energy.bind(5)]]],
		["Hora", "relógio do dia (liga o relógio)", [["6h", set_time.bind(360)], ["12h", set_time.bind(720)],
			["18h", set_time.bind(1080)], ["0h", set_time.bind(1440)]]],
		["Clima de hoje", "efeito imediato", [["Sol", set_weather.bind("sol")], ["Chuva", set_weather.bind("chuva")],
			["Tempestade", set_weather.bind("tempestade")], ["Neve", set_weather.bind("neve")]]],
		["Calendário", "dia, estação e festas", [["Dormir 1 dia", skip_day], ["Próx. estação", next_season],
			["Dia de festa", next_festival]]],
		["Lavoura", "campo da fazenda", [["Tudo maduro", ripen_all], ["Regar tudo", water_all]]],
		["Moradores", "amizade com todos", [["10 corações", max_friendship], ["Zerar", reset_friendship]]],
		["Casamento", "com a Helena", [["Casar", marry], ["Solteiro", unmarry]]],
		["Melhorias", "ferramentas, pasto, casa, mochila", [["Tudo no máximo", max_upgrades], ["Tudo nível 1", reset_upgrades]]],
		["Ferramentas", "vara de pescar, picareta e machado", [["Ganhar todas", give_shop_tools]]],
		["Receitas", "fogão e bancada", [["Aprender todas", learn_all_recipes], ["Só as iniciais", reset_recipes]]],
		["Comidas", "efeitos até dormir", [["Todos os efeitos", all_buffs], ["Tirar", clear_buffs]]],
		["Lenha e mato", "fazenda (vale ao abrir o mapa)", [["Nascer mais", grow_debris], ["Limpar", clear_debris]]],
		["Mina", "andares e máquinas", [["+5 andares", deeper_mine], ["Kit de máquinas", machine_kit], ["Ligar tudo", fuel_generators]]],
		["Golens", "fazenda (Pacote V)", [["Kit de golens", golem_kit], ["Carregar todos", charge_golems]]],
		["Animais", "no pasto (cabe o que o pasto deixar)", [["+ galinha", add_animal.bind("chicken")], ["+ vaca", add_animal.bind("cow")],
			["+ porco", add_animal.bind("pig")], ["+ ovelha", add_animal.bind("sheep")]]],
		["Cavalo", "D2: estábulo e cavalo", [["Estábulo e cavalo", give_horse], ["Cavalo na fazenda", horse_home]]],
		["Ano 2", "D1: virada, festas, moradores", [["Fim do ano 1", end_of_year], ["Pular para o ano 2", to_year_two]]],
		["Pesca", "C4: varas e iscas", [["Vara +1 nível", rod_up], ["Kit de iscas", bait_kit]]],
		["Pet", "C3: cão ou gato", [["Escolher de novo", reset_pet], ["Tear e lã", loom_kit]]],
		["Moradores novos", "B1: Zeca, Joana, Juca", [["Forja pronta amanhã", forge_tomorrow], ["Aniversário do Zeca", birthday_of.bind("zeca")],
			["Aniversário do Juca", birthday_of.bind("juca")], ["Minérios", ore_kit]]],
		["Feira", "B2: sábado, raridades da semana", [["Restaurar a feira", restore_fair], ["Próximo sábado", next_fair_day]]],
		["Estufa", "C2: planta o ano todo", [["Erguer a estufa", build_greenhouse], ["Sementes de verão", summer_seeds]]],
		["Colmeia", "C1: mel e flores", [["Kit da colmeia", hive_kit], ["Mel pronto", hives_ready]]],
		["Correio", "B3: cartas da fazenda", [["Conferir gatilhos", check_mail], ["Uma de cada", all_letters]]],
		["Jogo salvo", "slot em uso (A1)", [["Salvar agora", save_now], ["+1 h de jogo", add_play_time]]],
		["Conquistas", "diário", [["Liberar todas", unlock_achievements], ["Zerar", reset_achievements]]],
	]


## Destinos de "Ir para": [rótulo, mapa, entrada].
const WARPS := [["Fazenda", "farm", "porta_casa"], ["Estrada", "road", "saida_fazenda"], ["Vila", "village", "saida_estrada"], ["Empório", "shop", "porta"],
	["Pedreira", "quarry", "saida_estrada"], ["Rancho do Zeca", "road", "saida_vila"], ["Estufa", "greenhouse", "porta"], ["Galinheiro", "galinheiro", "porta"], ["Curral", "curral", "porta"], ["Carpintaria", "carpintaria", "porta"], ["Casa da Marina", "casa_marina", "porta"], ["Casa do Rafa", "casa_rafa", "porta"], ["Casa do Elias", "casa_elias", "porta"], ["Posto de Saúde", "posto_saude", "porta"], ["Escola", "escola", "porta"],
		["Casa da Rosa", "casa_rosa", "porta"], ["Casa do Tonho", "casa_tonho", "porta"], ["Pousada", "pousada", "porta"], ["Quartos da Pousada", "pousada_quartos", "porta"], ["Cooperativa", "cooperativa", "porta"], ["Oficina da Joana", "oficina_joana", "porta"], ["Casa do Tião", "casa_tiao", "porta"], ["Casa da Cida", "casa_cida", "porta"], ["Casa", "house", "alcapao"], ["Mina (mais fundo)", "mine", "chegada"]]


## B1: a encomenda da forja fica pronta na próxima manhã.
static func forge_tomorrow() -> String:
	if String(GameState.forge.get("upgrade", "")) == "":
		return "Nenhuma encomenda na forja."
	GameState.forge["ready_day"] = GameState.day + 1
	return "%s fica pronta amanhã." % GameData.UPGRADES[GameState.forge["upgrade"]]["name"]


## Pula para o aniversário do morador (no ano atual).
static func birthday_of(npc_id: String) -> String:
	var date := GameData.birthday_of(npc_id)
	var start := (GameState.year() - 1) * GameData.DAYS_PER_SEASON * GameData.SEASONS.size()
	GameState.day = start + GameData.SEASONS.find(String(date[0])) * GameData.DAYS_PER_SEASON + int(date[1])
	GameState.time_changed.emit(GameState.minutes)
	GameState.weather_changed.emit()
	return "Hoje: %s (aniversário de %s)." % [GameState.calendar_text(), GameData.get_npc(npc_id).display_name]


static func ore_kit() -> String:
	for item_id: String in ["copper_ore", "iron_ore", "gold_ore", "quartz"]:
		GameState.add_item(item_id, 10, false)
	return "+10 cobre, ferro, ouro e quartzo."


static func restore_fair() -> String:
	GameState.restore["restored"]["feira"] = GameState.day
	GameState.restore_changed.emit()
	return "Feira restaurada: abre aos sábados."


## Pula para o próximo sábado de feira (sem festa), às 9h.
static func next_fair_day() -> String:
	var d := GameState.day + 1
	while GameData.weekday(d) != GameData.FAIR_WEEKDAY or GameData.festival_on(d) != "":
		d += 1
	GameState.day = d
	GameState.clock_enabled = true
	GameState.set_minutes(GameData.SHOP_OPEN_MINUTES)
	GameState.restore_changed.emit()
	GameState.weather_changed.emit()
	return "Sábado de feira: %s (saia e volte à vila para ver as barracas)." % GameState.calendar_text()


static func give_horse() -> String:
	GameState.upgrades["stable"] = 2
	GameState.upgrades_changed.emit()
	GameState.get_horse(GameData.HORSE_DEFAULT_NAME)
	return "Estábulo pronto e %s esperando na frente (aperte %s para montar)." % [GameState.horse["name"], Controls.key_label("mount")]


static func horse_home() -> String:
	GameState._horse_end_day()
	return "O cavalo voltou ao estábulo."


## Último dia do ano 1 (inverno, 28), às 20h: dormir vira o ano.
static func end_of_year() -> String:
	GameState.day = GameData.DAYS_PER_SEASON * GameData.SEASONS.size() * GameState.year()
	GameState.clock_enabled = true
	GameState.set_minutes(1200)
	GameState.weather_changed.emit()
	return "Hoje: %s. Durma para virar o ano." % GameState.calendar_text()


## Dorme direto para o dia 1 do ano seguinte (com o resumo da manhã de verdade).
static func to_year_two() -> String:
	GameState.day = GameData.DAYS_PER_SEASON * GameData.SEASONS.size() * GameState.year()
	GameState.end_day()
	return "Bom dia! %s. Cartas novas no correio." % GameState.calendar_text()


static func rod_up() -> String:
	GameState.set_flag("fishing_rod")
	GameState.upgrades["fishing_rod"] = mini(GameState.upgrade_level("fishing_rod") + 1, int(GameData.UPGRADE_MAX["fishing_rod"]))
	GameState.upgrades_changed.emit()
	GameState.inventory_changed.emit()
	return "Vara no nível %d." % GameState.upgrade_level("fishing_rod")


static func bait_kit() -> String:
	for bait_id: String in GameData.BAITS:
		GameState.add_item(bait_id, 10, false)
	return "+10 de cada isca (comum, rara, de riacho)."


static func reset_pet() -> String:
	GameState.pet = GameState.empty_pet()
	GameState.pet_changed.emit()
	return "Sem pet: a escolha aparece ao chegar na fazenda."


static func loom_kit() -> String:
	GameState.add_item("loom", 1, false)
	GameState.add_item("la", 3, false)
	GameState.add_item("la_fina", 1, false)
	return "+1 tear, 3 lãs e 1 lã fina."


static func build_greenhouse() -> String:
	GameState.upgrades["greenhouse"] = 2
	GameState.upgrades_changed.emit()
	return "Estufa erguida no canto sudeste da fazenda."


static func summer_seeds() -> String:
	for seed_id: String in ["tomato_seed", "corn_seed", "watermelon_seed"]:
		GameState.add_item(seed_id, 5, false)
	return "+5 sementes de tomate, milho e melancia (plante na estufa em qualquer estação)."


static func hive_kit() -> String:
	GameState.add_item("beehive", 2, false)
	for flower: String in GameData.HONEY_FLOWERS:
		GameState.add_item(flower + "_seed", 5, false)
	return "+2 colmeias e 5 sementes de cada flor (plante na estação; a flor madura muda o mel)."


static func hives_ready() -> String:
	var count := 0
	for map_id: String in GameState.artisan:
		for key: String in GameState.artisan[map_id]:
			if GameData.ARTISAN.get(GameState.placed_at(map_id, GameState.key_to_cell(key)), {}).get("auto", false):
				GameState.artisan[map_id][key]["ready_at"] = GameState.absolute_minutes()
				GameState.artisan[map_id][key]["output"] = GameState.honey_at(map_id, GameState.key_to_cell(key))
				count += 1
		GameState.artisan_changed.emit(map_id)
	return "%d colmeias com mel pronto." % count


static func check_mail() -> String:
	var arrived := GameState.mail_new_day()
	return "Chegaram %d cartas." % arrived


## Põe no correio uma carta de cada (as que ainda não chegaram), para ver textos e anexos.
static func all_letters() -> String:
	var count := 0
	for letter: Dictionary in GameData.LETTERS.letters:
		var key := "debug:" + String(letter["id"])
		if GameState.mail_entry(key).is_empty():
			GameState.mail["inbox"].append({"key": key, "letter": String(letter["id"]), "day": GameState.day, "arg": "lina" if String(letter["trigger"]["type"]) == "birthday_eve" else "rio",
				"read": false, "taken": false})
			count += 1
	GameState.mail_changed.emit()
	return "+%d cartas no correio da fazenda." % count


static func save_now() -> String:
	var result := SaveManager.save_game()
	return "Salvo no jogo %d." % SaveManager.slot if result == SaveManager.Result.OK else SaveManager.message_for(result)


static func add_play_time() -> String:
	GameState.play_seconds += 3600.0
	return "Tempo de jogo: %s." % GameData.play_time_text(GameState.play_seconds)


static func add_money(amount: int) -> String:
	GameState.earn_money(amount)
	return "+%d moedas." % amount


static func fill_energy() -> String:
	return set_energy(GameState.max_energy)


static func set_energy(value: int) -> String:
	GameState.energy = clampi(value, 0, GameState.max_energy)
	GameState.energy_changed.emit(GameState.energy, GameState.max_energy)
	return "Energia %d/%d." % [GameState.energy, GameState.max_energy]


static func set_time(minutes: int) -> String:
	GameState.clock_enabled = true
	GameState.set_minutes(minutes)
	return "Agora são %s." % GameData.clock_text(minutes)


static func set_weather(weather: String) -> String:
	GameState.climate_enabled = true
	GameState.weather_today = weather
	GameState.weather_changed.emit()
	return "Clima de hoje: %s." % GameData.WEATHER_NAMES.get(weather, weather)


## Passa a noite como se tivesse dormido (crescimento, vendas, clima, casamento...).
static func skip_day() -> String:
	GameState.end_day()
	return "Dormiu: dia %d, %s." % [GameState.day, GameData.SEASON_NAMES.get(GameState.season(), GameState.season())]


static func next_season() -> String:
	var into_season := (GameState.day - 1) % GameData.DAYS_PER_SEASON
	GameState.day += GameData.DAYS_PER_SEASON - into_season
	GameState.weather_changed.emit()
	GameState.time_changed.emit(GameState.minutes)
	return "Dia %d: começo de %s." % [GameState.day, GameData.SEASON_NAMES.get(GameState.season(), GameState.season())]


## Vai para o próximo dia de festa (hoje conta), às 10h.
static func next_festival() -> String:
	for offset in GameData.DAYS_PER_SEASON * GameData.SEASONS.size():
		var festival := GameData.festival_on(GameState.day + offset)
		if festival != "":
			GameState.day += offset
			set_time(GameData.FESTIVAL_START_MINUTES)
			GameState.weather_changed.emit()
			return "Hoje é %s (dia %d), 10h." % [GameData.festival(festival)["name"], GameState.day]
	return "Nenhuma festa no calendário."


static func ripen_all() -> String:
	var count := 0
	for map_id: String in GameState.farms:
		for cell: Vector2i in GameState.farms[map_id]:
			var tile: Dictionary = GameState.farms[map_id][cell]
			if tile.has("crop_id"):
				tile["growth_days"] = GameData.get_crop(tile["crop_id"]).growth_days_required
				count += 1
				GameState.farm_tile_changed.emit(map_id, cell)
	return "%d planta(s) prontas para colher." % count


static func water_all() -> String:
	var count := 0
	for map_id: String in GameState.farms:
		for cell: Vector2i in GameState.farms[map_id]:
			var tile: Dictionary = GameState.farms[map_id][cell]
			if tile.get("tilled", false):
				tile["watered_today"] = true
				count += 1
				GameState.farm_tile_changed.emit(map_id, cell)
	return "%d célula(s) regadas." % count


static func max_friendship() -> String:
	for npc_id: String in GameData.NPCS:
		GameState.add_friendship(npc_id, GameData.FRIENDSHIP_MAX)
	return "Todos com 10 corações."


static func reset_friendship() -> String:
	GameState.friendship.clear()
	for npc_id: String in GameData.NPCS:
		GameState.friendship_changed.emit(npc_id)
	return "Amizade zerada."


static func marry() -> String:
	GameState.engaged = ""
	GameState.spouse = "helena"
	GameState.married_day = GameState.day
	GameState.relationship_changed.emit()
	GameState.check_achievements()
	return "Casado(a) com a Helena (ela aparece pela agenda de casada)."


static func unmarry() -> String:
	GameState.spouse = ""
	GameState.engaged = ""
	GameState.married_day = 0
	GameState.relationship_changed.emit()
	return "Solteiro(a) de novo."


static func max_upgrades() -> String:
	var had_room := GameState.upgrade_level("house") >= 3
	for target: String in GameData.UPGRADE_MAX:
		GameState.upgrades[target] = int(GameData.UPGRADE_MAX[target])
	if not had_room:
		GameState.max_energy = GameState.START_MAX_ENERGY + GameData.HOUSE_ENERGY_BONUS
	GameState.upgrades_changed.emit()
	GameState.animals_changed.emit()
	GameState.energy_changed.emit(GameState.energy, GameState.max_energy)
	GameState.check_achievements()
	return "Todas as melhorias no máximo."


static func reset_upgrades() -> String:
	for target: String in GameData.UPGRADE_MAX:
		GameState.upgrades[target] = 1
	GameState.max_energy = GameState.START_MAX_ENERGY
	GameState.energy = mini(GameState.energy, GameState.max_energy)
	GameState.upgrades_changed.emit()
	GameState.animals_changed.emit()
	GameState.energy_changed.emit(GameState.energy, GameState.max_energy)
	return "Tudo de volta ao nível 1."


static func give_shop_tools() -> String:
	for tool_id: String in GameData.SHOP_TOOLS:
		GameState.set_flag(tool_id)
	return "Vara de pescar, picareta e machado na hotbar."


static func learn_all_recipes() -> String:
	for recipe_id: String in GameData.RECIPE_SOURCES:
		GameState.learn_recipe(recipe_id)
	return "Todas as receitas aprendidas (%d)." % GameState.known_recipes.size()


static func reset_recipes() -> String:
	GameState.known_recipes.clear()
	for recipe_id: String in GameData.RECIPE_SOURCES:
		if String(GameData.RECIPE_SOURCES[recipe_id]["type"]) == "start":
			GameState.known_recipes[recipe_id] = GameState.day
	GameState.inventory_changed.emit()
	return "Só as receitas iniciais."


static func all_buffs() -> String:
	for buff: String in GameData.BUFFS:
		if buff != "cure":
			GameState._apply_buff(buff)
	return "Todos os efeitos das comidas, até dormir."


static func clear_buffs() -> String:
	if GameState.buffs.has("max_energy"):
		GameState.max_energy -= GameData.BUFF_MAX_ENERGY
		GameState.energy = mini(GameState.energy, GameState.max_energy)
		GameState.energy_changed.emit(GameState.energy, GameState.max_energy)
	GameState.buffs.clear()
	GameState.buffs_changed.emit()
	return "Sem efeitos de comida."


## Lenha e mato: o próximo abrir da fazenda faz nascer de novo (como num dia novo).
static func grow_debris() -> String:
	for map_id: String in GameState.debris:
		GameState.debris[map_id]["day"] = 0
	return "Mais lenha e mato ao entrar na fazenda."


static func clear_debris() -> String:
	for map_id: String in GameState.debris:
		GameState.debris[map_id]["cells"] = {}
		GameState.debris_changed.emit(map_id)
	return "Fazenda sem lenha nem mato."


static func add_animal(kind: String) -> String:
	if not GameState.pasture_has_room():
		return "O pasto está cheio (%d)." % GameState.pasture_capacity()
	GameState.earn_money(GameData.get_animal(kind).buy_price)
	var animal := GameState.buy_animal(kind)
	return "Chegou: %s." % animal.get("name", kind)


static func unlock_achievements() -> String:
	for achievement_id: String in GameData.ACHIEVEMENTS:
		if not GameState.achievements.has(achievement_id):
			GameState.achievements[achievement_id] = GameState.day
	GameState.journal_changed.emit()
	return "Todas as conquistas liberadas."


static func reset_achievements() -> String:
	GameState.achievements.clear()
	GameState.journal_changed.emit()
	return "Conquistas zeradas."



## Mina: o mais fundo desce 5 (o elevador passa a parar lá) e libera as receitas das máquinas.
static func deeper_mine() -> String:
	GameState.mine["deepest"] = GameState.mine_deepest() + 5
	GameState.check_recipe_milestones()
	GameState.mine_changed.emit(GameState.mine_floor)
	return "Mais fundo: andar %d (elevador e receitas)." % GameState.mine_deepest()


## Duas de cada máquina, 20 esteiras, Pedra Luminosa e minério para testar a fábrica.
static func machine_kit() -> String:
	for kind: String in GameData.MACHINES:
		GameState.learn_recipe(kind)
		if GameState.has_room_for(kind):
			GameState.add_item(kind, 20 if kind == "conveyor" else 2, false)
	for item_id in ["glow_stone", "copper_ore", "iron_ore", "gold_ore", "geode"]:
		if GameState.has_room_for(item_id):
			GameState.add_item(item_id, 20, false)
	GameState.set_flag("pickaxe")
	return "Kit de máquinas na mochila (e a picareta)."


## Golens: desce até o andar 25 (libera os 3), dá 3 golens, Pedra Luminosa, sementes e ração no baú.
static func golem_kit() -> String:
	GameState.mine["deepest"] = maxi(GameState.mine_deepest(), GameData.GOLEM_FLOORS[-1])
	GameState.check_recipe_milestones()
	GameState.learn_recipe(GameData.GOLEM)
	if GameState.has_room_for(GameData.GOLEM):
		GameState.add_item(GameData.GOLEM, GameData.GOLEM_FLOORS.size(), false)
	if GameState.has_room_for("glow_stone"):
		GameState.add_item("glow_stone", 20, false)
	for item_id in ["turnip_seed", "potato_seed", "feed"]:
		GameState._chest_add(item_id, 30)
	GameState.mine_changed.emit(GameState.mine_floor)
	return "3 golens, Pedra Luminosa; sementes e ração no baú."


## Golens com a carga cheia e a energia do dia renovada.
static func charge_golems() -> String:
	for g: Dictionary in GameState.golems:
		g["charge"] = GameData.GOLEM_CHARGE_MAX
		g["spent"] = 0
		if String(g["status"]) in ["no_charge", "tired"]:
			g["status"] = "idle"
	GameState.golems_changed.emit()
	return "%d golem(ns) carregado(s)." % GameState.golems.size()


## Enche todos os geradores de Pedra Luminosa (todos os andares).
static func fuel_generators() -> String:
	var count := 0
	for floor_key: String in GameState.factory:
		for key: String in GameState.factory[floor_key]:
			var m: Dictionary = GameState.factory[floor_key][key]
			if m["type"] == "generator":
				m["fuel"] = GameData.GENERATOR_FUEL_CAP
				count += 1
		GameState.factory_changed.emit(int(floor_key))
	return "%d gerador(es) cheios." % count
