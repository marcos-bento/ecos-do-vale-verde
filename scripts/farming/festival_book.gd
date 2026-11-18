## Festas em dados (D1): as variações de cada ano e as brincadeiras da barraca da festa.
##   "variants": [{"id": festa de GameData.FESTIVALS, "year": a partir de que ano, e o que muda:
##                 "name", "contest", "kinds", "first", "second", "invite", "lines" (mescladas), "activity"}]
##   "activities": {id: {"name", "intro", "window" (0..1, tamanho do acerto), "speed" (voltas por
##                  segundo), "throws", "prizes": {"0".."3": ["coins", n] | [item, quantidade] | []}}}
##   "base_activity": {festa: brincadeira do ano 1}
class_name FestivalBook
extends Resource

@export var variants: Array[Dictionary] = []
@export var activities: Dictionary = {}
@export var base_activity: Dictionary = {}
