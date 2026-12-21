## Salva/carrega o GameState em JSON versionado (Autoload "SaveManager").
## Gravação segura: escreve em .tmp, guarda o save anterior em .bak e só então promove o .tmp.
## Um arquivo inválido nunca é apagado: ao salvar por cima, ele é guardado como .corrupt.
extends Node

enum Result { OK, NO_SAVE, READ_ERROR, PARSE_ERROR, INVALID, INCOMPATIBLE_VERSION, WRITE_ERROR }

const SCHEMA_VERSION := 47
const DEFAULT_DIR := "user://saves/"
## Arquivo do slot 1. O save único de antes (A1) já se chamava assim: vira o slot 1 sem cópia.
const SLOT_FILE := "slot_01.json"
## A1: quantos jogos salvos cabem (cada um no seu arquivo slot_NN.json, com .bak próprio).
const SLOT_COUNT := 3

const RESULT_MESSAGES := {
	Result.OK: "Jogo salvo.",
	Result.NO_SAVE: "Nenhum jogo salvo encontrado.",
	Result.READ_ERROR: "Não foi possível ler o arquivo de save.",
	Result.PARSE_ERROR: "O arquivo de save está corrompido.",
	Result.INVALID: "O arquivo de save tem dados inválidos.",
	Result.INCOMPATIBLE_VERSION: "O save é de uma versão incompatível.",
	Result.WRITE_ERROR: "Falha ao gravar o save. Tente novamente.",
}

var save_dir: String = DEFAULT_DIR
## true quando o último load precisou usar o .bak porque o principal era inválido.
var last_load_used_backup := false
## Pacote J (§12.1, opção 1): a partida em memória já está ligada ao save — foi carregada dele
## ou já salvou uma vez (menu ou dormindo). Só então salvar sozinho (app pausado/fechado) é
## permitido; um Novo jogo nunca substitui o save antigo sem o jogador salvar.
var session_linked := false
## A1: slot em uso (1..SLOT_COUNT). Salvar, carregar e salvar sozinho usam só ele.
var slot := 1
## Onde fica o último slot jogado (os testes apontam para outro arquivo).
var settings_path := "user://settings.cfg"


func _ready() -> void:
	slot = last_slot()


static func slot_file(n: int) -> String:
	return "slot_%02d.json" % n


func get_save_path() -> String:
	return slot_path(slot)


func slot_path(n: int) -> String:
	return save_dir.path_join(slot_file(n))


## Troca o slot em uso (não carrega nada). Lembrado em settings.cfg para o Continuar do menu.
func select_slot(n: int) -> void:
	slot = clampi(n, 1, SLOT_COUNT)
	session_linked = false
	Settings.save_value(settings_path, "saves", "last_slot", slot)


## Último slot jogado (1 se nunca escolheu).
func last_slot() -> int:
	return clampi(int(Settings.load_value(settings_path, "saves", "last_slot", 1)), 1, SLOT_COUNT)


func slot_has_save(n: int) -> bool:
	var path := slot_path(n)
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak")


## Lê o save de um slot sem aplicar (principal ou .bak). {} se vazio ou ilegível.
func peek_slot(n: int) -> Dictionary:
	var path := slot_path(n)
	var main := _validate_file(path)
	if main.result == Result.OK:
		return main.data
	var fallback := _validate_file(path + ".bak")
	return fallback.data if fallback.result == Result.OK else {}


## Resumo para a tela de jogos salvos: {} se vazio; senão nomes, calendário, moedas e tempo.
func slot_summary(n: int) -> Dictionary:
	var data := peek_slot(n)
	if data.is_empty():
		return {"empty": true, "broken": slot_has_save(n)}
	var profile: Dictionary = data.get("profile", {})
	var day := int(data["day"])
	return {
		"empty": false,
		"farm_name": String(profile.get("farm_name", GameState.DEFAULT_FARM_NAME)),
		"player_name": String(profile.get("player_name", "")),
		"day": day,
		"calendar": GameData.calendar_text(day),
		"wallet": int(data["wallet"]),
		"play_time": GameData.play_time_text(float(profile.get("play_seconds", 0.0))),
	}


## Apaga o jogo do slot (principal, backup, temporário e corrompido). Se era o slot em uso, a
## partida em memória perde o vínculo e não salva sozinha por cima.
func delete_slot(n: int) -> void:
	var path := slot_path(n)
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)
	if n == slot:
		session_linked = false


func get_backup_path() -> String:
	return get_save_path() + ".bak"


func get_temp_path() -> String:
	return get_save_path() + ".tmp"


func has_save() -> bool:
	return FileAccess.file_exists(get_save_path()) or FileAccess.file_exists(get_backup_path())


static func message_for(result: Result) -> String:
	return RESULT_MESSAGES.get(result, "Erro desconhecido.")


# ---------------------------------------------------------------- salvar

func save_game() -> Result:
	var data := GameState.to_dict()
	data["schema_version"] = SCHEMA_VERSION
	var text := JSON.stringify(data, "  ", false)

	if DirAccess.make_dir_recursive_absolute(save_dir) != OK:
		return Result.WRITE_ERROR
	var tmp_path := get_temp_path()
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return Result.WRITE_ERROR
	file.store_string(text)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK or _read_text(tmp_path) != text:
		DirAccess.remove_absolute(tmp_path)
		return Result.WRITE_ERROR

	var path := get_save_path()
	var backup := get_backup_path()
	# Só vira backup um save que ainda carrega; nunca troca um .bak bom por um arquivo ruim.
	if FileAccess.file_exists(path) and _validate_file(path).result == Result.OK:
		if FileAccess.file_exists(backup):
			DirAccess.remove_absolute(backup)
		if DirAccess.rename_absolute(path, backup) != OK:
			DirAccess.remove_absolute(tmp_path)
			return Result.WRITE_ERROR
	elif FileAccess.file_exists(path):
		# Save principal ilegível: guarda para inspeção em vez de apagar.
		var corrupt := path + ".corrupt"
		if FileAccess.file_exists(corrupt):
			DirAccess.remove_absolute(corrupt)
		if DirAccess.rename_absolute(path, corrupt) != OK:
			DirAccess.remove_absolute(tmp_path)
			return Result.WRITE_ERROR
	if DirAccess.rename_absolute(tmp_path, path) != OK:
		return Result.WRITE_ERROR
	session_linked = true
	return Result.OK


## Partida nova ou que não veio de um save válido: salvar sozinho fica desligado até salvar.
func begin_unsaved_session() -> void:
	session_linked = false


## Salvar sozinho (app pausado ou fechado). Partida sem vínculo com o save: não grava nada
## e retorna NO_SAVE.
func autosave() -> Result:
	if not session_linked:
		return Result.NO_SAVE
	return save_game()


# ---------------------------------------------------------------- carregar

## Lê o save (ou o .bak, se o principal estiver ruim) sem aplicar nada. {} se não houver save válido.
func peek_save() -> Dictionary:
	var main := _validate_file(get_save_path())
	if main.result == Result.OK:
		return main.data
	var fallback := _validate_file(get_backup_path())
	return fallback.data if fallback.result == Result.OK else {}


## Em caso de erro, o GameState atual fica intacto.
func load_game() -> Result:
	last_load_used_backup = false
	var main := _validate_file(get_save_path())
	if main.result == Result.OK:
		GameState.apply_dict(main.data)
		session_linked = true
		return Result.OK
	var fallback := _validate_file(get_backup_path())
	if fallback.result == Result.OK:
		push_warning("Save principal inválido (%s); usando backup." % message_for(main.result))
		last_load_used_backup = true
		GameState.apply_dict(fallback.data)
		session_linked = true
		return Result.OK
	return main.result


func _read_text(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	var text := file.get_as_text()
	file.close()
	return text


## Retorna {result, data}.
func _validate_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"result": Result.NO_SAVE, "data": {}}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"result": Result.READ_ERROR, "data": {}}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return {"result": Result.PARSE_ERROR, "data": {}}
	var data: Dictionary = json.data
	if not _is_number(data.get("schema_version")):
		return {"result": Result.INVALID, "data": {}}
	var version := int(data["schema_version"])
	if version < 1 or version > SCHEMA_VERSION:
		return {"result": Result.INCOMPATIBLE_VERSION, "data": {}}
	if version == 1:
		_migrate_v1_to_v2(data)
	if version <= 2:
		_migrate_v2_to_v3(data)
	if version <= 3:
		_migrate_v3_to_v4(data)
	if version <= 4:
		_migrate_v4_to_v5(data)
	if version <= 5:
		_migrate_v5_to_v6(data)
	if version <= 6:
		_migrate_v6_to_v7(data)
	if version <= 7:
		_migrate_v7_to_v8(data)
	if version <= 8:
		_migrate_v8_to_v9(data)
	if version <= 9:
		_migrate_v9_to_v10(data)
	if version <= 10:
		_migrate_v10_to_v11(data)
	if version <= 11:
		_migrate_v11_to_v12(data)
	if version <= 12:
		_migrate_v12_to_v13(data)
	if version <= 13:
		_migrate_v13_to_v14(data)
	if version <= 14:
		_migrate_v14_to_v15(data)
	if version <= 15:
		_migrate_v15_to_v16(data)
	if version <= 16:
		_migrate_v16_to_v17(data)
	if version <= 17:
		_migrate_v17_to_v18(data)
	if version <= 18:
		_migrate_v18_to_v19(data)
	if version <= 19:
		_migrate_v19_to_v20(data)
	if version <= 20:
		_migrate_v20_to_v21(data)
	if version <= 21:
		_migrate_v21_to_v22(data)
	if version <= 22:
		data["tv"] = {"price_day": 0, "price_item": ""}
	if version <= 23:
		# v24: quadro de avisos (os pedidos da semana são sorteados ao carregar).
		data["board"] = {"week": -1, "requests": [], "done_total": 0}
	if version <= 24:
		# v25: máquinas de produtos (queijo, maionese, geleia, conserva) trabalhando.
		data["artisan"] = {}
	if version <= 25:
		# v26: restaurar o vale (livro de coleções do coreto) e a feira de sábado.
		data["restore"] = {"donated": {}, "done": {}, "restored": {}, "pending": [], "fair_week": -1, "fair_bought": {}}
	if version <= 26:
		# v27 (A1): vários slots; o save ganha nome da fazenda, do jogador e tempo de jogo.
		data["profile"] = {"farm_name": GameState.DEFAULT_FARM_NAME, "player_name": "", "play_seconds": 0.0}
	if version <= 27:
		# v28 (B1): moradores novos e a ferraria (nenhuma encomenda).
		data["forge"] = {"upgrade": "", "ready_day": 0}
	if version <= 28:
		# v29 (B3): correio vazio; as cartas de boas-vindas chegam na próxima manhã.
		data["mail"] = {"inbox": [], "seen": {}}
	if version <= 29:
		# v30 (C2): estufa como melhoria (nível 1 = só o terreno).
		if data.get("upgrades") is Dictionary:
			data["upgrades"]["greenhouse"] = 1
	if version <= 30:
		# v31 (C3): sem pet; a escolha aparece na fazenda (evento para saves antigos).
		data["pet"] = GameState.empty_pet()
	if version <= 31:
		# v32 (C4): varas com nível (quem tinha vara está no nível 1).
		if data.get("upgrades") is Dictionary:
			data["upgrades"]["fishing_rod"] = 1
	if version <= 32:
		# v33 (D1): brincadeiras das festas (nenhuma jogada).
		data["festival_games"] = {}
	if version <= 33:
		# v34 (D2): estábulo (nível 1 = não construído) e nenhum cavalo.
		if data.get("upgrades") is Dictionary:
			data["upgrades"]["stable"] = 1
		data["horse"] = {"owned": false, "name": "", "mounted": false, "map": "farm",
			"cell": GameState.cell_to_key(GameData.STABLE_HOME)}
	if version <= 34:
		# v35 (Diário, 12/12): nenhum gosto descoberto e nenhum Eco visto.
		data["diary"] = {"tastes": {}, "ecos": {}}
	if version <= 35:
		# v36 (quests do roteiro, 14/12): nenhuma quest começada.
		data["quests"] = {}
	if version <= 36:
		# v37 (falas por contexto, 14/12): nenhuma fala ouvida.
		data["falas"] = {"heard": {}, "day": {}}
	if version <= 37:
		# v38 (História 2, 16/12): save antigo não contava as vendas; vale o que já foi colhido, para
		# quem jogou bastante não ter de vender 30 colheitas de novo pela Pipoca.
		var harvested := 0
		var journal = data.get("journal")
		if journal is Dictionary and journal.get("harvested") is Dictionary:
			for item_id in journal["harvested"]:
				harvested += int(journal["harvested"][item_id])
		data["crops_shipped"] = harvested
	if version <= 38:
		# v39 (Pacote Abrigos, 19/12): curral em ruína (quem já tem bicho grande fica com ele de pé) e
		# nenhuma encomenda de bicho.
		if data.get("upgrades") is Dictionary:
			data["upgrades"]["barn"] = 1
		data["animal_orders"] = []
	if version <= 39:
		# v40 (História 3, 19/12): a obra da Carpintaria, vazia.
		data["works"] = {"upgrade": "", "ready_day": 0}
	if version <= 43:
		data["silo_hay"] = 0 # v44: silo do curral
	if version <= 44:
		data["fish_seen"] = {} # v45: caderno da Marina
		data["butterflies_seen"] = {}
	if version <= 45:
		data["chapters_seen"] = [] # v46: encerramentos de capítulo
	if version <= 46:
		data["scenes_seen"] = {} # v47: cenas de passagem e acontecimentos do dia
		data["happenings"] = {}
	if version <= 42:
		# v43 (filhotes, 20/12): quem já existia é adulto; o sexo alterna pela ordem de chegada.
		for animal in data.get("animals", []):
			if animal is Dictionary:
				animal["sex"] = "f" if int(animal.get("id", 0)) % 2 == 0 else "m"
				animal["young"] = false
				animal["care"] = 0
				animal["due"] = 0
	if version <= 41:
		data["photos"] = {} # v42: álbum do Rafa (as fotos chegam na próxima manhã)
	if version <= 40:
		# v41 (pelagens do Codex, 20/12): todo bicho que já existia fica com a pelagem de sempre.
		for animal in data.get("animals", []):
			if animal is Dictionary:
				animal["coat"] = ""
		if data.get("pet") is Dictionary:
			data["pet"]["coat"] = ""
		if data.get("horse") is Dictionary:
			data["horse"]["coat"] = ""
	if not validate_data(data):
		return {"result": Result.INVALID, "data": {}}
	return {"result": Result.OK, "data": data}


## v1 só tinha solo arado e nenhum item: sem as sementes iniciais o save ficaria sem como plantar.
## Tolera dados malformados; quem os rejeita é validate_data(), logo depois.
static func _migrate_v1_to_v2(data: Dictionary) -> void:
	var inventory = data.get("inventory")
	if inventory is Dictionary and inventory.is_empty():
		data["inventory"] = GameData.STARTER_INVENTORY.duplicate()
	var farms = data.get("farms")
	if not (farms is Dictionary):
		return
	for map_id in farms:
		if farms[map_id] is Dictionary:
			for key in farms[map_id]:
				if farms[map_id][key] is Dictionary:
					farms[map_id][key]["watered_today"] = false


## v3: hotbar com item equipado (a enxada, como no Novo Jogo).
static func _migrate_v2_to_v3(data: Dictionary) -> void:
	data["equipped"] = GameData.STARTER_EQUIPPED


## v4: conversas com moradores e marcas de progresso. Quem já jogava antes do tutorial existir
## recebe a carta e as dicas como vistas (dá para religar as dicas no menu).
static func _migrate_v3_to_v4(data: Dictionary) -> void:
	data["npc_talks"] = {}
	var flags := {Tutorial.INTRO_FLAG: true}
	for step: Array in Tutorial.STEPS:
		flags[step[0]] = true
	data["flags"] = flags


## v5: animais do pasto (Pacote G). Saves antigos começam com o pasto vazio.
static func _migrate_v4_to_v5(data: Dictionary) -> void:
	data["animals"] = []
	data["next_animal_id"] = 1


## v6: melhorias (Pacote H). Saves antigos começam com tudo no nível 1.
static func _migrate_v5_to_v6(data: Dictionary) -> void:
	data["upgrades"] = {"hoe": 1, "watering_can": 1, "pasture": 1}


## v7: clima e saúde (Pacote I). Saves antigos seguem com sol hoje e amanhã, e sem gripe.
static func _migrate_v6_to_v7(data: Dictionary) -> void:
	data["weather"] = {"today": "sol", "tomorrow": "sol", "seed": 1}
	data["sick_today"] = false


## v8: relógio, amizade e pedidos (Pacote K). Saves antigos começam às 6h, sem amizade nem pedidos.
static func _migrate_v7_to_v8(data: Dictionary) -> void:
	data["minutes"] = GameData.DAY_START_MINUTES
	data["friendship"] = {}
	data["requests"] = {}


## v9: coleta no chão (Pacote L). A vara de pescar é uma flag; saves antigos não têm nenhuma das duas.
static func _migrate_v8_to_v9(data: Dictionary) -> void:
	data["forage"] = {}


## v10: pedras da Pedreira (Pacote L-08) e a lavoura ampliada como melhoria (H-06, nível 1 = original).
static func _migrate_v9_to_v10(data: Dictionary) -> void:
	data["rocks"] = {}
	if data.get("upgrades") is Dictionary:
		data["upgrades"]["field"] = 1


## v11: festivais das estações (Fase 7, Pacote P); ninguém participou de nenhum.
static func _migrate_v10_to_v11(data: Dictionary) -> void:
	data["festivals"] = {}


## v12: diário e conquistas (Fase 7, Pacote Q). O diário começa vazio; o que o save já cumpre
## (moedas, corações, animais, melhorias) é liberado na próxima noite.
static func _migrate_v11_to_v12(data: Dictionary) -> void:
	data["journal"] = GameState.empty_journal()
	data["achievements"] = {}


## v13: casa como melhoria (Fase 7, Pacote R, nível 1 = a casa de sempre) e receitas no diário.
static func _migrate_v12_to_v13(data: Dictionary) -> void:
	if data.get("upgrades") is Dictionary:
		data["upgrades"]["house"] = 1
	if data.get("journal") is Dictionary and not data["journal"].has("cooked"):
		data["journal"]["cooked"] = {}


## v14: mochila limitada (melhoria "backpack", nível 1 = 12 espaços) e baú de casa vazio. Um save
## antigo com mais itens que espaços abre normalmente; só não cabe item novo até liberar espaço.
static func _migrate_v13_to_v14(data: Dictionary) -> void:
	if data.get("upgrades") is Dictionary:
		data["upgrades"]["backpack"] = 1
	data["chest"] = {}


## v15: relacionamento (Fase 7, Pacote S); solteiro, nenhuma fala de coração vista.
static func _migrate_v14_to_v15(data: Dictionary) -> void:
	data["relationship"] = {"spouse": "", "engaged": "", "married_day": 0, "heart_events": {}, "spouse_gift_day": 0}


## v16: craft e receitas (Pacote T). Quem já jogava sabia todas as 8 receitas antigas do fogão:
## continua sabendo, mais as receitas iniciais da bancada. Sem efeitos, objetos ou lenha.
const OLD_RECIPES := ["sopa_de_nabo", "omelete", "pure_de_batata", "salada", "pamonha", "doce_de_abobora", "peixe_assado", "pinhao_cozido"]


static func _migrate_v15_to_v16(data: Dictionary) -> void:
	var recipes := {}
	for recipe_id: String in OLD_RECIPES:
		recipes[recipe_id] = 1
	for recipe_id: String in GameData.RECIPE_SOURCES:
		if String(GameData.RECIPE_SOURCES[recipe_id]["type"]) == "start":
			recipes[recipe_id] = 1
	data["recipes"] = recipes
	data["buffs"] = []
	data["placed"] = {}
	data["debris"] = {}


## v17: mina e automação (Pacote U). Ninguém desceu ainda; picareta no nível 1.
static func _migrate_v16_to_v17(data: Dictionary) -> void:
	data["mine"] = {"deepest": 0, "floors": {}}
	data["mine_floor"] = 1
	data["factory"] = {}
	if data.get("upgrades") is Dictionary:
		data["upgrades"]["pickaxe"] = 1


## v18: golens programáveis (Pacote V). Ninguém tem golem ainda.
static func _migrate_v17_to_v18(data: Dictionary) -> void:
	data["golems"] = []
	data["next_golem_id"] = 1


## v19: recordes de tamanho da pesca (começam vazios).
static func _migrate_v18_to_v19(data: Dictionary) -> void:
	data["fish_records"] = {}


## v20: árvores (o desenho dos mapas entra no estado ao abrir cada mapa de novo).
static func _migrate_v19_to_v20(data: Dictionary) -> void:
	data["trees"] = {}


## v21: preços de venda escondidos até a primeira venda (save antigo começa sem nenhum conhecido).
static func _migrate_v20_to_v21(data: Dictionary) -> void:
	data["known_prices"] = []


## v22: Estrada do Vale e vila ampliada (42x30, com a vila antiga deslocada de (8, 6)). As árvores e a
## coleta da vila eram do desenho antigo: recomeçam (o mapa registra as árvores novas ao abrir). Quem
## salvou na vila volta para a mesma célula, agora deslocada.
static func _migrate_v21_to_v22(data: Dictionary) -> void:
	for key in ["trees", "forage"]:
		if data.get(key) is Dictionary:
			(data[key] as Dictionary).erase("village")
	var player = data.get("player")
	if player is Dictionary and player.get("map_id") == "village" and player.get("cell") is Dictionary:
		var cell: Dictionary = player["cell"]
		if _is_integral(cell.get("x")) and _is_integral(cell.get("y")):
			cell["x"] = int(cell["x"]) + 8
			cell["y"] = int(cell["y"]) + 6


static func _is_pair(value) -> bool:
	return value is Array and value.size() == 2 and _is_int_at_least(value[0], 0) and _is_int_at_least(value[1], 0) \
		and int(value[0]) < GameData.GOLEM_FARM_SIZE.x and int(value[1]) < GameData.GOLEM_FARM_SIZE.y


static func _is_valid_golem(g, ids: Dictionary) -> bool:
	if not (g is Dictionary):
		return false
	for field in ["id", "name", "home", "cell", "facing", "program", "start", "charge", "spent", "bag", "run", "ran_day", "status"]:
		if not g.has(field):
			return false
	if not _is_int_at_least(g["id"], 1) or ids.has(int(g["id"])) or not (g["name"] is String):
		return false
	ids[int(g["id"])] = true
	if not _is_pair(g["home"]) or not _is_pair(g["cell"]) or not _is_int_at_least(g["facing"], 0) or int(g["facing"]) >= GameData.DIRS.size():
		return false
	if not GolemProgram.is_valid(g["program"]) or not _is_int_at_least(g["start"], 0) or int(g["start"]) > GameData.DAY_END_MINUTES:
		return false
	if not _is_int_at_least(g["charge"], 0) or int(g["charge"]) > GameData.GOLEM_CHARGE_MAX:
		return false
	if not _is_int_at_least(g["spent"], 0) or int(g["spent"]) > GameData.GOLEM_DAILY or not _is_int_at_least(g["ran_day"], 0):
		return false
	if not (g["status"] is String) or not GameData.GOLEM_STATUS.has(g["status"]):
		return false
	if g["bag"] is Dictionary and g["bag"].is_empty():
		pass
	elif not _is_item_buffer(g["bag"]):
		return false
	if g.has("today"):
		if not (g["today"] is Dictionary):
			return false
		for op in g["today"]:
			if not (op is String) or not GameData.GOLEM_COSTS.has(op) or not _is_int_at_least(g["today"][op], 0):
				return false
	return _is_valid_run(g["run"])


## Pilha da execução do golem (GolemBrain): só a forma (o cérebro aguenta programa trocado).
static func _is_valid_run(run) -> bool:
	if not (run is Dictionary):
		return false
	if run.is_empty():
		return true
	if not (run.get("phase") in ["work", "home"]) or not _is_int_at_least(run.get("wait"), 0) or not (run.get("frames") is Array):
		return false
	if run["frames"].size() > GameData.GOLEM_MAX_DEPTH * 2 + 2:
		return false
	for f in run["frames"]:
		if not (f is Dictionary) or not (f.get("t") is String):
			return false
		if f["t"] == "act":
			if not (f.get("op") is String) or not GameData.GOLEM_COSTS.has(f["op"]) or not (f.get("targets") is Array) \
					or not _is_int_at_least(f.get("ti"), 0):
				return false
			if f["op"] == "plant" and (not (f.get("seed") is String) or not GameData.seed_ids().has(f["seed"])):
				return false
			for target in f["targets"]:
				if not (_is_pair(target) or _is_int_at_least(target, 0)):
					return false
			continue
		if not (f["t"] in ["list", "area", "each", "rep", "if"]) or not _is_int_at_least(f.get("c"), 0) or not _is_int_at_least(f.get("i"), 0):
			return false
		match String(f["t"]):
			"area":
				var r = f.get("rect")
				if not (r is Array) or r.size() != 4:
					return false
				for n in r:
					if not _is_int_at_least(n, 0):
						return false
			"each":
				if not (f.get("cells") is Array) or f["cells"].is_empty() or not _is_int_at_least(f.get("ci"), 0) or int(f["ci"]) >= f["cells"].size():
					return false
				for c in f["cells"]:
					if not _is_pair(c):
						return false
			"rep":
				if not _is_int_at_least(f.get("left"), 1):
					return false
	return true


## Chave de mapa do estado: um mapa do jogo ou um andar da mina ("mine_7").
static func _is_state_map(map_id) -> bool:
	if not (map_id is String):
		return false
	if map_id.begins_with("mine_"):
		return map_id.trim_prefix("mine_").is_valid_int() and int(map_id.trim_prefix("mine_")) >= 1
	return GameData.MAPS.has(map_id)


static func _is_floor_key(key) -> bool:
	return key is String and key.is_valid_int() and int(key) >= 1


static func _is_item_buffer(buffer) -> bool:
	if not (buffer is Dictionary):
		return false
	for item_id in buffer:
		if not (item_id is String) or GameData.get_item(item_id) == null or not _is_int_at_least(buffer[item_id], 1):
			return false
	return true


static func _is_valid_machine(m) -> bool:
	if not (m is Dictionary) or not (m.get("type") is String) or not GameData.is_machine(m["type"]):
		return false
	if not _is_int_at_least(m.get("dir"), 0) or int(m["dir"]) >= GameData.DIRS.size():
		return false
	var template := GameState.new_machine(m["type"], 0)
	if m.size() != template.size():
		return false
	for field in template:
		if not m.has(field):
			return false
	match String(m["type"]):
		"conveyor":
			return m["item"] is String and (m["item"] == "" or GameData.get_item(m["item"]) != null)
		"generator":
			return _is_int_at_least(m["fuel"], 0) and int(m["fuel"]) <= GameData.GENERATOR_FUEL_CAP and _is_int_at_least(m["charge"], 0) \
				and int(m["charge"]) <= GameData.GENERATOR_CHARGE
		"drill":
			if not (m["ore"] is String) or GameData.get_item(m["ore"]) == null:
				return false
	if not _is_item_buffer(m["out"]) or not _is_int_at_least(m["progress"], 0) or not (m["state"] is String):
		return false
	if m.has("in"):
		if not _is_item_buffer(m["in"]) or not (m["job"] is String):
			return false
		for item_id in m["in"]:
			if not GameData.machine_accepts(m["type"], item_id):
				return false
		if m["job"] != "" and not GameData.machine_accepts(m["type"], m["job"]):
			return false
	return true


## Checa tipos e faixas de todos os campos usados por GameState.apply_dict().
static func validate_data(data: Dictionary) -> bool:
	if not _is_int_at_least(data.get("day"), 1):
		return false
	var profile = data.get("profile")
	if not (profile is Dictionary) or not (profile.get("farm_name") is String) or not (profile.get("player_name") is String) \
			or not _is_number(profile.get("play_seconds")) or float(profile["play_seconds"]) < 0.0:
		return false
	var forge = data.get("forge")
	if not (forge is Dictionary) or not (forge.get("upgrade") is String) or not _is_int_at_least(forge.get("ready_day"), 0):
		return false
	if forge["upgrade"] != "" and not GameData.UPGRADES.has(forge["upgrade"]):
		return false
	if not _is_int_at_least(data.get("silo_hay", 0), 0):
		return false
	var chapters = data.get("chapters_seen", [])
	if not (chapters is Array) or chapters.any(func(c) -> bool: return not (c is String)):
		return false
	for field in ["fish_seen", "butterflies_seen", "scenes_seen", "happenings"]:
		var marks = data.get(field, {})
		if not (marks is Dictionary):
			return false
		for key in marks:
			if not (key is String) or not _is_int_at_least(marks[key], 0):
				return false
		if field == "fish_seen" and marks.keys().any(func(k: String) -> bool: return not GameData.FISH.has(k)):
			return false
	var photos = data.get("photos")
	if not (photos is Dictionary):
		return false
	for photo_id in photos:
		if not (photo_id is String) or GameData.photo(photo_id).is_empty() or not _is_int_at_least(photos[photo_id], 1):
			return false
	var works = data.get("works")
	if not (works is Dictionary) or not (works.get("upgrade") is String) or not _is_int_at_least(works.get("ready_day"), 0):
		return false
	if works["upgrade"] != "" and not GameData.UPGRADES.has(works["upgrade"]):
		return false
	var horse = data.get("horse")
	if not (horse is Dictionary) or not (horse.get("owned") is bool) or not (horse.get("name") is String) or not (horse.get("mounted") is bool) \
			or not (horse.get("map") is String) or not GameData.MAPS.has(horse["map"]) or not (horse.get("cell") is String) \
			or not GameState.is_valid_cell_key(horse["cell"]) or not _is_valid_coat("horse", horse.get("coat")):
		return false
	# Diário (v35): gostos descobertos por morador e Ecos vistos (dia).
	var diary = data.get("diary")
	if not (diary is Dictionary) or not (diary.get("tastes") is Dictionary) or not (diary.get("ecos") is Dictionary):
		return false
	for npc_id in diary["tastes"]:
		if not (npc_id is String) or GameData.get_npc(npc_id) == null or not (diary["tastes"][npc_id] is Dictionary):
			return false
		for item_id in diary["tastes"][npc_id]:
			var reaction = diary["tastes"][npc_id][item_id]
			if not (item_id is String) or GameData.get_item(item_id) == null or not (reaction is String) \
					or not GameData.TASTE_ORDER.has(reaction):
				return false
	for eco_id in diary["ecos"]:
		if not (eco_id is String) or not GameData.ECOS.has(eco_id) or not _is_int_at_least(diary["ecos"][eco_id], 1):
			return false
	# Quests do roteiro (v36).
	var quest_data = data.get("quests")
	if not (quest_data is Dictionary):
		return false
	for quest_id in quest_data:
		var q = quest_data[quest_id]
		if not (quest_id is String) or not QuestBook.QUESTS.has(quest_id) or not (q is Dictionary):
			return false
		if not _is_int_at_least(q.get("step"), 0) or int(q["step"]) >= (QuestBook.QUESTS[quest_id]["steps"] as Array).size() \
				or not _is_int_at_least(q.get("started"), 1) or not _is_int_at_least(q.get("done"), 0) \
				or not _is_int_at_least(q.get("base"), 0) or not (q.get("events") is Array):
			return false
		for event in q["events"]:
			if not (event is String):
				return false
	# Colheitas vendidas pela caixa (v38).
	if not _is_int_at_least(data.get("crops_shipped"), 0):
		return false
	# Encomendas de bicho (v39).
	var orders = data.get("animal_orders")
	if not (orders is Array):
		return false
	for order in orders:
		if not (order is Dictionary) or not (order.get("kind") is String) or GameData.get_animal(order["kind"]) == null:
			return false
	# Falas por contexto (v37).
	var falas = data.get("falas")
	if not (falas is Dictionary) or not (falas.get("heard") is Dictionary) or not (falas.get("day") is Dictionary):
		return false
	for npc_id in falas["heard"]:
		if not (npc_id is String) or GameData.get_npc(npc_id) == null or not (falas["heard"][npc_id] is Array):
			return false
		for h in falas["heard"][npc_id]:
			if not (h is int or h is float):
				return false
	for npc_id in falas["day"]:
		if not (npc_id is String) or GameData.get_npc(npc_id) == null or not _is_int_at_least(falas["day"][npc_id], 0):
			return false
	var games = data.get("festival_games")
	if not (games is Dictionary):
		return false
	for key in games:
		if not (key is String) or not GameData.FESTIVALS.has(String(key).get_slice(":", 0)) or not _is_int_at_least(games[key], 0):
			return false
	var pet = data.get("pet")
	if not (pet is Dictionary) or not (pet.get("kind") in ["", "dog", "cat"]) or not (pet.get("name") is String):
		return false
	if not _is_valid_coat(String(pet["kind"]), pet.get("coat")):
		return false
	for key in ["affection", "petted_day", "bowl_day", "asked_day"]:
		if not _is_int_at_least(pet.get(key), 0):
			return false
	if int(pet["affection"]) > GameData.MAX_AFFECTION:
		return false
	var mail = data.get("mail")
	if not (mail is Dictionary) or not (mail.get("inbox") is Array) or not (mail.get("seen") is Dictionary):
		return false
	for entry in mail["inbox"]:
		if not (entry is Dictionary) or not (entry.get("key") is String) or not (entry.get("arg") is String) \
				or not (entry.get("letter") is String) or GameData.letter(entry["letter"]).is_empty() \
				or not _is_int_at_least(entry.get("day"), 1) or not (entry.get("read") is bool) or not (entry.get("taken") is bool):
			return false
	for key in mail["seen"]:
		if not (key is String) or not _is_int_at_least(mail["seen"][key], 1):
			return false
	if not _is_int_at_least(data.get("wallet"), 0):
		return false

	var player = data.get("player")
	if not (player is Dictionary):
		return false
	if not (player.get("map_id") is String) or not (player.get("facing") is String):
		return false
	if not GameData.MAPS.has(player["map_id"]):
		return false
	if not GameState.FACING_NAMES.has(player["facing"]):
		return false
	if not _is_int_at_least(player.get("max_energy"), 1) or not _is_int_at_least(player.get("energy"), 0):
		return false
	if int(player["energy"]) > int(player["max_energy"]):
		return false
	if player.has("cell"):
		var cell = player["cell"]
		if not (cell is Dictionary) or not _is_integral(cell.get("x")) or not _is_integral(cell.get("y")):
			return false

	var inventory = data.get("inventory")
	if not (inventory is Dictionary):
		return false
	for item_id in inventory:
		if not (item_id is String) or not GameData.is_storable(item_id) or not _is_int_at_least(inventory[item_id], 0):
			return false
	var equipped = data.get("equipped")
	if not (equipped is String) or not (GameData.is_tool_item(equipped) or GameData.is_hand_item(equipped)):
		return false
	var npc_talks = data.get("npc_talks")
	if not (npc_talks is Dictionary):
		return false
	for npc_id in npc_talks:
		if not (npc_id is String) or not GameData.NPCS.has(npc_id) or not _is_int_at_least(npc_talks[npc_id], 0):
			return false
	var flags = data.get("flags")
	if not (flags is Dictionary):
		return false
	for flag in flags:
		if not (flag is String) or not (flags[flag] is bool):
			return false
	var shipping_bin = data.get("shipping_bin")
	if not (shipping_bin is Array):
		return false
	for entry in shipping_bin:
		if not (entry is Dictionary) or not (entry.get("item_id") is String) \
				or not GameData.is_storable(entry["item_id"]) or not _is_int_at_least(entry.get("quantity"), 1):
			return false

	var weather = data.get("weather")
	if not (weather is Dictionary) or not GameData.WEATHER_NAMES.has(weather.get("today")) \
			or not GameData.WEATHER_NAMES.has(weather.get("tomorrow")) or not _is_int_at_least(weather.get("seed"), 0):
		return false
	if not (data.get("sick_today") is bool):
		return false
	# Pacote K: relógio, amizade e pedidos.
	if not _is_int_at_least(data.get("minutes"), GameData.DAY_START_MINUTES) or int(data["minutes"]) > GameData.DAY_END_MINUTES:
		return false
	var friendship = data.get("friendship")
	if not (friendship is Dictionary):
		return false
	for npc_id in friendship:
		var f = friendship[npc_id]
		if not (npc_id is String) or not GameData.NPCS.has(npc_id) or not (f is Dictionary):
			return false
		if not _is_int_at_least(f.get("points"), 0) or int(f["points"]) > GameData.FRIENDSHIP_MAX:
			return false
		for key in ["talk_day", "gift_day", "met_day"]:
			if not _is_int_at_least(f.get(key), 0):
				return false
	# Pacote S: relacionamento. Só pretendentes casam; não dá para estar noivo e casado.
	var rel = data.get("relationship")
	if not (rel is Dictionary):
		return false
	for key in ["spouse", "engaged"]:
		if not (rel.get(key) is String) or (rel[key] != "" and not GameData.MARRIAGE_CANDIDATES.has(rel[key])):
			return false
	if rel["spouse"] != "" and rel["engaged"] != "":
		return false
	if not _is_int_at_least(rel.get("married_day"), 0) or not _is_int_at_least(rel.get("spouse_gift_day"), 0):
		return false
	if (rel["spouse"] != "") != (int(rel["married_day"]) > 0):
		return false
	var events = rel.get("heart_events")
	if not (events is Dictionary):
		return false
	for npc_id in events:
		if not (npc_id is String) or not GameData.HEART_EVENTS.has(npc_id) or not (events[npc_id] is Array):
			return false
		for threshold in events[npc_id]:
			if not _is_integral(threshold) or not GameData.HEART_EVENTS[npc_id].has(int(threshold)):
				return false
	# Baú de casa: item guardável -> quantidade.
	var chest = data.get("chest")
	if not (chest is Dictionary):
		return false
	for item_id in chest:
		if not (item_id is String) or not GameData.is_storable(item_id) or not _is_int_at_least(chest[item_id], 1):
			return false
	# Preços descobertos: lista de itens que se vendem.
	var known = data.get("known_prices")
	if not (known is Array):
		return false
	for item_id in known:
		if not (item_id is String) or GameData.get_item(item_id) == null or GameData.get_item(item_id).sell_price <= 0:
			return false
	# TV (canal 3): dia e item da última cotação.
	var tv = data.get("tv")
	if not (tv is Dictionary) or not _is_int_at_least(tv.get("price_day"), 0) or not (tv.get("price_item") is String):
		return false
	if tv["price_item"] != "" and GameData.get_item(tv["price_item"]) == null:
		return false
	# Quadro de avisos: semana, pedidos e total entregue.
	var board = data.get("board")
	if not (board is Dictionary) or not _is_integral(board.get("week")) or int(board["week"]) < -1 \
			or not _is_int_at_least(board.get("done_total"), 0) or not (board.get("requests") is Array):
		return false
	for r in board["requests"]:
		if not (r is Dictionary) or not (r.get("id") is String) or not GameData.NPCS.has(r.get("npc")) \
				or not (r.get("item") is String) or GameData.get_item(r["item"]) == null or not _is_int_at_least(r.get("quantity"), 1) \
				or not _is_int_at_least(r.get("reward"), 0) or not (r.get("note") is String) or not (r.get("done") is bool):
			return false
	# Restaurar o vale: doações por coleção (até o pedido), coleções completas, lugares prontos e a feira.
	var restore = data.get("restore")
	if not (restore is Dictionary) or not (restore.get("donated") is Dictionary) or not (restore.get("done") is Dictionary) \
			or not (restore.get("restored") is Dictionary) or not (restore.get("pending") is Array) \
			or not _is_integral(restore.get("fair_week")) or int(restore["fair_week"]) < -1 or not (restore.get("fair_bought") is Dictionary):
		return false
	for collection_id in restore["donated"]:
		var spec := GameData.restore_collection(String(collection_id)) if collection_id is String else {}
		if spec.is_empty() or not (restore["donated"][collection_id] is Dictionary):
			return false
		for key in restore["donated"][collection_id]:
			var given = restore["donated"][collection_id][key]
			if not spec["items"].has(key) or not _is_int_at_least(given, 1) or int(given) > int(spec["items"][key]):
				return false
	for collection_id in restore["done"]:
		if not (collection_id is String) or GameData.restore_collection(collection_id).is_empty() or not _is_int_at_least(restore["done"][collection_id], 1):
			return false
	for project_id in restore["restored"]:
		if not (project_id is String) or not (GameData.RESTORE_PROJECTS.has(project_id) or project_id == GameData.RESTORE_FINAL) \
				or not _is_int_at_least(restore["restored"][project_id], 1):
			return false
	for project_id in restore["pending"]:
		if not (project_id is String) or not GameData.RESTORE_PROJECTS.has(project_id) or restore["restored"].has(project_id):
			return false
	for item_id in restore["fair_bought"]:
		if not (item_id is String) or not GameData.fair_key_valid(item_id) or not _is_int_at_least(restore["fair_bought"][item_id], 1):
			return false
	# Pacote Q: diário (contagem por item conhecido) e conquistas (id -> dia).
	var journal = data.get("journal")
	if not (journal is Dictionary) or not _is_int_at_least(journal.get("earned"), 0):
		return false
	for category in GameData.JOURNAL_CATEGORIES:
		var entries = journal.get(category)
		if not (entries is Dictionary):
			return false
		for item_id in entries:
			if not (item_id is String) or GameData.get_item(item_id) == null or not _is_int_at_least(entries[item_id], 1):
				return false
	var achievements = data.get("achievements")
	if not (achievements is Dictionary):
		return false
	for achievement_id in achievements:
		if not (achievement_id is String) or not GameData.ACHIEVEMENTS.has(achievement_id) or not _is_int_at_least(achievements[achievement_id], 1):
			return false
	# Pacote P: festivais ("festival_id:ano" -> item inscrito e colocação).
	var festivals = data.get("festivals")
	if not (festivals is Dictionary):
		return false
	for key in festivals:
		var entry = festivals[key]
		if not (key is String) or not (entry is Dictionary):
			return false
		var parts: PackedStringArray = key.split(":")
		if parts.size() != 2 or not GameData.FESTIVALS.has(parts[0]) or not parts[1].is_valid_int() or int(parts[1]) < 1:
			return false
		if not (entry.get("item") is String) or not GameData.contest_accepts(parts[0], entry["item"]):
			return false
		if not _is_integral(entry.get("place")) or int(entry["place"]) < 1 or int(entry["place"]) > 3:
			return false
	# Pacote T: receitas (id -> dia), efeitos de hoje, objetos no chão e lenha/mato.
	var recipes = data.get("recipes")
	if not (recipes is Dictionary):
		return false
	for recipe_id in recipes:
		if not (recipe_id is String) or GameData.recipe_kind(recipe_id) == "" or not _is_int_at_least(recipes[recipe_id], 1):
			return false
	var buffs = data.get("buffs")
	if not (buffs is Array):
		return false
	var seen_buffs := {}
	for buff in buffs:
		if not (buff is String) or not GameData.BUFFS.has(buff) or buff == "cure" or seen_buffs.has(buff):
			return false
		seen_buffs[buff] = true
	var placed = data.get("placed")
	if not (placed is Dictionary):
		return false
	for map_id in placed:
		if not _is_state_map(map_id) or not (placed[map_id] is Dictionary):
			return false
		for key in placed[map_id]:
			var item_id = placed[map_id][key]
			if not (key is String) or not GameState.is_valid_cell_key(key) or not (item_id is String) \
					or not GameData.PLACEABLES.get(item_id, []).has(GameData.base_map(map_id)):
				return false
	# Máquinas de produtos: só onde há a máquina colocada; insumo aceito, produto dela, minuto de pronto.
	var artisan = data.get("artisan")
	if not (artisan is Dictionary):
		return false
	for map_id in artisan:
		if not (artisan[map_id] is Dictionary) or not (placed.get(map_id) is Dictionary):
			return false
		for key in artisan[map_id]:
			var w = artisan[map_id][key]
			if not (key is String) or not (w is Dictionary) or not GameData.is_artisan(placed[map_id].get(key, "")) \
					or not (w.get("input") is String) or not (w.get("output") is String) or not _is_int_at_least(w.get("amount"), 0) \
					or not _is_int_at_least(w.get("ready_at"), 0):
				return false
			var machine: String = placed[map_id][key]
			# C1: a colmeia trabalha sem insumo (input "" e amount 0).
			var auto: bool = GameData.ARTISAN[machine].get("auto", false)
			var input_ok: bool = (w["input"] == "" and int(w["amount"]) == 0) if auto else GameData.artisan_amount(machine, w["input"]) > 0
			if not input_ok or not GameData.artisan_outputs(machine).has(GameData.base_of(w["output"])) or GameData.get_item(w["output"]) == null:
				return false
	# Pacote U: mina (mais fundo, células cavadas por andar), andar atual e máquinas.
	var mine = data.get("mine")
	if not (mine is Dictionary) or not _is_int_at_least(mine.get("deepest"), 0) or not (mine.get("floors") is Dictionary):
		return false
	for floor_key in mine["floors"]:
		if not _is_floor_key(floor_key) or int(floor_key) > int(mine["deepest"]) or not (mine["floors"][floor_key] is Dictionary):
			return false
		for key in mine["floors"][floor_key]:
			if not (key is String) or not GameState.is_valid_cell_key(key):
				return false
	if not _is_int_at_least(data.get("mine_floor"), 1) or int(data["mine_floor"]) > maxi(1, int(mine["deepest"])):
		return false
	var factory = data.get("factory")
	if not (factory is Dictionary):
		return false
	for floor_key in factory:
		if not _is_floor_key(floor_key) or not (factory[floor_key] is Dictionary):
			return false
		for key in factory[floor_key]:
			if not (key is String) or not GameState.is_valid_cell_key(key) or not _is_valid_machine(factory[floor_key][key]):
				return false
	if not (data.get("golems") is Array) or data["golems"].size() > GameData.GOLEM_FLOORS.size():
		return false
	var golem_ids := {}
	for g in data["golems"]:
		if not _is_valid_golem(g, golem_ids):
			return false
	if not _is_int_at_least(data.get("next_golem_id"), 1):
		return false
	for golem_id in golem_ids:
		if int(golem_id) >= int(data["next_golem_id"]):
			return false
	var records = data.get("fish_records")
	if not (records is Dictionary):
		return false
	for fish_id in records:
		if not (fish_id is String) or not GameData.FISH.has(fish_id) or not _is_int_at_least(records[fish_id], 1) or int(records[fish_id]) > 999:
			return false
	var debris = data.get("debris")
	if not (debris is Dictionary):
		return false
	for map_id in debris:
		var entry = debris[map_id]
		if not (map_id is String) or not GameData.DEBRIS_MAPS.has(map_id) or not (entry is Dictionary):
			return false
		if not _is_int_at_least(entry.get("day"), 1) or not (entry.get("cells") is Dictionary) or entry["cells"].size() > GameData.DEBRIS_MAX:
			return false
		for key in entry["cells"]:
			if not (key is String) or not GameState.is_valid_cell_key(key) or not GameData.DEBRIS.has(entry["cells"][key]):
				return false
	# Árvores.
	var trees = data.get("trees")
	if not (trees is Dictionary):
		return false
	for map_id in trees:
		var entry = trees[map_id]
		if not (map_id is String) or not GameData.TREE_MAPS.has(map_id) or not (entry is Dictionary):
			return false
		if not (entry.get("cells") is Dictionary) or not (entry.get("spots") is Array) or entry["cells"].size() > 400:
			return false
		for key in entry["cells"]:
			var rec = entry["cells"][key]
			if not (key is String) or not GameState.is_valid_cell_key(key) or not (rec is Dictionary):
				return false
			if not _is_int_at_least(rec.get("age"), 0) or not _is_int_at_least(rec.get("look"), 0) or not (rec.get("wild") is bool):
				return false
			if not (rec.get("scene") is String) or not (String(rec["scene"]) in ["", "g1", "g2", "m", "p"]):
				return false
		for key in entry["spots"]:
			if not (key is String) or not GameState.is_valid_cell_key(key):
				return false
	# Pacote L-08: pedras.
	var rocks = data.get("rocks")
	if not (rocks is Dictionary):
		return false
	for map_id in rocks:
		var entry = rocks[map_id]
		if not (map_id is String) or not GameData.MINING_MAPS.has(map_id) or not (entry is Dictionary):
			return false
		if not _is_int_at_least(entry.get("day"), 1) or not (entry.get("cells") is Dictionary):
			return false
		if entry["cells"].size() > GameData.ROCKS_PER_DAY:
			return false
		for key in entry["cells"]:
			if not (key is String) or not GameState.is_valid_cell_key(key) or not GameData.ROCKS.has(entry["cells"][key]):
				return false
	# Pacote L: coleta.
	var forage = data.get("forage")
	if not (forage is Dictionary):
		return false
	for map_id in forage:
		var entry = forage[map_id]
		if not (map_id is String) or not GameData.FORAGE_MAPS.has(map_id) or not (entry is Dictionary):
			return false
		if not _is_int_at_least(entry.get("day"), 1) or not (entry.get("items") is Dictionary):
			return false
		if entry["items"].size() > GameData.FORAGE_MAX:
			return false
		for key in entry["items"]:
			var item_id = entry["items"][key]
			if not (key is String) or not GameState.is_valid_cell_key(key) or not (item_id is String) or not _is_forage_item(item_id):
				return false
	var requests = data.get("requests")
	if not (requests is Dictionary):
		return false
	for request_id in requests:
		var r = requests[request_id]
		if not (request_id is String) or not GameData.REQUESTS.has(request_id) or not (r is Dictionary):
			return false
		if not (r.get("done") is bool) or not _is_int_at_least(r.get("asked_day"), 0):
			return false
	var upgrades = data.get("upgrades")
	if not (upgrades is Dictionary) or upgrades.size() != GameData.UPGRADE_MAX.size():
		return false
	for target in GameData.UPGRADE_MAX:
		if not _is_int_at_least(upgrades.get(target), 1) or int(upgrades[target]) > int(GameData.UPGRADE_MAX[target]):
			return false
	var animals = data.get("animals")
	# Pacote Abrigos: o limite é por abrigo; saves antigos podiam ter até 10 bichos de uma espécie.
	var most := maxi(int(GameData.PASTURE_CAPACITY_BY_LEVEL[int(upgrades["pasture"])]), 10) * GameData.SHELTERS.size()
	if not (animals is Array) or animals.size() > most:
		return false
	var ids := {}
	for animal in animals:
		if not (animal is Dictionary) or not _is_valid_animal(animal) or ids.has(int(animal["id"])):
			return false
		ids[int(animal["id"])] = true
	if not _is_int_at_least(data.get("next_animal_id"), 1):
		return false
	for animal_id: int in ids:
		if animal_id >= int(data["next_animal_id"]):
			return false

	var farms = data.get("farms")
	if not (farms is Dictionary):
		return false
	for map_id in farms:
		var tiles = farms[map_id]
		if not (map_id is String) or not (tiles is Dictionary):
			return false
		for key in tiles:
			var tile = tiles[key]
			if not (key is String) or not GameState.is_valid_cell_key(key):
				return false
			if not (tile is Dictionary) or not _is_valid_tile(tile):
				return false
	return true


static func _is_forage_item(item_id: String) -> bool:
	for season: String in GameData.FORAGE:
		if GameData.FORAGE[season].has(item_id):
			return true
	return false


## Pelagem (v41): a de sempre ("") ou uma das três da espécie.
static func _is_valid_coat(kind: String, coat: Variant) -> bool:
	return coat == null or (coat is String and (coat == "" or GameData.ANIMAL_COATS.get(kind, []).has(coat)))


static func _is_valid_animal(animal: Dictionary) -> bool:
	if not _is_int_at_least(animal.get("id"), 1) or not (animal.get("kind") is String) or not GameData.ANIMALS.has(animal["kind"]):
		return false
	if not (animal.get("name") is String) or String(animal["name"]).is_empty():
		return false
	if not _is_int_at_least(animal.get("affection"), 0) or int(animal["affection"]) > GameData.MAX_AFFECTION:
		return false
	if not (animal.get("fed_today") is bool) or not (animal.get("petted_today") is bool) or not (animal.get("product") is String):
		return false
	if animal.has("days") and not _is_int_at_least(animal["days"], 0):
		return false
	if not _is_valid_coat(String(animal["kind"]), animal.get("coat")):
		return false
	if animal.has("sex") and not (animal["sex"] in ["m", "f"]):
		return false
	if animal.has("young") and not (animal["young"] is bool):
		return false
	for key in ["care", "due", "born", "grew"]:
		if animal.has(key) and not _is_int_at_least(animal[key], 0):
			return false
	var definition := GameData.get_animal(animal["kind"])
	return animal["product"] in ["", definition.product_item_id, definition.special_product_item_id]


static func _is_valid_tile(tile: Dictionary) -> bool:
	if not (tile.get("tilled") is bool) or not (tile.get("watered_today") is bool):
		return false
	# Adubo (Pacote T): opcional, só em terra arada.
	if tile.has("fertilized") and (not (tile["fertilized"] is bool) or not tile["tilled"] or not _is_int_at_least(tile.get("fert_nights"), 0)):
		return false
	# Lavoura nova: palha (terra arada) e marca da geada (só com planta).
	if tile.has("mulched") and (not (tile["mulched"] is bool) or not tile["tilled"]):
		return false
	if tile.has("frosted") and (not (tile["frosted"] is bool) or not tile.has("crop_id")):
		return false
	if not tile.has("crop_id"):
		return true
	return tile["tilled"] and tile["crop_id"] is String and GameData.CROPS.has(tile["crop_id"]) \
		and _is_int_at_least(tile.get("growth_days"), 0) and _is_int_at_least(tile.get("planted_on_day"), 1)


static func _is_number(value) -> bool:
	return value is int or value is float


static func _is_integral(value) -> bool:
	return _is_number(value) and is_equal_approx(float(value), roundf(float(value)))


static func _is_int_at_least(value, minimum: int) -> bool:
	return _is_integral(value) and int(value) >= minimum
