## Diário (Fase 7, Pacote Q), aberto pelo menu de pausa ou pela tecla J: cinco abas.
## Jornal (12/12) — pedidos dos moradores, do quadro, a restauração do vale, encomendas e o que já foi
## concluído. Moradores (12/12) — ficha de cada morador conhecido: ofício, casa, corações, aniversário,
## onde costuma estar agora e os gostos já descobertos (inclusive alergias). Ecos (12/12) — as 8
## lembranças do vale, com a pista das que faltam e "Rever" nas vistas.
## Coleções — cada item que já colheu, pescou, coletou ou minerou, com quantas vezes ("?" e ícone
## apagado no que ainda não achou). Conquistas — as metas com o progresso ou o dia em que conseguiu.
## Montado em código, acima do menu de pausa (como a tela de Controles).
class_name JournalScreen
extends CanvasLayer

signal closed

enum Tab { JOURNAL, RESIDENTS, ECOS, PHOTOS, COLLECTIONS, ACHIEVEMENTS }

var overlay: ColorRect
var rows: VBoxContainer
var summary_label: Label
var journal_button: Button
var residents_button: Button
var ecos_button: Button
var photos_button: Button
## Foto do álbum em tela cheia (toque fecha).
var viewer: PictureCard
## Caderno da Marina (20/12), aberto pelo botão no alto das Coleções.
var caderno: CadernoScreen
var collections_button: Button
var achievements_button: Button
var back_button: Button
var eco_scene: EcoScene
var tab := Tab.JOURNAL
const TAB_ICONS := ["res://assets/ui/aba_jornal.png", "res://assets/ui/aba_moradores.png", "res://assets/ui/aba_ecos.png"]
const SEAL_ICON := "res://assets/ui/selo_candidato.png"
const ALLERGY_ICON := "res://assets/ui/icone_alergia.png"


func _ready() -> void:
	layer = 21
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.7)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.12, 0.1, 0.98)
	style.border_color = Color(0.58, 0.44, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", style)
	UiSkin.dress_panel(panel) # interface tradicional (06/12): pergaminho
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)
	var title := Label.new()
	title.text = "Diário"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	box.add_child(title)
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 3)
	box.add_child(tabs)
	journal_button = _button("Jornal", 64)
	_tab_icon(journal_button, TAB_ICONS[0])
	journal_button.pressed.connect(show_tab.bind(Tab.JOURNAL))
	tabs.add_child(journal_button)
	residents_button = _button("Moradores", 64)
	_tab_icon(residents_button, TAB_ICONS[1])
	residents_button.pressed.connect(show_tab.bind(Tab.RESIDENTS))
	tabs.add_child(residents_button)
	ecos_button = _button("Ecos", 64)
	_tab_icon(ecos_button, TAB_ICONS[2])
	ecos_button.pressed.connect(show_tab.bind(Tab.ECOS))
	tabs.add_child(ecos_button)
	photos_button = _button("Fotos", 56)
	photos_button.pressed.connect(show_tab.bind(Tab.PHOTOS))
	tabs.add_child(photos_button)
	collections_button = _button("Coleções", 64)
	collections_button.pressed.connect(show_tab.bind(Tab.COLLECTIONS))
	tabs.add_child(collections_button)
	achievements_button = _button("Conquistas", 64)
	achievements_button.pressed.connect(show_tab.bind(Tab.ACHIEVEMENTS))
	tabs.add_child(achievements_button)
	summary_label = Label.new()
	summary_label.add_theme_font_size_override("font_size", 10)
	summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(summary_label)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(440, 220)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var inner := MarginContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("margin_right", 12)
	scroll.add_child(inner)
	rows = VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 3)
	inner.add_child(rows)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(buttons)
	back_button = _button("Voltar", 90)
	back_button.pressed.connect(close)
	buttons.add_child(back_button)
	viewer = PictureCard.new()
	viewer.name = "AlbumViewer"
	add_child(viewer)
	viewer.layer = 23
	eco_scene = EcoScene.new()
	eco_scene.name = "EcoScene"
	add_child(eco_scene)
	caderno = CadernoScreen.new()
	caderno.name = "CadernoMarina"
	add_child(caderno)
	caderno.closed.connect(func() -> void: back_button.grab_focus.call_deferred())
	eco_scene.finished.connect(func(_id: String) -> void: _refresh_if_open())
	GameState.journal_changed.connect(_refresh_if_open)
	GameState.inventory_changed.connect(_refresh_if_open)
	GameState.friendship_changed.connect(func(_id: String) -> void: _refresh_if_open())
	GameState.achievement_unlocked.connect(func(_id: String) -> void: _refresh_if_open())


func is_open() -> bool:
	return overlay.visible


func open(start_tab: Tab = Tab.JOURNAL) -> void:
	tab = start_tab
	overlay.visible = true
	_rebuild()
	Sfx.play("pagina")
	back_button.grab_focus()


func close() -> void:
	if not is_open():
		return
	if eco_scene.is_playing():
		eco_scene.finish()
	overlay.visible = false
	Sfx.play("fechar")
	closed.emit()


func show_tab(new_tab: Tab) -> void:
	tab = new_tab
	Sfx.play("pagina")
	_rebuild()


func _input(event: InputEvent) -> void:
	if is_open() and not eco_scene.is_playing() and not viewer.is_showing() and not caderno.is_open() and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		close()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()


## Textos das linhas (para os testes).
func row_texts() -> PackedStringArray:
	var out := PackedStringArray()
	for row in rows.get_children():
		if row.is_queued_for_deletion():
			continue
		var text := (row as Label).text + " " if row is Label else ""
		for label in row.find_children("*", "Label", true, false):
			text += (label as Label).text + " "
		out.append(text.strip_edges())
	return out


func _refresh_if_open() -> void:
	if is_open():
		_rebuild.call_deferred()


func _rebuild() -> void:
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	_mark_tab(journal_button, tab == Tab.JOURNAL)
	_mark_tab(residents_button, tab == Tab.RESIDENTS)
	_mark_tab(ecos_button, tab == Tab.ECOS)
	_mark_tab(photos_button, tab == Tab.PHOTOS)
	_mark_tab(collections_button, tab == Tab.COLLECTIONS)
	_mark_tab(achievements_button, tab == Tab.ACHIEVEMENTS)
	match tab:
		Tab.JOURNAL:
			_build_journal()
		Tab.RESIDENTS:
			_build_residents()
		Tab.ECOS:
			_build_ecos()
		Tab.PHOTOS:
			_build_photos()
		Tab.COLLECTIONS:
			_build_collections()
		_:
			_build_achievements()


# ---------------------------------------------------------------- Jornal (12/12)

func _build_journal() -> void:
	var active := 0
	var finished := 0
	# Histórias (quests do roteiro, 14/12): em andamento, com o passo atual e quanto falta.
	var running: Array = QuestBook.ORDER.filter(func(id: String) -> bool: return GameState.quest_status(id) == "active")
	if not running.is_empty():
		_header("Histórias")
		for quest_id: String in running:
			var q: Dictionary = QuestBook.QUESTS[quest_id]
			var step := GameState.quest_step(quest_id)
			var progress := GameState.quest_goal_progress(quest_id)
			var detail := String(step["text"])
			if int(progress["need"]) > 1:
				detail += " (%d/%d)" % [int(progress["have"]), int(progress["need"])]
			_entry("%s · com %s" % [q["title"], _npc_name(q["npc"])], detail, "quest:" + quest_id,
				bool(progress["done"]) and step.has("talk"))
			active += 1
	# Pistas: quests que ainda não começaram, mas de que o jogador já ouviu falar.
	var hints: Array = QuestBook.ORDER.filter(func(id: String) -> bool: return GameState.quest_hint_visible(id))
	if not hints.is_empty():
		_header("Pistas")
		for quest_id: String in hints:
			var q: Dictionary = QuestBook.QUESTS[quest_id]
			var hint_text := String(q["hint"]["text"])
			if quest_id == "pipoca":
				hint_text += " (%d de %d colheitas vendidas)" % [mini(GameState.crops_shipped, QuestBook.PIPOCA_SHIPPED), QuestBook.PIPOCA_SHIPPED]
			var hint := _small("? " + hint_text, 9, UiSkin.INK_SOFT)
			hint.set_meta("entry", "hint:" + quest_id)
			hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rows.add_child(hint)
	# Pedidos que um morador fez na conversa e ainda não foram entregues.
	var asked: Array = []
	for npc_id: String in GameData.NPCS:
		var request_id := GameState.open_request(npc_id)
		if request_id != "" and int(GameState.requests.get(request_id, {}).get("asked_day", 0)) > 0:
			asked.append(request_id)
	if not asked.is_empty():
		_header("Pedidos dos moradores")
		for request_id: String in asked:
			var r: Dictionary = GameData.REQUESTS[request_id]
			var have := GameState.item_count(r["item"])
			_entry("%s: %d %s" % [_npc_name(r["npc"]), int(r["quantity"]), GameData.item_name(r["item"]).to_lower()],
				"Recompensa: %d moedas e amizade · você tem %d" % [int(r["reward"]), have], "request:" + request_id,
				have >= int(r["quantity"]))
			active += 1
	# Quadro de avisos da semana.
	var open_board: Array = GameState.board_requests().filter(func(r: Dictionary) -> bool: return not r["done"])
	if not open_board.is_empty():
		var week_end := GameData.board_week_end(GameData.board_week(GameState.day))
		_header("Quadro de avisos · até %s" % GameData.calendar_text(week_end))
		for r: Dictionary in open_board:
			var have := GameState.item_count(r["item"])
			_entry("%s: %d %s" % [_npc_name(r["npc"]), int(r["quantity"]), GameData.item_name(r["item"]).to_lower()],
				"Paga %d moedas · você tem %d" % [int(r["reward"]), have], "board:" + String(r["id"]), have >= int(r["quantity"]))
			active += 1
	# Restaurar o vale: projetos em andamento.
	var projects: Array = []
	for project_id: String in GameData.RESTORE_PROJECTS:
		if not GameState.is_restored(project_id):
			projects.append(project_id)
	if not projects.is_empty():
		_header("Restaurar o vale")
		for project_id: String in projects:
			var p: Dictionary = GameData.RESTORE_PROJECTS[project_id]
			var parts := PackedStringArray()
			for collection_id: String in p["collections"]:
				var mark := "✓" if GameState.restore_collection_done(collection_id) else "·"
				parts.append("%s %s" % [mark, p["collections"][collection_id]["name"]])
			var status := "fica pronto amanhã" if GameState.restore_pending(project_id) else "%d/%d coleções" % [
				GameState.restore_project_progress(project_id), p["collections"].size()]
			_entry("%s · %s" % [p["name"], status], "  ".join(parts), "restore:" + project_id, false)
			active += 1
	# Encomenda na ferraria e obra na Carpintaria (História 3).
	var header_done := false
	for job: Array in [[GameState.forge, "Joana", "forge"], [GameState.works, "Dita", "works"]]:
		var pending: Dictionary = job[0]
		if String(pending.get("upgrade", "")) == "":
			continue
		if not header_done:
			_header("Encomendas")
			header_done = true
		var upgrade: Dictionary = GameData.UPGRADES[pending["upgrade"]]
		_entry("%s: %s" % [job[1], upgrade["name"]], "Fica pronta no dia %s" % GameData.calendar_text(int(pending["ready_day"])),
			String(job[2]), false)
		active += 1
	if active == 0:
		_note("Nada pendente agora. Converse com os moradores e confira o quadro de avisos da vila.")
	# Concluídas.
	var done_lines := PackedStringArray()
	for quest_id: String in QuestBook.ORDER:
		if GameState.quest_status(quest_id) == "done":
			done_lines.append("História: %s · %s" % [QuestBook.QUESTS[quest_id]["title"],
				GameData.calendar_text(int(GameState.quests[quest_id]["done"]))])
	for request_id: String in GameData.REQUESTS:
		if GameState.is_request_done(request_id):
			var r: Dictionary = GameData.REQUESTS[request_id]
			done_lines.append("Pedido de %s: %d %s" % [_npc_name(r["npc"]), int(r["quantity"]), GameData.item_name(r["item"]).to_lower()])
	for project_id: String in GameData.RESTORE_PROJECTS:
		if GameState.is_restored(project_id):
			done_lines.append("%s restaurado · %s" % [GameData.RESTORE_PROJECTS[project_id]["name"],
				GameData.calendar_text(int(GameState.restore["restored"][project_id]))])
	if GameState.is_restored(GameData.RESTORE_FINAL):
		done_lines.append("%s reformado · o vale está restaurado" % GameData.RESTORE_FINAL_NAME)
	var board_done := int(GameState.board.get("done_total", 0))
	if board_done > 0:
		done_lines.append("Pedidos do quadro entregues: %d" % board_done)
	if not done_lines.is_empty():
		_header("Concluídas")
		for line in done_lines:
			_note("✓ " + line)
		finished = done_lines.size()
	summary_label.text = "Em andamento: %d  ·  Concluídas: %d" % [active, finished]


# ---------------------------------------------------------------- Moradores (12/12)

func _build_residents() -> void:
	var met := GameState.met_npcs()
	var known_tastes := 0
	var total_tastes := 0
	for npc_id in met:
		rows.add_child(_resident_row(npc_id))
	var strangers := 0
	for npc_id: String in GameData.NPCS:
		if not met.has(npc_id) and GameData.npc_present(npc_id):
			strangers += 1
	if strangers > 0:
		_note("Ainda falta conhecer %d morador%s. Dê uma volta pela vila e pela Estrada." % [strangers, "" if strangers == 1 else "es"])
	for npc_id in met:
		var definition := GameData.get_npc(npc_id)
		total_tastes += definition.loves.size() + definition.likes.size() + definition.dislikes.size() + definition.allergies.size()
		known_tastes += _counted_tastes(npc_id)
	summary_label.text = "Moradores conhecidos: %d de %d  ·  Gostos descobertos: %d de %d" % [met.size(),
		_present_count(), known_tastes, total_tastes]
	if met.is_empty():
		_note("Você ainda não conversou com ninguém. O Seu Tião costuma ficar no banco da praça.")


func _present_count() -> int:
	var count := 0
	for npc_id: String in GameData.NPCS:
		if GameData.npc_present(npc_id):
			count += 1
	return count


## Gostos descobertos que estão de fato na ficha do morador (um item que virou "neutro" não conta).
func _counted_tastes(npc_id: String) -> int:
	var definition := GameData.get_npc(npc_id)
	var count := 0
	var known := GameState.known_tastes(npc_id)
	for item_id: String in known:
		if definition.reaction_to(item_id) == known[item_id]:
			count += 1
	return count


func _resident_row(npc_id: String) -> Control:
	var definition := GameData.get_npc(npc_id)
	var row := HBoxContainer.new()
	row.set_meta("npc_id", npc_id)
	row.add_theme_constant_override("separation", 6)
	var face := TextureRect.new()
	# Retrato HD do Codex (20/12) na roupa da estação, à metade (48 px); sem ele, o de 32.
	var hd := GameData.hd_portrait(npc_id)
	face.texture = hd if hd != null else GameData.npc_portrait(npc_id)
	face.custom_minimum_size = Vector2(48, 48) if hd != null else Vector2(32, 32)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(face)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 0)
	row.add_child(texts)
	var title := definition.display_name
	if definition.role != "":
		title += "  ·  " + definition.role
	var name_label := _small(title, 11, UiSkin.INK_TITLE)
	texts.add_child(name_label)
	var hearts := GameState.hearts(npc_id)
	var max_hearts := GameData.FRIENDSHIP_MAX / GameData.POINTS_PER_HEART
	var status := ""
	if GameState.spouse == npc_id:
		status = "  ·  casados"
	elif GameState.engaged == npc_id:
		status = "  ·  noivado: casamento amanhã"
	elif GameData.MARRIAGE_CANDIDATES.has(npc_id):
		status = "  ·  pode casar"
	var hearts_row := HBoxContainer.new()
	hearts_row.add_theme_constant_override("separation", 3)
	texts.add_child(hearts_row)
	hearts_row.add_child(_small("♥".repeat(hearts) + "♡".repeat(max_hearts - hearts) + status, 10, UiSkin.MONEY))
	if GameData.MARRIAGE_CANDIDATES.has(npc_id) and GameState.spouse != npc_id:
		hearts_row.add_child(_icon(SEAL_ICON, "Selo"))
	var info := PackedStringArray()
	var birthday := GameData.birthday_text(npc_id)
	if birthday != "":
		info.append("Aniversário: " + birthday + _birthday_hint(npc_id))
	if definition.home != "":
		info.append("Mora: " + definition.home)
	info.append("Agora: " + _where_now(npc_id))
	texts.add_child(_small("  ·  ".join(info), 9, UiSkin.INK))
	for reaction: String in GameData.TASTE_ORDER:
		var line := _taste_line(npc_id, reaction)
		if line != "":
			var label := _small(line, 9, UiSkin.INK_SOFT if reaction != "allergy" else Color(0.62, 0.22, 0.18))
			label.set_meta("reaction", reaction)
			if reaction == "allergy":
				var allergy_row := HBoxContainer.new()
				allergy_row.add_theme_constant_override("separation", 3)
				allergy_row.add_child(_icon(ALLERGY_ICON, "Alergia"))
				allergy_row.add_child(label)
				texts.add_child(allergy_row)
			else:
				texts.add_child(label)
	return row


## "(hoje!)" ou "(em 3 dias)" quando falta até uma semana.
func _birthday_hint(npc_id: String) -> String:
	for ahead in 8:
		if GameData.birthday_on(GameState.day + ahead) == npc_id:
			return " (hoje!)" if ahead == 0 else " (amanhã)" if ahead == 1 else " (em %d dias)" % ahead
	return ""


func _where_now(npc_id: String) -> String:
	if GameState.spouse == npc_id:
		return "mora com você"
	var slot := GameData.npc_slot(npc_id, GameState.minutes, GameState.is_wet_today(), GameState.festival_today() != "")
	return String(GameData.PLACE_WORDS.get(String(slot["map"]), "por aí"))


## "Ama: morango, cenoura, ? ?" — o que já descobriu e um "?" por item que falta. "" se não houver
## nada dessa reação na ficha do morador.
func _taste_line(npc_id: String, reaction: String) -> String:
	var definition := GameData.get_npc(npc_id)
	var all: PackedStringArray = {"love": definition.loves, "like": definition.likes, "dislike": definition.dislikes,
		"allergy": definition.allergies}[reaction]
	if all.is_empty():
		return ""
	var known := GameState.known_tastes(npc_id)
	var names := PackedStringArray()
	var missing := 0
	for item_id in all:
		if known.get(item_id, "") == reaction:
			names.append(GameData.item_name(item_id).to_lower())
		else:
			missing += 1
	if reaction == "allergy" and not names.is_empty() and definition.allergy_label != "":
		return "%s: %s (%s)%s" % [GameData.TASTE_TITLES[reaction], definition.allergy_label, ", ".join(names),
			" e mais coisas" if missing > 0 else ""]
	for i in mini(missing, 5):
		names.append("?")
	if missing > 5:
		names.append("+%d" % (missing - 5))
	return "%s: %s" % [GameData.TASTE_TITLES[reaction], ", ".join(names)]


# ---------------------------------------------------------------- Ecos (12/12)

func _build_ecos() -> void:
	for i in GameData.ECO_ORDER.size():
		var eco_id: String = GameData.ECO_ORDER[i]
		var eco: Dictionary = GameData.ECOS[eco_id]
		var seen := GameState.eco_seen(eco_id)
		var row := HBoxContainer.new()
		row.set_meta("eco_id", eco_id)
		row.add_theme_constant_override("separation", 6)
		var frame := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = EcoScene.SEPIA if seen else Color(0.12, 0.09, 0.07)
		style.border_color = Color(0.72, 0.58, 0.38) if seen else Color(0.35, 0.28, 0.22)
		style.set_border_width_all(2)
		style.set_corner_radius_all(2)
		frame.add_theme_stylebox_override("panel", style)
		frame.custom_minimum_size = Vector2(56, 32)
		frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var number := Label.new()
		number.text = str(i + 1) if seen else "?"
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number.add_theme_font_size_override("font_size", 14)
		number.add_theme_color_override("font_color", EcoScene.CREAM if seen else Color(0.55, 0.46, 0.36))
		frame.add_child(number)
		row.add_child(frame)
		var texts := VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.add_theme_constant_override("separation", 0)
		row.add_child(texts)
		if seen:
			texts.add_child(_small("Eco %d · %s" % [i + 1, eco["title"]], 11, UiSkin.INK_TITLE))
			texts.add_child(_small("Contado por %s · visto em %s" % [EcoScene.narrator_name(eco["narrator"]),
				GameData.calendar_text(GameState.eco_seen_day(eco_id))], 9, UiSkin.INK_SOFT))
			var again := _button("Rever", 56)
			again.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			again.pressed.connect(replay_eco.bind(eco_id))
			UiSkin.secondary(again)
			row.add_child(again)
		else:
			texts.add_child(_small("Eco %d · ainda não visto" % (i + 1), 11, UiSkin.INK_SOFT))
			var hint := _small(String(eco["hint"]), 9, UiSkin.INK_SOFT)
			hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			texts.add_child(hint)
		rows.add_child(row)
	var seen_count := GameState.ecos_seen_count()
	summary_label.text = "Ecos vistos: %d de %d" % [seen_count, GameData.ECO_ORDER.size()]
	if GameState.eco_seen(GameData.ECO_FINAL):
		_note("O Caderno da Aurora foi lido no Dia da Aurora, na praça, com a vila inteira.")
		var again := Button.new()
		again.text = "Rever: O Caderno da Aurora"
		again.pressed.connect(func() -> void: replay_eco(GameData.ECO_FINAL))
		rows.add_child(again)
	elif seen_count == GameData.ECO_ORDER.size():
		_note("Com os 8 Ecos, o Caderno da Aurora está completo. Algo vai acontecer no Dia da Aurora (28 de outono).")


# ---------------------------------------------------------------- Fotos do Rafa (20/12)

## Álbum: as fotos que o Rafa deixou (paisagens do vale e das festas), em miniaturas; tocar abre em
## tela cheia. As que faltam aparecem como moldura vazia com a dica.
func _build_photos() -> void:
	if not GameData.npc_present(GameData.PHOTOGRAPHER) and GameState.photos.is_empty():
		_note("Ainda não há fotógrafo no vale. Dizem que o filho do Seu Zeca mexe com fotografia na cidade...")
		summary_label.text = "Fotos: 0 de %d" % GameData.PHOTOS.size()
		return
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	for entry: Dictionary in GameData.PHOTOS:
		grid.add_child(_photo_tile(entry))
	rows.add_child(grid)
	summary_label.text = "Fotos do Rafa: %d de %d" % [GameState.photos.size(), GameData.PHOTOS.size()]


func _photo_tile(entry: Dictionary) -> Control:
	var owned := GameState.has_photo(entry["id"])
	var tile := VBoxContainer.new()
	tile.set_meta("photo_id", entry["id"])
	tile.add_theme_constant_override("separation", 1)
	var frame := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.95, 0.91, 0.82) if owned else Color(0.12, 0.09, 0.07)
	style.border_color = Color(0.72, 0.58, 0.38) if owned else Color(0.35, 0.28, 0.22)
	style.set_border_width_all(3 if owned else 2)
	frame.add_theme_stylebox_override("panel", style)
	frame.custom_minimum_size = Vector2(134, 78)
	if owned:
		var button := TextureButton.new()
		button.texture_normal = load(String(entry["path"]))
		button.ignore_texture_size = true
		button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		button.custom_minimum_size = Vector2(128, 72)
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		button.pressed.connect(open_photo.bind(String(entry["id"])))
		frame.add_child(button)
	else:
		var mark := Label.new()
		mark.text = "?"
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mark.add_theme_font_size_override("font_size", 18)
		mark.add_theme_color_override("font_color", Color(0.55, 0.46, 0.36))
		frame.add_child(mark)
	tile.add_child(frame)
	var caption := _small(String(entry["title"]) if owned else _photo_hint(entry), 9, UiSkin.INK if owned else UiSkin.INK_SOFT)
	caption.custom_minimum_size = Vector2(134, 0)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tile.add_child(caption)
	return tile


## Dica da foto que falta, sem estragar surpresa.
func _photo_hint(entry: Dictionary) -> String:
	var need := String(entry["need"])
	if need.begins_with("festa:"):
		var parts := need.split(":")
		var name := String(GameData.festival(parts[1])["name"])
		return ("%s, ano 1" % name) if parts[2] == "1" else ("%s, do ano 2 em diante" % name)
	if need == "mine_open":
		return "Quando a pedreira abrir"
	if need.begins_with("restored:"):
		return "Quando o vale melhorar"
	return "O Rafa ainda vai trazer"


## Abre a foto do álbum em tela cheia (toque fecha). false se ainda não tem.
func open_photo(photo_id: String) -> bool:
	if not GameState.has_photo(photo_id):
		return false
	var entry := GameData.photo(photo_id)
	return viewer.show_picture(String(entry["path"]), "%s · foto do Rafa, %s" % [entry["title"],
		GameData.calendar_text(int(GameState.photos[photo_id]))], "", 0.0)


## "Rever" um Eco já visto (não muda o dia em que foi visto).
func replay_eco(eco_id: String) -> bool:
	if not GameState.eco_seen(eco_id):
		return false
	return eco_scene.play(eco_id, false)


# ---------------------------------------------------------------- peças comuns

func _header(text: String) -> void:
	rows.add_child(_small(text, 11, UiSkin.INK_TITLE))


func _note(text: String) -> void:
	var label := _small(text, 9, UiSkin.INK_SOFT)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(label)


## Uma linha do Jornal: o que fazer e o detalhe. `ready` = já tem tudo para entregar (marca verde).
func _entry(text: String, detail: String, key: String, ready: bool) -> void:
	var box := VBoxContainer.new()
	box.set_meta("entry", key)
	box.add_theme_constant_override("separation", 0)
	box.add_child(_small(("✓ " if ready else "• ") + text, 10, Color(0.2, 0.45, 0.16) if ready else UiSkin.INK))
	var detail_label := _small("   " + detail, 9, UiSkin.INK_SOFT)
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(detail_label)
	rows.add_child(box)


func _small(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _npc_name(npc_id: String) -> String:
	var definition := GameData.get_npc(npc_id)
	return definition.display_name if definition != null else npc_id


func _build_collections() -> void:
	var found := 0
	var total := 0
	# O caderno da Marina chega com ela (verão 10).
	if GameData.npc_present("marina"):
		var open_caderno := _button("Caderno da Marina", 150)
		open_caderno.name = "AbrirCaderno"
		open_caderno.pressed.connect(func() -> void: caderno.open())
		rows.add_child(open_caderno)
	for category: String in GameData.JOURNAL_CATEGORIES:
		var items := GameData.journal_items(category)
		var seen := 0
		for item_id in items:
			if GameState.journal_count(category, item_id) > 0:
				seen += 1
		found += seen
		total += items.size()
		var header := Label.new()
		header.text = "%s  %d/%d" % [GameData.JOURNAL_TITLES[category], seen, items.size()]
		header.add_theme_font_size_override("font_size", 11)
		header.add_theme_color_override("font_color", UiSkin.INK_TITLE)
		rows.add_child(header)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 4)
		flow.add_theme_constant_override("v_separation", 2)
		flow.set_meta("category", category)
		rows.add_child(flow)
		for item_id in items:
			flow.add_child(_tile(category, item_id))
	summary_label.text = "Achados: %d de %d  ·  Ganhos na caixa: %d moedas" % [found, total, int(GameState.journal.get("earned", 0))]


func _tile(category: String, item_id: String) -> Control:
	var count := GameState.journal_count(category, item_id)
	var tile := VBoxContainer.new()
	tile.custom_minimum_size = Vector2(40, 0)
	tile.add_theme_constant_override("separation", 0)
	tile.set_meta("item_id", item_id)
	var icon := TextureRect.new()
	icon.texture = GameData.get_item(item_id).icon
	icon.custom_minimum_size = Vector2(24, 24)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if count == 0:
		icon.modulate = Color(0, 0, 0, 0.55)
	tile.add_child(icon)
	var label := Label.new()
	label.text = "×%d" % count if count > 0 else "?"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 9)
	tile.add_child(label)
	tile.tooltip_text = GameData.item_name(item_id) if count > 0 else "Ainda não encontrado"
	return tile


func _build_achievements() -> void:
	for achievement_id: String in GameData.ACHIEVEMENTS:
		var a: Dictionary = GameData.ACHIEVEMENTS[achievement_id]
		var done := GameState.has_achievement(achievement_id)
		var row := HBoxContainer.new()
		row.set_meta("achievement_id", achievement_id)
		row.add_theme_constant_override("separation", 6)
		var mark := Label.new()
		mark.text = "★" if done else "☆"
		mark.custom_minimum_size = Vector2(14, 0)
		mark.add_theme_color_override("font_color", UiSkin.MONEY if done else UiSkin.INK_SOFT)
		row.add_child(mark)
		# Medalha do Codex (19/12) ao lado da estrela, na conquista feita.
		var medal := ProgressFx.medal(achievement_id) if done else null
		if medal != null:
			var icon := TextureRect.new()
			icon.texture = medal
			icon.custom_minimum_size = Vector2(24, 24)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.name = "Medalha"
			row.add_child(icon)
		var texts := VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.add_theme_constant_override("separation", 0)
		var name_label := Label.new()
		name_label.text = String(a["name"])
		name_label.add_theme_font_size_override("font_size", 11)
		texts.add_child(name_label)
		var info := Label.new()
		info.text = String(a["info"])
		info.add_theme_font_size_override("font_size", 9)
		info.add_theme_color_override("font_color", UiSkin.INK_SOFT)
		texts.add_child(info)
		row.add_child(texts)
		var progress := GameState.achievement_progress(achievement_id)
		var state := Label.new()
		state.text = "dia %d" % GameState.achievements[achievement_id] if done else "%d/%d" % [progress[0], progress[1]]
		state.add_theme_font_size_override("font_size", 10)
		state.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		state.custom_minimum_size = Vector2(46, 0)
		row.add_child(state)
		rows.add_child(row)
	summary_label.text = "Conquistas: %d de %d" % [GameState.achievements.size(), GameData.ACHIEVEMENTS.size()]


## Aba ativa em verde (interface tradicional, 06/12) e marcada por "▸ ◂"; a outra de madeira.
func _mark_tab(button: Button, active: bool) -> void:
	var base := button.get_meta("base_text", button.text) as String
	button.set_meta("base_text", base)
	button.text = "▸ %s ◂" % base if active else base
	if active:
		UiSkin.primary(button)
	else:
		UiSkin.secondary(button)


## Ícone 16×16 do Codex (selo de candidato, alergia), nítido.
func _icon(path: String, icon_name: String) -> TextureRect:
	var icon := TextureRect.new()
	icon.name = icon_name
	icon.texture = load(path)
	icon.custom_minimum_size = Vector2(12, 12)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return icon


## Ícones das abas novas (Codex, 19/12): 32×32 desenhados em 16×16 ao lado do texto.
func _tab_icon(button: Button, path: String) -> void:
	button.icon = load(path)
	button.add_theme_constant_override("icon_max_width", 14)
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.custom_minimum_size.x += 12


func _button(text: String, width: float) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(width, 22)
	button.add_theme_font_size_override("font_size", 12)
	return button
