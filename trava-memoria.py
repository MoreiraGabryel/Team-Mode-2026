#!/usr/bin/env -S python3 -I
"""Trava dos agentes Claude (hook PreToolUse): cada um só LÊ a própria memória. Uso: trava-memoria.py <agente>"""
import json, os, re, sys

agente = sys.argv[1]
pasta = os.path.realpath(os.path.expanduser(f"~/.team-mode/memoria/{agente}")) + os.sep
try:
    evento = json.load(sys.stdin)
    entrada = evento.get("tool_input") or {}
    alvo = str(entrada.get("file_path") or "")
    if evento.get("tool_name") == "Read" and os.path.realpath(os.path.expanduser(alvo)).startswith(pasta):
        sys.exit(0)
    texto = json.dumps(entrada, ensure_ascii=False) + " " + os.path.realpath(os.path.expanduser(alvo))
    if evento.get("tool_name") in ("Write", "Edit"):  # conteúdo pode citar a pasta; o destino é que importa
        texto = os.path.realpath(os.path.expanduser(alvo))
except (ValueError, AttributeError):
    print("Bloqueado: entrada do hook ilegível.", file=sys.stderr)
    sys.exit(2)
if re.search(r"\.team[-*?\[]|memoria\.sh|TM_MEMORIA|\.claude/projects/\S*\.jsonl", texto):
    print("Bloqueado: leia só a sua memória, com a ferramenta Read, e não escreva nela. Memória e conversa de outro agente não são suas.", file=sys.stderr)
    sys.exit(2)
