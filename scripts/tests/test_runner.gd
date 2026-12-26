# Roda as suítes de teste como cena (assim os Autoloads GameState/SaveManager existem).
# Todas:   godot --headless --path . res://scripts/tests/test_runner.tscn
# Algumas: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_b
# Exit code = total de falhas (ou 99 em caso de timeout).
extends Node

const SUITES := ["test_package_a", "test_touch_controls", "test_package_b", "test_package_c", "test_package_d", "test_package_e", "test_menu_audio", "test_package_f", "test_package_g", "test_package_h", "test_package_i", "test_package_j", "test_package_k", "test_package_l", "test_package_m", "test_package_n", "test_quarry", "test_package_o", "test_package_p", "test_package_q", "test_package_r", "test_inventory", "test_backpack", "test_package_s", "test_debug_room", "test_ajustes", "test_craft", "test_mina", "test_golem", "test_build", "test_map", "test_player_actions", "test_pesca", "test_arvores", "test_precos", "test_mapas", "test_vizinhos", "test_qualidade", "test_restauro", "test_saves", "test_volume", "test_moradores", "test_feira", "test_correio", "test_colmeia", "test_estufa", "test_animais", "test_varas", "test_ano2", "test_cavalo", "test_casas", "test_postes", "test_creditos", "test_artisan_animation", "test_arte_2x", "test_lavoura_nova", "test_janelas", "test_item_up", "test_cerca", "test_estacoes", "test_diario", "test_quests", "test_falas", "test_historia2", "test_arte_codex", "test_abrigos", "test_aguas", "test_historia3", "test_efeitos_codex", "test_ilustracoes", "test_filhotes", "test_silo_pegadas", "test_caderno", "test_luz_reflexos", "test_reacoes_capitulos", "test_historia4", "test_historia5", "test_ano2_historia", "test_codex_historia", "test_ano2_casas", "test_historias_moradores", "test_ano3", "test_pendencias", "test_abertura", "test_interiores_modulares", "test_fazenda_modular", "test_profundidade", "test_mapas_modulares", "test_margens_rio", "test_reflexo_jogador"]
const TIMEOUT_SECONDS := 420.0 # 23/12: a bateria inteira (85 suítes) já passa de 300 s de tempo de jogo


func _ready() -> void:
	# Garante que o processo termina mesmo se uma suíte travar.
	get_tree().create_timer(TIMEOUT_SECONDS, true, false, true).timeout.connect(func() -> void:
		printerr("TIMEOUT: testes passaram de %d s" % TIMEOUT_SECONDS)
		get_tree().quit(99))
	# Sem tocar som nos testes (o registro Sfx.history continua); não grava a preferência do jogador.
	# Clima e saúde (Pacote I) são sorteados: as suítes antigas rodam sem; test_package_i liga.
	GameState.climate_enabled = false
	GameState.clock_enabled = false
	# Qualidade da colheita também é sorteada: as suítes colhem normal; test_qualidade sorteia ou força.
	GameState.quality_override = ""
	Sfx.muted = true
	# Pacote N: teclas e tamanho de texto do jogo, sem ler nem gravar a preferência do jogador.
	Controls.use_settings_file("user://test_saves/controls_settings.cfg")
	Music.muted = true
	Music.fade_time = 0.0
	# A2: volume sem ler nem gravar a preferência do jogador (tudo em 100%; Sfx/Music seguem mudos).
	Volume.settings_path = "user://test_saves/volume_settings.cfg"
	DirAccess.remove_absolute(Volume.settings_path)
	Volume.levels = {"master": 1.0, "music": 1.0, "sfx": 1.0, "ambient": 1.0}
	for key: String in Volume.BUSES:
		Volume._apply(key)
	# A1: slot 1 e preferência de último slot fora do arquivo do jogador.
	SaveManager.settings_path = "user://test_saves/save_settings.cfg"
	SaveManager.slot = 1
	_run_all.call_deferred()


func _run_all() -> void:
	var requested := Array(OS.get_cmdline_user_args())
	var suites := requested if not requested.is_empty() else SUITES
	var total := 0
	for suite_name: String in suites:
		print("\n== %s" % suite_name)
		# Uma suíte que liga o clima não pode mudar a seguinte (26/12: dormir sem energia daria gripe).
		GameState.climate_enabled = false
		GameState.clock_enabled = false
		var suite: Node = load("res://scripts/tests/%s.gd" % suite_name).new()
		add_child(suite)
		var failures: int = await suite.run()
		suite.queue_free()
		await get_tree().process_frame
		total += failures
	print("\n==== %s — %d falha(s) no total" % ["OK" if total == 0 else "FALHOU", total])
	get_tree().quit(total)
