## Folha de quadros do Codex tocada uma vez (corte de árvores, mineração, colheita, 20/12): grade em
## leitura por linhas, nearest, escala 0,5 por padrão. A camada se apaga sozinha no fim.
class_name SheetFx
extends RefCounted


## Toca `frames` quadros a `fps` a partir de `at`. hold: segura o último quadro; fade: some depois em
## tantos segundos; fade_last: some ao longo dos últimos N quadros (em vez de depois). events =
## {quadro: Callable}, chamados quando o quadro aparece. delay: espera antes de aparecer.
static func play(parent: Node, texture: Texture2D, columns: int, rows: int, frames: int, at: Vector2,
		fps := 20.0, offset := Vector2.ZERO, flip := false, scale := 0.5, hold := 0.0, fade := 0.0,
		events := {}, fade_last := 0, delay := 0.0) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.hframes = columns
	sprite.vframes = rows
	sprite.frame = 0
	sprite.scale = Vector2.ONE * scale
	sprite.offset = offset
	sprite.flip_h = flip
	sprite.position = at
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(sprite)
	var fired := {}
	var tween := sprite.create_tween()
	if delay > 0.0:
		sprite.visible = false
		tween.tween_interval(delay)
		tween.tween_callback(sprite.show)
	tween.tween_method(func(f: float) -> void:
		var frame := mini(int(f), frames - 1)
		sprite.frame = frame
		if fade_last > 0 and frame >= frames - fade_last:
			sprite.modulate.a = clampf(float(frames - f) / float(fade_last), 0.0, 1.0)
		for key: int in events:
			if frame >= key and not fired.has(key):
				fired[key] = true
				(events[key] as Callable).call(), 0.0, float(frames) - 0.001, frames / fps)
	if hold > 0.0:
		tween.tween_interval(hold)
	if fade > 0.0:
		tween.tween_property(sprite, "modulate:a", 0.0, fade)
	tween.tween_callback(sprite.queue_free)
	return sprite


## Textura se existir (as camadas são opcionais: sem a arte, quem chama usa o efeito antigo).
static func tex(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
