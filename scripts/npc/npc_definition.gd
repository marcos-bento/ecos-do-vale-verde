## Dados de um morador: nome, aparência e falas. Quantas vezes o jogador já conversou fica no GameState.
class_name NpcDefinition
extends Resource

@export var id: String
@export var display_name: String
## Folha 2x4 igual à do jogador (colunas: parado/passo; linhas: baixo, esquerda, direita, cima).
@export var sheet: Texture2D
## Primeira conversa.
@export_multiline var greeting: String
## Conversas seguintes, em ciclo.
@export var lines: Array[String] = []


## Fala da conversa número `talk` (1 = primeira).
func line_for(talk: int) -> String:
	if talk <= 1 or lines.is_empty():
		return greeting
	return lines[(talk - 2) % lines.size()]
