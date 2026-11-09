## Salva/carrega o GameState em JSON versionado (Autoload "SaveManager").
## Gravação segura: escreve em .tmp, guarda o save anterior em .bak e só então promove o .tmp.
## Um arquivo inválido nunca é apagado: ao salvar por cima, ele é guardado como .corrupt.
extends Node

enum Result { OK, NO_SAVE, READ_ERROR, PARSE_ERROR, INVALID, INCOMPATIBLE_VERSION, WRITE_ERROR }

const SCHEMA_VERSION := 4
const DEFAULT_DIR := "user://saves/"
const SLOT_FILE := "slot_01.json"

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


func get_save_path() -> String:
	return save_dir.path_join(SLOT_FILE)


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
	return Result.OK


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
		return Result.OK
	var fallback := _validate_file(get_backup_path())
	if fallback.result == Result.OK:
		push_warning("Save principal inválido (%s); usando backup." % message_for(main.result))
		last_load_used_backup = true
		GameState.apply_dict(fallback.data)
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


## Checa tipos e faixas de todos os campos usados por GameState.apply_dict().
static func validate_data(data: Dictionary) -> bool:
	if not _is_int_at_least(data.get("day"), 1):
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
	if not (equipped is String) or not (GameData.is_tool_item(equipped) or GameData.crop_for_seed(equipped) != ""):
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
		if not (entry is Dictionary) or not (entry.get("item_id") is String) 				or not GameData.is_storable(entry["item_id"]) or not _is_int_at_least(entry.get("quantity"), 1):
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


static func _is_valid_tile(tile: Dictionary) -> bool:
	if not (tile.get("tilled") is bool) or not (tile.get("watered_today") is bool):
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
