## Sol do Vale (teste): move as sombras do cenário conforme a hora e a estação. Nasce a leste (sombras
## longas para o oeste/esquerda), sobe até o meio do dia (sombras curtas, para baixo) e se põe a oeste
## (sombras longas para o leste/direita). Horários aproximados do Sudeste do Brasil (São Paulo). Antes
## do nascer e depois do pôr do sol a sombra projetada some e fica só a mancha de contato, mais fraca.
## Atualiza o material compartilhado (sombra_terreiro) e o "só sombra"; com o relógio parado volta à
## luz fixa de antes (cima-esquerda).
class_name SunShadow
extends RefCounted

## [nascer, pôr] em minutos do dia, por estação (aproximado para São Paulo).
const SUN_HOURS := {
	"spring": [345, 1100], # 5h45 – 18h20
	"summer": [330, 1130], # 5h30 – 18h50
	"autumn": [375, 1070], # 6h15 – 17h50
	"winter": [405, 1055], # 6h45 – 17h35
}
## Desvio lateral máximo (sombra/altura) no nascer e no pôr do sol.
const MAX_SKEW := 0.9
## Comprimento da sombra (fração da altura): ao meio-dia e no limite com o sol baixo.
const NOON_SQUASH := 0.12
const LOW_SQUASH := 0.42
## Luz fixa de antes (relógio parado, testes antigos).
const STILL := {"skew": 0.24, "squash": 0.17, "cast_strength": 1.0, "contact_strength": 1.0}

static var last := {}
## Valores atuais (os da luz fixa até o relógio andar).
static var current := STILL
## Sombras "manchas" (elipses de personagens, animais, árvores e pedras): [WeakRef, posição base,
## escala base, alfa base, altura do objeto em px lógicos, tipo ("cast" = árvore/pedra projetada,
## "contact" = pés de personagem/animal)].
static var _blobs: Array = []
const CHARACTER_SHADOW := preload("res://assets/characters/sombra_jogador.png")


## Valores do shader para um minuto do dia numa estação.
static func params(minutes: float, season: String) -> Dictionary:
	var hours: Array = SUN_HOURS.get(season, SUN_HOURS["spring"])
	var day_part := (minutes - float(hours[0])) / float(hours[1] - hours[0])
	if day_part <= 0.0 or day_part >= 1.0:
		return {"skew": 0.0, "squash": NOON_SQUASH, "cast_strength": 0.0, "contact_strength": 0.55, "day_part": day_part}
	# Altura do sol: 0 no horizonte, 1 no ponto mais alto.
	var elevation := sin(day_part * PI)
	var skew := -cos(day_part * PI) * MAX_SKEW * (1.0 - 0.6 * elevation)
	var squash := lerpf(LOW_SQUASH, NOON_SQUASH, elevation)
	# Some devagar perto do horizonte (amanhecer e entardecer).
	var strength := smoothstep(0.0, 0.18, elevation)
	return {"skew": skew, "squash": squash, "cast_strength": strength, "contact_strength": lerpf(0.55, 1.0, strength), "day_part": day_part}


## Chamado pela luz do dia (DayNight) a cada quadro.
static func update(minutes: float, season: String, clock_running: bool) -> void:
	var values: Dictionary = (params(minutes, season) if clock_running else STILL).duplicate()
	values.erase("day_part")
	if values == last:
		return
	last = values
	current = values
	for material: ShaderMaterial in materials():
		for key: String in ["skew", "squash", "cast_strength", "contact_strength"]:
			material.set_shader_parameter(key, values[key])
	var alive: Array = []
	for entry: Array in _blobs:
		var blob := (entry[0] as WeakRef).get_ref() as Node2D
		if blob != null:
			_apply_blob(blob, entry)
			alive.append(entry)
	_blobs = alive


## Registra uma sombra-mancha já posicionada para a luz fixa (cima-esquerda): o sol passa a deslocá-la
## para o lado oposto ao sol, esticá-la quando o sol está baixo e clareá-la à noite.
static func register_blob(blob: Node2D, height: float, kind := "contact") -> void:
	if blob == null or blob.has_meta("sun_blob"):
		return
	blob.set_meta("sun_blob", true)
	var entry := [weakref(blob), blob.position, blob.scale, blob.modulate.a, height, kind]
	_blobs.append(entry)
	_apply_blob(blob, entry)


## As sombras desenhadas no nó "Sombras" do mapa (copas das árvores e elipses das pedras grandes).
static func register_map(map: Node) -> void:
	var holder := map.get_node_or_null("Sombras")
	if holder == null:
		return
	for child in holder.get_children():
		if child is Sprite2D:
			var sprite := child as Sprite2D
			var width: float = (sprite.region_rect.size.x if sprite.region_enabled else float(sprite.texture.get_width())) * absf(sprite.scale.x)
			# Copa: sombra larga de objeto alto; pedra: elipse baixa.
			register_blob(sprite, width * 0.9, "cast" if width >= 40.0 else "contact")


## Sombra oval nos pés (animais, golem): filha de `holder`, centrada em `foot` (px locais do holder).
static func add_feet_shadow(holder: Node2D, foot: Vector2, width: float, height: float) -> Sprite2D:
	var shadow := holder.get_node_or_null("SombraSol") as Sprite2D
	if shadow != null:
		return shadow
	shadow = Sprite2D.new()
	shadow.name = "SombraSol"
	shadow.texture = CHARACTER_SHADOW
	shadow.centered = true
	shadow.show_behind_parent = true
	holder.add_child(shadow)
	holder.move_child(shadow, 0)
	var k := width / CHARACTER_SHADOW.get_width()
	shadow.scale = Vector2(k, k * 0.8) / holder.scale
	shadow.position = foot
	shadow.modulate.a = 0.85
	register_blob(shadow, height)
	return shadow


## Desloca, estica e clareia uma mancha conforme o sol atual (a base é a da luz fixa).
static func _apply_blob(blob: Node2D, entry: Array) -> void:
	var base_position: Vector2 = entry[1]
	var base_scale: Vector2 = entry[2]
	var base_alpha: float = entry[3]
	var height: float = entry[4]
	var p := current
	var still_reach := STILL["skew"] * STILL["squash"]
	var reach: float = p["skew"] * p["squash"]
	var scale_x := (1.0 + absf(reach) * 2.2) / (1.0 + still_reach * 2.2)
	var scale_y := sqrt(clampf(p["squash"] / STILL["squash"], 0.6, 2.4))
	var parent_scale := Vector2.ONE
	if blob.get_parent() is Node2D:
		parent_scale = (blob.get_parent() as Node2D).scale.abs()
	var shift := Vector2((reach - still_reach) * height * 0.5, (p["squash"] - STILL["squash"]) * height * 0.3) / parent_scale
	blob.position = base_position + shift
	blob.scale = base_scale * Vector2(scale_x, scale_y)
	var strength: float = p["cast_strength"] if entry[5] == "cast" else p["contact_strength"]
	blob.modulate.a = base_alpha * lerpf(0.3 if entry[5] == "cast" else 0.55, 1.0, strength)


static func materials() -> Array[ShaderMaterial]:
	var list: Array[ShaderMaterial] = [ContactShadow.MATERIAL]
	var shadow_only := ContactShadow.shadow_only_material()
	if shadow_only != null:
		list.append(shadow_only)
	return list
