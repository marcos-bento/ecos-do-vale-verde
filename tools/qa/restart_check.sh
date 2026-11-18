#!/bin/sh
# Save com reinício real do processo (F5-04): roda as 5 fases de tools/qa/restart_check.gd,
# cada uma num processo novo do Godot. Uso (na raiz do projeto; no Windows, pelo Git Bash):
#   GODOT="/e/Arquivos/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe" sh tools/qa/restart_check.sh
# Sai com 0 se as 5 fases passarem.
G="${GODOT:-godot}"
FAILED=0
for PHASE in 1 2 3 4 5; do
	if ! "$G" --headless --path . res://tools/qa/restart_check.tscn -- --phase=$PHASE; then
		FAILED=$((FAILED + 1))
	fi
done
[ $FAILED -eq 0 ] && echo "== reinício: TODAS AS FASES OK ==" || echo "== reinício: $FAILED fase(s) com falha =="
exit $FAILED
