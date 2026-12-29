# Gerador de personagens (Blockbench + GLB)

Pipeline da missão TREINADORES-01 (ADR-058): cada personagem é um arquivo em `personagens/<nome>.js`
que descreve cubos (forma), cores e pinturas (textura) sobre o esqueleto padrão; `gerar.js` monta a
textura, abre a web app do Blockbench 5.2.2 num Chromium sem janela (Playwright) e exporta o GLB
(esqueleto + 5 animações + 2 texturas nearest) e o `.bbmodel` editável.

```
node tools/personagens/gerar.js marina
```

Saída: `assets/models/personagens/marina.glb` (o jogo) e `assets/models/personagens/fontes/`
(`.bbmodel`, `_atlas.png`, `_rosto.png`, `_modelo.json`, `_registro.json`, captura do viewport).
Precisa de Node ≥ 18 e do pacote `playwright` (resolvido por `require` ou pelo cache do npx).
`BLOCKBENCH_URL` troca a web app (padrão `https://web.blockbench.net/`).

Convenções: 16 unidades por metro; frente em −Z; o Pintor desenha cada face como vista por fora
(x para a direita, y para baixo); um cubo tem uma textura só (o rosto é um cubo próprio);
expressões em linhas de 32 px na textura do rosto, trocadas por `uv1_offset` no `CorpoGltf`.

Molde (NPCS-ACABAMENTO): `lib/molde.js` monta o corpo-padrão dos NPCs (cabeça com rosto em cubo próprio,
estilos de cabelo `curto|espetado|rabo|longo|coque|chiquinhas|tranca|ralo`, tronco, mangas, calça/bermuda/saia,
tênis/bota) a partir de uma ficha curta; o que dá identidade vai em `extras(m, k)`. Usado pelos guardiões,
`treinador_tico`, `treinador_bia`, `rock_mineira`, `rock_alpinista` e `rock_lider`.

Gerações simultâneas: cada `construir` ocupa uma vaga em `$TMPDIR/murilo_blockbench_vagas` (no máximo
`BLOCKBENCH_MAX`, padrão 2; vaga de processo morto vence em 15 min) e o `page.goto` tem três tentativas.
`node tools/personagens/testar_vagas.js` confere o semáforo sem abrir o Blockbench.

