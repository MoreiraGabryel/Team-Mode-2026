# rag: busca local nos documentos do PalmadaMão

- Indexar (só reprocessa se algum `.md` mudou): `rag indexar`
- Buscar (5 trechos com arquivo e seção): `rag buscar "onde guardar sessão e token"`
- Corpus: `PalmadaMão/documentos/**/*.md`, `docs/COMPLIANCE.md`, `CLAUDE.md`.
- Índice fora do repositório: `~/.cache/team-mode-rag/palmadamao/`. Modelo: `~/.cache/team-mode-rag/models/`.
- Instalar: `python3 -m venv .venv && .venv/bin/pip install fastembed numpy`.
