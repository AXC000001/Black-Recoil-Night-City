#!/usr/bin/env bash
# Compila sin abrir el juego todas las formas de instalar los dos mods, a la vez:
#   dev      los dos, con lo de pruebas       principal, cromo   cada uno solo, versión pública
#   juntos   los dos, versión pública         viejo              el cromo público con el principal 0.1.1
#   todos    los dos de pruebas junto a los mods instalados en MO2
# Uso: JUEGO=<carpeta del juego> MODS=<carpeta mods de MO2> TRABAJO=<carpeta temporal> bash herramientas/compilar.sh
set -u
cd "$(dirname "$0")/.."
: "${JUEGO:?}" "${MODS:?}" "${TRABAJO:?}"
SCC="$MODS/redscript/engine/tools/scc.exe"
FORMAS="dev principal cromo juntos viejo todos"
PRINCIPAL=BlackRecoilNC; CROMO=BlackRecoilNC_Cromo
pon() {   # pon <forma> <carpeta con los .reds> <nombre del mod>
  mkdir -p "$TRABAJO/$1/r6/scripts/$3"; cp "$2"/*.reds "$TRABAJO/$1/r6/scripts/$3/"
}
compila() {
  "$SCC" -compile "$(cygpath -w "$TRABAJO/$1/r6/scripts")" "$(cygpath -w "$TRABAJO/$1/r6/cache/final.redscripts")" 2>&1 |
    grep -A6 -E "ERROR|WARN|Compilation complete" | cut -c1-240 | head -60 | sed "s/^/$1: /"
}
for f in $FORMAS; do
  rm -rf "${TRABAJO:?}/$f"; mkdir -p "$TRABAJO/$f/r6/scripts" "$TRABAJO/$f/r6/cache"
  cp "$JUEGO/r6/cache/final.redscripts" "$TRABAJO/$f/r6/cache/"
done
for d in "$MODS"/*/r6/scripts; do case "$d" in *"Black Recoil NC"*) ;; *) cp -r "$d/." "$TRABAJO/todos/r6/scripts/" ;; esac; done
i=0   # los plugins de RED4ext traen sus scripts aparte; RedFunctions trae uno por versión del juego
while read -r f; do i=$((i+1)); mkdir -p "$TRABAJO/todos/r6/scripts/_plugins/$i"; cp "$f" "$TRABAJO/todos/r6/scripts/_plugins/$i/"; done \
  < <(find "$MODS" -path "*red4ext/plugins*" -name "*.reds" ! -path "*2_31*" ! -path "*2_50*")
rm -rf "$TRABAJO/todos/r6/scripts/$PRINCIPAL" "$TRABAJO/todos/r6/scripts/$CROMO"
for f in dev todos; do pon $f prototipo/r6/scripts/$PRINCIPAL $PRINCIPAL; pon $f cromo/r6/scripts/$CROMO $CROMO; done
for f in principal juntos; do pon $f publicar/dist/mod/r6/scripts/$PRINCIPAL $PRINCIPAL; done
for f in cromo juntos viejo; do pon $f publicar/dist/cromo/r6/scripts/$CROMO $CROMO; done
mkdir -p "$TRABAJO/viejo/r6/scripts/$PRINCIPAL"
git archive v0.1.1 prototipo/r6/scripts/$PRINCIPAL | tar -x --strip-components=4 -C "$TRABAJO/viejo/r6/scripts/$PRINCIPAL"
for f in $FORMAS; do compila $f > "$TRABAJO/$f.txt" & done; wait
bien=0
for f in $FORMAS; do cat "$TRABAJO/$f.txt"; grep -q "Compilation complete" "$TRABAJO/$f.txt" && bien=$((bien+1)); done
[ $bien = 6 ] || { echo "NO COMPILA: $bien de 6"; exit 1; }
