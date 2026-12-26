## Conteúdo da sala de debug (só em builds de depuração), montado por código a partir dos catálogos
## do GameData — o que entrar no jogo aparece aqui sozinho:
## - fileira de cima: Painel de debug, Baú com todos os itens, fogão, baú da casa, caixa de envio,
##   cama, cocho e balcão do Empório (todos funcionam);
## - meio: cada cultura em todos os estágios, com o nome;
## - embaixo: todos os moradores (conversam e recebem presente), os animais, as pedras da Pedreira,
##   o que nasce no mato, a lenha e o mato da fazenda e os objetos da bancada (Pacote T);
## - à direita, embaixo: um golem andando em círculo sem parar (para ver a animação de passos nas
##   quatro direções). É só desenho: não entra em GameState.golems.
class_name DebugRoom
extends Node2D

const MAP_ID := "debug_room"
const OBSTACLE_ATLAS := Vector2i(3, 2)
const NPC_SCENE := preload("res://scenes/npc/npc.tscn")
const ROCKS_SHEET := preload("res://assets/mining/rochas_2x.png")
## [nome, Kind, png, células]. Base esquerda = menor x, maior y.
const STATIONS := [
	["Painel de debug", Interactable.Kind.DEBUG_PANEL, "res://assets/interior/painel_oficina.png", [Vector2i(2, 2)]],
	["Baú de tudo", Interactable.Kind.DEBUG_ITEMS, "res://assets/interior/bau.png", [Vector2i(4, 2)]],
	["Fogão a lenha", Interactable.Kind.STOVE, "res://assets/interior/fogao.png", [Vector2i(6, 2)]],
	["Baú", Interactable.Kind.CHEST, "res://assets/interior/bau.png", [Vector2i(8, 2)]],
	["Caixa de envio", Interactable.Kind.SHIPPING_BIN, "res://assets/buildings/caixa_envio.png", [Vector2i(10, 2)]],
	["Bancada", Interactable.Kind.WORKBENCH, "res://assets/buildings/bancada.png", [Vector2i(12, 2)]],
	["Cama", Interactable.Kind.BED, "res://assets/interior/cama.png", [Vector2i(14, 2), Vector2i(14, 3)]],
	["Cocho", Interactable.Kind.FEEDER, "res://assets/animals/cocho.png", [Vector2i(17, 2)]],
	["Balcão", Interactable.Kind.SHOP, "res://assets/interior/balcao.png", [Vector2i(20, 2), Vector2i(21, 2), Vector2i(22, 2)]],
]
## Sala de 40x26 (tools/build_interiors.gd). Cada grupo na sua faixa, com folga entre eles.
const CROPS_ORIGIN := Vector2i(2, 5)
const CROPS_STEP := 2
const MACHINES_FROM := Vector2i(2, 11)
## Pacote T: lenha e mato (amostra) e os objetos que se põem no chão.
const PLACEABLES_FROM := Vector2i(2, 15)
const NPCS_ROW := 18
const NPCS_FROM := 2
const ANIMALS_FROM := Vector2i(2, 22)
const ROCKS_FROM := Vector2i(12, 22)
const DEBRIS_FROM := Vector2i(26, 22)
const FORAGE_FROM := Vector2i(26, 19)
## Golem de amostra: anda em círculo em volta desta célula.
## Ala leste (a sala vai até x = 55): flores 2x em linhas (estágios lado a lado, raiz no chão) e os
## prédios/caixa de correio com a arte 2x, identificados e com os pés bloqueados como no mapa.
const FLOWERS_2X_FROM := Vector2i(44, 5)
const FLOWERS_2X_STEP := Vector2i(2, 3)
const PLACES_2X := [["ferraria", Vector2i(43, 17)], ["estufa", Vector2i(48, 17)], ["estabulo", Vector2i(53, 17)],
	["rancho", Vector2i(43, 23)], ["correio", Vector2i(49, 23)], ["mascate", Vector2i(59, 23)], ["barraca_festa", Vector2i(65, 23)]]
## Ala leste 2 (x = 57..70): árvore jovem, tigela e chafariz (com estado alternável, sem mexer no save)
## e a ponte sobre uma faixa de água com terra nas duas pontas.
const YOUNG_TREE_FROM := Vector2i(58, 7)
const BOWL_DEMO := Vector2i(62, 7)
const FOUNTAIN_DEMO := Vector2i(66, 7)
const WATER_ROWS := Vector2i(12, 14)
const WATER_COLUMNS := Vector2i(57, 70)
const BRIDGE_DEMO_COLUMNS := [63, 64]
## Alavanca da estação da Estrada viva.
const ESTRADA_SEASON_SWITCH := Vector2i(66, 9)
## Árvores da demonstração "Estrada viva": [porte do TreeLayer, base em células].
const ESTRADA_TREES := [["g1", Vector2(70, 11.2)], ["m", Vector2(70.2, 16.6)], ["p", Vector2(68, 11.2)]]
const WATER_FILL := preload("res://assets/tilesets/agua_rasa_miolo.png")
## Ala leste 2, linha 20: coreto (3x2 células, pé no meio), poste, poço, quadro de avisos e o interruptor
## de noite (só na Debug Room, para conferir as luzes do coreto e do poste).
const CORETO_DEMO := Vector2i(59, 20)
const POSTE_DEMO := Vector2i(62, 20)
const POCO_DEMO := Vector2i(64, 20)
const QUADRO_DEMO := Vector2i(66, 20)
const NIGHT_SWITCH := Vector2i(69, 20)
## Clima das janelas da sala (WindowView): do dia → sol → nublado → chuva → tempestade → neve → geada.
const WINDOW_WEATHER_SWITCH := Vector2i(71, 20)
const WINDOW_WEATHERS: Array[String] = ["", "sol", "nublado", "chuva", "tempestade", "neve", "geada"]
## Bancada de piso (x = 73..86): o mesmo canto da praça da vila (grama, borda e pedras, células 10..16
## x 20..26 das camadas Grama e Caminho) na arte atual e na 2x nova (caminho_32_2x.png/grama_32_2x.png),
## com coreto, chafariz, poço e poste em cima, para aprovar o chão antes de refazer o resto.
const PISO_FROM := Vector2i(10, 20)
const PISO_SIZE := Vector2i(7, 7)
const PISO_PANELS := [Vector2i(73, 4), Vector2i(80, 4)]
## Ala da lavoura nova (x = 89..107): as 12 culturas novas em 3 colunas x 4 linhas (estágios lado a lado,
## raiz no chão) e, embaixo, a trepadeira bloqueando, geada x palha e as três máquinas novas (alternáveis).
const LAVOURA_CROPS: Array[String] = ["lettuce", "green_bean", "chili", "passion_fruit", "pineapple", "okra",
	"peanut", "cassava", "garlic", "broccoli", "cauliflower", "winter_strawberry"]
const LAVOURA_FROM := Vector2i(90, 5)
const LAVOURA_STEP := Vector2i(6, 3)
const LAVOURA_COLUMNS := 3
const TRELLIS_DEMO := Vector2i(90, 19)
const FROST_DEMO := Vector2i(94, 19)
const MULCH_DEMO := Vector2i(97, 19)
## Palha na terra arada: célula sem palha e duas cobertas lado a lado (emenda entre vizinhas).
const MULCH_STRIP := Vector2i(90, 21)
## Ícones dos produtos e pratos da lavoura nova (mais a palha), um por célula.
const LAVOURA_ICONS: Array[String] = ["molho_de_pimenta", "suco_de_abacaxi", "suco_de_maracuja", "farinha_de_mandioca",
	"pacoca", "tempero_pronto", "salada_verde", "feijao_tropeiro", "quiabo_refogado", "mousse_de_maracuja",
	"brocolis_gratinado", "pe_de_moleque", "pirao_de_peixe", "mulch"]
const LAVOURA_ICONS_FROM := Vector2i(95, 21)
## Terra arada da lavoura (mesmo tile do SoilVisual: terra_fertil.png, atlas 2,1).
const SOIL_TEXTURE := preload("res://assets/tilesets/terra_fertil.png")
const LAVOURA_MACHINES: Array[String] = ["juicer", "flour_oven", "mortar"]
const LAVOURA_MACHINES_FROM := Vector2i(101, 19)
## Ala dos moradores (x = 110..123): retrato + andando nas 4 direções (baixo, esquerda, direita,
## cima), parada/passo alternando, cada um na escala do jogo. 2 colunas x 5 linhas.
const VITRINE_FROM := Vector2i(111, 5)
const VITRINE_STEP := Vector2i(7, 3)
const VITRINE_COLUMNS := 2
## Ordem das linhas da folha dos moradores: baixo, esquerda, direita, cima.
const VITRINE_DIRECTIONS: Array[String] = ["baixo", "esq.", "dir.", "cima"]
## Troca parada/passo a cada tanto (mesmo ritmo da caminhada no jogo).
const VITRINE_STEP_TIME := 0.25
## Ala das casas e da vila (x = 126..146): miniaturas dos fundos novos (casa do Tião, casa da Cida,
## estufa — as salas de verdade estão nos mapas), barracas da feira alternando rasgada/reformada,
## canteiro e cerca vertical 2x, a TV com os seis estados e a Rosa normal × roupa de praia.
const CASAS_PREVIEWS: Array[Array] = [["Casa do Tião", "res://assets/interior/fundo_casa_tiao_v3_2x.png", Vector2i(127, 3)],
	["Casa da Cida", "res://assets/interior/fundo_casa_cida_v3_2x.png", Vector2i(132, 3)],
	["Estufa", "res://assets/interior/estufa_fundo_2x.png", Vector2i(137, 3)]]
const CASAS_PREVIEW_SCALE := 0.14
const BARRACAS_DEMO: Array[Vector2i] = [Vector2i(129, 12), Vector2i(133, 12)]
const BARRACAS_SWITCH := Vector2i(136, 12)
const CANTEIRO_DEMO := Vector2i(127, 17)
## Cerca vertical: três trechos empilhados (base de cada um no chão da célula, como na fazenda).
## Cerca que se liga (29/11): um pedaço com reta, curva, ponta, "T" e "X", mais um solto ao lado.
const FENCE_DEMO: Array[Vector2i] = [Vector2i(129, 14), Vector2i(130, 14), Vector2i(131, 14), Vector2i(132, 14), Vector2i(133, 14),
	Vector2i(129, 15), Vector2i(130, 15), Vector2i(131, 15), Vector2i(133, 15),
	Vector2i(129, 16), Vector2i(130, 16), Vector2i(131, 16), Vector2i(133, 16), Vector2i(135, 14)]
const TV_DEMO := Vector2i(134, 17)
const TV_STATES: Array[String] = ["desligada", "chiado", "menu", "Vale Vivo", "Cozinha do Vale", "Dicas da Roça"]
const ROSA_DEMO_FROM := Vector2i(127, 21)
const ROSA_SWITCH := Vector2i(142, 21)
## Móveis novos das casas (Codex, 27/11; camas de lado e vasos da Helena na 2ª linha), na escala 0,5 do HomeMap e com a base no pé da célula:
## Tião à esquerda, Cida à direita; os dois tapetes no chão, sem colisão, perto da TV.
const MOVEIS_DEMO: Array[Array] = [["cabideiro_chapeu", Vector2i(127, 9)], ["cadeira_balanco", Vector2i(128, 9)],
	["radio_mesinha", Vector2i(129, 9)], ["cadeira_simples", Vector2i(130, 9)], ["cama_lina", Vector2i(131, 9)],
	["lampiao_banquinho", Vector2i(132, 9)], ["cesto_lenha", Vector2i(133, 9)], ["mesa_cozinha_cida", Vector2i(135, 9)],
	["cadeira_cozinha_cida", Vector2i(137, 9)], ["guarda_louca_cida", Vector2i(139, 9)], ["filtro_barro", Vector2i(141, 9)],
	["cama_helena", Vector2i(143, 9)], ["vaso_margaridas", Vector2i(145, 9)], ["vaso_flores_rosas", Vector2i(146, 9)],
	["cama_lado", Vector2i(127, 11)], ["cama_lina_lado", Vector2i(140, 11)], ["cama_helena_lado", Vector2i(143, 11)],
	["vaso_flores_amarelas", Vector2i(146, 11)], ["sofa_cida_frente", Vector2i(137, 11)],
	["cadeira_simples_costas", Vector2i(139, 13)], ["cadeira_cozinha_cida_costas", Vector2i(140, 13)],
	["pia_bancada_cida_frente", Vector2i(142, 13)], ["bancada_canto_cida_frente", Vector2i(144, 13)],
	["criado_mudo_frente", Vector2i(145, 13)], ["maquina_costura_cida_frente", Vector2i(146, 13)],
	["guarda_roupa_frente", Vector2i(138, 15)], ["mesa_centro_cida", Vector2i(137, 13)]]
const TAPETES_DEMO: Array[Array] = [["tapete_trancado", Vector2i(140, 15)], ["tapete_retalhos_cida", Vector2i(144, 15)]]
const GOLEM_CENTER := Vector2i(32, 12)
const GOLEM_RADIUS := 80.0
## Pixels por segundo na volta e quadros de passo por segundo.
const GOLEM_SPEED := 36.0
const GOLEM_STEPS_PER_SECOND := 5.0
## Ciclo de passos: passo 1, parado, passo 2, parado (colunas da folha).
const GOLEM_WALK_CYCLE := [1, 0, 2, 0]

var map: GameMap
var machine_sprites := {}
var machine_states := {}
var machine_labels := {}
var artisan_demos := {}
var animal_demos := {}
## Moradores andando na vitrine (DebugRoom._process troca parada/passo).
var vitrine_walkers: Array[Sprite2D] = []
var animal_demo_clock := 0.0
var place_demos := {}
var toggle_demos := {}
var village_demos := {}
var fountain_clock := 0.0
var bridge_demo: Sprite2D
var floor_demos: Array[Node2D] = []
var floor_hd_ready := false
## Golem de amostra (desenho só): nó, sprite, ângulo da volta e relógio dos passos.
var golem_node: Node2D
var golem_sprite: Sprite2D
var golem_angle := 0.0
var golem_clock := 0.0
var golem_paused := false


static func attach(target: GameMap) -> DebugRoom:
	if String(target.map_id) != MAP_ID:
		return null
	var room := DebugRoom.new()
	room.name = "DebugRoom"
	room.map = target
	target.add_child(room)
	return room


func _ready() -> void:
	_build_stations()
	_build_crops()
	_build_flowers_2x()
	_build_lavoura_nova()
	_build_vitrine_moradores()
	_build_casas_e_vila()
	_build_places_2x()
	_build_wing_2x()
	_build_estrada_viva()
	_build_village_2x()
	_build_floor_bench()
	_build_people_and_things()
	_build_golem()
	_build_ui_samples()
	_build_pet_samples()


## Amostras locais: não consomem recursos nem alteram GameState.factory.
func _process(delta: float) -> void:
	animal_demo_clock += delta
	var step := int(animal_demo_clock / VITRINE_STEP_TIME) % 2
	for walker: Sprite2D in vitrine_walkers:
		walker.frame_coords = Vector2i(step, walker.frame_coords.y)
	for demo: Dictionary in animal_demos.values():
		var art: Sprite2D = demo["sprite"]
		art.frame = AnimalVisual.walk_frame(demo["kind"], animal_demo_clock) if demo["walking"] else 0
	for cell: Vector2i in machine_sprites:
		FactoryLayer._update_sprite(machine_sprites[cell], machine_states[cell], delta)
	for demo: Dictionary in artisan_demos.values():
		ArtisanVisual.update(demo["sprite"], demo["id"], demo["state"] == 1, delta)
	if not golem_paused:
		step_golem(delta)
	fountain_clock += delta
	if toggle_demos.has(FOUNTAIN_DEMO):
		ValleyRestoration.step_fountain(toggle_demos[FOUNTAIN_DEMO]["node"], fountain_clock)


## Centro da volta do golem (coordenadas deste nó).
func golem_center() -> Vector2:
	return map.cell_to_world(GOLEM_CENTER) - global_position + Vector2(0, 12)


## Avança o golem na volta (sentido horário na tela) e escolhe direção e quadro de passo.
func step_golem(delta: float) -> void:
	if golem_node == null:
		return
	golem_angle = fposmod(golem_angle + GOLEM_SPEED / GOLEM_RADIUS * delta, TAU)
	golem_clock += delta
	golem_node.position = golem_center() + Vector2(cos(golem_angle), sin(golem_angle)) * GOLEM_RADIUS
	# Tangente da volta: para onde ele está andando agora.
	var heading := Vector2(-sin(golem_angle), cos(golem_angle))
	var dir := 0
	if absf(heading.x) >= absf(heading.y):
		dir = 0 if heading.x > 0 else 2
	else:
		dir = 1 if heading.y > 0 else 3
	var column: int = GOLEM_WALK_CYCLE[int(golem_clock * GOLEM_STEPS_PER_SECOND) % GOLEM_WALK_CYCLE.size()]
	golem_sprite.frame_coords = Vector2i(column, GolemLayer.ROW_FOR_DIR[dir])


## Usar no centro da volta: pausa ou volta a andar (para olhar um quadro com calma).
func toggle_golem() -> String:
	golem_paused = not golem_paused
	return "Golem: %s (teste)." % ("parado" if golem_paused else "andando")


func _build_golem() -> void:
	golem_node = Node2D.new()
	golem_node.name = "GolemCirculo"
	golem_node.y_sort_enabled = true
	var art := Node2D.new()
	art.name = "Art"
	art.scale = GolemLayer.ART_SCALE
	golem_node.add_child(art)
	golem_sprite = Sprite2D.new()
	golem_sprite.texture = GolemLayer.SHEET
	golem_sprite.hframes = 4
	golem_sprite.vframes = 4
	golem_sprite.offset = Vector2(0, -GolemLayer.FRAME.y / 2.0)
	art.add_child(golem_sprite)
	golem_node.z_index = 2
	add_child(golem_node)
	# A volta fica livre de obstáculos; o centro é um marco (pedra) que bloqueia e explica.
	var marker := Sprite2D.new()
	marker.texture = ROCKS_SHEET
	marker.hframes = 4
	marker.scale = Vector2(0.25, 0.25)
	marker.position = map.cell_to_world(GOLEM_CENTER) - global_position + Vector2(0, -4)
	marker.set_meta("golem_marker", true)
	add_child(marker)
	map.obstacles.set_cell(GOLEM_CENTER, 0, OBSTACLE_ATLAS)
	_label("Golem: anda em círculo", GOLEM_CENTER, Vector2(0, -GOLEM_RADIUS - 52))
	_label("Usar na pedra: pausa", GOLEM_CENTER, Vector2(0, GOLEM_RADIUS + 18))
	step_golem(0.0)


func golem_hint(cell: Vector2i) -> String:
	return ("Golem: %s (teste)" % ("andar" if golem_paused else "pausar")) if cell == GOLEM_CENTER else ""


func machine_hint(cell: Vector2i) -> String:
	if toggle_demos.has(cell):
		return "%s: alternar (teste)" % toggle_demos[cell]["name"]
	if animal_demos.has(cell):
		return "Animal: alternar parado/caminhada (teste)"
	if artisan_demos.has(cell):
		return "%s: mudar estado (teste)" % GameData.item_name(artisan_demos[cell]["id"])
	if cell == GOLEM_CENTER:
		return golem_hint(cell)
	if not machine_states.has(cell):
		return ""
	var state: Dictionary = machine_states[cell]
	return "%s %s (teste)" % ["Desligar" if FactoryLayer.is_running(state) else "Ligar", GameData.item_name(state["type"])]


func toggle_machine(cell: Vector2i) -> String:
	if DebugTools.enabled() and toggle_demos.has(cell):
		return toggle_demo(cell)
	if DebugTools.enabled() and animal_demos.has(cell):
		animal_demos[cell]["walking"] = not animal_demos[cell]["walking"]
		return "Animal: %s (teste)." % ("caminhando" if animal_demos[cell]["walking"] else "parado")
	if DebugTools.enabled() and artisan_demos.has(cell):
		var demo: Dictionary = artisan_demos[cell]
		demo["state"] = (int(demo["state"]) + 1) % 3
		ArtisanVisual.update(demo["sprite"], demo["id"], demo["state"] == 1, 0.0)
		(demo["bubble"] as Node2D).visible = demo["state"] == 2
		(demo["label"] as Label).text = ["Parada", "Trabalhando", "Pronta"][demo["state"]]
		return "%s: %s (teste)." % [GameData.item_name(demo["id"]), demo["label"].text]
	if DebugTools.enabled() and cell == GOLEM_CENTER:
		return toggle_golem()
	if not DebugTools.enabled() or not machine_states.has(cell):
		return ""
	var state: Dictionary = machine_states[cell]
	var running := not FactoryLayer.is_running(state)
	state["state"] = "working" if running else "idle"
	state["fuel"] = 1 if running else 0
	state["item"] = "copper_ore" if running else ""
	FactoryLayer._update_sprite(machine_sprites[cell], state, 0.0)
	(machine_labels[cell] as Label).text = "Ligada" if running else "Desligada"
	return "%s: %s (teste)." % [GameData.item_name(state["type"]), "ligada" if running else "desligada"]


## Alterna o estado de uma amostra local (tigela vazia/cheia, chafariz seco/jorrando). Não toca no save.
func toggle_demo(cell: Vector2i) -> String:
	var demo: Dictionary = toggle_demos[cell]
	if demo["kind"] == "window_weather":
		demo["index"] = (int(demo["index"]) + 1) % WINDOW_WEATHERS.size()
		_apply_demo(demo)
		return "Janelas: %s (teste)." % demo["states"][demo["index"]]
	if demo["kind"] == "tv":
		demo["index"] = (int(demo["index"]) + 1) % TV_STATES.size()
		_apply_demo(demo)
		return "TV: %s." % TV_STATES[demo["index"]]
	if demo["kind"] == "estrada_estacao":
		demo["index"] = (int(demo["index"]) + 1) % SeasonShowcase.SEASONS.size()
		_apply_demo(demo)
		return "Estrada viva: %s (teste)." % demo["states"][demo["index"]]
	if demo["kind"] == "estacoes":
		open_season_showcase()
		return "Vitrine das estações: ←/→ página, 1–4 estação, Esc fecha."
	if demo["kind"] == "arte_nova":
		open_codex_showcase()
		return "Arte nova: ←/→ página, ↑/↓ seção, 1–4 estação, N noite, Esc fecha."
	demo["on"] = not demo["on"]
	_apply_demo(demo)
	return "%s: %s (teste)." % [demo["name"], demo["states"][1 if demo["on"] else 0]]


func _apply_demo(demo: Dictionary) -> void:
	if demo["kind"] == "fountain":
		ValleyRestoration.set_fountain(demo["node"], demo["on"])
	elif demo["kind"] == "coreto":
		ValleyRestoration.set_building_art(demo["node"].get_node("Arte"), ValleyRestoration.CORETO_NEW if demo["on"] else ValleyRestoration.CORETO_OLD)
	elif demo["kind"] == "poste":
		ValleyRestoration.set_poste(demo["node"], demo["on"])
	elif demo["kind"] == "night":
		DayNight.debug_night = demo["on"]
	elif demo["kind"] == "window_weather":
		WindowView.debug_weather = WINDOW_WEATHERS[demo["index"]]
		(demo["label"] as Label).text = "Janelas — %s" % demo["states"][demo["index"]]
		return
	elif demo["kind"] == "estrada_estacao":
		_set_estrada_season(demo["holders"], SeasonShowcase.SEASONS[demo["index"]])
		(demo["label"] as Label).text = "Estação — %s" % demo["states"][demo["index"]]
		return
	elif demo["kind"] == "tv":
		var tv := demo["node"] as TvSet
		tv._show(int(demo["index"]) as TvSet.Screen)
		# Chiado parado (no jogo ele dura STATIC_TIME e passa à tela seguinte).
		tv._static_left = INF if tv.screen == TvSet.Screen.STATIC else 0.0
		tv._after_static = TvSet.Screen.STATIC
		(demo["label"] as Label).text = "TV — %s" % TV_STATES[demo["index"]]
		return
	elif demo["kind"] == "barracas":
		for index in BARRACAS_DEMO.size():
			ValleyRestoration.set_barraca(demo["node"].get_child(index), index, demo["on"])
	elif demo["kind"] == "sprinkler":
		SprinklerVisual.set_running(demo["node"], demo["on"])
	elif demo["kind"] == "menu_fundo":
		(demo["node"] as MenuBackdrop).animate = demo["on"]
		if demo["on"]:
			(demo["node"] as MenuBackdrop).spawn_flock_now()
	elif demo["kind"] == "rosa_praia":
		GameState.set_npc_outfit("rosa", "praia" if demo["on"] else "")
		for walker: Sprite2D in vitrine_walkers:
			if walker.get_meta("vitrine_npc") == "rosa" and not walker.has_meta("outfit_fixed"):
				walker.texture = GameData.get_npc("rosa").current_sheet()
	else:
		(demo["node"].get_node("Arte") as Sprite2D).frame = 1 if demo["on"] else 0
	(demo["label"] as Label).text = "%s — %s" % [demo["name"], demo["states"][1 if demo["on"] else 0]]
	# Luzes do coreto reformado e do poste aceso, como na vila (sempre ligadas aqui; mais visíveis à noite).
	for light: PointLight2D in demo.get("lights", []):
		light.visible = demo["on"]


## Sprite com a base no fundo da célula de baixo à esquerda (como os móveis do build_interiors).
func _place(texture: Texture2D, bottom_left: Vector2i, parent: Node) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	var tile := Vector2(map.ground.tile_set.tile_size)
	sprite.position = map.ground.map_to_local(bottom_left) + Vector2(-tile.x / 2, tile.y / 2)
	sprite.offset = Vector2(0, -texture.get_height())
	parent.add_child(sprite)
	return sprite


func _label(text: String, cell: Vector2i, offset := Vector2(0, -26)) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 7)
	label.add_theme_constant_override("outline_size", 3)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.position = map.cell_to_world(cell) - global_position + offset - Vector2(30, 0)
	label.size = Vector2(60, 10)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.z_index = 30
	add_child(label)
	return label


func _build_stations() -> void:
	for spec: Array in STATIONS:
		var it := Interactable.new()
		it.name = String(spec[0]).replace(" ", "")
		it.kind = spec[1]
		it.display_name = spec[0]
		it.cells.assign(spec[3])
		var cells: Array = spec[3]
		var bottom_left := Vector2i(cells.map(func(c: Vector2i) -> int: return c.x).min(), cells.map(func(c: Vector2i) -> int: return c.y).max())
		var sprite := _place(load(spec[2]) as Texture2D, bottom_left, it)
		if it.kind in [Interactable.Kind.STOVE, Interactable.Kind.SHOP, Interactable.Kind.CHEST, Interactable.Kind.DEBUG_ITEMS, Interactable.Kind.BED, Interactable.Kind.WORKBENCH]:
			sprite.scale = HouseExtras.ART_SCALE
		elif it.kind == Interactable.Kind.FEEDER:
			sprite.hframes = 2
		if String(spec[2]).begins_with("res://assets/buildings/"):
			GroundArt.upgrade(sprite) # caixa de envio 2x (29/11) e o que mais ganhar X_2x.png
		map.add_interactable(it)
		for cell: Vector2i in cells:
			map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		_label(spec[0], cells[0], Vector2(0, 8))


## Cada cultura numa coluna: do estágio 0 (em cima) ao maduro (embaixo), com o nome no topo.
func _build_crops() -> void:
	var column := 0
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		if GameData.HONEY_FLOWERS.has(crop_id) or LAVOURA_CROPS.has(crop_id):
			continue # flores na ala leste (_build_flowers_2x), lavoura nova na ala dela
		var x := CROPS_ORIGIN.x + column * CROPS_STEP
		_label(crop.display_name, Vector2i(x, CROPS_ORIGIN.y), Vector2(0, -22))
		for stage in crop.stage_count:
			var sprite := Sprite2D.new()
			var at := map.cell_to_world(Vector2i(x, CROPS_ORIGIN.y)) - global_position + Vector2(0, stage * 18)
			if crop.stages_texture_2x != null:
				# Já redesenhada em 2x (cenoura, 30/11): mesma geometria do campo, um estágio por
				# célula, raiz no chão.
				crop.setup_sprite(sprite, map.cell_to_world(Vector2i(x, CROPS_ORIGIN.y + stage)) - global_position)
			else:
				sprite.texture = crop.stages_texture
				sprite.hframes = crop.stage_count
				sprite.position = at
			sprite.frame = stage
			sprite.set_meta("crop_id", crop_id)
			add_child(sprite)
		column += 1


## Culturas com arte 2x (flores): uma linha por espécie, os quatro estágios lado a lado com a mesma
## geometria do campo (CropDefinition.setup_sprite: escala 0.5, raiz no chão da célula).
func _build_flowers_2x() -> void:
	_label("Flores 2x", FLOWERS_2X_FROM + Vector2i(3, -2), Vector2(0, -4))
	var row := 0
	for crop_id: String in GameData.HONEY_FLOWERS:
		var crop := GameData.get_crop(crop_id)
		var y := FLOWERS_2X_FROM.y + row * FLOWERS_2X_STEP.y
		_label(crop.display_name, Vector2i(FLOWERS_2X_FROM.x - 2, y), Vector2(0, 2))
		for stage in crop.stage_count:
			var cell := Vector2i(FLOWERS_2X_FROM.x + stage * FLOWERS_2X_STEP.x, y)
			var sprite := Sprite2D.new()
			crop.setup_sprite(sprite, map.cell_to_world(cell) - global_position)
			sprite.frame = stage
			sprite.set_meta("crop_id", crop_id)
			add_child(sprite)
		row += 1


## Objeto da bancada posto como na fazenda (arte 2x em escala 0.5); as máquinas artesanais viram
## demonstração alternável (parada → trabalhando → pronta) por Usar.
func _place_object(item_id: String, cell: Vector2i) -> Sprite2D:
	var thing := _place(GameData.PLACED_TEXTURES[item_id], cell, self)
	if GameData.PLACED_HD.has(item_id) or ArtisanVisual.supports(item_id):
		thing.scale = Vector2(0.5, 0.5)
	if ArtisanVisual.supports(item_id):
		ArtisanVisual.update(thing, item_id, false, 0.0)
		var bubble := ReadySparkle.new()
		bubble.visible = false
		thing.add_child(bubble)
		ArtisanVisual.place_product(bubble, thing, item_id) # pronta: brilhinhos na boca da máquina
		artisan_demos[cell] = {"id": item_id, "sprite": thing, "state": 0, "bubble": bubble, "label": _label("Parada", cell, Vector2(0, 17))}
	thing.set_meta("placeable", item_id)
	map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
	if item_id == GameData.SPRINKLER:
		# Irrigador 2x (05/12): Usar liga e desliga os jatos (no jogo, só de manhã, sem chuva).
		toggle_demos[cell] = {"kind": "sprinkler", "node": thing, "on": true, "name": "Irrigador", "states": ["parado", "regando"],
			"label": _label("", cell, Vector2(0, 17))}
		_apply_demo(toggle_demos[cell])
	return thing


## Terra arada da lavoura numa célula (por baixo da palha e da planta).
func _soil_demo(cell: Vector2i) -> void:
	var soil := Sprite2D.new()
	var region := AtlasTexture.new()
	region.atlas = SOIL_TEXTURE
	region.region = Rect2(64, 32, 32, 32)
	soil.texture = region
	soil.position = map.cell_to_world(cell) - global_position
	soil.set_meta("soil_demo", true)
	add_child(soil)


## Planta 2x madura (ou no estágio pedido) numa célula, com a geometria do campo.
func _crop_demo(crop_id: String, cell: Vector2i, stage := -1) -> Sprite2D:
	var crop := GameData.get_crop(crop_id)
	var sprite := Sprite2D.new()
	crop.setup_sprite(sprite, map.cell_to_world(cell) - global_position)
	sprite.frame = crop.stage_count - 1 if stage < 0 else stage
	sprite.set_meta("crop_id", crop_id)
	add_child(sprite)
	return sprite


## Lavoura nova: cada cultura com os quatro estágios lado a lado (nome em cima, e as marcas
## "trepadeira"/"sofre geada"), mais as demonstrações das mecânicas e das máquinas novas.
func _build_lavoura_nova() -> void:
	_label("Lavoura nova", LAVOURA_FROM + Vector2i(7, -3), Vector2(0, 4))
	for index in LAVOURA_CROPS.size():
		var crop_id := LAVOURA_CROPS[index]
		var crop := GameData.get_crop(crop_id)
		var origin := LAVOURA_FROM + Vector2i(index % LAVOURA_COLUMNS * LAVOURA_STEP.x, index / LAVOURA_COLUMNS * LAVOURA_STEP.y)
		var tags := PackedStringArray()
		if crop.trellis:
			tags.append("trepadeira")
		if not crop.frost_hardy:
			tags.append("geada")
		var title := crop.display_name if tags.is_empty() else "%s (%s)" % [crop.display_name, ", ".join(tags)]
		_label(title, origin + Vector2i(1, 0), Vector2(16, -40))
		for stage in crop.stage_count:
			_crop_demo(crop_id, origin + Vector2i(stage, 0), stage)
	# Trepadeira madura: a célula fica bloqueada como na lavoura.
	_crop_demo("green_bean", TRELLIS_DEMO).set_meta("mechanic_demo", true)
	map.obstacles.set_cell(TRELLIS_DEMO, 0, OBSTACLE_ATLAS)
	_label("Trepadeira: bloqueia", TRELLIS_DEMO, Vector2(0, 17))
	# Geada: sem palha a planta fica azulada; com palha, normal (as duas na terra arada).
	_soil_demo(FROST_DEMO)
	_soil_demo(MULCH_DEMO)
	var frosted := _crop_demo("winter_strawberry", FROST_DEMO)
	frosted.self_modulate = FarmingController.FROST_TINT
	frosted.set_meta("mechanic_demo", true)
	_label("Geada sem palha", FROST_DEMO, Vector2(0, 17))
	var straw := Sprite2D.new()
	straw.name = "PalhaDemo"
	straw.texture = FarmingController.MULCH_TEXTURE
	straw.scale = Vector2(0.5, 0.5)
	straw.position = map.cell_to_world(MULCH_DEMO) - global_position
	straw.set_meta("mulch_demo", true)
	add_child(straw)
	# Faixa da palha: terra sem palha | duas células cobertas vizinhas.
	for step in 3:
		var cell := MULCH_STRIP + Vector2i(step, 0)
		_soil_demo(cell)
		if step > 0:
			var cover := Sprite2D.new()
			cover.texture = FarmingController.MULCH_TEXTURE
			cover.scale = Vector2(0.5, 0.5)
			cover.position = map.cell_to_world(cell) - global_position
			cover.set_meta("mulch_demo", true)
			add_child(cover)
	_label("Terra | com palha", MULCH_STRIP + Vector2i(1, 0), Vector2(0, 17))
	# Ícones dos produtos, pratos e da palha.
	for index in LAVOURA_ICONS.size():
		var cell := LAVOURA_ICONS_FROM + Vector2i(index, 0)
		var icon := Sprite2D.new()
		icon.texture = GameData.get_item(LAVOURA_ICONS[index]).icon
		icon.position = map.cell_to_world(cell) - global_position
		icon.set_meta("item_icon", LAVOURA_ICONS[index])
		add_child(icon)
	_label("Produtos, pratos e palha", LAVOURA_ICONS_FROM + Vector2i(6, 0), Vector2(16, 17))
	_crop_demo("winter_strawberry", MULCH_DEMO).set_meta("mechanic_demo", true)
	_label("Com palha: protegida", MULCH_DEMO, Vector2(0, 17))
	for index in LAVOURA_MACHINES.size():
		var cell := LAVOURA_MACHINES_FROM + Vector2i(index * 3, 0)
		_place_object(LAVOURA_MACHINES[index], cell)
		_label(GameData.item_name(LAVOURA_MACHINES[index]), cell, Vector2(0, -56))
		# Ícone da mochila ao lado da máquina posta.
		var icon := Sprite2D.new()
		icon.texture = GameData.get_item(LAVOURA_MACHINES[index]).icon
		icon.position = map.cell_to_world(cell + Vector2i.RIGHT) - global_position + Vector2(0, -8)
		icon.set_meta("machine_icon", LAVOURA_MACHINES[index])
		add_child(icon)


## Vitrine dos moradores: retrato e as quatro direções andando (parada/passo), na escala do jogo.
func _build_vitrine_moradores() -> void:
	_label("Moradores: retrato e caminhada", VITRINE_FROM + Vector2i(6, -3), Vector2(0, 4))
	var index := 0
	for npc_id: String in GameData.NPCS:
		var definition := GameData.get_npc(npc_id)
		var origin := VITRINE_FROM + Vector2i(index % VITRINE_COLUMNS * VITRINE_STEP.x, index / VITRINE_COLUMNS * VITRINE_STEP.y)
		var portrait := Sprite2D.new()
		portrait.texture = GameData.npc_portrait(npc_id)
		portrait.position = map.cell_to_world(origin) - global_position + Vector2(0, -12)
		portrait.set_meta("vitrine_portrait", npc_id)
		add_child(portrait)
		_label(definition.display_name, origin, Vector2(0, 8))
		for direction in VITRINE_DIRECTIONS.size():
			var walker := Sprite2D.new()
			walker.texture = definition.current_sheet()
			walker.hframes = 2
			walker.vframes = 4
			walker.frame_coords = Vector2i(0, direction)
			walker.scale = Vector2.ONE * definition.sprite_scale
			# Mesma montagem da cena do morador (Sprite2D a 18 px acima do centro da célula).
			walker.position = map.cell_to_world(origin + Vector2i(1 + direction, 0)) - global_position + Vector2(0, -18)
			walker.set_meta("vitrine_npc", npc_id)
			add_child(walker)
			vitrine_walkers.append(walker)
		index += 1


## Móveis novos das casas: mesmo tamanho e base do HomeMap; os em pé bloqueiam a célula, os tapetes não.
## Chão da mina 2x (Codex, 29/11): a mesma grade de 32 px do jogo, desenhada pela folha 2x com o
## shader hd_atlas. Linha de cima: chão (5 variações), rocha e rocha dura; de baixo: veios e jazidas.
const MINA_DEMO_FROM := Vector2i(127, 23)
const MINA_DEMO_TILES: Array[Array] = [[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(4, 1)],
	[Vector2i(0, 2), Vector2i(2, 2), Vector2i(5, 2), Vector2i(8, 2), Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3)]]


## Pose de erguer o item (Item Up, 29/11) nas 4 direções, repetindo, com o ícone por cima como no jogo.
const LEVANTAR_DEMO_FROM := Vector2i(142, 24)


func _build_levantar_item() -> void:
	for row in 4:
		var cell := LEVANTAR_DEMO_FROM + Vector2i(row, 0)
		var body := Sprite2D.new()
		body.name = "LevantarItem%d" % row
		body.texture = PlayerMotions.RAISE
		body.hframes = 3
		body.vframes = 4
		body.frame_coords = Vector2i(0, row)
		body.centered = false
		body.scale = Vector2(0.5, 0.5)
		body.offset = Vector2(-56, -98)
		body.position = map.cell_to_world(cell) - global_position + Vector2(0, 16)
		body.set_meta("levantar_demo", row)
		add_child(body)
		var icon := Sprite2D.new()
		icon.texture = GameData.item_icon("potato")
		icon.position = Vector2(0, ItemUp.HEAD_Y) / body.scale
		icon.scale = Vector2.ONE * (ItemUp.ICON_SIZE / maxf(icon.texture.get_width(), icon.texture.get_height())) / body.scale.x
		body.add_child(icon)
		var loop := body.create_tween().set_loops()
		loop.tween_callback(func() -> void:
			body.frame_coords.x = 0
			icon.visible = false)
		loop.tween_interval(0.3)
		loop.tween_callback(func() -> void: body.frame_coords.x = 1)
		loop.tween_interval(0.12)
		loop.tween_callback(func() -> void:
			body.frame_coords.x = 2
			icon.visible = true)
		loop.tween_interval(0.9)
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
	_label("Erguer item", LEVANTAR_DEMO_FROM + Vector2i(1, 0), Vector2(16, 14))


## Vitrine da interface tradicional (06/12): botões de madeira e verdes nos 4 estados, o contorno de
## foco, um painel largo e um alto de pergaminho com texto longo. Fica em (115..125, 19..22).
const INTERFACE_DEMO_FROM := Vector2i(115, 19)
const INTERFACE_STATES := [["normal", "Normal"], ["realce", "Realce"], ["pressionado", "Apertado"], ["desativado", "Desativado"]]


func _build_interface_tradicional() -> void:
	var origin := map.cell_to_world(INTERFACE_DEMO_FROM) - global_position - Vector2(16, 16)
	var root := Control.new()
	root.name = "InterfaceTradicional"
	root.position = origin
	root.theme = UiFont.theme()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_meta("interface_demo", true)
	add_child(root)
	var y := 0.0
	for kind: String in ["madeira", "verdes"]:
		var x := 0.0
		for state: Array in INTERFACE_STATES:
			var button := Button.new()
			button.text = state[1]
			button.focus_mode = Control.FOCUS_NONE
			button.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_theme_font_size_override("font_size", 7)
			if kind == "verdes":
				UiSkin.primary(button)
			else:
				UiSkin.secondary(button)
			if state[0] == "desativado":
				button.disabled = true
			else:
				button.add_theme_stylebox_override("normal", UiSkin.button_style(kind, state[0]))
				if kind == "madeira" and state[0] == "pressionado":
					button.add_theme_color_override("font_color", UiSkin.CREAM) # como no aperto real
			button.position = Vector2(x, y)
			button.set_deferred("size", Vector2(66, 20)) # depois do tema resolvido (o mínimo cai de 95x31 para 58x22)
			button.set_meta("interface_state", kind + "_" + String(state[0]))
			root.add_child(button)
			x += 70.0
		y += 24.0
	# Foco de teclado/controle: contorno claro por cima do botão (separado do realce).
	var focused := Button.new()
	focused.text = "Foco"
	focused.focus_mode = Control.FOCUS_NONE
	focused.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focused.add_theme_font_size_override("font_size", 7)
	UiSkin.secondary(focused)
	focused.position = Vector2(0, y)
	focused.set_deferred("size", Vector2(66, 20))
	root.add_child(focused)
	var ring := Panel.new()
	ring.add_theme_stylebox_override("panel", UiSkin.focus_style())
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.position = focused.position
	ring.size = Vector2(66, 20)
	ring.set_meta("interface_state", "foco")
	root.add_child(ring)
	# Painel largo (texto longo quebrando linha) e painel alto.
	var wide := PanelContainer.new()
	UiSkin.dress_panel(wide)
	wide.position = Vector2(70, y)
	wide.custom_minimum_size = Vector2(206, 0)
	wide.set_meta("interface_state", "painel_largo")
	var text := Label.new()
	text.text = "Painel de pergaminho: o texto longo quebra a linha e a moldura acompanha o tamanho."
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(176, 0)
	text.add_theme_font_size_override("font_size", 7)
	wide.add_child(text)
	root.add_child(wide)
	var tall := PanelContainer.new()
	UiSkin.dress_panel(tall)
	tall.position = Vector2(284, 0)
	tall.custom_minimum_size = Vector2(54, 96)
	tall.set_meta("interface_state", "painel_alto")
	var tall_text := Label.new()
	tall_text.text = "Alto"
	tall_text.add_theme_font_size_override("font_size", 7)
	tall.add_child(tall_text)
	root.add_child(tall)
	for dx in 11:
		for dy in 4:
			map.obstacles.set_cell(INTERFACE_DEMO_FROM + Vector2i(dx, dy), 0, OBSTACLE_ATLAS)
	_label("Interface tradicional (botões, foco e painéis)", INTERFACE_DEMO_FROM + Vector2i(5, 0), Vector2(0, -26))


## Vitrine das peças 2x de 03-04/12: entrada da mina (ainda sem lugar no jogo), escadas, porta do
## paredão, e folhas e borboleta (no tamanho do jogo e ampliadas).
## Menu principal v2 (06/12): fundo do menu em miniatura (paisagem, nuvens, pássaros e tufos com brisa),
## o logo e o calendário do cartão do save; a alavanca alterna parado/brisa (movimento reduzido).
const MENU_DEMO_FROM := Vector2i(141, 3)
const MENU_DEMO_SIZE := Vector2(176, 99)
const MENU_SWITCH := Vector2i(146, 7)
## Alavanca da vitrine "Estações" (11/12): abre a tela com toda a arte sazonal (SeasonShowcase).
const SEASON_SWITCH := Vector2i(140, 7)
## Alavanca da vitrine "Arte nova" (19/12): a entrega grande do Codex (CodexShowcase).
const CODEX_SWITCH := Vector2i(143, 7)


func _build_season_lever() -> void:
	_add_toggle([SEASON_SWITCH], {"kind": "estacoes", "name": "Vitrine das estações", "states": ["fechada", "aberta"]}, Vector2(0, 12))
	map.obstacles.set_cell(SEASON_SWITCH, 0, OBSTACLE_ATLAS)
	(toggle_demos[SEASON_SWITCH]["label"] as Label).text = "Estações"
	_add_toggle([CODEX_SWITCH], {"kind": "arte_nova", "name": "Vitrine da arte nova", "states": ["fechada", "aberta"]}, Vector2(0, 12))
	map.obstacles.set_cell(CODEX_SWITCH, 0, OBSTACLE_ATLAS)
	(toggle_demos[CODEX_SWITCH]["label"] as Label).text = "Arte nova"


## Abre a vitrine da arte nova do Codex (pausa o jogo até fechar).
func open_codex_showcase() -> CodexShowcase:
	var showcase := CodexShowcase.new()
	showcase.name = "VitrineArteNova"
	add_child(showcase)
	showcase.open()
	return showcase


## Abre a vitrine das estações (pausa o jogo até fechar).
func open_season_showcase() -> SeasonShowcase:
	var showcase := SeasonShowcase.new()
	showcase.name = "VitrineEstacoes"
	add_child(showcase)
	showcase.open()
	return showcase


func _build_menu_v2() -> void:
	var origin := map.cell_to_world(MENU_DEMO_FROM) - global_position - Vector2(16, 16)
	var root := Control.new()
	root.name = "MenuV2"
	root.position = origin
	root.theme = UiFont.theme()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_meta("menu_demo", true)
	add_child(root)
	var backdrop := MenuBackdrop.new()
	backdrop.name = "FundoMenu"
	backdrop.size = MENU_DEMO_SIZE
	root.add_child(backdrop)
	var frame := Panel.new()
	var border := StyleBoxFlat.new()
	border.draw_center = false
	border.border_color = UiSkin.SLOT_BORDER
	border.set_border_width_all(2)
	frame.add_theme_stylebox_override("panel", border)
	frame.position = Vector2(-2, -2)
	frame.size = MENU_DEMO_SIZE + Vector2(4, 4)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(frame)
	var logo := TextureRect.new()
	logo.name = "Logo"
	logo.texture = load(MenuBackdrop.DIR + "logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	logo.position = Vector2(0, MENU_DEMO_SIZE.y + 6)
	logo.size = Vector2(100, 35)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(logo)
	var calendar := TextureRect.new()
	calendar.name = "Calendario"
	calendar.texture = load(MenuBackdrop.DIR + "calendario.png")
	calendar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	calendar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	calendar.position = Vector2(108, MENU_DEMO_SIZE.y + 10)
	calendar.size = Vector2(26, 26)
	calendar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(calendar)
	var number := Label.new()
	number.text = "12"
	number.add_theme_font_size_override("font_size", 11)
	number.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.set_anchors_preset(Control.PRESET_FULL_RECT)
	number.offset_top = 6.0
	calendar.add_child(number)
	for dx in 6:
		for dy in 4:
			map.obstacles.set_cell(MENU_DEMO_FROM + Vector2i(dx, dy), 0, OBSTACLE_ATLAS)
	var title := _label("Menu principal v2: fundo, logo e calendário", MENU_DEMO_FROM)
	title.size = Vector2(160, 10)
	title.position = origin + Vector2(MENU_DEMO_SIZE.x / 2.0 - 80.0, MENU_DEMO_SIZE.y + 44)
	_add_toggle([MENU_SWITCH], {"kind": "menu_fundo", "node": backdrop, "name": "Fundo do menu", "states": ["parado", "brisa"]}, Vector2(-10, 12))
	map.obstacles.set_cell(MENU_SWITCH, 0, OBSTACLE_ATLAS)
	toggle_demos[MENU_SWITCH]["on"] = true
	_apply_demo.call_deferred(toggle_demos[MENU_SWITCH])


const MINA_PECAS_BASE_Y := 19
const MINA_PECAS: Array[Array] = [
	["entrada", "res://assets/mine/entrada_mina_2x.png", 137, 0.25, "Entrada 2x"],
	["desce", "res://assets/mine/escada_desce_2x.png", 140, 0.25, "Desce 2x"],
	["sobe", "res://assets/mine/escada_sobe_2x.png", 142, 0.25, "Sobe 2x"],
	["porta", "res://assets/mining/porta_lavrada_2x.png", 144, 0.25, "Porta 2x"],
]


func _build_mina_pecas_2x() -> void:
	for spec: Array in MINA_PECAS:
		var tex := load(spec[1]) as Texture2D
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.centered = false
		sprite.scale = Vector2.ONE * float(spec[3])
		sprite.offset = Vector2(0, -tex.get_height())
		var left := map.cell_to_world(Vector2i(spec[2], MINA_PECAS_BASE_Y)) - global_position + Vector2(-16, 16)
		sprite.position = left
		sprite.set_meta("mina_peca_demo", spec[0])
		add_child(sprite)
		var width := ceili(tex.get_width() * float(spec[3]) / 32.0)
		for dx in width:
			map.obstacles.set_cell(Vector2i(spec[2] + dx, MINA_PECAS_BASE_Y), 0, OBSTACLE_ATLAS)
		_label(spec[4], Vector2i(spec[2], MINA_PECAS_BASE_Y), Vector2(16.0 * (width - 1), 24))
	# Folhas e borboleta: os 2 quadros de cada, no tamanho do jogo (0,5) e ampliados (x4) ao lado.
	var x := 0.0
	for path: String in ["res://assets/fx/folhas_2x.png", "res://assets/fx/borboleta_2x.png"]:
		var tex := load(path) as Texture2D
		for zoom: float in [0.5, 4.0]:
			for frame in 2:
				var fx_sprite := Sprite2D.new()
				fx_sprite.texture = tex
				fx_sprite.hframes = 2
				fx_sprite.frame = frame
				fx_sprite.scale = Vector2.ONE * zoom
				fx_sprite.position = map.cell_to_world(Vector2i(137, 17)) - global_position + Vector2(x, 0)
				fx_sprite.set_meta("fx_demo", path.get_file())
				add_child(fx_sprite)
				x += tex.get_width() / 2.0 * zoom + 6.0
		x += 14.0
	_label("Folhas e borboleta 2x", Vector2i(139, 17), Vector2(0, 30))


func _build_mina_2x() -> void:
	var layer := TileMapLayer.new()
	layer.name = "MinaDemo"
	layer.tile_set = MineMap.mine_tileset()
	layer.collision_enabled = false
	layer.material = GroundArt.hd_atlas_material(MineMap.TILES)
	layer.position = map.cell_to_world(MINA_DEMO_FROM) - global_position - Vector2(16, 16)
	for row in MINA_DEMO_TILES.size():
		for col in (MINA_DEMO_TILES[row] as Array).size():
			layer.set_cell(Vector2i(col, row), MineMap.SOURCE, MINA_DEMO_TILES[row][col])
	add_child(layer)
	move_child(layer, 0)
	_label("Chão da mina 2x (mesma grade)", MINA_DEMO_FROM + Vector2i(9, 0), Vector2(0, 8))
	# Elevador 2x (03/12) montado como na mina: mesma escala e base, com a luz no lampião.
	var cell := MINA_DEMO_FROM + Vector2i(13, 1)
	var lift := Sprite2D.new()
	lift.texture = MineMap.ELEVATOR_TEXTURE
	lift.centered = false
	lift.scale = Vector2.ONE * (32.0 / lift.texture.get_width())
	lift.offset = Vector2(0, -lift.texture.get_height())
	lift.position = map.cell_to_world(cell) - global_position + Vector2(-16, 16)
	lift.set_meta("elevador_demo", true)
	add_child(lift)
	var lamp := PointLight2D.new()
	lamp.texture = MineMap.light_texture()
	lamp.position = map.cell_to_world(cell) - global_position + Vector2(0, 16) + MineMap.ELEVATOR_LAMP
	lamp.color = Color("#ffbf76")
	lamp.energy = 0.36
	lamp.scale = Vector2(0.24, 0.24)
	add_child(lamp)
	map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
	_label("Elevador 2x", cell, Vector2(0, -60))


func _build_moveis_casas() -> void:
	# Os tapetes ficam num nó sem ordenação no alto da sala: assim vão sempre por baixo de quem pisa.
	var rugs := Node2D.new()
	rugs.name = "TapetesDemo"
	rugs.position = -global_position
	add_child(rugs)
	for spec: Array in MOVEIS_DEMO + TAPETES_DEMO:
		var piece := Sprite2D.new()
		piece.texture = load("res://assets/interior/%s.png" % spec[0])
		piece.centered = false
		piece.scale = Vector2(HomeMap.FURNITURE_SCALE, HomeMap.FURNITURE_SCALE)
		piece.offset = Vector2(-piece.texture.get_width() / 2.0, -piece.texture.get_height())
		piece.position = map.cell_to_world(spec[1]) - global_position + Vector2(0, 16)
		piece.set_meta("movel_demo", spec[0])
		if spec in TAPETES_DEMO:
			piece.position += global_position
			rugs.add_child(piece)
			continue
		map.obstacles.set_cell(spec[1], 0, OBSTACLE_ATLAS)
		add_child(piece)
	_label("Móveis novos das casas (Tião | Cida)", Vector2i(135, 9), Vector2(16, 26))
	_label("Tapetes (sem colisão)", Vector2i(142, 15), Vector2(0, 12))


## Casas, vila e TV (entregas do Codex de 26/11), com as mesmas funções que o jogo usa.
func _build_casas_e_vila() -> void:
	_label("Casas, vila e TV", Vector2i(136, 1), Vector2(0, 22))
	for preview: Array in CASAS_PREVIEWS:
		var art := Sprite2D.new()
		art.texture = load(preview[1])
		art.centered = false
		art.scale = Vector2.ONE * CASAS_PREVIEW_SCALE
		art.position = map.cell_to_world(preview[2]) - global_position - Vector2(16, 16)
		art.set_meta("casa_preview", preview[1])
		add_child(art)
		var size := art.texture.get_size() * CASAS_PREVIEW_SCALE
		_label(preview[0], preview[2], Vector2(size.x / 2.0 - 16, size.y - 8))
	# Barracas: o nó fica no pé das duas células, como na vila; o interruptor alterna as duas.
	var stalls := Node2D.new()
	stalls.name = "BarracasDemo"
	add_child(stalls)
	for index in BARRACAS_DEMO.size():
		var foot := Node2D.new()
		foot.position = map.cell_to_world(BARRACAS_DEMO[index]) - global_position + Vector2(16, 16)
		var art := Sprite2D.new()
		art.name = "Arte"
		foot.add_child(art)
		stalls.add_child(foot)
		ValleyRestoration.set_barraca(foot, index, false)
		map.obstacles.set_cell(BARRACAS_DEMO[index], 0, OBSTACLE_ATLAS)
		map.obstacles.set_cell(BARRACAS_DEMO[index] + Vector2i.RIGHT, 0, OBSTACLE_ATLAS)
	_build_moveis_casas()
	_build_mina_2x()
	_build_mina_pecas_2x()
	_build_interface_tradicional()
	_build_menu_v2()
	_build_season_lever()
	_build_levantar_item()
	_add_toggle([BARRACAS_SWITCH], {"kind": "barracas", "node": stalls, "name": "Barracas", "states": ["rasgadas", "reformadas"]}, Vector2(0, 12))
	map.obstacles.set_cell(BARRACAS_SWITCH, 0, OBSTACLE_ATLAS)
	_apply_demo(toggle_demos[BARRACAS_SWITCH])
	# Canteiro da vila (2x em 0,5, base no pé da célula) e a cerca vertical empilhada.
	var bed := Sprite2D.new()
	bed.name = "CanteiroDemo"
	bed.texture = preload("res://assets/village/canteiro_2x.png")
	bed.centered = false
	bed.scale = Vector2(0.5, 0.5)
	bed.offset = Vector2(0, -64)
	bed.position = map.cell_to_world(CANTEIRO_DEMO) - global_position + Vector2(-16, 16)
	add_child(bed)
	_label("Canteiro", CANTEIRO_DEMO + Vector2i(0, 1), Vector2(16, 4))
	var fence_set := {}
	for cell: Vector2i in FENCE_DEMO:
		fence_set[cell] = true
	for cell: Vector2i in FENCE_DEMO:
		var piece := Sprite2D.new()
		piece.centered = false
		FenceKit.apply(piece, FenceKit.mask_of(cell, fence_set))
		var size := FenceKit.piece_size(piece)
		piece.offset = Vector2(-size.x / 2.0, -size.y)
		piece.position = map.cell_to_world(cell) - global_position + Vector2(0, 14)
		piece.set_meta("fence_demo", FenceKit.shape_name(FenceKit.mask_of(cell, fence_set)))
		add_child(piece)
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
	_label("Cerca: reta, curva, ponta, T e X", Vector2i(131, 16), Vector2(0, 17))
	# Peça horizontal solta de reserva (fence_2x, 04/12): só aparece no jogo se faltar a folha de conexões.
	var spare_cell := Vector2i(127, 14)
	var spare := Sprite2D.new()
	spare.centered = false
	spare.texture = FenceKit.FENCE_H
	spare.scale = Vector2(0.5, 0.5)
	spare.offset = Vector2(-spare.texture.get_width() / 2.0, -spare.texture.get_height())
	spare.position = map.cell_to_world(spare_cell) - global_position + Vector2(0, 14)
	spare.set_meta("fence_spare", true)
	add_child(spare)
	map.obstacles.set_cell(spare_cell, 0, OBSTACLE_ATLAS)
	_label("Cerca solta 2x", spare_cell, Vector2(0, 26))
	# TV: a arte da casa com a tela por cima; Usar passa pelos seis estados.
	var tv_art := _place(HouseExtras.TV_TEXTURE, TV_DEMO, self)
	tv_art.scale = HouseExtras.ART_SCALE
	var screen := TvSet.new()
	screen.name = "TvDemo"
	screen.scale = tv_art.scale
	screen.centered = false
	screen.position = tv_art.position
	screen.offset = tv_art.offset
	add_child(screen)
	toggle_demos[TV_DEMO] = {"kind": "tv", "node": screen, "index": 0, "label": _label("", TV_DEMO, Vector2(16, 17))}
	map.obstacles.set_cell(TV_DEMO, 0, OBSTACLE_ATLAS)
	_apply_demo(toggle_demos[TV_DEMO])
	# Rosa de sempre × roupa de praia, nas quatro direções; o interruptor veste a Rosa do jogo.
	for row in 2:
		var sheet: Texture2D = GameData.get_npc("rosa").sheet if row == 0 else GameData.get_npc("rosa").outfits["praia"]
		var origin := ROSA_DEMO_FROM + Vector2i(row * 7, 0)
		_label("Rosa" if row == 0 else "Rosa (praia)", origin, Vector2(0, 8))
		for direction in VITRINE_DIRECTIONS.size():
			var walker := Sprite2D.new()
			walker.texture = sheet
			walker.hframes = 2
			walker.vframes = 4
			walker.frame_coords = Vector2i(0, direction)
			walker.scale = Vector2.ONE * GameData.get_npc("rosa").sprite_scale
			walker.position = map.cell_to_world(origin + Vector2i(1 + direction, 0)) - global_position + Vector2(0, -18)
			walker.set_meta("vitrine_npc", "rosa")
			walker.set_meta("outfit_fixed", true)
			walker.set_meta("rosa_demo", "praia" if row == 1 else "")
			add_child(walker)
			vitrine_walkers.append(walker)
	_add_toggle([ROSA_SWITCH], {"kind": "rosa_praia", "node": self, "name": "Rosa no jogo", "states": ["roupa de sempre", "roupa de praia"]}, Vector2(0, 12))
	map.obstacles.set_cell(ROSA_SWITCH, 0, OBSTACLE_ATLAS)
	_apply_demo(toggle_demos[ROSA_SWITCH])


## Prédios e caixa de correio com a arte 2x, montados como no mapa (MapPlaces.make_art): pé na célula
## indicada, base no chão e as células do prédio bloqueadas. Só desenho: não abrem loja nem porta.
func _build_places_2x() -> void:
	var tile := Vector2(map.ground.tile_set.tile_size)
	for spec: Array in PLACES_2X:
		var place: PlaceDefinition = GameData.PLACES[spec[0]]
		var foot: Vector2i = spec[1]
		var holder := Node2D.new()
		holder.name = "Lugar" + place.id
		holder.position = map.ground.map_to_local(foot) - global_position + Vector2(place.foot_offset_x, tile.y / 2.0 - 1.0)
		holder.add_child(MapPlaces.make_art(place))
		holder.set_meta("place", spec[0])
		add_child(holder)
		place_demos[spec[0]] = holder
		if place.indicator == "mail":
			# Aviso de carta sobre a caixa, como no mapa (sempre visível aqui, balançando).
			var flag := Sprite2D.new()
			flag.name = "Aviso"
			flag.texture = MapPlaces.MAIL_FLAG
			flag.scale = Vector2.ONE * MapPlaces.MAIL_FLAG_SCALE
			flag.position = Vector2(0, -place.art_size().y - 6.0)
			holder.add_child(flag)
		for cell: Vector2i in place.cells + place.blocked:
			map.obstacles.set_cell(foot + cell - place.foot, 0, OBSTACLE_ATLAS)
		_label(place.display_name, foot, Vector2(place.foot_offset_x, 14))


## Ala leste 2: árvore jovem (bolota e broto, como TreeLayer), tigela do pet e chafariz (alternáveis,
## montados como no jogo) e a ponte 2x sobre uma faixa de água, atravessável pelas colunas da ponte.
func _build_wing_2x() -> void:
	var tile := Vector2(map.ground.tile_set.tile_size)
	for i in 2:
		var cell := YOUNG_TREE_FROM + Vector2i(i * 2, 0)
		var root := Node2D.new()
		root.name = "ArvoreJovem%d" % i
		root.position = map.cell_to_world(cell) - global_position + Vector2(0, tile.y / 2.0 - 2.0)
		add_child(root)
		var sprite := Sprite2D.new()
		sprite.name = "Tronco"
		sprite.texture = TreeLayer.YOUNG
		sprite.hframes = 2
		sprite.frame = i
		sprite.centered = false
		sprite.scale = Vector2.ONE * TreeLayer.YOUNG_SCALE
		sprite.offset = Vector2(-16, -30) / TreeLayer.YOUNG_SCALE + Vector2(0, -2)
		sprite.set_meta("young_tree", ["bolota", "broto"][i])
		root.add_child(sprite)
		_label(["Bolota", "Broto"][i], cell, Vector2(0, 10))
	# Tigela: mesma montagem do PetLayer.
	var bowl := Node2D.new()
	bowl.name = "TigelaDemo"
	bowl.position = map.cell_to_world(BOWL_DEMO) - global_position + Vector2(0, 8)
	var art := Sprite2D.new()
	art.name = "Arte"
	art.texture = PetLayer.BOWL_TEXTURE
	art.hframes = 2
	art.scale = Vector2.ONE * PetLayer.BOWL_SCALE
	art.offset = Vector2(0, -8 / PetLayer.BOWL_SCALE)
	bowl.add_child(art)
	add_child(bowl)
	map.obstacles.set_cell(BOWL_DEMO, 0, OBSTACLE_ATLAS)
	toggle_demos[BOWL_DEMO] = {"kind": "bowl", "node": bowl, "on": false, "name": "Tigela", "states": ["vazia", "com água"],
		"label": _label("", BOWL_DEMO, Vector2(0, 10))}
	# Chafariz: nó com o pé no meio da base, como o da vila (2 células de largura).
	var fountain := Node2D.new()
	fountain.name = "ChafarizDemo"
	fountain.position = map.cell_to_world(FOUNTAIN_DEMO) - global_position + Vector2(tile.x / 2.0, tile.y / 2.0)
	fountain.add_child(Sprite2D.new())
	add_child(fountain)
	for x in 2:
		map.obstacles.set_cell(FOUNTAIN_DEMO + Vector2i(x, 0), 0, OBSTACLE_ATLAS)
	toggle_demos[FOUNTAIN_DEMO] = {"kind": "fountain", "node": fountain, "on": false, "name": "Chafariz", "states": ["seco", "jorrando"],
		"label": _label("", FOUNTAIN_DEMO, Vector2(16, 10))}
	toggle_demos[FOUNTAIN_DEMO + Vector2i(1, 0)] = toggle_demos[FOUNTAIN_DEMO]
	for cell: Vector2i in [BOWL_DEMO, FOUNTAIN_DEMO]:
		_apply_demo(toggle_demos[cell])
	# Faixa de água (3 linhas, como o riacho da Estrada) com terra acima e abaixo; só a ponte atravessa.
	var top_left := map.cell_to_world(Vector2i(WATER_COLUMNS.x, WATER_ROWS.x)) - global_position - tile / 2.0
	var water := Sprite2D.new()
	water.name = "AguaDemo"
	water.texture = WATER_FILL
	water.centered = false
	water.region_enabled = true
	water.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	water.region_rect = Rect2(Vector2.ZERO, Vector2(WATER_COLUMNS.y - WATER_COLUMNS.x + 1, WATER_ROWS.y - WATER_ROWS.x + 1) * tile)
	water.position = top_left
	# Água 2x animada (28/11), com o mesmo shader e folha do lago.
	var water_mat := ShaderMaterial.new()
	water_mat.shader = load("res://assets/shaders/water.gdshader")
	GroundArt.apply_water_2x(water_mat, WATER_FILL.resource_path)
	water.material = water_mat
	add_child(water)
	for y in range(WATER_ROWS.x, WATER_ROWS.y + 1):
		for x in range(WATER_COLUMNS.x, WATER_COLUMNS.y + 1):
			if not BRIDGE_DEMO_COLUMNS.has(x):
				map.obstacles.set_cell(Vector2i(x, y), 0, OBSTACLE_ATLAS)
	# Ponte: centro lógico no meio das colunas e da faixa (como build_farm), arte 2x em escala 0.5.
	var bridge_tex := load("res://assets/road/modular/ponte_2x.png") as Texture2D
	var center := map.cell_to_world(Vector2i(BRIDGE_DEMO_COLUMNS[0], (WATER_ROWS.x + WATER_ROWS.y) / 2)) - global_position + Vector2(tile.x / 2.0, 0)
	bridge_demo = Sprite2D.new()
	bridge_demo.name = "PonteDemo"
	bridge_demo.texture = bridge_tex
	bridge_demo.centered = false
	bridge_demo.scale = Vector2(0.5, 0.5)
	bridge_demo.position = (center - bridge_tex.get_size() * 0.25).round()
	add_child(bridge_demo)
	_label("Ponte 2x", Vector2i(BRIDGE_DEMO_COLUMNS[0], WATER_ROWS.x - 2), Vector2(16, -8))


## Estrada do Vale, revisão de 26/12: plantas e pedras na água (abaixo da ponte), plantas que balançam e
## reagem ao contato, a moita que abre diante do jogador, as três sombras de contato com as folhas da base e
## uma poça. Usa as mesmas classes do mapa (FoliageFx) e as medidas do TreeLayer. A alavanca ao lado troca a
## estação das peças e das árvores (26/12), com a mesma regra da Estrada e sem mexer no calendário.
func _build_estrada_viva() -> void:
	var origin := map.cell_to_world(Vector2i.ZERO)
	var floor_art := Node2D.new()
	floor_art.name = "EstradaVivaChao"
	add_child(floor_art)
	move_child(floor_art, bridge_demo.get_index())
	for spec: Array in [["nenufares", Vector2(59, 13.4)], ["rocha_rio", Vector2(61.4, 14.2)], ["seixos", Vector2(67.5, 13.2)], ["nenufares", Vector2(69, 14)]]:
		floor_art.add_child(_natureza(spec[0], floor_art.to_local(origin + spec[1] * 32.0)))
	for spec: Array in ESTRADA_TREES:
		var kind: String = spec[0]
		var base := floor_art.to_local(origin + spec[1] * 32.0) + Vector2(float(TreeLayer.TRUNK_SHIFT[kind]), 0)
		var shadow := _natureza(String(TreeLayer.CONTACT[kind]).trim_suffix("_2x"), base)
		shadow.offset = -shadow.texture.get_size() / 2.0
		floor_art.add_child(shadow)
		var litter := _natureza("folhas_base", base + Vector2(0, TreeLayer.LITTER_DROP), float(TreeLayer.LITTER_SCALE[kind]))
		litter.offset = -litter.texture.get_size() / 2.0
		floor_art.add_child(litter)
	var puddle := Sprite2D.new()
	puddle.name = "PocaDemo"
	puddle.texture = load("res://assets/fx/clima/poca_larga_anim_2x.png")
	puddle.hframes = PuddleLayer.FRAMES
	puddle.scale = Vector2(0.5, 0.5)
	puddle.position = floor_art.to_local(origin + Vector2(60, 10.6) * 32.0)
	floor_art.add_child(puddle)
	# Em pé: filho direto do mapa com este nome entra na ordenação pela base (GameMap.DEPTH_GROUPS).
	var standing := Node2D.new()
	standing.name = ModularMapArt.DECOR_STANDING
	map.add_child(standing)
	for spec: Array in [["taboas", Vector2(57.6, 11.6)], ["juncos", Vector2(66, 11.6)], ["capim", Vector2(66, 16)], ["margaridas", Vector2(67.2, 16)],
			["samambaia", Vector2(68.6, 16)], ["arbusto_rosa", Vector2(61, 16.4)], ["moita_alta", Vector2(58, 17)]]:
		standing.add_child(_natureza(spec[0], standing.to_local(origin + spec[1] * 32.0)))
	for spec: Array in ESTRADA_TREES:
		var rect: Rect2 = TreeLayer.LOOKS[spec[0]]["rect"]
		var tree := Sprite2D.new()
		tree.name = "Arvore_" + String(spec[0])
		tree.texture = load(TreeLayer.PROPS_HD)
		tree.region_enabled = true
		tree.region_rect = Rect2(rect.position * 2.0, rect.size * 2.0)
		tree.centered = false
		tree.scale = Vector2(0.5, 0.5)
		tree.offset = Vector2(-rect.size.x, -rect.size.y * 2.0)
		tree.position = standing.to_local(origin + spec[1] * 32.0)
		tree.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		standing.add_child(tree)
	var foliage := FoliageFx.new()
	foliage.name = "Folhagem"
	foliage.map = map
	add_child(foliage)
	foliage.setup([floor_art, standing] as Array[Node2D])
	_label("Estrada viva: vento, contato e sombra", Vector2i(68, 9), Vector2(0, 0))
	_add_toggle([ESTRADA_SEASON_SWITCH], {"kind": "estrada_estacao", "name": "Estrada viva", "index": 0,
		"states": SeasonShowcase.SEASON_NAMES.values(), "holders": [floor_art, standing]}, Vector2(0, 12))
	map.obstacles.set_cell(ESTRADA_SEASON_SWITCH, 0, OBSTACLE_ATLAS)
	_apply_demo(toggle_demos[ESTRADA_SEASON_SWITCH])


## Estação de demonstração nas peças da Estrada viva (as árvores e as folhas da base seguem o SeasonArt).
func _set_estrada_season(holders: Array, season: String) -> void:
	for holder: Node2D in holders:
		for child in holder.get_children():
			var piece := String(child.get_meta("piece", ""))
			if piece.begins_with("contato") or not child is Sprite2D:
				continue
			if piece == "":
				SeasonArt.apply_sprite(child, season)
			else:
				(child as Sprite2D).visible = ModularMapArt.NATUREZA.dress(child, piece, season)


## Reflexo do jogador na faixa de água e na poça da demonstração (mesma classe da Estrada, 26/12).
func attach_reflections(player: Player) -> void:
	var demo_water := get_node_or_null("AguaDemo") as Sprite2D
	if demo_water != null:
		PlayerReflection.add_water(self, demo_water, player, demo_water, true)
	var floor_art := get_node_or_null("EstradaVivaChao")
	if floor_art != null:
		var puddle := floor_art.get_node("PocaDemo") as Sprite2D
		PlayerReflection.add_puddles(self, floor_art, player, func() -> Array[Sprite2D]: return [puddle] as Array[Sprite2D])


## Peça da Natureza Viva com a origem embaixo, no meio (como no ModularMapArt).
func _natureza(piece: String, at: Vector2, size := 1.0) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(ModularMapArt.NATUREZA.DIR + piece + "_2x.png")
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width() / 2.0, -sprite.texture.get_height())
	sprite.scale = Vector2.ONE * 0.5 * size
	sprite.position = at
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.set_meta("piece", piece)
	return sprite


## Peças da praça em 2x, montadas como na vila (ValleyRestoration e build_farm): coreto velho/reformado
## com as luzes das lanternas, poste apagado/aceso com a luz no vidro, poço e quadro de avisos. Os estados
## alternam com Usar sem tocar no save; o interruptor deixa a sala com a cor da noite.
func _build_village_2x() -> void:
	var tile := Vector2(map.ground.tile_set.tile_size)
	var light_texture := GradientTexture2D.new()
	light_texture.width = 96
	light_texture.height = 96
	light_texture.fill = GradientTexture2D.FILL_RADIAL
	light_texture.fill_from = Vector2(0.5, 0.5)
	light_texture.fill_to = Vector2(1.0, 0.5)
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	light_texture.gradient = gradient
	var make_light := func(at: Vector2) -> PointLight2D:
		var light := PointLight2D.new()
		light.texture = light_texture
		light.color = ValleyRestoration.LAMP_COLOR
		light.texture_scale = 1.1
		light.energy = 0.9
		light.position = at - global_position
		add_child(light)
		return light
	# Coreto: pé no meio da base de 3 células (como o Interactable da vila).
	var coreto := Node2D.new()
	coreto.name = "CoretoDemo"
	coreto.position = map.cell_to_world(CORETO_DEMO) - global_position + Vector2(0, tile.y / 2.0)
	var art := Sprite2D.new()
	art.name = "Arte"
	ContactShadow.apply(art)
	coreto.add_child(art)
	add_child(coreto)
	for x in range(-1, 2):
		map.obstacles.set_cell(CORETO_DEMO + Vector2i(x, 0), 0, OBSTACLE_ATLAS)
	var coreto_lights: Array[PointLight2D] = []
	for lantern: Vector2 in ValleyRestoration.CORETO_LIGHTS:
		coreto_lights.append(make_light.call(coreto.global_position + lantern))
	_add_toggle([CORETO_DEMO + Vector2i(-1, 0), CORETO_DEMO, CORETO_DEMO + Vector2i(1, 0)], {"kind": "coreto", "node": coreto,
		"name": "Coreto", "states": ["antigo", "reformado"], "lights": coreto_lights}, Vector2(0, 12))
	# Poste: célula com o sprite em Props-style (origem no pé, canto esquerdo da arte de 16 px).
	var poste := Sprite2D.new()
	poste.name = "PosteDemo"
	poste.position = map.cell_to_world(POSTE_DEMO) - global_position + Vector2(-8, tile.y / 2.0 - 2)
	add_child(poste)
	ValleyRestoration.set_poste(poste, true)
	ContactShadow.apply(poste)
	var poste_light: PointLight2D = make_light.call(ValleyRestoration.poste_glass(poste))
	map.obstacles.set_cell(POSTE_DEMO, 0, OBSTACLE_ATLAS)
	_add_toggle([POSTE_DEMO], {"kind": "poste", "node": poste, "name": "Poste", "states": ["apagado", "aceso"],
		"lights": [poste_light]}, Vector2(0, 12))
	# Poço e quadro de avisos: só a arte (como no build_farm), pé no fundo da célula.
	for spec: Array in [["poco_2x", POCO_DEMO, "Poço"], ["quadro_avisos_2x", QUADRO_DEMO, "Quadro de avisos"]]:
		var holder := Node2D.new()
		holder.name = String(spec[2]).replace(" ", "") + "Demo"
		holder.position = map.cell_to_world(spec[1]) - global_position + Vector2(0, tile.y / 2.0)
		var sprite := Sprite2D.new()
		sprite.name = "Arte"
		holder.add_child(sprite)
		ValleyRestoration.set_building_art(sprite, load("res://assets/village/%s.png" % spec[0]))
		ContactShadow.apply(sprite)
		holder.set_meta("village_art", spec[0])
		add_child(holder)
		village_demos[spec[0]] = holder
		map.obstacles.set_cell(spec[1], 0, OBSTACLE_ATLAS)
		_label(spec[2], spec[1], Vector2(0, 12))
	_add_toggle([NIGHT_SWITCH], {"kind": "night", "node": self, "name": "Noite", "states": ["desligada", "ligada"]}, Vector2(0, 12))
	map.obstacles.set_cell(NIGHT_SWITCH, 0, OBSTACLE_ATLAS)
	var weather_names := ["clima do dia"]
	for weather_id: String in WINDOW_WEATHERS.slice(1):
		weather_names.append(GameData.WEATHER_NAMES[weather_id].to_lower())
	_add_toggle([WINDOW_WEATHER_SWITCH], {"kind": "window_weather", "node": self, "name": "Janelas", "states": weather_names, "index": 0}, Vector2(0, 12))
	map.obstacles.set_cell(WINDOW_WEATHER_SWITCH, 0, OBSTACLE_ATLAS)
	for cell: Vector2i in [CORETO_DEMO, POSTE_DEMO, NIGHT_SWITCH, WINDOW_WEATHER_SWITCH]:
		_apply_demo(toggle_demos[cell])


## Dois painéis de 7x7 células: à esquerda o piso atual (1x); à direita o mesmo piso com as folhas 2x se
## já existirem, senão um aviso de que a arte está pendente. Peças iguais nos dois, com sombra.
func _build_floor_bench() -> void:
	var tile := Vector2(map.ground.tile_set.tile_size)
	var village: Node = (load("res://scenes/maps/village.tscn") as PackedScene).instantiate()
	for i in PISO_PANELS.size():
		var corner: Vector2i = PISO_PANELS[i]
		var holder := Node2D.new()
		holder.name = "PisoAtual" if i == 0 else "PisoNovo"
		holder.position = map.cell_to_world(corner) - global_position - tile / 2.0
		add_child(holder)
		move_child(holder, 0)
		var upgraded := true
		for layer_name: String in ["Grama", "Caminho"]:
			var source := village.get_node(layer_name) as TileMapLayer
			var layer := TileMapLayer.new()
			layer.name = layer_name
			layer.tile_set = source.tile_set
			layer.material = source.material
			for y in PISO_SIZE.y:
				for x in PISO_SIZE.x:
					var from := PISO_FROM + Vector2i(x, y)
					if source.get_cell_source_id(from) >= 0:
						layer.set_cell(Vector2i(x, y), source.get_cell_source_id(from), source.get_cell_atlas_coords(from), source.get_cell_alternative_tile(from))
			holder.add_child(layer)
			if i == 1:
				upgraded = GroundArt.upgrade_layer(layer) and upgraded
		floor_demos.append(holder)
		if i == 1:
			floor_hd_ready = upgraded
			if not upgraded:
				holder.modulate = Color(0.55, 0.5, 0.5)
		_label("Piso atual (1x)" if i == 0 else ("Piso novo (2x, grama mesclada)" if floor_hd_ready else "Piso 2x: aguardando caminho_32_2x / grama_32_2x"),
				corner + Vector2i(3, 0), Vector2(16, -22))
		# Peças em cima (mesma montagem da vila): coreto reformado, chafariz seco, poço e poste aceso.
		var coreto := Node2D.new()
		coreto.position = map.cell_to_world(corner + Vector2i(2, 6)) - global_position + Vector2(0, tile.y / 2.0)
		var coreto_art := Sprite2D.new()
		ContactShadow.apply(coreto_art)
		coreto.add_child(coreto_art)
		ValleyRestoration.set_building_art(coreto_art, ValleyRestoration.CORETO_NEW)
		add_child(coreto)
		var fountain := Node2D.new()
		fountain.position = map.cell_to_world(corner + Vector2i(5, 6)) - global_position + Vector2(tile.x / 2.0, tile.y / 2.0)
		fountain.add_child(Sprite2D.new())
		add_child(fountain)
		ValleyRestoration.set_fountain(fountain, false)
		var well := Node2D.new()
		well.position = map.cell_to_world(corner + Vector2i(5, 3)) - global_position + Vector2(0, tile.y / 2.0)
		var well_art := Sprite2D.new()
		ContactShadow.apply(well_art)
		well.add_child(well_art)
		ValleyRestoration.set_building_art(well_art, load("res://assets/village/poco_2x.png"))
		add_child(well)
		var poste := Sprite2D.new()
		poste.position = map.cell_to_world(corner + Vector2i(1, 3)) - global_position + Vector2(-8, tile.y / 2.0 - 2)
		ValleyRestoration.set_poste(poste, true)
		ContactShadow.apply(poste)
		add_child(poste)
		for cell: Vector2i in [corner + Vector2i(1, 6), corner + Vector2i(2, 6), corner + Vector2i(3, 6),
				corner + Vector2i(5, 6), corner + Vector2i(6, 6), corner + Vector2i(5, 3), corner + Vector2i(1, 3)]:
			map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
	village.free()


func _exit_tree() -> void:
	DayNight.debug_night = false
	WindowView.debug_weather = ""
	GameState.set_npc_outfit("rosa", "")


## Registra uma amostra alternável (todas as células apontam para o mesmo estado) com o rótulo embaixo.
func _add_toggle(cells: Array, demo: Dictionary, label_offset: Vector2) -> void:
	demo["on"] = false
	demo["label"] = _label("", cells[cells.size() / 2], label_offset)
	for cell: Vector2i in cells:
		toggle_demos[cell] = demo


func _build_people_and_things() -> void:
	var holder := map.get_node_or_null("NPCs")
	var x := NPCS_FROM
	for npc_id: String in GameData.NPCS:
		var npc := NPC_SCENE.instantiate() as Npc
		npc.npc_id = npc_id
		npc.facing = Vector2i.DOWN
		npc.name = "Fixo" + npc_id.capitalize()
		# NpcDirector deixa em paz: aqui eles ficam parados, só para conversar e testar presentes.
		npc.set_meta("fixo", true)
		holder.add_child(npc)
		npc.global_position = map.cell_to_world(Vector2i(x, NPCS_ROW))
		npc.target_cell = Vector2i(x, NPCS_ROW)
		x += 2
	var i := 0
	for kind: String in GameData.ANIMALS:
		var definition := GameData.get_animal(kind)
		var cell := ANIMALS_FROM + Vector2i(i * 2, 0)
		var sprite := Sprite2D.new()
		sprite.texture = definition.sheet
		AnimalVisual.configure(sprite, kind)
		if AnimalVisual.IDS.has(kind):
			animal_demos[cell] = {"sprite": sprite, "kind": kind, "walking": false}
		sprite.position = map.cell_to_world(cell) - global_position
		sprite.set_meta("animal", kind)
		add_child(sprite)
		_label(definition.display_name, cell, Vector2(0, 8))
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		i += 1
	i = 0
	for kind: String in GameData.ROCKS:
		var cell := ROCKS_FROM + Vector2i(i, 0)
		var rock := Sprite2D.new()
		rock.texture = ROCKS_SHEET
		rock.scale = Vector2(0.25, 0.25)
		rock.hframes = 4
		rock.frame = int(GameData.ROCKS[kind]["frame"])
		rock.position = map.cell_to_world(cell) - global_position + Vector2(0, -4)
		rock.set_meta("rock", kind)
		add_child(rock)
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		i += 1
	i = 0
	for item_id in GameData.journal_items("foraged"):
		var cell := FORAGE_FROM + Vector2i(i, 0)
		var icon := Sprite2D.new()
		icon.texture = GameData.get_item(item_id).icon
		icon.scale = Vector2(0.6, 0.6)
		icon.position = map.cell_to_world(cell) - global_position
		icon.set_meta("forage", item_id)
		add_child(icon)
		i += 1
	i = 0
	for kind: String in GameData.DEBRIS:
		var cell := DEBRIS_FROM + Vector2i(i, 0)
		var piece := Sprite2D.new()
		piece.texture = DebrisLayer.SHEET
		piece.hframes = 3
		piece.frame = int(GameData.DEBRIS[kind]["frame"])
		piece.scale = Vector2.ONE * DebrisLayer.SCALE
		piece.position = map.cell_to_world(cell) - global_position + Vector2(0, -2)
		piece.set_meta("debris", kind)
		add_child(piece)
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		i += 1
	i = 0
	for item_id: String in GameData.PLACEABLES:
		if LAVOURA_MACHINES.has(item_id):
			continue # na ala da lavoura nova (_build_lavoura_nova)
		var cell := PLACEABLES_FROM + Vector2i(i * 2, 0)
		if not map.is_inside(cell):
			break
		_place_object(item_id, cell)
		i += 1
	# Máquinas da mina: demonstrações locais com liga/desliga por Usar.
	i = 0
	for kind: String in GameData.MACHINES:
		var cell := MACHINES_FROM + Vector2i(i * 2, 0)
		var sheet: Texture2D = FactoryLayer.OFF_SHEETS[kind]
		var machine := Sprite2D.new()
		machine.texture = sheet
		machine.scale = FactoryLayer.ART_SCALE
		machine.position = map.cell_to_world(cell) - global_position + Vector2(0, 0 if kind == "conveyor" else 16 - sheet.get_height() * FactoryLayer.ART_SCALE.y / 2.0)
		machine.set_meta("machine", kind)
		machine_sprites[cell] = machine
		machine_states[cell] = {"type": kind, "state": "idle", "fuel": 0, "charge": 0, "item": ""}
		machine_labels[cell] = _label("Desligada", cell, Vector2(0, 10))
		add_child(machine)
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		i += 1
	_label("Máquinas: Usar liga/desliga", MACHINES_FROM + Vector2i(5, 0), Vector2(0, -56))
	_label("Animais", ANIMALS_FROM + Vector2i(3, 0), Vector2(0, -40))
	_label("Lenha e mato", DEBRIS_FROM + Vector2i(1, 0), Vector2(0, 8))
	_label("Bancada: objetos / Usar nas máquinas: estado", PLACEABLES_FROM + Vector2i(6, 0), Vector2(0, 8))
	_label("Moradores", Vector2i(NPCS_FROM + 3, NPCS_ROW), Vector2(0, -40))
	_label("Mato", FORAGE_FROM + Vector2i(3, 0), Vector2(0, -20))
	_label("Pedras", ROCKS_FROM + Vector2i(1, 0), Vector2(0, 8))


## Galeria de arte: interface e ícones reais usados pelo inventário.
func _build_ui_samples() -> void:
	var tabs := TabContainer.new()
	tabs.name = "IconesInterface"
	tabs.position = map.cell_to_world(Vector2i(29, 3)) - global_position
	tabs.size = Vector2(272, 176)
	tabs.z_index = 30
	tabs.add_theme_font_size_override("font_size", 10)
	add_child(tabs)
	var interface_page := Control.new()
	interface_page.name = "Interface"
	tabs.add_child(interface_page)
	var index := 0
	for key: String in ["mochila", "moeda"]:
		for pixels: int in [12, 32]:
			var icon := TextureRect.new()
			icon.texture = load("res://assets/ui/%s.png" % key)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.position = Vector2(18 + index * 120 + (34 if pixels == 32 else 0), 28)
			icon.size = Vector2(pixels, pixels)
			icon.set_meta("ui_icon", key)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			interface_page.add_child(icon)
		var label := Label.new()
		label.text = key.capitalize() + " — 12 / 32 px"
		label.position = Vector2(8 + index * 120, 72)
		label.add_theme_font_size_override("font_size", 9)
		interface_page.add_child(label)
		index += 1
	# Aviso de carta e chapéu de aniversário (arte 2x): tamanho real (16 e 14 px) e ampliado (32 px).
	index = 0
	for spec: Array in [["aviso_carta", "Aviso de carta", 16], ["chapeu_aniversario", "Chapéu", 14]]:
		for pixels: int in [spec[2], 32]:
			var icon := TextureRect.new()
			icon.texture = load("res://assets/ui/%s_2x.png" % spec[0])
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.position = Vector2(18 + index * 120 + (34 if pixels == 32 else 0), 92 + (32 - pixels) / 2.0)
			icon.size = Vector2(pixels, pixels)
			icon.set_meta("ui_icon", spec[0])
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			interface_page.add_child(icon)
		var label := Label.new()
		label.text = "%s — %d / 32 px" % [spec[1], spec[2]]
		label.position = Vector2(8 + index * 120, 128)
		label.add_theme_font_size_override("font_size", 9)
		interface_page.add_child(label)
		index += 1
	var scroll := ScrollContainer.new()
	scroll.name = "Itens"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var grid := GridContainer.new()
	grid.name = "Amostras"
	grid.columns = 3
	scroll.add_child(grid)
	var samples: Array = [["hoe", "Enxada"], ["hoe_2", "Enxada de ferro"], ["hoe_3", "Enxada de ouro"], ["watering_can", "Regador"], ["watering_can_2", "Regador de ferro"], ["watering_can_3", "Regador de ouro"], ["quartz", "Quartzo"], ["pickaxe", "Picareta"], ["pickaxe_2", "Picareta de ferro"], ["pickaxe_3", "Picareta de ouro"], ["cheese_press", "Prensa"], ["mayo_machine", "Batedeira"], ["jelly_pot", "Tacho"], ["pickle_barrel", "Barril"], ["queijo", "Queijo"], ["maionese", "Maionese"], ["geleia", "Geleia"], ["conserva", "Conserva"], ["daisy", "Margarida"], ["sunflower", "Girassol"], ["carnation", "Cravo"], ["daisy_seed", "Sem. margarida"], ["sunflower_seed", "Sem. girassol"], ["carnation_seed", "Sem. cravo"], ["beehive", "Colmeia"], ["mel_silvestre", "Mel silvestre"], ["mel_margarida", "Mel de margarida"], ["mel_girassol", "Mel de girassol"], ["mel_cravo", "Mel de cravo"], ["hidromel", "Hidromel"], ["trufa", "Trufa"], ["trufa_negra", "Trufa negra"], ["la", "Lã"], ["la_fina", "Lã fina"], ["tecido", "Tecido"], ["loom", "Tear"], ["fishing_rod", "Vara"], ["fishing_rod_2", "Vara de bambu"], ["fishing_rod_3", "Vara de fibra"], ["fishing_rod_4", "Vara do mestre"], ["bait", "Isca"], ["isca_rara", "Isca rara"], ["isca_riacho", "Isca de riacho"]]
	for sample: Array in samples:
		var cell := VBoxContainer.new()
		cell.custom_minimum_size = Vector2(80, 58)
		cell.set_meta("item_icon", sample[0])
		grid.add_child(cell)
		var icon := TextureRect.new()
		icon.texture = load("res://assets/items/%s.png" % sample[0])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(32, 32)
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(icon)
		var label := Label.new()
		label.text = sample[1]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 9)
		cell.add_child(label)
	tabs.current_tab = 1


## Pets e cavalo: amostras locais; não modificam adoção, compra ou montaria.
func _build_pet_samples() -> void:
	var specs := [["dog", "Cão", PetLayer.SHEETS["dog"]], ["cat", "Gato", PetLayer.SHEETS["cat"]], ["horse", "Cavalo", HorseLayer.SHEET]]
	for i in range(specs.size()):
		var cell := Vector2i(14 + i * 3, 19)
		var sprite := Sprite2D.new()
		sprite.texture = specs[i][2]
		AnimalVisual.configure(sprite, specs[i][0])
		sprite.position = map.cell_to_world(cell) - global_position
		sprite.set_meta("animal_demo", specs[i][0])
		add_child(sprite)
		animal_demos[cell] = {"sprite": sprite, "kind": specs[i][0], "walking": false}
		_label(specs[i][1], cell, Vector2(0, 10))
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
