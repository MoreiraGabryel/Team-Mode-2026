#!/usr/bin/env python3
"""RAG local minimo do PalmadaMao: indexa os .md do projeto e busca trechos. Offline apos o 1o download do modelo."""
import hashlib, json, re, sys
from pathlib import Path
import numpy as np

ROOT = Path("/home/moreiragabryel/PalmadaMão")
IDX = Path.home() / ".cache/team-mode-rag/palmadamao"
MODELS = Path.home() / ".cache/team-mode-rag/models"
MODEL = "sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2"
MAX_CHARS, TOP, MIN_SCORE = 1200, 5, 0.35


def corpus():
    files = sorted(ROOT.glob("documentos/**/*.md")) + [ROOT / "docs/COMPLIANCE.md", ROOT / "CLAUDE.md"]
    return [f for f in files if f.is_file()]


def digest():
    return {str(f.relative_to(ROOT)): hashlib.sha256(f.read_bytes()).hexdigest() for f in corpus()}


def chunks_of(f):
    rel, title, buf, out = str(f.relative_to(ROOT)), "(início)", [], []

    def flush():
        text = "\n".join(buf).strip()
        out.extend({"file": rel, "title": title, "text": text[i:i + MAX_CHARS].strip()}
                   for i in range(0, len(text), MAX_CHARS) if text[i:i + MAX_CHARS].strip())

    for line in f.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^#{1,3} (.+)", line)
        if m:
            flush()
            title, buf = m.group(1).strip(), []
        else:
            buf.append(line)
    flush()
    return out


def embedder():
    from fastembed import TextEmbedding
    return TextEmbedding(model_name=MODEL, cache_dir=str(MODELS))


def atualizado():
    m = IDX / "manifest.json"
    return m.exists() and json.loads(m.read_text()) == digest()


def indexar():
    if atualizado():
        print("Índice já está atualizado.")
        return
    chunks = [c for f in corpus() for c in chunks_of(f)]
    emb = np.array(list(embedder().embed([c["text"] for c in chunks])), dtype=np.float32)
    emb /= np.linalg.norm(emb, axis=1, keepdims=True)
    IDX.mkdir(parents=True, exist_ok=True)
    np.save(IDX / "emb.npy", emb)
    (IDX / "chunks.json").write_text(json.dumps(chunks, ensure_ascii=False), encoding="utf-8")
    (IDX / "manifest.json").write_text(json.dumps(digest()), encoding="utf-8")
    print(f"Indexados {len(corpus())} arquivos, {len(chunks)} trechos.")


def buscar(query):
    if not (IDX / "manifest.json").exists():
        sys.exit("Sem índice. Rode: rag indexar")
    if not atualizado():
        print("AVISO: índice desatualizado. Rode: rag indexar\n")
    chunks = json.loads((IDX / "chunks.json").read_text(encoding="utf-8"))
    emb = np.load(IDX / "emb.npy")
    q = np.array(next(embedder().embed([query])), dtype=np.float32)
    sim = emb @ (q / np.linalg.norm(q))
    termos = [t for t in re.findall(r"\w+", query.lower()) if len(t) >= 3]
    kw = np.array([sum(t in c["text"].lower() for t in termos) / max(len(termos), 1) for c in chunks])
    score = 0.7 * sim + 0.3 * kw
    top = [i for i in np.argsort(-score)[:TOP] if score[i] >= MIN_SCORE]
    if not top:
        print(f"Nenhum trecho relevante (score abaixo de {MIN_SCORE}).")
    for i in top:
        c = chunks[i]
        print(f"[{score[i]:.3f} sim={sim[i]:.3f} termos={kw[i]:.2f}] {c['file']} › {c['title']}")
        print("   " + " ".join(c["text"].split())[:300] + "\n")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args == ["indexar"]:
        indexar()
    elif len(args) >= 2 and args[0] == "buscar":
        buscar(" ".join(args[1:]))
    else:
        sys.exit('uso: rag indexar | rag buscar "tema"')
