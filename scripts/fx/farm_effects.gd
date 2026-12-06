## Efeitos das ações de cultivo (terra voando, respingo, planta reagindo, colheita saltando).
## Só escuta o FarmingController; não mexe em regra nem em estado.
extends Node2D

## Torrões contrastam com a terra arada (escura): uns claros, outros bem escuros.
const DIRT: Array[Color] = [Color8(214, 150, 100), Color8(92, 52, 36)]
const WATER: Array[Color] = [Color8(160, 225, 240), Color8(60, 150, 200)]
const LEAF: Array[Color] = [Color8(113, 187, 71), Color8(68, 127, 61)]

@onready var farming: FarmingController = get_parent().get_node("FarmingController")


func _ready() -> void:
	farming.action_performed.connect(_on_action)


func _on_action(cell: Vector2i, outcome: FarmingController.Outcome, crop_id: String) -> void:
	var at := farming.soil.map_to_local(cell)
	var sprite := farming.get_crop_sprite(cell)
	match outcome:
		FarmingController.Outcome.TILLED:
			FarmFx.burst(self, at + Vector2(0, 4), DIRT, 10, 55.0, 220.0)
			Sfx.play("arar")
		FarmingController.Outcome.PLANTED:
			FarmFx.burst(self, at + Vector2(0, 4), DIRT, 5, 30.0, 160.0)
			FarmFx.pop(sprite)
			Sfx.play("plantar")
		FarmingController.Outcome.WATERED:
			FarmFx.burst(self, at + Vector2(0, 2), WATER, 12, 45.0, 200.0)
			FarmFx.wiggle(sprite)
			Sfx.play("regar")
		FarmingController.Outcome.HARVESTED:
			FarmFx.burst(self, at, LEAF, 6, 40.0, 180.0)
			_harvest_jump(at, crop_id)
			Sfx.play("colher")


## A planta colhida (último estágio) salta e some: o sprite real já foi removido junto com o tile.
func _harvest_jump(at: Vector2, crop_id: String) -> void:
	var crop := GameData.get_crop(crop_id)
	if crop == null or crop.stages_texture == null:
		return
	var ghost := Sprite2D.new()
	# Mesma geometria da planta no chão (arte 2x: escala 0.5, origem na raiz): não muda de tamanho ao colher.
	crop.setup_sprite(ghost, at)
	ghost.frame = crop.stage_count - 1
	add_child(ghost)
	var tween := ghost.create_tween().set_parallel()
	tween.tween_property(ghost, "position:y", ghost.position.y - 20.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(ghost, "modulate:a", 0.0, 0.2).set_delay(0.25)
	tween.chain().tween_callback(ghost.queue_free)
