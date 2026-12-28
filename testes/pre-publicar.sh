#!/usr/bin/env bash
# Uso: pre-publicar.sh <pasta-do-repo> <ref-base>   (ex.: ... ~/Documentos/pixel-agents origin/main)
# Confere o que SAIRIA num push: identidade dos commits, dados da máquina, segredos, coautoria de IA.
set -u
R="${1:?pasta}"; B="${2:?ref-base}"; cd "$R" || exit 2; fail=0
bad(){ echo "FALHA: $1"; fail=1; }
echo "== commits a publicar"; git log --format='  %h %an <%ae> | committer %cn <%ce> | %s' "$B"..HEAD
N=$(git log --format='%an <%ae>%n%cn <%ce>' "$B"..HEAD | sort -u | wc -l)
[ "$N" -le 1 ] || bad "mais de uma identidade nos commits: $(git log --format='%an <%ae>%n%cn <%ce>' "$B"..HEAD | sort -u | tr '\n' ';')"
echo "== arquivos a publicar"; git diff --name-status "$B"..HEAD | sed 's/^/  /'
git diff --name-only "$B"..HEAD | grep -E '(^|/)(\.env|.*\.pem|.*\.key|id_rsa.*|.*token.*|package-lock\.json)$' | sed 's/^/  suspeito: /' | grep . && bad "arquivo sensível ou lockfile no diff"
ADD=$(git diff -U0 "$B"..HEAD | grep -E '^\+' | grep -vE '^\+\+\+' | sed 's#documentos/#docs/#g')  # pasta de projeto, não caminho da máquina
EM=$(git log -1 --format='%ae')
echo "$ADD" | grep -nIiE "/home/[a-z]|/tmp/claude|scratchpad|Documentos|token=[a-z0-9-]{8,}|api[_-]?key|secret|password|bearer [a-z0-9]{12,}|sk-[a-z0-9]{10,}|ghp_[A-Za-z0-9]{10,}|BEGIN [A-Z ]*PRIVATE KEY" | head -5 | sed 's/^/  achado: /' | grep . && bad "dado da máquina ou segredo nas linhas adicionadas"
echo "$ADD" | grep -oE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}' | grep -v "^$EM$" | sort -u | head -5 | sed 's/^/  e-mail no código: /' | grep . && echo "  (confira se cada e-mail acima é esperado)"
echo "$ADD" | grep -iE "co-authored-by:|generated with \\[|claude-session|noreply@anthropic" | head -3 | sed 's/^/  achado: /' | grep . && bad "atribuição a IA nas linhas adicionadas"
git log --format=%B "$B"..HEAD | grep -iE "^co-authored-by:|generated with|claude-session|noreply@anthropic" && bad "trailer de IA em mensagem de commit"
[ $fail = 0 ] && echo "OK: pronto para publicar" ; exit $fail
