## Modo construção: pôr no chão o que se fez na bancada (móveis, cerca, espantalho, irrigador, baú),
## as máquinas da mina e o Golem. Escolha o item (na mochila, "Construir", ou Usar com ele na mão):
## aparece um fantasma do objeto na célula à frente do jogador, verde onde dá para pôr e vermelho
## onde não dá (com o motivo na dica). O fantasma anda com o jogador; nada é posto até Confirmar
## (botão ✓, Usar/Espaço/A). Girar (↻, R/F/X) muda a saída das máquinas; Cancelar (✕, Esc/B) sai.
## Com mais unidades na mochila, continua construindo (cerca em fila); acabou, sai sozinho.
## Quem decide se pode e quem põe é a cena principal (main.build_check / main.build_place).
class_name BuildMode
extends CanvasLayer

signal started(item_id: String)
signal finished

const VALID := Color(0.55, 1.0, 0.62, 0.62)
const INVALID := Color(1.0, 0.4, 0.36, 0.55)

var main: Node
var bar: PanelContainer
var title_label: Label
var reason_label: Label
var confirm_button: Button
var rotate_button: Button
var cancel_button: Button

var item_id := ""
var cell := Vector2i.ZERO
## Direção da saída (índice de GameData.DIRS); segue o olhar do jogador até ele girar.
var dir := 1
var reason := ""
var _manual_dir := false
var _ghost: Node2D
var _sprite: Sprite2D
var _time := 0.0


func _ready() -> void:
	layer = 9
	bar = PanelContainer.new()
	bar.name = "BarraConstrucao"
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.09, 0.07, 0.92)
	style.border_color = Color(0.58, 0.44, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	bar.add_theme_stylebox_override("panel", style)
	bar.anchor_left = 0.5
	bar.anchor_right = 0.5
	bar.anchor_top = 1.0
	bar.anchor_bottom = 1.0
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_bottom = -100
	bar.visible = false
	add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	bar.add_child(row)
	var texts := VBoxContainer.new()
	texts.add_theme_constant_override("separation", 0)
	texts.custom_minimum_size = Vector2(170, 0)
	row.add_child(texts)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 11)
	texts.add_child(title_label)
	reason_label = Label.new()
	reason_label.add_theme_font_size_override("font_size", 9)
	reason_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reason_label.custom_minimum_size = Vector2(170, 0)
	texts.add_child(reason_label)
	rotate_button = _button("↻ Girar")
	rotate_button.pressed.connect(rotate)
	row.add_child(rotate_button)
	cancel_button = _button("✕ Cancelar")
	cancel_button.pressed.connect(cancel)
	row.add_child(cancel_button)
	confirm_button = _button("✓ Confirmar")
	confirm_button.pressed.connect(confirm)
	row.add_child(confirm_button)


## Teclas no modo construção: Esc/B (pausa) cancela, R ou F/X (secundário) gira.
func _input(event: InputEvent) -> void:
	if not is_active() or main == null or main.get_tree().paused:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		cancel()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("secondary") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R):
		rotate()
		get_viewport().set_input_as_handled()


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0, 30)
	button.add_theme_font_size_override("font_size", 11)
	return button


static func is_buildable(id: String) -> bool:
	return GameData.is_placeable(id) or GameData.is_machine(id) or id == GameData.GOLEM


func is_active() -> bool:
	return item_id != ""


## Entra no modo com o item (precisa ter na mochila). Retorna false se não é de construir.
func start(id: String) -> bool:
	if not is_buildable(id) or GameState.item_count(id) < 1:
		return false
	if is_active():
		_clear_ghost()
	item_id = id
	_manual_dir = false
	dir = GameData.dir_index(main.player.facing) if main.player.facing != Vector2i.ZERO else 1
	rotate_button.visible = GameData.is_machine(id)
	title_label.text = "Construir: %s ×%d" % [GameData.item_name(id), GameState.item_count(id)]
	bar.visible = true
	_make_ghost()
	update(main.get_target_cell())
	started.emit(id)
	Sfx.play("pagina")
	return true


func cancel() -> void:
	if not is_active():
		return
	_end()
	Sfx.play("voltar")


func _end() -> void:
	item_id = ""
	bar.visible = false
	_clear_ghost()
	finished.emit()


func rotate() -> void:
	if not is_active() or not GameData.is_machine(item_id):
		return
	_manual_dir = true
	dir = (dir + 1) % GameData.DIRS.size()
	Sfx.play("clique")
	update(cell)


## Põe o objeto onde está o fantasma. Retorna true se pôs.
func confirm() -> bool:
	if not is_active():
		return false
	update(main.get_target_cell())
	if reason != "":
		main.hud.show_message(reason)
		Sfx.play("recusa")
		_shake_ghost()
		return false
	var placed_id := item_id
	if not main.build_place(placed_id, cell, dir):
		Sfx.play("recusa")
		return false
	FarmFx.pop(_ghost if ArtisanVisual.supports(item_id) else _sprite)
	if GameState.item_count(placed_id) > 0 and main.build_check(placed_id, cell) != "":
		# Ainda tem: continua construindo (o fantasma vai para a próxima célula livre à frente).
		title_label.text = "Construir: %s ×%d" % [GameData.item_name(placed_id), GameState.item_count(placed_id)]
		update(main.get_target_cell())
	else:
		_end()
	return true


## A cada quadro (pela cena): fantasma na célula à frente, verde/vermelho, direção da saída.
func update(target: Vector2i) -> void:
	if not is_active():
		return
	if GameState.item_count(item_id) < 1 or main.current_map == null:
		_end()
		return
	if _ghost == null or not is_instance_valid(_ghost) or _ghost.get_parent() != main.current_map:
		_make_ghost()
	if not _manual_dir and main.player.facing != Vector2i.ZERO:
		dir = GameData.dir_index(main.player.facing)
	cell = target
	reason = main.build_check(item_id, cell)
	_place_ghost()
	reason_label.text = reason if reason != "" else ("Livre. A seta é a saída." if GameData.is_machine(item_id) else "Livre. Confirme para colocar.")
	reason_label.modulate = Color(1, 0.72, 0.62) if reason != "" else Color(0.7, 1, 0.72)
	confirm_button.disabled = reason != ""


func _process(delta: float) -> void:
	_time += delta
	if _sprite != null and is_instance_valid(_sprite):
		var base := VALID if reason == "" else INVALID
		_sprite.modulate = Color(base, base.a * (0.85 + 0.15 * sin(_time * 5.0)))
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.queue_redraw()


# ---------------------------------------------------------------- fantasma

func _clear_ghost() -> void:
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.queue_free()
	_ghost = null
	_sprite = null


func _make_ghost() -> void:
	_clear_ghost()
	var map: GameMap = main.current_map
	_ghost = Node2D.new()
	_ghost.name = "FantasmaConstrucao"
	_ghost.z_index = 21 # por cima da escuridão da mina (18) e da vinheta (20)
	_ghost.draw.connect(_draw_ghost.bind(_ghost))
	map.add_child(_ghost)
	_sprite = Sprite2D.new()
	_ghost.add_child(_sprite)
	var tile := Vector2(map.ground.tile_set.tile_size)
	if GameData.is_placeable(item_id):
		var texture: Texture2D = GameData.PLACED_TEXTURES.get(item_id, GameData.get_item(item_id).icon)
		_sprite.texture = texture
		_sprite.centered = false
		_sprite.scale = Vector2(0.5, 0.5) if GameData.PLACED_HD.has(item_id) or ArtisanVisual.supports(item_id) else Vector2.ONE
		_sprite.position = Vector2(-tile.x / 2, tile.y / 2)
		_sprite.offset = Vector2((tile.x / _sprite.scale.x - texture.get_width()) / 2.0, -texture.get_height())
	elif GameData.is_machine(item_id):
		_sprite.texture = FactoryLayer.OFF_SHEETS[item_id]
		_sprite.scale = FactoryLayer.ART_SCALE
		if item_id != "conveyor":
			_sprite.position = Vector2(0, 16)
			_sprite.offset = Vector2(0, -_sprite.texture.get_height() / 2.0)
	elif item_id == GameData.GOLEM:
		_sprite.texture = GolemLayer.SHEET
		_sprite.scale = GolemLayer.ART_SCALE
		_sprite.hframes = 4
		_sprite.vframes = 4
		_sprite.position = Vector2(0, 12)
		_sprite.offset = Vector2(0, -GolemLayer.FRAME.y / 2.0)


func _place_ghost() -> void:
	if _ghost == null:
		return
	var map: GameMap = main.current_map
	_ghost.position = map.to_local(map.cell_to_world(cell))
	if item_id == "conveyor":
		_sprite.rotation = Vector2(GameData.DIRS[dir]).angle()


func _draw_ghost(node: Node2D) -> void:
	if node != _ghost:
		return
	var color := VALID if reason == "" else INVALID
	var rect := Rect2(Vector2(-16, -16), Vector2(32, 32))
	_ghost.draw_rect(rect, Color(color, 0.16))
	_ghost.draw_rect(rect, Color(color, 0.95), false, 1.5)
	if GameData.is_machine(item_id):
		var d := Vector2(GameData.DIRS[dir])
		var tip := d * 22.0
		_ghost.draw_line(d * 8.0, tip, Color(1, 0.95, 0.5), 2.0)
		_ghost.draw_colored_polygon(PackedVector2Array([tip + d * 5.0, tip + d.orthogonal() * 4.0, tip - d.orthogonal() * 4.0]), Color(1, 0.95, 0.5))


func _shake_ghost() -> void:
	if _ghost == null:
		return
	var base := _ghost.position
	var tween := _ghost.create_tween()
	for x in [3.0, -3.0, 2.0, 0.0]:
		tween.tween_property(_ghost, "position", base + Vector2(x, 0), 0.04)


## Nó do fantasma (testes e capturas).
func ghost() -> Node2D:
	return _ghost
