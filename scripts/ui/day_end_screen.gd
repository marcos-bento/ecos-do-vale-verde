## Fim do dia: pergunta se quer dormir, escurece a tela, mostra o resumo da noite (vendas e save) e clareia.
## Só apresenta e emite pedidos; quem passa o dia e salva é a cena principal.
class_name DayEndScreen
extends CanvasLayer

signal confirmed
signal cancelled
signal retry_save_requested
signal finished

## Duração do escurecer/clarear (0 nos testes).
@export var fade_time: float = 0.35

@onready var fade: ColorRect = %Fade
@onready var confirm_panel: Control = %ConfirmPanel
@onready var sleep_button: Button = %SleepButton
@onready var cancel_button: Button = %CancelButton
@onready var summary_panel: Control = %SummaryPanel
@onready var title_label: Label = %TitleLabel
@onready var sales_label: Label = %SalesLabel
@onready var save_label: Label = %SaveLabel
@onready var retry_button: Button = %RetryButton
@onready var continue_button: Button = %ContinueButton


## Pacote J: mantém os painéis fora do recorte da câmera e da barra de gestos.
var safe_area: SafeAreaFitter

func _ready() -> void:
	safe_area = SafeAreaFitter.attach(self, [confirm_panel, summary_panel])
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Interface tradicional (06/12): pergaminho nos dois painéis; dormir e continuar em verde.
	UiSkin.dress_panel($ConfirmPanel/Panel)
	UiSkin.dress_panel($SummaryPanel/Panel)
	($ConfirmPanel/Panel/VBox/Hint as Label).add_theme_color_override("font_color", UiSkin.INK_SOFT)
	UiSkin.primary(sleep_button)
	UiSkin.primary(continue_button)
	fade.color.a = 0.0
	fade.visible = false
	confirm_panel.visible = false
	summary_panel.visible = false
	sleep_button.pressed.connect(_on_sleep_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	retry_button.pressed.connect(func() -> void: retry_save_requested.emit())
	continue_button.pressed.connect(_on_continue_pressed)


## Algum painel ou a transição está na tela.
func is_open() -> bool:
	return confirm_panel.visible or summary_panel.visible or fade.visible


func ask_confirm() -> void:
	Sfx.play("abrir")
	confirm_panel.visible = true
	sleep_button.grab_focus()


func _on_sleep_pressed() -> void:
	if not confirm_panel.visible:
		return # toque duplo: a confirmação já foi aceita
	confirm_panel.visible = false
	confirmed.emit()


func _on_cancel_pressed() -> void:
	confirm_panel.visible = false
	Sfx.play("voltar")
	cancelled.emit()


func fade_out() -> void:
	fade.visible = true
	await _fade_to(1.0)


func fade_in() -> void:
	await _fade_to(0.0)
	fade.visible = false


func _fade_to(alpha: float) -> void:
	if fade_time <= 0.0:
		fade.color.a = alpha
		return
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(fade, "color:a", alpha, fade_time)
	await tween.finished


## report: resultado de GameState.end_day().
func show_summary(report: Dictionary, saved: bool, save_message: String) -> void:
	title_label.text = "Bom dia! Dia %d" % report["day"]
	var lines := PackedStringArray()
	for sale: Dictionary in report["sold"]:
		var line := "%d× %s: %d moedas" % [sale["quantity"], GameData.item_name(sale["item_id"]), sale["earned"]]
		# Primeira venda do item: o preço aparece (antes era "??").
		if bool(sale.get("discovered", false)):
			line += "  ·  preço descoberto: %d cada!" % int(sale.get("price", 0))
		lines.append(line)
	if lines.is_empty():
		lines.append("Nada foi enviado para venda.")
	else:
		# Ano 3: o que a Cooperativa do Vale pagou a mais (10% e o produto da semana).
		if int(report.get("coop_bonus", 0)) > 0:
			lines.append("Cooperativa do Vale: +%d moedas" % int(report["coop_bonus"]))
		lines.append("Total: %d moedas" % report["earned"])
	# Pasto (Pacote G): o que os animais deixaram e quem ficou sem comer.
	var pasture: Dictionary = report.get("animals", {})
	# Pacote Abrigos: as encomendas de bicho chegaram na porteira (sábado).
	if not (report.get("animal_orders", []) as Array).is_empty():
		lines.append("Chegou a encomenda na porteira: %s. Já está no curral." % ", ".join(PackedStringArray(report["animal_orders"])))
	if int(pasture.get("produced", 0)) > 0:
		lines.append("No pasto: %d %s para pegar." % [pasture["produced"], "produto" if int(pasture["produced"]) == 1 else "produtos"])
	var hungry: Array = pasture.get("hungry", [])
	if not hungry.is_empty():
		lines.append("Sem comer: %s (perdeu carinho)." % ", ".join(PackedStringArray(hungry)))
	# Estação, clima e saúde (Pacote I).
	if report.has("frost") and int(report["frost"]["hit"]) + int(report["frost"]["safe"]) > 0:
		var frost: Dictionary = report["frost"]
		var lines_frost := []
		if int(frost["hit"]) > 0:
			lines_frost.append("%d planta%s sem palha sofre%s com a geada" % [frost["hit"], "" if int(frost["hit"]) == 1 else "s", "u" if int(frost["hit"]) == 1 else "ram"])
		if int(frost["safe"]) > 0:
			lines_frost.append("%d protegida%s pela palha" % [frost["safe"], "" if int(frost["safe"]) == 1 else "s"])
		lines.append("Geada! " + ", ".join(PackedStringArray(lines_frost)) + ".")
	if report.has("season"):
		var change: Dictionary = report["season"]
		var season_name := String(change["name"])
		var died := int(change["died"])
		var lost := "" if died == 0 else " %d %s de outra estação %s." % [died, "planta" if died == 1 else "plantas", "morreu" if died == 1 else "morreram"]
		lines.append("Chegou %s %s!%s" % ["a" if season_name == "Primavera" else "o", season_name.to_lower(), lost])
	if report.has("weather") and GameState.climate_enabled:
		var today := String(GameData.WEATHER_NAMES[report["weather"]])
		var wet := GameData.WET_WEATHER.has(report["weather"])
		# A previsão de amanhã agora é na TV de casa (o resumo só diz o clima de hoje).
		lines.append("Hoje: %s%s." % [today.to_lower(), " (a lavoura já está regada)" if wet else ""])
		if report["weather"] == "tempestade":
			lines.append("Na tempestade, cada trabalho na lavoura cansa 1 a mais.")
	# Festivais (Pacote P): avisa no dia e na véspera.
	var festival := String(report.get("festival", ""))
	if festival != "":
		var f: Dictionary = GameData.festival(festival)
		lines.append("Hoje é dia de %s na praça da vila, das 10h às 18h! O Empório fica fechado." % f["name"])
	var next_festival := String(report.get("festival_tomorrow", ""))
	if next_festival != "":
		lines.append("Amanhã: %s na vila. Vai ter %s." % [GameData.festival(next_festival)["name"], GameData.festival(next_festival)["invite"]])
	# Aniversário do dia e pedidos novos no quadro de avisos.
	var birthday := String(report.get("birthday", ""))
	if birthday != "":
		lines.append("Hoje é aniversário de %s! Um presente hoje vale o dobro." % GameData.NPCS[birthday].display_name)
	# C1: colmeias com mel pronto.
	if int(report.get("hives", 0)) > 0:
		lines.append("Tem mel pronto em %s." % ("uma colmeia" if int(report["hives"]) == 1 else "%d colmeias" % int(report["hives"])))
	# B3: cartas novas.
	if int(report.get("mail", 0)) > 0:
		lines.append("Chegou %s no correio da fazenda!" % ("uma carta" if int(report["mail"]) == 1 else "%d cartas" % int(report["mail"])))
	# B1: a ferraria entregou a ferramenta melhorada.
	if String(report.get("forge_done", "")) != "":
		lines.append("A Joana terminou na forja: %s está pronta para usar!" % GameData.UPGRADES[report["forge_done"]]["name"])
	if String(report.get("works_done", "")) != "":
		lines.append("A Dita terminou a obra: %s está pronta!" % GameData.UPGRADES[report["works_done"]]["name"])
	# Filhotes (20/12): quem cresceu e quem nasceu.
	for name: String in report.get("grew", []):
		lines.append("%s cresceu e virou adulto!" % name)
	for birth: String in report.get("born", []):
		lines.append("Nasceu um filhote: %s!" % birth)
	# Fotos do Rafa (20/12): o que chegou no álbum do Diário.
	var new_photos: Array = report.get("photos", [])
	if not new_photos.is_empty():
		lines.append("O Rafa deixou %s no álbum do Diário." % ("uma foto nova" if new_photos.size() == 1 else "%d fotos novas" % new_photos.size()))
	if report.get("board_new", false):
		lines.append("Pedidos novos no quadro de avisos da vila.")
	# Restaurar o vale: lugares que ficaram prontos esta manhã.
	for project_id: String in report.get("restored", []):
		var line: String = GameData.RESTORE_DONE_LINES[project_id]
		lines.append(line % GameData.RESTORE_FINAL_REWARD if line.contains("%d") else line)
	# Casamento (Pacote S).
	if String(report.get("wedding", "")) != "":
		for wedding_line: String in GameData.WEDDING_LINES:
			lines.append(wedding_line % GameData.NPCS[report["wedding"]].display_name if wedding_line.contains("%s") else wedding_line)
	# Pacote T: irrigadores, corvos, receitas aprendidas e o programa de domingo.
	if int(report.get("sprinkled", 0)) > 0:
		lines.append("Os irrigadores regaram %d %s." % [report["sprinkled"], "célula" if int(report["sprinkled"]) == 1 else "células"])
	if String(report.get("crow", "")) != "":
		lines.append("Um corvo comeu um pé de %s! Espantalhos protegem a lavoura." % String(report["crow"]).to_lower())
	# Pacote U: o que as máquinas da mina fizeram desde ontem (os principais, numa linha).
	var made: Dictionary = report.get("factory", {})
	if not made.is_empty():
		var ids: Array = made.keys()
		ids.sort_custom(func(a: String, b: String) -> bool: return int(made[a]) > int(made[b]))
		var parts := PackedStringArray()
		for item_id: String in ids.slice(0, 3):
			parts.append("%d %s" % [made[item_id], GameData.item_name(item_id).to_lower()])
		lines.append("As máquinas da mina fizeram: %s%s." % [", ".join(parts), "..." if ids.size() > 3 else ""])
	# Pacote V: o que os golens fizeram hoje na fazenda.
	var golem_work: Dictionary = report.get("golems", {})
	if not golem_work.is_empty():
		var words := {"till": "arou %d", "plant": "plantou %d", "water": "regou %d", "harvest": "colheu %d", "feed": "alimentou %d bicho(s)",
			"pet": "fez %d carinho(s)", "collect": "recolheu %d produto(s)"}
		var parts := PackedStringArray()
		for op: String in words:
			if int(golem_work.get(op, 0)) > 0:
				parts.append(String(words[op]) % int(golem_work[op]))
		if not parts.is_empty():
			lines.append("Os golens: %s." % ", ".join(parts))
	for recipe_id: String in report.get("recipes", []):
		lines.append("Receita nova: %s." % GameData.item_name(recipe_id))
	if GameData.is_tv_cooking_day(int(report["day"])) and GameState.tv_recipe_today() != "":
		lines.append("Domingo: tem o programa %s na TV, com receita nova." % GameData.TV_COOKING_SHOW)
	# Conquistas da noite (Pacote Q), como as moedas que chegaram.
	for achievement_id: String in report.get("achievements", []):
		lines.append("Conquista: %s (veja no Diário)" % GameData.achievement_title(achievement_id))
	if report.get("fainted", false):
		if report.get("faint_reason", "clock") == "energy":
			lines.insert(0, "Sua energia acabou e você desmaiou. Acordou em casa no dia seguinte, com metade da energia.")
		else:
			lines.insert(0, "Você desmaiou de cansaço às 2h e acordou em casa, com metade da energia.")
		# Ano 2: com a Bia no vale, ela cuida de quem desmaia (acorda com 3/4 da energia).
		if report.get("bia_cuidou", false):
			lines[0] = lines[0].replace("com metade da energia", "com três quartos da energia, porque a Bia passou para ver você")
	if report.get("sick", false):
		lines.append("Você dormiu esgotado e acordou gripado: metade da energia hoje.")
	sales_label.text = "\n".join(lines)
	_show_medals(report.get("achievements", []))
	set_save_status(saved, save_message)
	summary_panel.visible = true
	if int(report["earned"]) > 0:
		Sfx.play("comprar") # moedas da caixa de envio
	continue_button.grab_focus()


## Medalhas das conquistas da noite (arte do Codex, 19/12), numa fileira logo abaixo do texto.
func _show_medals(ids: Array) -> void:
	var row := sales_label.get_parent().get_node_or_null("Medalhas") as HBoxContainer
	if row == null:
		row = HBoxContainer.new()
		row.name = "Medalhas"
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		sales_label.get_parent().add_child(row)
		sales_label.get_parent().move_child(row, sales_label.get_index() + 1)
	for child in row.get_children():
		child.queue_free()
	var added := 0
	for achievement_id: String in ids:
		var medal := ProgressFx.medal(achievement_id)
		if medal == null:
			continue
		var icon := TextureRect.new()
		icon.texture = medal
		icon.custom_minimum_size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		row.add_child(icon)
		added += 1
	row.visible = added > 0


func set_save_status(saved: bool, message: String) -> void:
	save_label.text = message
	save_label.add_theme_color_override("font_color", Color(0.75, 0.95, 0.7) if saved else Color(1, 0.6, 0.5))
	retry_button.visible = not saved


func _on_continue_pressed() -> void:
	if not summary_panel.visible:
		return
	summary_panel.visible = false
	Sfx.play("confirmar")
	finished.emit()
