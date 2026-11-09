# Roda as suítes de teste como cena (assim os Autoloads GameState/SaveManager existem).
# Todas:   godot --headless --path . res://scripts/tests/test_runner.tscn
# Algumas: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_b
# Exit code = total de falhas (ou 99 em caso de timeout).
extends Node

const SUITES := ["test_package_a", "test_touch_controls", "test_package_b", "test_package_c", "test_package_d", "test_package_e", "test_menu_audio"]
const TIMEOUT_SECONDS := 120.0


func _ready() -> void:
	# Garante que o processo termina mesmo se uma suíte travar.
	get_tree().create_timer(TIMEOUT_SECONDS, true, false, true).timeout.connect(func() -> void:
		printerr("TIMEOUT: testes passaram de %d s" % TIMEOUT_SECONDS)
		get_tree().quit(99))
	# Sem tocar som nos testes (o registro Sfx.history continua); não grava a preferência do jogador.
	Sfx.muted = true
	Music.muted = true
	Music.fade_time = 0.0
	_run_all.call_deferred()


func _run_all() -> void:
	var requested := Array(OS.get_cmdline_user_args())
	var suites := requested if not requested.is_empty() else SUITES
	var total := 0
	for suite_name: String in suites:
		print("\n== %s" % suite_name)
		var suite: Node = load("res://scripts/tests/%s.gd" % suite_name).new()
		add_child(suite)
		var failures: int = await suite.run()
		suite.queue_free()
		await get_tree().process_frame
		total += failures
	print("\n==== %s — %d falha(s) no total" % ["OK" if total == 0 else "FALHOU", total])
	get_tree().quit(total)
