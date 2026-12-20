## Livro de quests (roteiro, Pacote História 1, 14/12): as quests únicas dos moradores, em dados.
##
## Cada quest:
##   "npc", "title", "summary"   quem dá, o nome no Jornal e uma linha de resumo
##   "hint"    a pista que o Jornal mostra antes de começar: {"hearts": n, "text": "..."} (e os
##             mesmos "needs" do início, abaixo, menos a janela de hora e lugar)
##   "start"   quando começa (falando com o morador): "hearts", "seasons", "from"/"to" (minutos),
##             "weekdays" (0 = domingo), "sunny", "map", "season_day_min" e "needs" (lista de
##             condições: "restored:<projeto>", "flag:<flag>", "quest:<quest concluída>",
##             "shipped:<n>" (colheitas vendidas pela caixa), "pasture_room" (lugar no pasto))
##   "start_lines"  o que o morador fala ao dar a quest
##   "start_items" / "start_animal"  o que o morador dá ao começar ({"kind", "name"} vai direto ao pasto)
##   "steps"   em ordem. Cada passo tem "text" (o Jornal) e, opcionalmente:
##       "goal"   o que fazer: {"type": "bloom", "crop", "count", "map"} (plantas maduras agora),
##                {"type": "items", "items": {id: qtd}} (entregues na conversa),
##                {"type": "harvest", "item", "count"} (colhidos desde o começo do passo),
##                {"type": "caught", "item"} (pescado desde o começo do passo),
##                {"type": "event", "event"} (acontece no mapa; ver GameState.quest_event),
##                {"type": "variety", "count"} (colheitas diferentes na mochila, 1 de cada, entregues)
##                Sem "goal" e sem "talk", o passo termina na hora (a quest que é só uma cena).
##       "talk"   com quem relatar: {"npc", e a mesma janela do início}; sem "talk", o passo
##                termina sozinho quando o objetivo é cumprido
##       "lines"  o que o morador fala ao relatar; "remind" = fala de lembrete se ainda falta
##   "reward"  {"money", "items": {id: qtd}, "friendship" (com o npc da quest), "eco"}
class_name QuestBook
extends RefCounted

const ORDER := ["pipoca", "borboletas", "mapa_do_pai", "moedinha", "semente_aurora", "tucunare_velho",
	"livro_caixa", "banco_vazio"]
## Colheitas vendidas pela caixa de envio para o Seu Tião dar a galinha Pipoca (História 2).
const PIPOCA_SHIPPED := 30

const QUESTS := {
	"pipoca": {
		"npc": "tiao", "title": "A galinha Pipoca",
		"summary": "O Seu Tião guardou uma galinha da linhagem das galinhas da Aurora.",
		"hint": {"hearts": 0, "text": "O Seu Tião diz que fazenda que vende bem pela caixa de envio merece companhia no pasto."},
		"start": {"needs": ["shipped:30", "pasture_room"]},
		"start_lines": [
			"Fiquei sabendo pelo caminhão da cidade: a Fazenda do Alto já mandou mais de trinta cestas de colheita. Trinta! A Cida não fala de outra coisa.",
			"Então chegou a hora. Lá em casa tem uma galinha, a Pipoca, neta da neta das galinhas da sua avó. Eu cuidei da linhagem esse tempo todo.",
			"Já mandei levar pro seu pasto. Dá ração todo dia e um carinho de vez em quando, que galinha bem tratada bota ovo grande. E agora a Cida vai te vender bicho também, eu já avisei."],
		"start_animal": {"kind": "chicken", "name": "Pipoca"},
		"steps": [{
			"text": "Fazer carinho na Pipoca, no pasto da fazenda",
			"goal": {"type": "event", "event": "carinho"}}],
		"reward": {"friendship": 80},
	},
	"borboletas": {
		"npc": "lina", "title": "Sete borboletas",
		"summary": "A Lina quer as borboletas de volta na fazenda da vovó Aurora.",
		"hint": {"hearts": 1, "text": "A Lina vive falando das borboletas que enchiam a fazenda no tempo da sua avó."},
		"start": {"hearts": 2, "seasons": ["spring"], "from": 900, "to": 1020, "sunny": true, "map": "farm"},
		"start_lines": [
			"Sabia que o vovô diz que a sua fazenda era cheia de borboleta? Amarela, azul, laranja, de tudo quanto é cor! Ele fala que parecia confete.",
			"Ele diz que elas foram embora quando as flores sumiram. Se a gente plantar flor de novo, será que elas voltam? Eu acho que voltam.",
			"Planta margarida pra mim? Umas cinco! Quando elas abrirem, eu venho numa tarde de sol e a gente conta as borboletas juntos. Combinado?"],
		"steps": [{
			"text": "Cultivar 5 margaridas na fazenda até florescerem e mostrá-las à Lina numa tarde de sol (15h às 17h)",
			"goal": {"type": "bloom", "crop": "daisy", "count": 5, "map": "farm"},
			"talk": {"npc": "lina", "from": 900, "to": 1020, "sunny": true, "map": "farm"},
			"remind": "As margaridas ainda não abriram todas... Faltam %s! Eu espero. Eu sou boa de esperar. Mais ou menos.",
			"lines": [
				"Olha! Olha ali, em cima da margarida! Uma, duas, três... quatro, cinco, seis... SETE! Sete borboletas!",
				"O vovô vai chorar quando eu contar. Ele chora fácil, mas é de alegria, tá? Ele diz que é a terra lembrando das coisas boas.",
				"Toma, eu guardei umas sementes de margarida da horta da escola. Planta mais, que aí vem mais borboleta. E amanhã eu volto pra contar de novo!"]}],
		"reward": {"friendship": 150, "items": {"daisy_seed": 10}},
	},
	"mapa_do_pai": {
		"npc": "joana", "title": "O mapa do pai",
		"summary": "A Joana quer escorar a entrada da Mina Velha, como o pai dela fazia.",
		"hint": {"hearts": 1, "text": "O portão da Mina Velha está fechado. A Joana guarda um papel velho na forja e olha para a Pedreira quando acha que ninguém vê.", "needs": ["flag:pickaxe"]},
		"start": {"hearts": 2, "weekdays": [2, 4], "from": 600, "to": 960, "needs": ["flag:pickaxe"]},
		"start_lines": [
			"Você tem andado pela Pedreira, né? Eu vejo a poeira na sua bota. Senta aqui um minuto.",
			"Esse papel é um mapa da Mina Velha. Meu pai desenhou à mão, cada galeria e cada escora. Ele era o ferreiro da mina.",
			"O portão da mina está fechado desde o desabamento, e ninguém desce sem escora nova. Me traz 50 pedras e 10 minérios de cobre da Pedreira que eu faço as cintas e a gente escora do jeito dele."],
		"steps": [{
			"text": "Levar 50 pedras e 10 minérios de cobre para a Joana (terça ou quinta, das 10h às 16h)",
			"goal": {"type": "items", "items": {"stone": 50, "copper_ore": 10}},
			"talk": {"npc": "joana", "weekdays": [2, 4], "from": 600, "to": 960},
			"remind": "Ainda falta: %s. Sem pressa, mas sem enrolar também. Escora mal feita não perdoa.",
			"lines": [
				"Tudo aqui. Pedra boa e cobre limpo. Você tem mão pra isso.",
				"Escorei hoje cedo, viga por viga, conferindo no mapa. Meu pai ia gostar de ver.",
				"O portão da Mina Velha está aberto. Desce devagar, andar por andar. E leva comida, que lá embaixo a fome chega antes do cansaço."],
			"eco": "mapa"}],
		"reward": {"friendship": 150, "money": 400},
	},
	"moedinha": {
		"npc": "juca", "title": "A moedinha do chafariz",
		"summary": "O Juca viu algo brilhando no fundo do chafariz, de noite.",
		"hint": {"hearts": 0, "text": "Desde que o chafariz voltou a jorrar, o Juca fica olhando para o fundo dele.", "needs": ["restored:chafariz"]},
		"start": {"hearts": 1, "needs": ["restored:chafariz"]},
		"start_lines": [
			"Psiu! Vem cá. Ontem de noite eu vi uma coisa brilhando no fundo do chafariz. Brilhando DIFERENTE, sabe? Não é moedinha nova.",
			"Só que minha mãe não me deixa sair depois das oito. Você é grande, pode sair a hora que quiser!",
			"Vai lá de noite, entre as oito e as dez, que é quando brilha. Depois me conta! Não, conta pro Seu Tião, ele sabe tudo de coisa antiga."],
		"steps": [
			{"text": "Procurar no chafariz da praça entre 20h e 22h",
			 "goal": {"type": "event", "event": "moeda"}},
			{"text": "Mostrar a moeda antiga ao Seu Tião",
			 "talk": {"npc": "tiao"},
			 "lines": [
				"O que é isso na sua mão? Deixa eu ver de perto... Minha nossa senhora. Onde você achou isso?",
				"No chafariz. Claro. Claro que era lá. Senta aqui que essa história é comprida."],
			 "eco": "chafariz"}],
		"reward": {"friendship": 120, "money": 200},
	},
	"semente_aurora": {
		"npc": "tiao", "title": "A semente da Aurora",
		"summary": "O Seu Tião guardou o milho crioulo da sua avó por todos esses anos.",
		"hint": {"hearts": 2, "text": "O Seu Tião guarda alguma coisa da sua avó, mas só fala disso quando o verão chega."},
		"start": {"hearts": 3, "seasons": ["summer"], "from": 360, "to": 720},
		"start_lines": [
			"Bom dia. Hoje é dia de plantar milho, sabia? A sua avó plantava a primeira fileira no começo de todo verão, de madrugada.",
			"Eu guardei a semente dela esse tempo todo. Ia replantando um pé no meu quintal todo ano, só pra não deixar morrer.",
			"Toma. É milho crioulo, da família dela. Planta na Fazenda do Alto e me traz notícia quando colher cinco espigas."],
		"start_items": {"corn_seed": 5},
		"steps": [{
			"text": "Colher 5 espigas de milho e contar ao Seu Tião",
			"goal": {"type": "harvest", "item": "corn", "count": 5},
			"talk": {"npc": "tiao"},
			"remind": "Como está o milho? Faltam %s. Milho gosta de água todo dia, viu? Feito gente.",
			"lines": [
				"Cinco espigas. Cinco! Deixa eu segurar uma.",
				"É o cheiro do quintal da Aurora. Eu não sentia esse cheiro fazia trinta anos."],
			"eco": "semente"}],
		"reward": {"friendship": 200, "money": 300},
	},
	"tucunare_velho": {
		"npc": "zeca", "title": "O Tucunaré Velho",
		"summary": "Na lagoa da fazenda vive um tucunaré enorme que ninguém nunca tirou da água.",
		"hint": {"hearts": 1, "text": "O Seu Zeca jura que há um peixe enorme na lagoa da sua fazenda.", "needs": ["flag:fishing_rod"]},
		"start": {"hearts": 2, "seasons": ["summer"], "season_day_min": 21, "needs": ["flag:fishing_rod"]},
		"start_lines": [
			"Gostou da Festa da Lagoa? Então deixa eu te contar do peixe que nunca apareceu em festa nenhuma.",
			"Na lagoa da sua fazenda mora um tucunaré velho, do tamanho de um menino. Eu e o meu irmão tentamos pegar ele a vida inteira.",
			"Ele só sobe em fim de tarde de chuva, das seis às oito, no verão. Se você pegar, me traz pra eu ver com estes olhos. Depois ele é seu."],
		"steps": [{
			"text": "Pescar o Tucunaré Velho na lagoa da fazenda (verão, chuva, 18h às 20h) e mostrar ao Seu Zeca",
			"goal": {"type": "caught", "item": "tucunare_velho"},
			"talk": {"npc": "zeca"},
			"remind": "Ainda nada do velho? Chuva, fim de tarde, verão, na lagoa da sua fazenda. E segura firme, que ele puxa feito boi.",
			"lines": [
				"Não. Não acredito. É ele! Olha a cicatriz no rabo, foi o Dito que fez, com anzol de arame, em mil novecentos e setenta e pouco.",
				"Cinquenta anos atrás desse peixe e quem tira é você. O vale tem dessas coisas.",
				"Fica com ele, que é seu por direito. E toma isso aqui: é o que eu ganhei na última festa da lagoa que eu venci. Quero que fique com quem merece."]}],
		"reward": {"friendship": 200, "money": 600},
	},
	"livro_caixa": {
		"npc": "cida", "title": "O livro-caixa",
		"summary": "No último dia da estação, a Dona Cida confere o estoque do Empório no livro do pai dela.",
		"hint": {"hearts": 3, "text": "No último dia de cada estação, a Dona Cida fica no Empório até tarde conferindo as contas num livro velho."},
		"start": {"hearts": 4, "season_day_min": 28, "from": 960, "to": 1080, "map": "shop"},
		"start_lines": [
			"Último dia da estação: dia de fechar o livro. Esse aqui era do meu pai, e do pai dele antes.",
			"Tem uma coluna que eu nunca mais preenchi: \"o que a Fazenda do Alto mandou\". Ficou em branco desde o ano em que o vale calou.",
			"Me traz uma de cada colheita que você tiver, cinco diferentes, que eu quero escrever de novo naquela coluna. Pago o que valem, não precisa ficar com cara de quem foi roubado."],
		"steps": [{
			"text": "Levar à Dona Cida, no Empório, 5 colheitas diferentes (1 de cada)",
			"goal": {"type": "variety", "count": 5},
			"talk": {"npc": "cida", "map": "shop"},
			"remind": "Ainda faltam %s. Uma de cada, que o livro gosta de variedade.",
			"lines": [
				"Deixa eu ver... uma, duas, três, quatro, cinco. Cada uma na sua linha, com o nome da sua fazenda do lado.",
				"Pronto. A coluna voltou a ter tinta. Senta aí, que eu vou te mostrar a primeira página."],
			"eco": "livro"}],
		"reward": {"friendship": 150, "money": 250, "flag": "freguesia"},
	},
	"banco_vazio": {
		"npc": "tiao", "title": "O banco vazio",
		"summary": "Com o coreto reformado, o Seu Tião quer companhia no banco da praça.",
		"hint": {"hearts": 4, "text": "O Seu Tião senta no banco da praça ao fim da tarde, olhando para o coreto.", "needs": ["restored:coreto"]},
		"start": {"hearts": 5, "from": 1080, "to": 1200, "sunny": true, "map": "village", "needs": ["restored:coreto"]},
		"start_lines": [
			"Boa tarde. Senta aqui um minuto? Esse banco é grande demais pra um velho só.",
			"Faz trinta anos que eu sento aqui olhando um coreto quebrado. Hoje ele está inteiro, e eu fiquei sem saber o que fazer com os olhos.",
			"Então eu vou fazer o que sei: contar. Fecha os olhos que eu te levo pra um sábado de antigamente."],
		"steps": [{"text": "Sentar com o Seu Tião no banco da praça", "eco": "banco"}],
		"reward": {"friendship": 200},
	},
}


## Condições "needs" ("restored:chafariz", "flag:pickaxe", "quest:borboletas").
static func needs_met(needs: Array) -> bool:
	for need: String in needs:
		var parts := need.split(":")
		match parts[0]:
			"restored":
				if not GameState.is_restored(parts[1]):
					return false
			"flag":
				if not GameState.has_flag(parts[1]):
					return false
			"quest":
				if GameState.quest_status(parts[1]) != "done":
					return false
			"shipped":
				if GameState.crops_shipped < int(parts[1]):
					return false
			"pasture_room":
				# Pacote Abrigos: a Pipoca precisa de lugar no galinheiro.
				if not GameState.has_room_for_animal("chicken"):
					return false
	return true


## As colheitas diferentes da mochila que vão para a entrega "variety": as mais baratas primeiro.
static func variety_items(count: int) -> Array[String]:
	var crops: Array[String] = []
	for item_id: String in GameState.inventory:
		if GameState.item_count(item_id) <= 0:
			continue
		var item := GameData.get_item(item_id)
		var base := GameData.base_of(item_id)
		if item != null and item.kind == ItemDefinition.Kind.CROP and item_id == base and not crops.has(item_id):
			crops.append(item_id)
	crops.sort_custom(func(a: String, b: String) -> bool:
		var pa := GameData.get_item(a).sell_price
		var pb := GameData.get_item(b).sell_price
		return pa < pb or (pa == pb and a < b))
	return crops.slice(0, count)


## A janela (estação, dia da semana, hora, sol, mapa) vale agora? `map_id` = onde o jogador está.
static func window_ok(window: Dictionary, map_id: String) -> bool:
	if window.has("seasons") and not (window["seasons"] as Array).has(GameState.season()):
		return false
	if window.has("season_day_min") and GameState.day_of_season() < int(window["season_day_min"]):
		return false
	if window.has("weekdays") and not (window["weekdays"] as Array).has(GameData.weekday(GameState.day)):
		return false
	if window.has("from") and (GameState.minutes < int(window["from"]) or GameState.minutes >= int(window["to"])):
		return false
	if bool(window.get("sunny", false)) and GameState.is_wet_today():
		return false
	if window.has("map") and String(window["map"]) != map_id:
		return false
	return true


## Texto curto da janela para o Jornal ("verão, terça ou quinta, 10h às 16h, na fazenda").
static func window_text(window: Dictionary) -> String:
	var parts := PackedStringArray()
	if window.has("seasons"):
		parts.append(" ou ".join((window["seasons"] as Array).map(func(s: String) -> String: return GameData.SEASON_NAMES[s].to_lower())))
	if window.has("weekdays"):
		parts.append(" ou ".join((window["weekdays"] as Array).map(func(d: int) -> String: return GameData.WEEKDAY_LONG[d])))
	if window.has("from"):
		parts.append("%dh às %dh" % [int(window["from"]) / 60, int(window["to"]) / 60])
	if bool(window.get("sunny", false)):
		parts.append("dia de sol")
	if window.has("map"):
		parts.append(String(GameData.PLACE_WORDS.get(String(window["map"]), "")))
	return ", ".join(parts)


## Quanto falta do objetivo do passo: {"done": bool, "have": int, "need": int, "missing": "texto"}.
static func goal_progress(quest_id: String, goal: Dictionary) -> Dictionary:
	match String(goal.get("type", "")):
		"bloom":
			var have := 0
			var tiles: Dictionary = GameState.farms.get(String(goal["map"]), {})
			for cell in tiles:
				var tile: Dictionary = tiles[cell]
				if String(tile.get("crop_id", "")) == String(goal["crop"]):
					var crop := GameData.get_crop(goal["crop"])
					if crop != null and crop.is_mature(int(tile.get("growth_days", 0))):
						have += 1
			var need := int(goal["count"])
			return {"done": have >= need, "have": mini(have, need), "need": need,
				"missing": "%d %s" % [need - mini(have, need), GameData.item_name(goal["crop"]).to_lower()]}
		"items":
			var missing := PackedStringArray()
			var have_all := 0
			var need_all := 0
			for item_id: String in goal["items"]:
				var need := int(goal["items"][item_id])
				var have := mini(GameState.item_count(item_id), need)
				have_all += have
				need_all += need
				if have < need:
					missing.append("%d %s" % [need - have, GameData.item_name(item_id).to_lower()])
			return {"done": missing.is_empty(), "have": have_all, "need": need_all, "missing": " e ".join(missing)}
		"harvest", "caught":
			var category := "harvested" if goal["type"] == "harvest" else "caught"
			var have := GameState.journal_count(category, goal["item"]) - int(GameState.quests.get(quest_id, {}).get("base", 0))
			var need := int(goal.get("count", 1))
			return {"done": have >= need, "have": clampi(have, 0, need), "need": need,
				"missing": "%d %s" % [need - clampi(have, 0, need), GameData.item_name(goal["item"]).to_lower()]}
		"variety":
			var need := int(goal["count"])
			var have := variety_items(need).size()
			return {"done": have >= need, "have": have, "need": need,
				"missing": "%d %s" % [need - have, "colheita diferente" if need - have == 1 else "colheitas diferentes"]}
		"event":
			var done := (GameState.quests.get(quest_id, {}).get("events", []) as Array).has(goal["event"])
			return {"done": done, "have": 1 if done else 0, "need": 1, "missing": ""}
	return {"done": true, "have": 0, "need": 0, "missing": ""}


## Item cujo contador o passo acompanha (para guardar a base quando o passo começa).
static func goal_base(goal: Dictionary) -> int:
	match String(goal.get("type", "")):
		"harvest":
			return GameState.journal_count("harvested", goal["item"])
		"caught":
			return GameState.journal_count("caught", goal["item"])
	return 0
