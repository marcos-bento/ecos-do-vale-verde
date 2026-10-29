## Cena principal: liga jogador, mapa atual, indicador de alvo e HUD.
## No Pacote A a interação apenas identifica o tile; ações de fazenda vêm no Pacote B.
extends Node

@onready var current_map: FarmMap = $World/Farm
@onready var player: Player = $Player
@onready var target_indicator: TargetIndicator = $TargetIndicator
@onready var hud: Hud = $HUD


func _ready() -> void:
	player.global_position = current_map.player_spawn.global_position
	player.set_camera_limits(current_map.get_world_rect())
	player.camera.reset_smoothing()
	target_indicator.tile_size = Vector2(current_map.ground.tile_set.tile_size)
	target_indicator.visible = OS.is_debug_build()
	player.interact_requested.connect(_on_player_interact_requested)


func _process(_delta: float) -> void:
	var cell := get_player_cell()
	var target := get_target_cell()
	var plantable := current_map.is_plantable(target)
	var blocked := current_map.is_blocked(target) or not current_map.is_inside(target)
	target_indicator.show_cell(current_map.cell_to_world(target), plantable, blocked)
	hud.set_debug_text("Célula %s  →  alvo %s  |  cultivável: %s" % [
		cell, target, "sim" if plantable else "não"])


func get_player_cell() -> Vector2i:
	return current_map.world_to_cell(player.global_position)


## Tile à frente do jogador, no grid do mapa atual.
func get_target_cell() -> Vector2i:
	return get_player_cell() + player.facing


func _on_player_interact_requested() -> void:
	var target := get_target_cell()
	if current_map.is_plantable(target):
		hud.show_message("Tile %s é cultivável." % target)
	elif current_map.is_blocked(target) or not current_map.is_inside(target):
		hud.show_message("Tile %s está bloqueado." % target)
	else:
		hud.show_message("Não dá para cultivar em %s." % target)
