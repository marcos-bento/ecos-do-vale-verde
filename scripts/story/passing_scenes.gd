## Cenas de passagem (Pacote História 4): pequenas conversas da vila que acontecem sem o jogador
## pedir (GameData.PASSING_SCENES). A cada passo do relógio e ao entrar no mapa, vê se alguma está na
## hora, com os atores no mapa; toca as falas no canto, com o balão de reação sobre quem fala, sem
## parar o jogo. Uma vez por estação cada (GameState.scenes_seen).
class_name PassingScenes
extends Node

var main: Node
var playing := ""
var _token := 0


func _init(owner_main: Node = null) -> void:
	main = owner_main
	name = "CenasDePassagem"


func _ready() -> void:
	GameState.time_changed.connect(func(_m: int) -> void: check())


## A cena que pode tocar agora neste mapa ("" se nenhuma).
func ready_scene() -> String:
	var map: GameMap = main.current_map
	if map == null or playing != "":
		return ""
	for id: String in GameData.PASSING_SCENES:
		if scene_ok(id, map):
			return id
	return ""


func scene_ok(id: String, map: GameMap) -> bool:
	var scene: Dictionary = GameData.PASSING_SCENES[id]
	if String(scene["map"]) != String(map.map_id):
		return false
	if GameState.scenes_seen.has(id) and GameState.day - int(GameState.scenes_seen[id]) < GameData.PASSING_REPEAT_DAYS:
		return false
	if GameState.minutes < int(scene["from"]) or GameState.minutes >= int(scene["to"]):
		return false
	if scene.has("season") and GameState.season() != String(scene["season"]):
		return false
	if scene.has("weekday") and GameData.weekday(GameState.day) != int(scene["weekday"]):
		return false
	if bool(scene.get("dry", false)) and GameState.is_wet_today():
		return false
	if bool(scene.get("blackout", false)) and not GameState.blackout_today():
		return false
	if scene.has("present") and not GameData.npc_present(String(scene["present"])):
		return false
	if GameState.festival_now() != "":
		return false
	var limits: Dictionary = scene.get("max_hearts", {})
	for npc_id: String in limits:
		if GameState.hearts(npc_id) >= int(limits[npc_id]):
			return false
	for npc_id: String in scene["actors"]:
		if map.find_npc(npc_id) == null:
			return false
	# Bicho de estimação perto do primeiro ator (o gato e o Rafa alérgico).
	if scene.has("pet"):
		if String(GameState.pet.get("kind", "")) != String(scene["pet"]):
			return false
		var pet_layer := map.get_node_or_null("Pet") as PetLayer
		if pet_layer == null or pet_layer.cell == Vector2i(-1, -1):
			return false
		var actor: Npc = map.find_npc(String(scene["actors"][0]))
		if Vector2(map.world_to_cell(actor.global_position) - pet_layer.cell).length() > float(scene.get("pet_near", 4)):
			return false
	var near := int(scene.get("near", 0))
	if near > 0:
		var first: Npc = map.find_npc(String(scene["actors"][0]))
		var player_cell: Vector2i = main.get_player_cell()
		if Vector2(map.world_to_cell(first.global_position) - player_cell).length() > near:
			return false
	return true


func check() -> void:
	if main == null or main._is_busy() or main.picture.is_showing():
		return
	var id := ready_scene()
	if id != "":
		play(id)


## Toca a cena (também da Debug Room). Não pausa o jogo; trocar de mapa interrompe.
func play(id: String) -> void:
	var scene: Dictionary = GameData.PASSING_SCENES[id]
	GameState.scenes_seen[id] = GameState.day
	playing = id
	_token += 1
	var token := _token
	var map: GameMap = main.current_map
	for entry: Array in scene["lines"]:
		if token != _token or main.current_map != map:
			break
		var npc: Npc = map.find_npc(String(entry[0]))
		var who := npc.display_name() if npc != null else String(entry[0]).capitalize()
		main.hud.show_message("%s: %s" % [who, entry[1]])
		if npc != null:
			ReactionBubble.pop(npc, String(entry[2]), GameData.PASSING_LINE_SECONDS - 1.6)
		await get_tree().create_timer(GameData.PASSING_LINE_SECONDS, false).timeout
	if token == _token:
		playing = ""


func stop() -> void:
	_token += 1
	playing = ""
