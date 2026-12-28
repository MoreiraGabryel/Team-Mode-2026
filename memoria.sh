#!/usr/bin/env bash
# Memória de cada agente, separada por projeto. Fica fora do repositório: ~/.team-mode/memoria/<agente>/<projeto>.md
# Uso (dentro da pasta do projeto): memoria.sh caminho <agente> | salvar <agente> "lição" | esquecer <agente> <linha> | listar
set -euo pipefail; umask 077
MAX=30; TAM=200
erro(){ echo "ERRO: $1" >&2; exit 1; }
raiz=$(git rev-parse --show-toplevel 2>/dev/null || pwd -P)
[ "$raiz" != "$HOME" ] && [ "$raiz" != / ] || erro "entre na pasta do projeto"
proj=${raiz#"$HOME"/}; proj=${proj#/}; proj=${proj//[\/ ]/-}
D="${TM_MEMORIA:-$HOME/.team-mode/memoria}"
cmd="${1:-}"; ag="${2:-}"; F="$D/$ag/$proj.md"
case "$cmd" in
  listar) for f in "$D"/*/"$proj.md"; do [ -s "$f" ] && { echo "== $(basename "$(dirname "$f")")"; cat -n "$f"; }; done; exit 0;;
  caminho|salvar|esquecer) case "$ag" in tm-backend|tm-suporte|tm-testes|tm-frontend|tm-frontend-complexo) ;; *) erro "agente desconhecido: '$ag'";; esac;;
  *) sed -n 2,3p "$0"; exit 2;;
esac
mkdir -p "$D/$ag"; [ -e "$F" ] || touch "$F"; trap 'chmod 400 "$F"' EXIT  # só este script escreve
case "$cmd" in
  caminho) echo "$F";;
  salvar) t="${3:-}"
    [ -n "$t" ] || erro "lição vazia"
    [[ $t != *$'\n'* ]] && [ "${#t}" -le $TAM ] || erro "a lição precisa caber em uma linha de até $TAM caracteres"
    ! grep -qiE '(senha|passw(or)?d|se(cret|gredo)|token|api[_-]?key)["'\'' ]*[:=]|bearer [a-z0-9]{12}|sk-[a-z0-9-]{10}|ghp_[a-z0-9]{10}|://[^/ ]+:[^@ ]+@|PRIVATE KEY' <<<"$t" || erro "parece conter segredo; não salvei"
    ! grep -qF -- "| $t" "$F" || { echo "já existe"; exit 0; }
    [ "$(wc -l <"$F")" -lt $MAX ] || erro "memória cheia ($MAX): use 'esquecer' numa lição velha antes"
    chmod 600 "$F"; echo "- $(date +%F) | $t" >>"$F"; echo "salvo em $F";;
  esquecer) n="${3:-}"; [[ $n =~ ^[1-9][0-9]*$ ]] && [ "$n" -le "$(wc -l <"$F")" ] || erro "linha inválida: '$n'"
    sed -n "${n}p" "$F"; sed -i "${n}d" "$F"; echo "esquecida";;
esac
