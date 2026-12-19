## Dormir e acordar na cama (arte do Codex, 19/12): as folhas acoes/dormir.png (24 quadros de 64×112,
## em ciclo) e acoes/acordar.png (32 quadros, uma vez) já trazem a cama azul inteira com o jogador.
## Durante a cena a textura da cama (Interactables/Cama/Cama da casa) vira a folha e o jogador some;
## no fim a cama e o jogador voltam como eram. Estação: a do dia que termina ao dormir e a do dia
## novo ao acordar (a roupa de cada folha).
class_name BedRoutine
extends RefCounted

const SLEEP := "res://assets/characters/acoes/dormir.png"
const WAKE := "res://assets/characters/acoes/acordar.png"
const FPS := 10.0
const BED_PATH := "Interactables/Cama/Cama"
## Cenas com espera (deitar, acordar, porta abrindo antes do escuro). Desligadas no modo sem tela
## (a bateria de testes roda headless e conta com a troca imediata); a captura e o jogo mostram tudo.
static var animate := DisplayServer.get_name() != "headless"


static func bed(map: Node) -> Sprite2D:
	return map.get_node_or_null(BED_PATH) as Sprite2D if map != null else null


## Põe a folha na cama (quadro 0) e esconde o jogador. Devolve false se não houver cama ou arte.
static func begin(map: Node, player: Node2D, sheet_path: String) -> bool:
	var sprite := bed(map)
	if sprite == null or not ResourceLoader.exists(sheet_path):
		return false
	if not sprite.has_meta("bed_texture"):
		sprite.set_meta("bed_texture", sprite.texture)
	var sheet := SeasonArt.texture_for(load(sheet_path), GameState.season())
	sprite.texture = sheet
	sprite.hframes = sheet.get_width() / 64
	sprite.vframes = 1
	sprite.frame = 0
	player.visible = false
	return true


## Quadro da cena no tempo t (o sono em ciclo; o despertar para no último quadro).
static func frame_at(sprite: Sprite2D, t: float, loop: bool) -> int:
	var index := int(t * FPS)
	return index % sprite.hframes if loop else mini(index, sprite.hframes - 1)


## Volta a cama de sempre e mostra o jogador.
static func finish(map: Node, player: Node2D) -> void:
	var sprite := bed(map)
	if sprite != null and sprite.has_meta("bed_texture"):
		sprite.texture = sprite.get_meta("bed_texture")
		sprite.hframes = 1
		sprite.vframes = 1
		sprite.frame = 0
		sprite.remove_meta("bed_texture")
	if player != null:
		player.visible = true


## Toca a cena (dormir em ciclo por `seconds`, ou acordar inteira) e devolve quando termina.
static func play(map: Node, player: Node2D, sheet_path: String, seconds: float, loop: bool) -> void:
	if not begin(map, player, sheet_path):
		return
	var sprite := bed(map)
	var tree := map.get_tree()
	# Relógio real: a cena roda com o jogo em pausa de modal.
	var start := Time.get_ticks_msec()
	var t := 0.0
	while t < seconds and is_instance_valid(sprite):
		await tree.process_frame
		t = (Time.get_ticks_msec() - start) / 1000.0
		if is_instance_valid(sprite):
			sprite.frame = frame_at(sprite, t, loop)
