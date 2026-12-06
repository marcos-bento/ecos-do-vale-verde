## Tabela de raridades da feira de sábado (B2). Cada entrada é um Dictionary:
##   "id"      item à venda, ou "recipe:<id>" (ensina a receita na hora; some se já souber)
##   "price"   preço (acima do normal)
##   "weight"  peso no sorteio (comum 10, raro 4, muito raro 1)
##   "stall"   barraca: "feira" (as duas barracas restauradas) ou "mascate" (a barraca do mascate)
##   "year"    a partir de que ano aparece (opcional, padrão 1; D1: novidades do ano 2)
##   "offseason" true: semente que só aparece fora da própria estação (opcional)
##   "season"  só aparece nesta estação (opcional; sementes raras da lavoura nova)
class_name FairTable
extends Resource

@export var entries: Array[Dictionary] = []
## Quantas raridades cada barraca mostra por feira.
@export var per_stall: Dictionary = {"feira": 4, "mascate": 3}
## Quantas de cada uma dá para comprar por feira (receitas: uma só).
@export var limit := 5
