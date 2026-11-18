#!/bin/sh
# Build de distribuição para Windows (F5-07): exporta o .exe (pacote embutido), junta créditos,
# licenças do Godot e notas de versão, e compacta em build/windows/EcosDoValeVerde_v<versão>.zip.
# Uso (na raiz do projeto; no Windows, pelo Git Bash):
#   GODOT="/e/Arquivos/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe" sh tools/release/build_windows.sh
# Precisa dos modelos de exportação 4.7.2 instalados (Editor > Gerenciar modelos de exportação).
set -e
G="${GODOT:-godot}"
VERSION=$(grep '^config/version=' project.godot | cut -d'"' -f2)
OUT=build/windows
DIST="$OUT/EcosDoValeVerde_v$VERSION"
rm -rf "$DIST"
mkdir -p "$DIST"
"$G" --headless --path . --export-release "Windows Desktop" "$DIST/EcosDoValeVerde.exe"
"$G" --headless --path . --script res://tools/release/write_licenses.gd -- "$DIST/LICENCAS_TERCEIROS.txt"
cp assets/CREDITS.md "$DIST/CREDITOS.md"
cp docs/NOTAS_DE_VERSAO.md "$DIST/NOTAS_DE_VERSAO.md"
if command -v zip >/dev/null 2>&1; then
	(cd "$OUT" && rm -f "EcosDoValeVerde_v$VERSION.zip" && zip -qr "EcosDoValeVerde_v$VERSION.zip" "EcosDoValeVerde_v$VERSION")
	echo "Pacote: $OUT/EcosDoValeVerde_v$VERSION.zip"
elif command -v powershell >/dev/null 2>&1; then
	powershell -NoProfile -Command "Compress-Archive -Force -Path '$DIST' -DestinationPath '$OUT/EcosDoValeVerde_v$VERSION.zip'"
	echo "Pacote: $OUT/EcosDoValeVerde_v$VERSION.zip"
else
	echo "Pasta pronta (sem zip/powershell para compactar): $DIST"
fi
