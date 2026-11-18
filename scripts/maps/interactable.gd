## Objeto do mapa que responde ao botão Usar: porta, cama, caixa de envio, balcão da loja.
## Ocupa células do grid (bloqueadas no Obstacles pelo gerador do mapa). Não tem regra:
## a cena principal decide o que fazer pelo tipo.
class_name Interactable
extends Node2D

## Valores novos só no fim (as cenas guardam o número). FEEDER: cocho do pasto (Pacote G).
## NOTICE: coisa da paisagem que só mostra um texto ao Usar (poço, coreto...). BULLETIN: o quadro de
## avisos da vila (pedidos da semana e aniversários).
## NPC_SHOP (B1): loja de um morador definida em dados (ShopDefinition, shop_id).
enum Kind { DOOR, BED, SHIPPING_BIN, SHOP, FEEDER, STOVE, CHEST, DEBUG_PANEL, DEBUG_ITEMS, TV, WORKBENCH, LADDER_UP, LADDER_DOWN, ELEVATOR, NOTICE, BULLETIN, RESTORE, FAIR, NPC_SHOP, MAILBOX, PET_BOWL, FESTIVAL_GAME, STABLE }

@export var kind: Kind
@export var display_name: String
## Células que respondem ao Usar (o jogador mira uma delas).
@export var cells: Array[Vector2i] = []
## Porta: mapa e entrada de destino. Sem destino, a porta está trancada (e mostra locked_message).
## NOTICE: locked_message é o texto mostrado.
@export var target_map: String = ""
@export var target_entry: String = ""
@export var locked_message: String = "Está trancada."
## NPC_SHOP: id da loja (GameData.SHOPS).
@export var shop_id: String = ""
