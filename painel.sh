#!/usr/bin/env bash
# Painel Pixel Agents (só localhost). Uso: painel.sh start | open | stop | reiniciar | status
# O token fica em ~/.pixel-agents/standalone-token (0600) e nunca é impresso aqui.
set -eu
umask 077
APP="$HOME/Documentos/pixel-agents"; ST="$HOME/.pixel-agents"; PORT=3100
mkdir -p "$ST"
alive(){ [ -f "$1" ] && kill -0 "$(cat "$1")" 2>/dev/null; }
case "${1:-status}" in
  start)
    alive "$ST/painel-server.pid" || { cd "$APP"; nohup node dist/cli.js --port $PORT >"$ST/painel-server.log" 2>&1 & echo $! >"$ST/painel-server.pid"; sleep 3; }
    alive "$ST/painel-bridge.pid" || { cd "$APP"; nohup node scripts/opencode-bridge.mjs >"$ST/painel-bridge.log" 2>&1 & echo $! >"$ST/painel-bridge.pid"; }
    echo "painel no ar em http://127.0.0.1:$PORT (use: painel.sh open)";;
  open)
    [ -s "$ST/standalone-token" ] || { echo "sem token: rode start antes"; exit 1; }
    xdg-open "http://127.0.0.1:$PORT/?token=$(cat "$ST/standalone-token")" >/dev/null 2>&1 &;;
  stop)
    for n in server bridge; do
      if alive "$ST/painel-$n.pid"; then P=$(cat "$ST/painel-$n.pid"); kill "$P"
        for _ in $(seq 1 50); do kill -0 "$P" 2>/dev/null || break; sleep 0.1; done
        kill -0 "$P" 2>/dev/null && kill -9 "$P"
      fi; rm -f "$ST/painel-$n.pid"
    done
    for _ in $(seq 1 50); do ss -ltn 2>/dev/null | grep -q ":$PORT " || break; sleep 0.1; done; echo parado;;
  reiniciar) # build + reinicia PC e TV (limpa cache do app); script no repo smartpro-painel-tv
    PIXEL_AGENTS_DIR="$APP" TV="${TV:-192.168.0.105:5555}" exec "$HOME/Documentos/SmartPro-modification/repo-publico/reiniciar-paineis.sh";;
  status)
    for n in server bridge; do alive "$ST/painel-$n.pid" && echo "$n: rodando" || echo "$n: parado"; done;;
  *) echo "uso: $0 start|open|stop|reiniciar|status"; exit 2;;
esac
