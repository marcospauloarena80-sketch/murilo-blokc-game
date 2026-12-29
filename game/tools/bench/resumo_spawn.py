"""Consolidação 2, Bloco D: tabelas Markdown dos JSON de bench_spawn.mjs.

Uso: python3 -I resumo_spawn.py <D-001_base.json> [<D-003_degraus.json>]
"""

import json
import sys


def por_contagem(amostras):
    """Nascimentos pelo aumento da contagem entre amostras (2 s): não depende de
    casar posições, que conta a mais quando a criatura anda ou foge."""
    tempos, ant = [], 0
    for a in amostras:
        for _ in range(max(0, a["n"] - ant)):
            tempos.append(a["t"])
        ant = a["n"]
    inter = [b - a for a, b in zip(tempos, tempos[1:]) if b > a]
    media = round(sum(inter) / len(inter), 1) if inter else None
    return len(tempos), media, (tempos[0] if tempos else None)


def base(caminho):
    d = json.load(open(caminho))
    c = d["carregamento"]
    print(f"Carregamento: index.pck {c['menu_ms']} ms; mundo (sonda) {c['mundo_ms']} ms; estado {c['estado']}\n")
    print("| Cena | Carga (1/5/15 min) | Nascimentos/240 s (contagem; casamento) | Por min | Intervalo médio | 1º selvagem | Simult. máx/média/final | Distância mín/méd/máx | Espécies | FPS médio | Quadro médio | p95 | Pior quadro | >33 ms | Mem. Godot | JS heap | Pacotes baixados na cena | Reaparecimento (60 s após limpar) |")
    print("|" + "---|" * 18)
    for r in d["cenas"]:
        e = r["enchimento"]
        n_cont, inter_cont, prim_cont = por_contagem(e["amostras"])
        q = r["quadros"]
        m = r["memoria"]
        re_ = r["reaparecimento"]
        pac = ", ".join(p["nome"] for p in r["pacotes_baixados_na_cena"]) or "nenhum"
        js = (m.get("js_heap") or {}).get("usado_mb")
        print(
            f"| {r['cena']} | {r.get('carga_inicio')} | {n_cont}; {e['nascimentos']} | {round(n_cont / (e['seg'] / 60), 2)} | {inter_cont} s | {prim_cont} s |"
            f" {e['simultaneas_max']}/{e['simultaneas_media']}/{e['simultaneas_final']} | {e['distancia_min']}/{e['distancia_media']}/{e['distancia_max']} |"
            f" {', '.join(e['especies'])} | {q.get('fps_medio')} | {q.get('quadro_medio_ms')} ms | {q.get('p95_ms')} | {q.get('pior_ms')} ms | {q.get('acima_33ms')}/{q.get('quadros')} |"
            f" {m['godot_static_mb']} MB | {js} MB | {pac} | {re_['nascimentos']} nasc., 1º em {re_['primeiro_s']} s, {re_['simultaneas_final']} vivos |"
        )


def degraus(caminho):
    d = json.load(open(caminho))
    print("\n| Cena | Degrau N | Carga | Vivos após preencher | Tentativas | Contagens (5 s) | FPS médio | Quadro médio | p95 | p99 | Pior quadro | >33 ms | Mem. Godot antes→depois | Nós antes→depois |")
    print("|" + "---|" * 14)
    for r in d["cenas"]:
        q = r["quadros"]
        a, b = r["memoria_antes"], r["memoria_depois"]
        print(
            f"| {r['cena']} | {r['degrau']} | {r.get('carga')} | {r['preenchimento'].get('criaturas')} | {r['preenchimento'].get('tentativas')} |"
            f" {','.join(str(x) for x in r['contagens'])} | {q.get('fps_medio')} | {q.get('quadro_medio_ms')} | {q.get('p95_ms')} | {q.get('p99_ms')} | {q.get('pior_ms')} | {q.get('acima_33ms')}/{q.get('quadros')} |"
            f" {a['godot_static_mb']}→{b['godot_static_mb']} | {a['nos']}→{b['nos']} |"
        )


if __name__ == "__main__":
    base(sys.argv[1])
    if len(sys.argv) > 2:
        degraus(sys.argv[2])
