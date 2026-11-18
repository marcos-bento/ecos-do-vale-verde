## Dados estáticos de um tipo de animal (galinha, vaca). Cada animal comprado fica no GameState.animals.
class_name AnimalDefinition
extends Resource

@export var id: String
@export var display_name: String
## Preço no Empório (Pacote G; valores de balanceamento em tools/qa/economy e no plano §12.1).
@export var buy_price: int = 0
## Rações que come por dia (o cocho tira do inventário ao abastecer).
@export var feed_per_day: int = 1
## Produto do dia seguinte quando comeu; com carinho no máximo, o produto especial.
@export var product_item_id: String
@export var special_product_item_id: String
## Folha 2x1 de 32 px olhando para a direita (parado, passo); o jogo espelha para a esquerda.
@export var sheet: Texture2D
## Nomes dados na ordem da compra (o primeiro livre).
@export var names: PackedStringArray = []
## Som ao receber carinho (nome da tabela do Sfx).
@export var sound: String = "toque"
