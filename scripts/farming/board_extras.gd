## Pedidos extras do quadro de avisos (D1), em dados: entram no sorteio a partir de "year" e só se o
## jogador já consegue o item ("animal": tem esse bicho; "flag": tem a ferramenta; "placed": tem a
## máquina posta na fazenda). Cada entrada: {"item", "min", "max", "year", ...}.
class_name BoardExtras
extends Resource

@export var entries: Array[Dictionary] = []
