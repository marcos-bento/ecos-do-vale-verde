## Objeto do mapa que responde ao botão Usar: porta, cama, caixa de envio, balcão da loja.
## Ocupa células do grid (bloqueadas no Obstacles pelo gerador do mapa). Não tem regra:
## a cena principal decide o que fazer pelo tipo.
class_name Interactable
extends Node2D

enum Kind { DOOR, BED, SHIPPING_BIN, SHOP }

@export var kind: Kind
@export var display_name: String
## Células que respondem ao Usar (o jogador mira uma delas).
@export var cells: Array[Vector2i] = []
## Porta: mapa e entrada de destino. Sem destino, a porta está trancada.
@export var target_map: String = ""
@export var target_entry: String = ""
@export var locked_message: String = "Está trancada."
