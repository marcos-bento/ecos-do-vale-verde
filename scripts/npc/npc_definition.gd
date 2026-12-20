## Dados de um morador: nome, aparência e falas. Quantas vezes o jogador já conversou fica no GameState.
class_name NpcDefinition
extends Resource

@export var id: String
@export var display_name: String
## Folha 2x4 igual à do jogador (colunas: parado/passo; linhas: baixo, esquerda, direita, cima).
@export var sheet: Texture2D
@export_range(0.1, 2.0) var sprite_scale := 1.0
## Primeira conversa.
@export_multiline var greeting: String
## Conversas seguintes, em ciclo.
@export var lines: Array[String] = []

@export_group("Presentes (Pacote K)")
## Itens que o morador adora, gosta ou detesta; o resto é recebido com educação.
@export var loves: PackedStringArray = []
@export var likes: PackedStringArray = []
@export var dislikes: PackedStringArray = []
## Falas ao receber um presente; %s = nome do item.
@export var love_line := "Nossa, %s! Eu adoro! Muito obrigado!"
@export var like_line := "Que bom, %s! Obrigado."
@export var neutral_line := "Ah, %s. Obrigado pela lembrança."
@export var dislike_line := "Hum... %s. Obrigado, mas não é muito a minha."
## Alergias (Diário, 12/12): itens que fazem mal. Valem mais que "adora/gosta/não gosta" e tiram o
## dobro de um "não gosta". `allergy_label` é o nome na ficha ("pólen", "mel"); `allergy_line`, a fala.
@export var allergies: PackedStringArray = []
@export var allergy_label := ""
@export var allergy_line := "Ai, %s... eu tenho alergia. Melhor não. Mas obrigado por lembrar de mim."

@export_group("Ficha (Diário, 12/12)")
## O que a pessoa faz no vale e onde mora (aba Moradores do Diário).
@export var role := ""
@export var home := ""

@export_group("Vila (B1: moradores definidos só em dados)")
## Os 4 primeiros moradores guardam isto em GameData (tabelas antigas); os novos, aqui.
## Aniversário: estação ("spring", "summer", "autumn", "winter") e dia (0 = sem aniversário aqui).
@export var birthday_season := ""
@export var birthday_day := 0
@export_multiline var birthday_line := ""
@export_multiline var birthday_thanks := ""
## Recados no quadro de avisos (%s = "5 nabos"). Vazio = não prega pedidos.
@export var board_notes: PackedStringArray = []
## Agenda (mesmo formato de GameData.NPC_SCHEDULES: "dry", "wet", "doors" e, opcional, por estação
## "summer_dry", "winter_wet"...). Vazio = usa a tabela antiga.
@export var schedule: Dictionary = {}
## Lugar na festa da praça (célula e direção).
@export var festival_cell := Vector2i(-1, -1)
@export var festival_facing := Vector2i.DOWN
@export var festival_line := ""
## Retrato 32x32 (calendário, cartas). Vazio = recorte de assets/ui/retratos.png (moradores antigos).
@export var portrait: Texture2D
## Roupas de evento (nome -> folha 160x320 com a mesma grade de `sheet`), ex.: {"praia": ...}.
## Quem escolhe é o evento, por GameState.set_npc_outfit; fora dele vale `sheet`.
@export var outfits: Dictionary = {}
## A partir de que ano mora no vale (D1: quem chega no ano 2).
@export var arrives_year := 1
## História 3 (19/12): chega num dia certo (dia absoluto do jogo, 0 = sem data) e/ou por uma marca
## ("restored:<projeto>" ou o nome de uma flag; "" = nenhuma). Com as duas, vale a que vier primeiro.
@export var arrives_day := 0
@export var arrives_flag := ""
## Criança: no quadro pede quantidades pequenas (metade, no mínimo 1).
@export var simple_requests := false


## "allergy", "love", "like", "dislike" ou "neutral".
func reaction_to(item_id: String) -> String:
	if allergies.has(item_id):
		return "allergy"
	if loves.has(item_id):
		return "love"
	if likes.has(item_id):
		return "like"
	if dislikes.has(item_id):
		return "dislike"
	return "neutral"


func gift_line(reaction: String, item_name: String) -> String:
	var template: String = {"love": love_line, "like": like_line, "dislike": dislike_line, "allergy": allergy_line}.get(reaction, neutral_line)
	var line := template % item_name.to_lower() if template.contains("%s") else template
	return line.left(1).to_upper() + line.substr(1)


## Fala da conversa número `talk` (1 = primeira).
func line_for(talk: int) -> String:
	if talk <= 1 or lines.is_empty():
		return greeting
	return lines[(talk - 2) % lines.size()]


## Folha a desenhar com a roupa de evento atual (GameState.npc_outfits).
func current_sheet() -> Texture2D:
	var outfit := String(GameState.npc_outfits.get(id, ""))
	if outfit != "" and outfits.get(outfit) is Texture2D:
		return outfits[outfit]
	# Traje da estação (arte do Codex, 19/12): npc_<id>_<estação>.png; roupa de evento vem antes.
	return SeasonArt.texture_for(sheet, GameState.season())
