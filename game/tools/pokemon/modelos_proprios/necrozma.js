'use strict';
// Necrozma (#800) — ser de cristal preto facetado (arestas claras): tronco estreito de prismas com coroa de
// espinhos no alto e nas costas, cabeça pequena em cunha com o olho de faixas coloridas; pernas finas com
// pés de três garras; braços longos e finos que terminam em dois prismas enormes de cada lado (as
// "mãos"), com brilho branco nas pontas e garras finas embaixo. Flutua de leve.
// Referência: arte oficial #800 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const F4 = require('./lib/a4_formas');
const { cubo, grupo } = P;

const PRETO = '#26262c';
const PRETO_MED = '#34343c';
const ARESTA = '#8c8c9a';
const BRILHO = '#f2eee0';

// Prisma de cristal: faces pretas com aresta clara; brilho = fração do alto pintada de branco em degradê;
// banda = [ini, fim] (frações a partir do alto) = faixa branca brilhante no meio, esmaecendo para baixo.
function cristal(m, c) {
  const pint = (p) => {
    if (c.brilho) for (let y = 0; y < Math.round(p.h * c.brilho); y++) p.ret(0, y, p.w, 1, P.mistura(BRILHO, PRETO_MED, y / Math.max(1, p.h * c.brilho)));
    if (c.banda) { const y0 = Math.round(p.h * c.banda[0]), y1 = Math.round(p.h * c.banda[1]);
      for (let y = y0; y < y1; y++) p.ret(0, y, p.w, 1, P.mistura(BRILHO, PRETO_MED, Math.pow((y - y0) / Math.max(1, y1 - y0), 1.6))); }
    p.moldura(ARESTA);
  };
  return cubo(m, { ...c, cor: c.cor || PRETO, semBorda: true, ruido: 0.01, faces: { north: { pintar: pint }, south: { pintar: pint }, east: { pintar: pint }, west: { pintar: pint }, up: { pintar: (p) => p.moldura(ARESTA) }, down: { pintar: (p) => p.moldura(ARESTA) } } });
}

function montar() {
  const m = P.criar('necrozma', { semente: 800 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 18, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, -2], 'corpo');
  grupo(m, 'braco_dir', [4.5, 30, 0], 'corpo');
  grupo(m, 'braco_esq', [-4.5, 30, 0], 'corpo');
  grupo(m, 'perna_dir', [2, 18, 0], 'corpo');
  grupo(m, 'perna_esq', [-2, 18, 0], 'corpo');

  // Tronco facetado em V (largo nos ombros, afinando até a cintura), placas do peito inclinadas,
  // ombreiras pontudas e coroa de espinhos no alto e nas costas.
  F4.ponta(m, { nome: 'tronco_v', grupo: 'corpo', a: [0, 31.0, -0.2], b: [0, 17.0, -0.2], r0: 7.0, r1: 1.6, n: 3, esp: 0.55, cor: PRETO });
  cristal(m, { nome: 'tronco', grupo: 'corpo', de: [-1.8, 18, -1.6], ate: [1.8, 29, 1.8], rot: [0, 45, 0], origem: [0, 24, 0] });
  for (const s of [1, -1]) {
    cristal(m, { nome: s > 0 ? 'peito_dir' : 'peito_esq', grupo: 'corpo', de: [s > 0 ? 0.2 : -3.8, 22.5, -3.0], ate: [s > 0 ? 3.8 : -0.2, 30.5, -1.2], rot: [-6, s * 14, -s * 12], origem: [0, 26, -2] });
    F4.ponta(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', a: [s * 2.4, 29.6, -0.4], b: [s * 6.6, 33.6, -0.4], r0: 3.2, r1: 0.3, n: 2, esp: 0.8, cor: PRETO_MED });
    F4.ponta(m, { nome: s > 0 ? 'cintura_dir' : 'cintura_esq', grupo: 'corpo', a: [s * 2.0, 22.0, -1.4], b: [s * 4.4, 17.4, -2.2], r0: 2.0, r1: 0.2, n: 2, esp: 0.7, cor: PRETO_MED });
  }
  cristal(m, { nome: 'quadril', grupo: 'corpo', de: [-2.2, 16.4, -1.8], ate: [2.2, 19.6, 1.8], rot: [0, 45, 0], origem: [0, 18, 0] });
  const espinhos = [[0, 31, 0, 0.6, 40, 2.4], [1.6, 30.5, 0.6, 4.6, 37.5, 2.6], [-1.6, 30.5, 0.6, -4.2, 38.4, 2.0], [0.8, 29, 2.2, 2.4, 35, 6.6], [-0.8, 28.6, 2.2, -2.6, 34, 6.8], [0, 26, 2.4, 0, 30, 7.6]];
  espinhos.forEach(([ax, ay, az, bx, by, bz], i) => F.ponta(m, { nome: 'espinho_' + i, grupo: 'corpo', a: [ax, ay, az], b: [bx, by, bz], r0: 2.6, r1: 0.25, n: 2, cor: i % 2 ? PRETO : PRETO_MED }));
  [[-6, 33, -1.5, -10.5, 39.5, -2.5], [6, 33, -1.5, 10.5, 40, -2.5], [0, 24, 2.4, 0, 22, 9.4], [1.6, 21, 1.8, 3.4, 17.6, 7.6], [-1.6, 21, 1.8, -3.4, 17.6, 7.6]].forEach(([ax, ay, az, bx, by, bz], i) => F4.ponta(m, { nome: 'espinho_extra_' + i, grupo: 'corpo', a: [ax, ay, az], b: [bx, by, bz], r0: 2.6, r1: 0.25, n: 2, esp: 0.9, cor: i % 2 ? PRETO_MED : PRETO }));

  // Cabeça em cunha com olho colorido.
  cristal(m, { nome: 'cabeca', grupo: 'cabeca', de: [-2.0, 25.4, -6.0], ate: [2.0, 29.4, -2.0], rot: [0, 45, 0], origem: [0, 27.4, -4.0] });
  cubo(m, { nome: 'olho', grupo: 'cabeca', de: [-1.4, 26.4, -7.0], ate: [1.4, 28.0, -6.0], cor: PRETO, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    ['#e04848', '#f0b030', '#58c858', '#4890f0', '#a060e0'].forEach((c, k) => p.ret(Math.round(p.w * (0.1 + k * 0.16)), Math.round(p.h * 0.25), Math.max(1, Math.round(p.w * 0.14)), Math.round(p.h * 0.5), c));
  } } } });
  F.ponta(m, { nome: 'chifre_rosto', grupo: 'cabeca', a: [0, 28.4, -4.8], b: [0, 31.6, -8.0], r0: 1.4, r1: 0.2, n: 2, cor: PRETO_MED });

  // Pernas finas com pés de três garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    F.tubo(m, { nome: g, grupo: g, pts: [[s * 1.8, 17.5, 0, 1.6], [s * 3.6, 10.5, -1.4, 1.3], [s * 4.0, 3.4, 0.6, 1.0]], cor: PRETO });
    cristal(m, { nome: g + '_joelho', grupo: g, de: [s * 3.6 - 1.1, 9.4, -2.6], ate: [s * 3.6 + 1.1, 12.0, -0.4], rot: [0, 45, 0], origem: [s * 3.6, 10.7, -1.5] });
    [[-2.6, -2.2], [0, -3.4], [2.4, -1.6]].forEach(([dx, dz], k) => F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [s * 4.0, 3.4, 0.4], b: [s * 4.0 + dx, 0, dz], r0: 0.9, r1: 0.2, n: 2, cor: PRETO_MED }));
  }

  // Braços: braço fino sobe do ombro até o cotovelo alto, antebraço desce e entra no topo do prisma
  // enorme (a "mão"), que pende ao lado do corpo com a faixa branca brilhante no meio e termina em três
  // garras pretas curvas embaixo. Tudo encadeado no mesmo grupo (nada solto).
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F4.tubo(m, { nome: g, grupo: g, pts: [[s * 3.6, 30.0, 0, 1.5], [s * 9.0, 34.6, 0, 1.2], [s * 12.6, 29.2, 0, 1.1]], cor: PRETO, esp: 1, sobra: 0.5 });
    cristal(m, { nome: g + '_cotovelo', grupo: g, de: [s * 9.0 - 1.0, 33.6, -1.0], ate: [s * 9.0 + 1.0, 35.6, 1.0], rot: [0, 45, 0], origem: [s * 9.0, 34.6, 0] });
    // prisma angulado: o punho fica no alto, perto do corpo, e o prisma abre para fora e para baixo
    // (inclinado ~32°), grosso também em profundidade; faixa branca brilhante no meio.
    cristal(m, { nome: g + '_prisma', grupo: g, de: [s * 17.4 - 2.8, 12.4, -3.0], ate: [s * 17.4 + 2.8, 29.4, 3.0], rot: [0, s * 20, s * 32], origem: [s * 17.4, 20.9, 0], banda: [0.3, 0.64] });
    F4.ponta(m, { nome: g + '_prisma_topo', grupo: g, a: [s * 12.8, 27.6, 0], b: [s * 10.8, 31.6, 0.4], r0: 3.6, r1: 0.4, n: 2, esp: 0.9, cor: PRETO_MED });
    F4.ponta(m, { nome: g + '_prisma_base', grupo: g, a: [s * 20.8, 15.6, 0], b: [s * 23.4, 12.4, -0.4], r0: 5.0, r1: 1.4, n: 2, esp: 0.9, cor: PRETO });
    cristal(m, { nome: g + '_lamina', grupo: g, de: [s * 19.8 - 0.8, 16.0, -1.8], ate: [s * 19.8 + 0.8, 28.0, 1.8], rot: [0, 0, s * 32], origem: [s * 19.8, 22.0, 0] });
    // garras pretas abertas em leque na ponta de baixo do prisma
    [[-3.0, -6.4, -1.6], [0.6, -7.2, -0.4], [3.6, -6.0, 1.0], [1.4, -6.6, 2.4]].forEach(([dx, dy, dz], k) => F4.ponta(m, { nome: `${g}_garra_${k}`, grupo: g,
      a: [s * 22.6, 13.4, dz * 0.4], b: [s * (22.6 + dx), 13.4 + dy, dz], r0: 1.3, r1: 0.15, n: 3, curva: [-s * 0.8, 0, 0], cor: k % 2 ? PRETO_MED : PRETO }));
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 18 });
  // Desmaio próprio: cai de costas (prismas deitados dos dois lados) em vez de tombar de lado e ficar
  // apoiado na ponta de um prisma com o corpo erguido no ar.
  m.animacoes = m.animacoes.filter(x => x.nome !== 'faint');
  const zmax = P.caixa(m).max[2];
  P.animacao(m, 'faint', 1.2, false, [
    P.rot('raiz', [[0, 0, 0, 0], [0.25, -8, 0, 0], [0.8, 86, 0, 0], [1.2, 84, 0, 0]]),
    P.pos('raiz', [[0, 0, 0, 0], [0.25, 0, 0, 0], [0.8, 0, zmax, 0], [1.2, 0, zmax * 0.98, 0]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.8, -10, 0, 0], [1.2, -10, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar, cristal };
