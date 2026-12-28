#!/usr/bin/env bash
# Liga a pasta Team Mode às configurações globais do Claude e do OpenCode (symlinks).
set -e
D="$(cd "$(dirname "$0")" && pwd)"
mkdir -p ~/.claude/agents ~/.claude/skills ~/.config/opencode/agents
for f in "$D"/claude/agents/*.md; do ln -sfn "$f" ~/.claude/agents/$(basename "$f"); done
for s in "$D"/claude/skills/*; do ln -sfn "$s" ~/.claude/skills/$(basename "$s"); done
for f in "$D"/opencode/agents/*.md; do ln -sfn "$f" ~/.config/opencode/agents/$(basename "$f"); done
mkdir -p ~/.team-mode
for f in memoria.sh trava-memoria.py liberar.sh; do ln -sfn "$D/$f" ~/.team-mode/$f; done
echo "Team Mode instalado."
