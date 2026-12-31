#!/usr/bin/env bash
# Compila el mod sin abrir el juego: solo (dev), la versión pública, y junto a los mods instalados en MO2.
# Uso: JUEGO=<carpeta del juego> MODS=<carpeta mods de MO2> TRABAJO=<carpeta temporal> bash herramientas/compilar.sh
set -u
cd "$(dirname "$0")/.."
SCC="$MODS/redscript/engine/tools/scc.exe"
prepara() { rm -rf "$TRABAJO/$1"; mkdir -p "$TRABAJO/$1/r6/scripts/BlackRecoilNC" "$TRABAJO/$1/r6/cache"; cp "$JUEGO/r6/cache/final.redscripts" "$TRABAJO/$1/r6/cache/"; }
compila() {
  "$SCC" -compile "$(cygpath -w "$TRABAJO/$1/r6/scripts")" "$(cygpath -w "$TRABAJO/$1/r6/cache/final.redscripts")" 2>&1 |
    grep -A6 -E "ERROR|WARN|Compilation complete" | cut -c1-240 | head -60 | sed "s/^/$1: /"
}
for v in solo publica todos; do prepara $v; done
cp prototipo/r6/scripts/BlackRecoilNC/*.reds "$TRABAJO/solo/r6/scripts/BlackRecoilNC/"
cp publicar/dist/mod/r6/scripts/BlackRecoilNC/*.reds "$TRABAJO/publica/r6/scripts/BlackRecoilNC/"
for d in "$MODS"/*/r6/scripts; do case "$d" in *"Black Recoil NC"*) ;; *) cp -r "$d/." "$TRABAJO/todos/r6/scripts/" ;; esac; done
i=0   # los plugins de RED4ext traen sus scripts aparte; RedFunctions trae uno por versión del juego
while read -r f; do i=$((i+1)); mkdir -p "$TRABAJO/todos/r6/scripts/_plugins/$i"; cp "$f" "$TRABAJO/todos/r6/scripts/_plugins/$i/"; done \
  < <(find "$MODS" -path "*red4ext/plugins*" -name "*.reds" ! -path "*2_31*" ! -path "*2_50*")
rm -rf "$TRABAJO/todos/r6/scripts/BlackRecoilNC"; cp -r "$TRABAJO/solo/r6/scripts/BlackRecoilNC" "$TRABAJO/todos/r6/scripts/"
for v in solo publica todos; do compila $v > "$TRABAJO/$v.txt" & done; wait
cat "$TRABAJO"/{solo,publica,todos}.txt
[ "$(cat "$TRABAJO"/{solo,publica,todos}.txt | grep -c "Compilation complete")" = 3 ] || { echo "NO COMPILA"; exit 1; }
