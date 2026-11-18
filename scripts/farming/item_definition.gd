## Dados estáticos de um item. A quantidade de cada jogador fica no GameState.
class_name ItemDefinition
extends Resource

## Ferramentas não ficam no inventário (o jogador sempre as tem); sementes, colheitas, produtos
## dos animais, ração, remédio (Pacote K), peixes, coleta e minérios (Pacote L) sim. Valores novos só no fim (o .tres guarda o número).
## Pacote T: MATERIAL (madeira e fibra) e CRAFTED (o que sai da bancada).
enum Kind { TOOL, SEED, CROP, PRODUCT, FEED, MEDICINE, FISH, FORAGE, MINERAL, DISH, KEEPSAKE, MATERIAL, CRAFTED }

@export var id: String
@export var display_name: String
@export var kind: Kind = Kind.CROP
@export var icon: Texture2D
## Preços temporários de balanceamento (plano §3.1). 0 = não se compra / não se vende.
@export var buy_price: int = 0
@export var sell_price: int = 0
