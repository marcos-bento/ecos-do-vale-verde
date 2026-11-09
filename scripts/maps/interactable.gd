## Objeto do mapa que responde ao botão Usar: porta da casa, caixa de envio, barraca de sementes.
## Ocupa células do grid (bloqueadas no Obstacles pelo build_farm.gd). Não tem regra:
## a cena principal decide o que fazer pelo tipo.
class_name Interactable
extends Node2D

enum Kind { HOUSE_DOOR, SHIPPING_BIN, SHOP }

@export var kind: Kind
@export var display_name: String
## Células que respondem ao Usar (o jogador mira uma delas).
@export var cells: Array[Vector2i] = []
