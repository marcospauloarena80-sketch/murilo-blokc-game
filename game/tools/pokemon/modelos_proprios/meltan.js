'use strict';
// Meltan (#808) — porca sextavada dourada e GROSSA como cabeça, levemente inclinada, com o furo central
// claro e, encostado na borda de dentro do furo, o olho: uma bola cinza-escura com brilho branco; embaixo,
// o corpo de metal líquido prateado em gota/poça (base larga e um calombo subindo pelo lado da porca, sem
// braços); atrás, saindo do pé da poça, o rabinho fino VERMELHO em zigue-zague com a pontinha bifurcada.
// Referência: arte oficial #808 (só olhada). Revisão A8 do rascunho da rodada 1.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A8 = require('./lib/a8_comum');
const { cubo, grupo, elipsoide } = P;

const OURO = '#ecc25a';
const OURO_CL = '#f8dc86';
const OURO_ESC = '#a8761e';
const PRATA = '#c4c8cf';
const PRATA_CL = '#f2f4f7';
const PRATA_ESC = '#6f7480';
const OLHO = '#45434a';
const VERMELHO = '#d0333a';
const FURO = '#eeeef0';

function montar() {
  const m = P.criar('meltan', { semente: 808 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 0, 0], 'raiz');
  grupo(m, 'cabeca', [0, 7, 0], 'corpo');
  grupo(m, 'cauda', [2.8, 1.6, 1.4], 'corpo');

  // Corpo: poça de metal líquido larga embaixo + gota no meio + calombo subindo pelo lado (−X) da porca.
  const mundo = (x, y, z) => (z < -2.2 && y > 2.6 && y < 4.2 && x > -2.6 && x < -0.6 ? PRATA_CL : null);
  elipsoide(m, { nome: 'poca', grupo: 'corpo', centro: [-0.6, 1.3, 0.2], raios: [5.0, 1.5, 4.0], chao: 0, cor: PRATA_ESC, cor_topo: PRATA, escala: 3 });
  elipsoide(m, { nome: 'gota', grupo: 'corpo', centro: [-0.6, 4.2, 0.2], raios: [3.6, 3.4, 3.0], passo: 0.8, cor: PRATA, cor_topo: PRATA_CL, escala: 3, mundo });
  elipsoide(m, { nome: 'calombo', grupo: 'corpo', centro: [-3.4, 6.6, 0.2], raios: [1.5, 2.6, 1.8], camadas: 4, cor: PRATA, cor_topo: PRATA_CL });
  elipsoide(m, { nome: 'calombo2', grupo: 'corpo', centro: [3.0, 3.0, 0.4], raios: [1.6, 1.8, 1.8], camadas: 3, cor: PRATA_ESC, cor_topo: PRATA });

  // Porca grossa (apótema 6, furo 3,7, espessura 4,2), inclinada ~10°.
  const C = [0, 12.4, 0];
  const rosca = (p) => { for (let x = 0; x < p.w; x += 2) p.ret(x, 0, 1, p.h, '#8c6216'); };
  A8.porca(m, { nome: 'porca', grupo: 'cabeca', centro: C, apotema: 6.0, furo: 3.7, esp: 4.2, inclina: -10, cor: OURO, cor_cl: OURO_CL, cor_esc: OURO_ESC, rosca });
  // Fundo claro do furo (recuado), para o furo ler claro como na arte.
  cubo(m, { nome: 'furo', grupo: 'cabeca', de: [C[0] - 3.9, C[1] - 3.9, C[2] + 1.3], ate: [C[0] + 3.9, C[1] + 3.9, C[2] + 1.8], cor: FURO, semBorda: true, ruido: 0, escala: 4,
    faces: { south: { cor: OURO_ESC } } });

  // Olho: bola cinza-escura encostada na borda de dentro do furo (alto, lado −X), brilho branco.
  const ox = -1.5, oy = C[1] + 0.9, oz = -0.2;
  elipsoide(m, { nome: 'olho', grupo: 'cabeca', centro: [ox, oy, oz], raios: [2.0, 2.0, 1.8], passo: 0.5, cor: '#2c2b30', cor_topo: OLHO, escala: 4,
    mundo: (x, y, z) => (z < oz - 0.9 && y > oy + 0.4 && y < oy + 1.4 && x > ox - 0.2 && x < ox + 0.9 ? '#ffffff' : null) });

  // Rabinho fino vermelho em zigue-zague, saindo do pé da poça para trás e para o lado (+X).
  F.tuboC(m, { nome: 'cauda', grupo: 'cauda', esp: 1, cor: VERMELHO,
    pts: [[2.6, 1.6, 1.4, 0.75], [4.2, 2.4, 2.2, 0.65], [5.2, 1.5, 3.0, 0.6], [6.6, 2.2, 3.6, 0.55], [7.6, 1.4, 4.2, 0.5]] });
  F.pontaC(m, { nome: 'cauda_f1', grupo: 'cauda', a: [7.6, 1.4, 4.2], b: [8.4, 1.9, 4.6], r0: 0.45, r1: 0.2, n: 1, cor: VERMELHO });
  F.pontaC(m, { nome: 'cauda_f2', grupo: 'cauda', a: [7.6, 1.4, 4.2], b: [8.2, 0.7, 4.8], r0: 0.45, r1: 0.2, n: 1, cor: VERMELHO });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'deslizar' });
  return m;
}
module.exports = { montar };
