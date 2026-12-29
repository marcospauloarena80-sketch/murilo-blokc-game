"""Utilitários comuns da investigação de fontes (frente W1, Universo Pokémon).

Requisições educadas: User-Agent genérico, pausa entre chamadas, cache em disco
(fora do repo) para reprodutibilidade sem martelar servidores.
"""
import hashlib, json, os, pathlib, time, urllib.request, urllib.error

UA = "MuriloBlocksResearch/1.0"
PAUSA = 0.4
AQUI = pathlib.Path(__file__).resolve().parent
REPO = AQUI.parents[3]
SAIDA = REPO / "docs" / "pesquisa"
CACHE = pathlib.Path(os.environ.get("PESQUISA_CACHE", "/tmp/murilo_pesquisa_cache"))
RECON = pathlib.Path(os.environ.get("RECON", ""))
DATA_ACESSO = "08/11/2026"

_log = {"requisicoes": 0, "cache": 0, "erros": []}


def get(url, data=None, headers=None, usar_cache=True):
    """Retorna (status, bytes). POST quando data != None (JSON)."""
    chave = hashlib.sha1((url + "|" + json.dumps(data, sort_keys=True)).encode()).hexdigest()
    CACHE.mkdir(parents=True, exist_ok=True)
    arq = CACHE / chave
    if usar_cache and arq.exists():
        _log["cache"] += 1
        st, corpo = arq.read_bytes().split(b"\n", 1)
        return int(st), corpo
    h = {"User-Agent": UA}
    h.update(headers or {})
    corpo_req = None
    if data is not None:
        corpo_req = json.dumps(data).encode()
        h["Content-Type"] = "application/json"
    req = urllib.request.Request(url, data=corpo_req, headers=h)
    time.sleep(PAUSA)
    _log["requisicoes"] += 1
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            st, corpo = r.status, r.read()
    except urllib.error.HTTPError as e:
        st, corpo = e.code, e.read()
    except Exception as e:  # rede
        _log["erros"].append(f"{url}: {e}")
        return 0, b""
    if st in (200, 404):
        arq.write_bytes(str(st).encode() + b"\n" + corpo)
    return st, corpo


def get_json(url, data=None):
    st, c = get(url, data)
    return st, (json.loads(c) if st == 200 and c else None)


def salvar(rel, obj):
    p = SAIDA / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    if rel.endswith(".jsonl"):
        with open(p, "w", encoding="utf-8") as f:
            for o in obj:
                f.write(json.dumps(o, ensure_ascii=False) + "\n")
    else:
        p.write_text(json.dumps(obj, ensure_ascii=False, indent=1), encoding="utf-8")
    return p


def log():
    return dict(_log)
