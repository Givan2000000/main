#!/usr/bin/env bash
# Gera assets/1123-4p.swf aplicando os .as modificados de swf-src/ sobre assets/1123.swf (JPEXS FFDec + Java).
# Uso: tools/build-swf.sh   (variável FFDEC_JAR para apontar um ffdec-cli.jar já baixado)
set -euo pipefail
cd "$(dirname "$0")/.."
JAR="${FFDEC_JAR:-$HOME/.cache/ffdec/app/ffdec-cli.jar}"
if [ ! -f "$JAR" ]; then
  echo "Baixando FFDec 26.6.0 para $(dirname "$JAR")..."
  mkdir -p "$HOME/.cache/ffdec"
  curl -sL -o "$HOME/.cache/ffdec/ffdec.zip" https://github.com/jindrapetrik/jpexs-decompiler/releases/download/version26.6.0/ffdec_26.6.0.zip
  unzip -q -o "$HOME/.cache/ffdec/ffdec.zip" -d "$HOME/.cache/ffdec/app"
fi
OUT=assets/1123-4p.swf
java -Djava.awt.headless=true -jar "$JAR" -importScript assets/1123.swf "$OUT" swf-src
ls -la "$OUT" | awk '{print $5, $9}'
