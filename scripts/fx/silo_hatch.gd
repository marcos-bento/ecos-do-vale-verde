## Escotilha do silo do curral (Codex, 20/12): camada sobre o silo da fachada do curral reformado
## (curral_2x), em (185,134) da textura. Folha 8×4 de 64×64: linhas = estoque (vazio, baixo, médio,
## cheio); colunas 0→7 abrem a 12 fps, segura 7 na consulta e volta para fechar.
class_name SiloHatch
extends Sprite2D

const SHEET := "res://assets/buildings/silo_curral_escotilha_2x.png"
const FPS := 12.0
const HOLD := 1.6

var _tween: Tween


## Procura o curral reformado no mapa e põe a escotilha nele. null sem curral, sem arte ou em ruína.
static func attach(map: Node) -> SiloHatch:
	if not ResourceLoader.exists(SHEET):
		return null
	for sprite: Sprite2D in map.find_children("*", "Sprite2D", true, false):
		if sprite.texture == null or not sprite.texture.resource_path.ends_with("curral_2x.png"):
			continue
		var old := sprite.get_node_or_null("SiloHatch")
		if old != null:
			old.free()
		var hatch := SiloHatch.new()
		hatch.name = "SiloHatch"
		hatch.texture = load(SHEET)
		hatch.hframes = 8
		hatch.vframes = 4
		hatch.centered = false
		hatch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var top_left := sprite.offset - (sprite.texture.get_size() / 2.0 if sprite.centered else Vector2.ZERO)
		hatch.position = top_left + GameData.SILO_HATCH
		sprite.add_child(hatch)
		hatch.refresh()
		GameState.silo_changed.connect(hatch.refresh)
		hatch.tree_exiting.connect(func() -> void:
			if GameState.silo_changed.is_connected(hatch.refresh):
				GameState.silo_changed.disconnect(hatch.refresh))
		return hatch
	return null


## Fechada, na linha do estoque de agora.
func refresh() -> void:
	if _tween != null and _tween.is_valid():
		frame = GameState.silo_level() * 8 + (frame % 8)
		return
	frame = GameState.silo_level() * 8


## Abre, mostra o estoque e fecha.
func peek() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var row := GameState.silo_level() * 8
	_tween = create_tween()
	_tween.tween_method(func(f: float) -> void: frame = row + mini(int(f), 7), 0.0, 7.99, 8.0 / FPS)
	_tween.tween_interval(HOLD)
	_tween.tween_method(func(f: float) -> void: frame = row + 7 - mini(int(f), 7), 0.0, 7.99, 8.0 / FPS)
