"""Gera docs/14-DISTRIBUICAO-POKEMON.md a partir de distribuicao.json, mundo.json e ginasios.json.
Uso (de qualquer pasta): python3 game/tools/pokemon/gerar_doc_distribuicao.py
Rodar de novo sempre que gerar_distribuicao.py mudar a distribuição."""
import os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))  # pasta game/
import json,sys
sys.path.insert(0,'tools/pokemon')
import gerar_distribuicao as GD
E=GD.carregar_catalogo()
D=json.load(open('data/pokemon/distribuicao.json'))
_,R=GD.gerar()
esp=D['especies']; ordem=D['ordem_padrao']
mundo={z['tipo']:z for z in json.load(open('data/campanha/mundo.json'))['zonas']}
gin=json.load(open('data/campanha/ginasios.json'))
NOMES={"normal":"Normal","fire":"Fogo","water":"Água","electric":"Elétrico","grass":"Planta","ice":"Gelo","fighting":"Lutador","poison":"Venenoso","ground":"Terrestre","flying":"Voador","psychic":"Psíquico","bug":"Inseto","rock":"Pedra","ghost":"Fantasma","dragon":"Dragão","dark":"Sombrio","steel":"Metal","fairy":"Fada"}
HAB={"campos_dourados":"Campos Dourados","floresta_cubica":"Floresta Cúbica","colinas_de_pedra":"Colinas de Pedra","deserto_de_ambar":"Deserto de Âmbar","picos_gelados":"Picos Gelados","caverna":"Caverna"}
ITENS={"poke_bola":"Poké Bola","pocao_cura":"Poção de Cura","pocao_maior":"Poção Maior","super_pocao_evolucao":"Super Poção de Evolução","mega_pocao_evolucao":"Mega Poção de Evolução"}
def n(s): return E[s]['nome'] if s in E else s
def cadeia(s,vis=None):
    out=[]
    for ev in E[s]['evolucoes']:
        p=ev['para']
        if p in E and not E[p]['forma'] or (p in E and E[p]['forma'] in ('alola','galar','hisui','paldea')):
            out.append(p); out+=cadeia(p)
    return out
L=[]
w=L.append
w("# 14 — Distribuição dos Pokémon por zona\n")
w("> Gerado a partir de `game/data/pokemon/distribuicao.json` (script `game/tools/pokemon/gerar_distribuicao.py`), `game/data/campanha/mundo.json` e `game/data/campanha/ginasios.json` . Plano mestre: D11, D12, §4.4, §10.2, §10.3.\n")
w("## Como ler\n")
w("- A jornada tem **18 zonas, uma por ginásio**. O jogador nasce na zona do Ginásio Normal (sempre a 1ª); a 2ª é sempre a do Ginásio Pedra (atrás do Muro das Colinas). **A ordem das zonas 3–18 é sorteada pela semente da campanha** (`Campanha.gerar_sequencia`).")
w("- Por isso cada espécie selvagem está ligada ao **tipo do ginásio** (`ginasio` no JSON), não a um número fixo. A **zona efetiva** é a posição desse tipo na sequência da campanha + 1. Os campos `zona` e `nivel_liberacao` do JSON (e a numeração abaixo) seguem a **ordem padrão** do `mundo.json` e servem de referência.")
w("- **Quando abre:** a zona de um ginásio abre quando o ginásio **anterior da sequência** dá a insígnia (`Zonas.zona_liberada`). Ou seja, a zona efetiva N exige N−1 insígnias. No Criativo tudo fica aberto. As espécies da zona aberta entram em `CreatureRegistry.ids_selvagens()` e passam a nascer no mundo pelo seu habitat e período, com o peso da raridade (comum 4, incomum 2, rara 1).")
w("- **Só 1º estágio** nasce solto: nada que seja evolução de outra espécie. Os estágios seguintes só se obtêm evoluindo (nível + 10 batalhas selvagens, pedra ou troca; as Poções de Evolução adiantam o contador).")
w("- **Lendários, míticos, ultracriaturas e paradoxos** não nascem soltos: ficam \"Indisponível na versão atual\". Zapdos e Zeraora continuam só na equipe do líder Elétrico.")
w("- **As %d curadas selvagens** (originais do jogo) nascem desde o começo, como antes, e mantêm habitat, período e raridade. Elas aparecem na zona coerente marcadas com ★. Snorlax deixou de nascer solto (é 2º estágio): agora vem só evoluindo o Munchlax, que nasce na zona Normal." % sum(1 for e in E.values() if e.get("selvagem")))
w("- **Comum global** (●): Meowth, Sentret, Starly e Fletchling, neutras da zona 1 que aparecem a jornada inteira.")
w("- Nenhuma zona repete a espécie-base de outra: cada número da Pokédex (com suas formas regionais) mora numa zona só.")
w("- **Equipes dos líderes e dos 6 treinadores originais estão preservadas** (teste `tests/unit/test_distribuicao.gd` compara com `tests/fixtures/ginasios_original.json`). Nomes de líder vazios continuam vazios (\"Líder do tipo X\").")
w("- Treinadores marcados *(extra)* foram adicionados nesta frente (2 por ginásio sem treinadores), com níveis relativos ao membro mais fraco do líder (`nivel_relativo`, igual ao Ginásio Pedra). Desliga-se tudo com `\"intermediarios_extras\": false` no ginásio.")
w("- Prêmio do líder: moedas + 1 **Mega Poção de Evolução** (2 quando o ginásio está da posição 12 em diante na sequência, contando do 0 — ou seja, os 6 últimos).\n")
w("## Resumo\n")
w(f"- Espécies selvagens distribuídas: **{R['especies']}** (de {R['linhas_total']} espécies de 1º estágio do catálogo, **{R['linhas_cobertas']} linhas evolutivas cobertas**).")
desc=R['linhas_descobertas']
leg=[s for s in desc if E[s]['raridade'] in ('lendaria','mitica')]
out=[s for s in desc if s not in leg]
w(f"- Não cobertas: {len(leg)} lendárias/míticas e {len(out)} ultracriaturas, paradoxos e fósseis de Galar ({', '.join(n(s) for s in out)}). Todas indisponíveis na versão atual.\n")
w("| Zona padrão | Ginásio | Ambiente | Selvagens | Curadas ★ |")
w("|---|---|---|---|---|")
for i,t in enumerate(ordem,1):
    l=[s for s,v in esp.items() if v['ginasio']==t]
    w(f"| {i} | {NOMES[t]} | {mundo[t]['ambiente']} | {len(l)} | {sum(1 for s in l if esp[s].get('curada'))} |")
w("")
for i,t in enumerate(ordem,1):
    z=mundo[t]; g=gin[t]
    w(f"## Zona {i} — {z['ambiente']} (Ginásio {NOMES[t]})\n")
    w(f"- **Ambiente:** {z['descricao']} Habitat principal: {HAB.get(z['habitat'],z['habitat'])}. {'Construída no mundo.' if z['construida'] else 'Especificada; será erguida na missão do ginásio.'}")
    w(f"- **Abre:** {'desde o início (sempre a 1ª zona).' if i==1 else ('ao vencer o Ginásio Normal (portão do Muro das Colinas).' if t=='rock' else 'quando o ginásio anterior da sequência sorteada dá a insígnia.')}")
    lider=g['lider'] or f"Líder do tipo {NOMES[t]} (nome a confirmar)"
    w(f"- **Líder:** {lider}. Equipe preservada: {', '.join(n(s) for s in g['equipe'])}.")
    if g.get('pendencias'): w(f"- **Pendências do ginásio:** {'; '.join(g['pendencias'])}.")
    w(f"- **Prêmio do líder:** moedas por posição + {', '.join(ITENS.get(x,x) for x in g.get('itens',[]))} (×2 da posição 12 em diante).")
    w(f"- **Insígnia:** Insígnia {NOMES[t]}.")
    w("- **Treinadores:**")
    for tr in g.get('intermediarios',[]):
        eq=', '.join(f"{n(s)} ({'+' if v>0 else ''}{v})" if tr.get('nivel_relativo') else f"{n(s)} (nv. {v})" for s,v in tr['equipe'])
        it=', '.join(f"{q} {ITENS.get(k,k)}" for k,q in tr.get('itens',{}).items())
        w(f"  - {tr['nome']}{' *(extra)*' if tr.get('extra') else ''}: {eq} — {tr['moedas']} moedas{', '+it if it else ''}.")
    w("- **Selvagens (1º estágio):**\n")
    w("| Período | Comum | Incomum | Rara |")
    w("|---|---|---|---|")
    for per in ('dia','noite'):
        cel=[]
        for rar in ('comum','incomum','rara'):
            l=[s for s,v in esp.items() if v['ginasio']==t and v['periodo']==per and v['raridade']==rar]
            cel.append(', '.join(n(s)+(' ★' if esp[s].get('curada') else '')+(' ●' if esp[s].get('comum_global') else '') for s in l) or '—')
        w(f"| {per.capitalize()} | {' | '.join(cel)} |")
    w("")
    evo=[]
    for s,v in esp.items():
        if v['ginasio']==t:
            c=cadeia(s)
            if c: evo.append(f"{n(s)} → {' / '.join(dict.fromkeys(n(x) for x in c))}")
    w(f"- **Evoluções alcançáveis aqui:** {'; '.join(evo) if evo else '—'}.")
    lend=[k for k,e in E.items() if not e['forma'] and e['raridade'] in ('lendaria','mitica') and e['tipos'][0]==t]
    w(f"- **Lendários/míticos do tipo (indisponíveis):** {', '.join(n(s) for s in lend) or '—'}.\n")
open('../docs/14-DISTRIBUICAO-POKEMON.md','w').write('\n'.join(L)+'\n')
print(len(L))
