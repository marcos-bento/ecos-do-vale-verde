## Loja de um morador (B1), definida em dados: quem atende, onde fica em pé para a loja estar aberta,
## o que vende (preço = buy_price do item) e, na ferraria, quais ferramentas melhora e em quantos dias.
class_name ShopDefinition
extends Resource

@export var id := ""
@export var display_name := ""
## Morador que atende; a loja abre quando a agenda dele está em keeper_map/keeper_cell.
@export var keeper := ""
@export var keeper_map := ""
@export var keeper_cell := Vector2i.ZERO
## Itens à venda (na ordem). Itens com "needs_flag" no catálogo seguem a mesma regra do Empório.
@export var goods: PackedStringArray = []
## Preço por item (sobrepõe o buy_price; obrigatório para itens que o Empório não vende).
@export var prices: Dictionary = {}
## Ferramentas únicas (GameData.SHOP_TOOLS) vendidas aqui em vez do Empório.
@export var tools: PackedStringArray = []
## Ferraria: alvos de melhoria (GameData.UPGRADES[*]["target"]) feitos aqui, e dias de espera por nível.
@export var forge_targets: PackedStringArray = []
@export var forge_days: Dictionary = {2: 1, 3: 2}
## História 3: onde fica a encomenda ("forge" = forja da Joana; "works" = obra da Carpintaria) e como
## a tela chama o serviço ("forja", "obra").
@export var job_slot := "forge"
@export var job_word := "forja"
## Melhorias compradas na hora aqui (C4: varas do Zeca), em vez do Empório.
@export var upgrade_targets: PackedStringArray = []
@export var closed_message := "Não tem ninguém no balcão."
@export var note := ""

