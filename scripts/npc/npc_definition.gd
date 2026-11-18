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


## "love", "like", "dislike" ou "neutral".
func reaction_to(item_id: String) -> String:
	if loves.has(item_id):
		return "love"
	if likes.has(item_id):
		return "like"
	if dislikes.has(item_id):
		return "dislike"
	return "neutral"


func gift_line(reaction: String, item_name: String) -> String:
	var template: String = {"love": love_line, "like": like_line, "dislike": dislike_line}.get(reaction, neutral_line)
	var line := template % item_name.to_lower() if template.contains("%s") else template
	return line.left(1).to_upper() + line.substr(1)


## Fala da conversa número `talk` (1 = primeira).
func line_for(talk: int) -> String:
	if talk <= 1 or lines.is_empty():
		return greeting
	return lines[(talk - 2) % lines.size()]
