#!/usr/bin/env bash
# Libera, para UMA tarefa, só o que um agente pediu. Cria o agente temporário <agente>-liberado; o original não muda.
# Uso: liberar.sh claude <agente> <ferramenta>...        nome exato, ex.: WebSearch, mcp__servidor__acao
#      liberar.sh opencode <agente> <"comando *"|webfetch>...   ex.: "npm test *"
#      liberar.sh listar | recolher
set -euo pipefail
C="$HOME/.claude/agents"; O="$HOME/.config/opencode/agents"
erro(){ echo "ERRO: $1" >&2; exit 1; }
case "${1:-}" in
  listar) ls "$C"/*-liberado.md "$O"/*-liberado.md 2>/dev/null | sed "s#$HOME#~#" | grep . || echo "nada liberado"; exit 0;;
  recolher) rm -f "$C"/tm-*-liberado.md "$O"/tm-*-liberado.md; echo "recolhido"; exit 0;;
  claude) D=$C;; opencode) D=$O;;
  *) sed -n 2,5p "$0"; exit 2;;
esac
onde=$1; ag="${2:-}"; [[ $ag =~ ^tm-[a-z-]+$ && $ag != *-liberado && -e "$D/$ag.md" ]] || erro "agente desconhecido em $onde: '$ag'"
shift 2; [ $# -gt 0 ] || erro "diga o que liberar"
F="$D/$ag-liberado.md"; txt=$(cat "$D/$ag.md"); lista=$(printf '%s; ' "$@")
if [ $onde = claude ]; then
  for t in "$@"; do
    [[ $t =~ ^[A-Za-z][A-Za-z0-9_-]*$ ]] || erro "nome inválido: '$t' (nome exato, sem curinga)"
    [[ $t != mcp__* || $t =~ ^mcp__.+[^_]__[^_].*$ ]] || erro "'$t' liberaria o servidor inteiro; diga a ferramenta"
    [[ $t != mcp__* ]] || grep -q '^tools:.*ToolSearch' <<<"$txt" || txt=$(sed 's/^\(tools: .*\)$/\1, ToolSearch/' <<<"$txt")  # conector só carrega por ela
    txt=$(sed "s/^\(tools: .*\)$/\1, $t/" <<<"$txt")
  done
  txt=$(sed "s/^name: $ag$/name: $ag-liberado/" <<<"$txt")
else
  regras=""
  for t in "$@"; do
    if [ "$t" = webfetch ]; then txt=$(sed 's/^  webfetch: deny$/  webfetch: allow/' <<<"$txt"); continue; fi
    [[ $t =~ ^[A-Za-z0-9./_-]+(\ [A-Za-z0-9./_:=@*\ -]*)?$ ]] || erro "comando inválido: '$t'"
    [[ ! $t =~ ^(sudo|su|rm|dd|sh|bash|zsh|env|eval|xargs|curl|wget|ssh|scp|git\ (push|commit|reset|clean|checkout)|git\ \*|git)(\ |$) ]] || erro "'$t' não se libera: o orquestrador faz"
    regras+="    \"$t\": allow"$'\n'
  done
  if [ -n "$regras" ]; then
    grep -q '^  bash: deny$' <<<"$txt" || erro "$ag já tem terminal"
    txt=$(R="$regras" awk '/^  bash: deny$/{print "  bash:\n    \"*\": deny"; printf "%s", ENVIRON["R"]; next} {print}' <<<"$txt")
  fi
fi
printf '%s\n\nLIBERADO SÓ NESTA TAREFA, pelo orquestrador: %s Isso vale acima da regra de não ter essa ferramenta. O resto continua proibido.\n' "$txt" "$lista" >"$F"
echo "criado: $ag-liberado ($onde) com: $lista"; echo "ao terminar: liberar.sh recolher"
