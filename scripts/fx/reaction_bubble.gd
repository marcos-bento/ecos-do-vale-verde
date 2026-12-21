## Balões de reação dos moradores (Codex, 20/12): assets/fx/reacoes/<reacao>.png, 16 quadros de 64×64
## numa linha. Toca uma vez a 10 fps (entrada 0–2, expressão 3–12, saída 13–15) e some; hold > 0
## repete só a expressão por esse tempo. Escala 0,5, ponta da seta no ponto (32, 58) da célula,
## alguns px acima da cabeça (altura fixa por personagem, mais baixa para as crianças). Não espelha
## com o personagem; um balão novo substitui o anterior; anda mesmo com o jogo pausado (conversa).
class_name ReactionBubble
extends Sprite2D

const DIR := "res://assets/fx/reacoes/"
const KINDS := ["felicidade", "tristeza", "surpresa", "irritacao", "vergonha", "afeto", "duvida", "ideia",
	"musica", "nervosismo", "pausa", "admiracao"]
const FPS := 10.0
const TIP := Vector2(32, 58)
## Topo da cabeça (ou do chapéu) acima dos pés, em px do mundo. Crianças mais baixas.
const HEAD_DEFAULT := 35.0
const HEAD := {"lina": 23.0, "juca": 25.0}
const GAP := 4.0
## Reação ao presente (trade.gifted): o balão acompanha o gesto, sem revelar afinidade além do que a
## fala já diz.
const GIFT := {"love": "afeto", "like": "felicidade", "dislike": "tristeza"}

var kind := ""
var hold := 0.0
var _t := 0.0


## Mostra o balão sobre quem (um Node2D com os pés na origem). Devolve o balão, ou null se não existe.
static func pop(who: Node2D, reaction: String, hold_time := 0.0, who_id := "") -> ReactionBubble:
	if who == null or not KINDS.has(reaction):
		return null
	var old := who.get_node_or_null("Reacao")
	if old != null:
		old.free()
	var bubble := ReactionBubble.new()
	bubble.name = "Reacao"
	bubble.kind = reaction
	bubble.hold = hold_time
	bubble.texture = load(DIR + reaction + ".png")
	bubble.hframes = 16
	bubble.centered = false
	bubble.offset = -TIP
	bubble.scale = Vector2(0.5, 0.5)
	bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bubble.z_index = 20
	bubble.process_mode = Node.PROCESS_MODE_ALWAYS
	var id := who_id if who_id != "" else String(who.get("npc_id")) if who.get("npc_id") != null else ""
	bubble.position = Vector2(0, -float(HEAD.get(id, HEAD_DEFAULT)) - GAP)
	who.add_child(bubble)
	return bubble


func _process(delta: float) -> void:
	_t += delta
	var f := int(_t * FPS)
	if f >= 13 and hold > 0.0:
		# Pausa longa: repete só a expressão (3–12) até o tempo acabar.
		hold -= delta
		f = 3 + (f - 3) % 10
		if hold <= 0.0:
			_t = 13.0 / FPS
			f = 13
	if f >= 16:
		queue_free()
		return
	frame = f
