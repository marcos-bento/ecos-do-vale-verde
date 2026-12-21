## Falas dos moradores por contexto (Pacote Falas, 14/12).
##
## Cada morador tem um arquivo em scripts/story/falas/<id>.gd com:
##   const LINES := [["texto", {condições}], ...]   as falas do dia a dia
##   const FAREWELLS := ["...", ...]                 a segunda conversa do mesmo dia (curta)
##
## Condições (todas opcionais; quanto mais condições, mais "específica" e mais provável a fala):
##   "s": estação ("spring", "summer", "autumn", "winter")
##   "w": clima ("sol" = não molhado, "chuva" = chuva ou tempestade, "neve")
##   "t": hora ("manha" 6h–12h, "tarde" 12h–18h, "noite" 18h em diante)
##   "m": mapa onde a conversa acontece ("village", "farm", "road", "shop", "casa_tiao"...)
##   "h"/"hx": corações mínimos / máximos com o jogador
##   "wd": dias da semana (0 = domingo)
##   "vespera": true = amanhã tem festa
##   "need": lista de condições do jogo: "restored:<projeto>", "flag:<flag>", "quest:<história concluída>",
##           "married", "single", "year:<n>" (ano mínimo), "eco:<id>", "mina:<andar>", "animais",
##           "golem", "present:<morador>" (já chegou à vila)
## No texto, {player} vira o nome do jogador e {farm} o nome da fazenda; " | " separa páginas do balão.
## O jogo não repete uma fala até o morador esgotar as que valem naquele momento.
class_name Falas
extends RefCounted

const BOOKS := {
	"tiao": preload("res://scripts/story/falas/tiao.gd"),
	"lina": preload("res://scripts/story/falas/lina.gd"),
	"cida": preload("res://scripts/story/falas/cida.gd"),
	"helena": preload("res://scripts/story/falas/helena.gd"),
	"zeca": preload("res://scripts/story/falas/zeca.gd"),
	"joana": preload("res://scripts/story/falas/joana.gd"),
	"juca": preload("res://scripts/story/falas/juca.gd"),
	"rosa": preload("res://scripts/story/falas/rosa.gd"),
	"tonho": preload("res://scripts/story/falas/tonho.gd"),
	"nena": preload("res://scripts/story/falas/nena.gd"),
}


static func lines_of(npc_id: String) -> Array:
	return BOOKS[npc_id].LINES if BOOKS.has(npc_id) else []


static func farewells_of(npc_id: String) -> Array:
	return BOOKS[npc_id].FAREWELLS if BOOKS.has(npc_id) else []


## A fala vale agora (conversando com `npc_id` em `map_id`)?
static func matches(npc_id: String, cond: Dictionary, map_id: String) -> bool:
	if cond.has("s") and cond["s"] != GameState.season():
		return false
	if cond.has("w"):
		var weather := GameState.weather_today
		var wet := GameState.is_wet_today()
		match String(cond["w"]):
			"sol":
				if wet:
					return false
			"chuva":
				if not wet or weather == "neve":
					return false
			"neve":
				if weather != "neve":
					return false
	if cond.has("t"):
		var period := "manha" if GameState.minutes < 720 else "tarde" if GameState.minutes < 1080 else "noite"
		if cond["t"] != period:
			return false
	if cond.has("m") and cond["m"] != map_id:
		return false
	var hearts := GameState.hearts(npc_id)
	if cond.has("h") and hearts < int(cond["h"]):
		return false
	if cond.has("hx") and hearts > int(cond["hx"]):
		return false
	if cond.has("wd") and not (cond["wd"] as Array).has(GameData.weekday(GameState.day)):
		return false
	if bool(cond.get("vespera", false)) and GameData.festival_on(GameState.day + 1) == "":
		return false
	for need: String in cond.get("need", []):
		if not need_ok(need):
			return false
	return true


static func need_ok(need: String) -> bool:
	var parts := need.split(":")
	match parts[0]:
		"married":
			return GameState.is_married()
		"single":
			return not GameState.is_married()
		"year":
			return GameState.year() >= int(parts[1])
		"eco":
			return GameState.eco_seen(parts[1])
		"mina":
			return GameState.mine_deepest() >= int(parts[1])
		"animais":
			return not GameState.animals.is_empty()
		"golem":
			return not GameState.golems.is_empty()
		"present":
			return GameData.npc_present(parts[1])
	return QuestBook.needs_met([need])


## Peso da fala no sorteio: as específicas (com chuva, com amizade, com o que você fez) aparecem mais.
static func weight(cond: Dictionary) -> int:
	var w := 1
	for key in cond:
		w += 2 if key != "need" else 3 * (cond["need"] as Array).size()
	return w


## Troca {player} e {farm} pelos nomes do jogo.
static func fill(text: String) -> String:
	var player := GameState.player_name if GameState.player_name != "" else "vizinho"
	return text.replace("{player}", player).replace("{farm}", GameState.farm_name)


## As páginas do balão (" | " separa).
static func pages(text: String) -> Array[String]:
	var out: Array[String] = []
	for part in fill(text).split(" | "):
		out.append(part.strip_edges())
	return out
