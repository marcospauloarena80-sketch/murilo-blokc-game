# Revisão dos modelos próprios de Pokémon (W10, plano §10.1)

Modelos artesanais, fiéis à espécie, para Pokémon sem modelo no Cobblemon. Cada espécie é um arquivo
`tools/pokemon/modelos_proprios/<slug>.js` (cubos com pivôs/ossos, pintura por face, textura nearest),
gerado por `gerar_proprios.js` (GLB + `.bbmodel` editável) e revisado aqui contra a arte oficial.

## Como gerar e revisar

```
cd game
node tools/pokemon/modelos_proprios/gerar_proprios.js <slug> [<slug>…]        # GLB + .bbmodel + índice
node tools/pokemon/modelos_proprios/renderizar_pranchas.js <slug> --refs <pasta com <num>.png da arte oficial>
godot --headless --path . --import                                              # reimporta os .glb
```

Prancha: `docs/qa/pokemon_universo/pranchas/modelos_proprios/<slug>.png` — arte oficial (referência, não vai
para o jogo) | frente | 3/4 pelo lado esquerdo | lado | costas | "a 10 m" (tamanho real numa tela 720p com
FOV 50°, ampliado ×1,5 sem suavizar). Tira das animações: `<slug>_animacoes.png` (repouso, andar, dano,
desmaio, feliz/grito e voo quando há).

A arte oficial (PokeAPI `official-artwork`, e o render HOME como segunda vista) é **só olhada**: nenhum
pixel é copiado para a textura; formas e cores são reconstruídas à mão em cubos.

## Escala

16 unidades do Blockbench = 1 m. Cada espécie é modelada num espaço de desenho confortável (≈ 16–40
unidades de altura) e o gerador calcula `base_scale` para a **altura de jogo** = `1,47 · altura_oficial^0,71`
(m), a mesma curva dos 950 modelos Cobblemon já no jogo (regressão log-log; Pikachu 0,4 m oficial → 0,86 m no
jogo). Assim um modelo próprio não fica minúsculo ao lado dos vizinhos convertidos. Acima de 3 m: ×1,2.
`altura_oficial_m` fica registrada no índice.

## Rubrica (nota 1–5 por critério)

| Critério | 5 | 3 | 1 |
|---|---|---|---|
| **Silhueta** | reconhecível só pela sombra, nas 4 vistas | reconhecível de frente/3-4, falha em alguma vista | outra criatura ou forma genérica |
| **Cores** | paleta da arte (tons, proporção das áreas, padrões no lugar certo) | cores certas, áreas ou tons um pouco fora | cor errada em parte grande |
| **Proporções** | relações cabeça/corpo/membros como na arte | uma relação visivelmente fora | anatomia distorcida |
| **Detalhes marcantes** | todos os traços que identificam a espécie presentes e no lugar | falta 1 traço secundário | falta traço principal (ex.: olhos, crista, padrão) |
| **Legibilidade a 10 m** | espécie identificável na miniatura "a 10 m" | só a cor/forma geral lê | vira borrão |

**Aprovado:** nenhum critério abaixo de 3 **e** média ≥ 3,6. **Reprovado → refazer** e revisar de novo.
Também conta como reprovação: animação quebrada na tira (peça solta, corpo enterrado ou flutuando no
desmaio), GLB que não carrega no Godot, ou face/detalhe invisível por estar dentro do corpo.

Duas revisões por espécie: (1) quem modelou, com a prancha; (2) uma revisão independente e crítica, de
outro agente, que não viu o código — só as pranchas e a arte. Vale a nota mais baixa das duas.

## Fichas

Piloto W10 (08/11/2026). Notas finais = revisão independente (rodada indicada); entre parênteses, a
autoavaliação do modelador. Ordem dos critérios: Silhueta / Cores / Proporções / Detalhes / 10 m.
Pranchas: `docs/qa/pokemon_universo/pranchas/modelos_proprios/<slug>.png` e `<slug>_animacoes.png`.

| # | Espécie | Notas (independente) | Média | Rodada | Veredito | Autoav. | GLB |
|---|---|---|---|---|---|---|---|
| 316 | gulpin | 4/4/3/4/4 | 3,8 | 2 | APROVADO | 4,0 | 141 KB |
| 317 | swalot | 4/4/3/3/4 | 3,6 | 3 | APROVADO (limite) | 4,0 | 375 KB |
| 351 | castform | 4/4/3/4/3 | 3,6 | 3 | APROVADO (limite) | 3,6 | 472 KB |
| 629 | vullaby | 4/4/4/4/4 | 4,0 | 2 | APROVADO | 4,0 | 519 KB |
| 630 | mandibuzz | 4/4/3/4/3 | 3,6 | 3 | APROVADO (limite) | 3,8 | 683 KB |
| 741 | oricorio (Baile) | 4/4/3/4/3 | 3,6 | 2 | APROVADO (limite) | 3,8 | 268 KB |
| 765 | oranguru | 4/4/3/4/4 | 3,8 | 2 | APROVADO | 3,8 | 554 KB |
| 766 | passimian | 4/4/3/4/4 | 3,8 | 2 | APROVADO | 3,8 | 412 KB |
| 824 | blipbug | 4/4/4/4/4 | 4,0 | 2 | APROVADO | 4,0 | 332 KB |
| 825 | dottler | 4/4/4/4/4 | 4,0 | 2 | APROVADO | 4,0 | 638 KB |
| 826 | orbeetle | 4/3/4/3/4 | 3,6 | 2 | APROVADO (limite) | 4,0 | 462 KB |
| 921 | pawmi | 3/4/3/4/4 | 3,6 | 2 | APROVADO (limite) | 4,0 | 352 KB |
| 922 | pawmo | 4/4/4/3/4 | 3,8 | 2 | APROVADO | 3,8 | 287 KB |
| 923 | pawmot | 4/4/4/4/4 | 4,0 | 2 | APROVADO | 4,0 | 350 KB |
| 962 | bombirdier | 3/3/3/3/4 | 3,2 | 3 | **REPROVADO → pendente** | 3,8 | 421 KB |

Histórico: rodada 1 = 5 aprovados / 10 reprovados (gulpin, swalot, castform, mandibuzz, oricorio — asa
enterrada no desmaio —, oranguru — leque enterrado no desmaio —, passimian, dottler, pawmi, bombirdier);
rodada 2 = 11/4; rodada 3 (só as 4) = 3/1.

### Pendências por espécie (defeito restante mais importante, da revisão independente)

- **gulpin** — corpo ainda um pouco alto (pede largura ≈ 1,6× a altura). Leitura adotada: a boca é a fenda
  na lateral esquerda (como na arte e no HOME); o broto pende para o lado da boca.
- **swalot** — os lábios ainda leem como bloco; o ideal são 3–4 gomos bem salientes com os bigodes nos cantos.
- **castform** — o lilás-claro sai acinzentado sob a luz da prancha; reforçar contraste da máscara branca.
- **vullaby** — pontas das asas ainda lembram um pente.
- **mandibuzz** — asas volumosas nos ombros (silhueta de barril); rosto de frente (a arte é 3/4).
- **oricorio** — asas são planos rígidos; curvar pontas e recortar bordas em babado.
- **oranguru** — focinho cinza pequeno; reforçar contorno preto.
- **passimian** — rosto preto chapado; mais contraste no focinho e nos olhos amarelos.
- **blipbug** — cabeça em cúpula; o ideal é oval inclinado para a frente.
- **dottler** — placa do rosto quadrada; arestas das faces inclinadas serrilhadas (faixas de cubos).
- **orbeetle** — o revisor ainda vê o vermelho puxando para tijolo e um leque de espinhos que lê como 6.
- **pawmi** — topete lê como barril; deveria afinar em gota curvada para a frente.
- **pawmo** — mecha lateral em blocos; fazer ponta.
- **pawmot** — luvas planas; arredondar e recortar dedos.
- **bombirdier (reprovado)** — corpo ainda lê cinza e em forma de garrafa; falta a bolsa/tipoia larga que
  curva para a frente e termina num bojo no chão. Fica no jogo como está (melhor que a caixa) e entra no
  próximo lote para refazer.

Observação comum: a luz da prancha (hemisférica + direcional, three.js) escurece brancos e lilases claros;
no jogo a luz é outra. Antes do próximo lote, calibrar a luz da prancha com um modelo Cobblemon branco
conhecido (ex.: togekiss) para separar defeito de cor do modelo de defeito de iluminação da prancha.
