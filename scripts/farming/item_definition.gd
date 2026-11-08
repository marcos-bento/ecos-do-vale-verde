## Dados estáticos de um item. A quantidade de cada jogador fica no GameState.
class_name ItemDefinition
extends Resource

@export var id: String
@export var display_name: String
## Preços temporários; só entram em uso na economia (Pacote D).
@export var buy_price: int = 0
@export var sell_price: int = 0
