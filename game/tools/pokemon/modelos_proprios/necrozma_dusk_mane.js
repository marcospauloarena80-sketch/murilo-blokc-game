'use strict';
// Necrozma Juba do Crepúsculo (#800, forma fundida com Solgaleo) — o corpo de Solgaleo, na mesma postura
// quadrúpede, fica creme-dourado pálido (juba amarelo-clara, sem a estrela dourada no rosto) e a armadura
// de cristal preto do Necrozma o cobre: elmo preto anguloso no lugar do rosto, com o visor de olho
// vermelho e faixa ciano; dois chifres de cristal enormes subindo da cabeça; um bloco de cristal preto
// sobre o dorso que se prolonga para trás numa lança preta acima da cauda; patas dianteiras encaixadas
// em caneleiras pretas facetadas; garras pretas de três dedos nas quatro patas; lascas pretas no peito.
// Geometria do corpo reaproveitada de solgaleo.js (montar com cores, semRosto e extra) e prismas de
// necrozma.js (cristal), como necrozma_dawn_wings.js faz com Lunala. Referência: arte oficial
// (necrozma-dusk, só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cristal } = require('./necrozma');
const solgaleo = require('./solgaleo');

const PRETO = '#26262c';
const PRETO_MED = '#34343c';

function armadura(m) {
  // (mesmo espaço de coordenadas de solgaleo.js; posições das patas iguais às de lá)
  const C = 'cabeca';
  // elmo preto no lugar do rosto, com visor (olho vermelho + faixa ciano)
  // elmo em cunha: crânio facetado atrás e focinho afilado para a frente (como o focinho de Solgaleo)
  cristal(m, { nome: 'elmo', grupo: C, de: [-4.2, 24.0, -16.4], ate: [4.2, 31.0, -10.0], rot: [-8, 0, 0], origem: [0, 27, -13] });
  F.ponta(m, { nome: 'elmo_focinho', grupo: C, a: [0, 27.0, -15.0], b: [0, 24.4, -24.6], r0: 7.6, r1: 2.4, n: 3, esp: 0.6, cor: PRETO }); // visor fica acima da cunha (visível de frente e em 3/4)
  F.ponta(m, { nome: 'elmo_queixo', grupo: C, a: [0, 22.8, -14.6], b: [0, 21.6, -21.4], r0: 4.4, r1: 1.4, n: 2, esp: 0.6, cor: PRETO_MED });
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'elmo_bochecha_dir' : 'elmo_bochecha_esq', grupo: C, a: [s * 3.6, 26.0, -12.0], b: [s * 6.4, 23.0, -17.0], r0: 2.6, r1: 0.3, n: 2, esp: 0.7, cor: PRETO_MED });
  cristal(m, { nome: 'elmo_topo', grupo: C, de: [-3.0, 29.4, -17.0], ate: [3.0, 32.6, -10.0], rot: [-14, 0, 0], origem: [0, 31, -13] });
  P.cubo(m, { nome: 'visor', grupo: C, de: [-3.6, 28.8, -17.9], ate: [3.6, 31.0, -17.1], cor: PRETO, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    p.ret(Math.round(p.w * 0.1), Math.round(p.h * 0.3), Math.round(p.w * 0.36), Math.round(p.h * 0.4), '#e03a3a');
    p.ret(Math.round(p.w * 0.18), Math.round(p.h * 0.42), Math.round(p.w * 0.14), Math.round(p.h * 0.18), '#ffd060');
    p.ret(Math.round(p.w * 0.54), Math.round(p.h * 0.36), Math.round(p.w * 0.36), Math.round(p.h * 0.3), '#5ce0f0');
  } } } });
  // chifres de cristal enormes subindo da cabeça (o grande com base larga)
  F.ponta(m, { nome: 'chifre_dir', grupo: C, a: [1.8, 30.6, -13.0], b: [3.2, 42.0, 2.0], r0: 6.0, r1: 0.3, n: 3, cor: PRETO });
  F.ponta(m, { nome: 'chifre_esq', grupo: C, a: [-1.8, 30.6, -13.0], b: [-3.0, 38.0, -2.0], r0: 4.0, r1: 0.3, n: 3, cor: PRETO_MED });
  F.ponta(m, { nome: 'chifre_tras', grupo: C, a: [0, 30.6, -11.0], b: [0, 36.6, -5.0], r0: 2.6, r1: 0.3, n: 2, cor: PRETO });
  // lascas pretas na juba (laterais do rosto) e no peito
  for (const s of [1, -1]) {
    F.ponta(m, { nome: (s > 0 ? 'lasca_rosto_dir' : 'lasca_rosto_esq'), grupo: C, a: [s * 3.6, 25.0, -14.0], b: [s * 7.6, 21.0, -15.0], r0: 2.4, r1: 0.3, n: 2, cor: PRETO_MED });
    F.ponta(m, { nome: (s > 0 ? 'lasca_peito_dir' : 'lasca_peito_esq'), grupo: 'corpo', a: [s * 3.4, 19.0, -10.0], b: [s * 6.0, 12.6, -12.0], r0: 2.4, r1: 0.3, n: 2, cor: PRETO });
  }
  // armadura do dorso: bloco + placas prismáticas largas e chatas em asa, para trás e para cima
  cristal(m, { nome: 'dorso', grupo: 'corpo', de: [-4.8, 19.0, -3.0], ate: [4.8, 24.6, 9.0], rot: [6, 0, 0], origem: [0, 22, 3] });
  cristal(m, { nome: 'dorso_crista', grupo: 'corpo', de: [-0.9, 23.0, 2.0], ate: [0.9, 29.6, 23.0], rot: [-26, 0, 0], origem: [0, 23, 2], brilho: 0.2 });
  for (const s of [1, -1]) {
    const g = s > 0 ? 'dir' : 'esq';
    cristal(m, { nome: 'asa_placa_' + g, grupo: 'corpo', de: [s * 4.2 - 0.8, 20.0, -1.0], ate: [s * 4.2 + 0.8, 27.0, 20.0], rot: [-24, s * 14, -s * 32], origem: [s * 4.2, 20, -1], brilho: 0.2 });
    cristal(m, { nome: 'asa_placa2_' + g, grupo: 'corpo', de: [s * 2.6 - 0.7, 23.0, 3.0], ate: [s * 2.6 + 0.7, 28.0, 21.0], rot: [-36, s * 8, -s * 16], origem: [s * 2.6, 23, 3] });
  }
  // patas: caneleiras pretas nas dianteiras; garras pretas (longas e afiadas na frente)
  for (const [g, x, z, tras] of [['perna_fd', 3.4, -6.6, false], ['perna_fe', -3.4, -6.6, false], ['perna_td', 3.3, 8.2, true], ['perna_te', -3.3, 8.2, true]]) {
    if (!tras) {
      cristal(m, { nome: g + '_caneleira', grupo: g, de: [x - 2.6, 2.6, z - 2.6], ate: [x + 2.6, 10.0, z + 2.2], rot: [0, 45, 0], origem: [x, 6, z] });
      F.ponta(m, { nome: g + '_espora', grupo: g, a: [x, 9.0, z], b: [x + Math.sign(x) * 2.6, 14.5, z - 1.6], r0: 2.0, r1: 0.3, n: 2, cor: PRETO_MED });
    }
    const L = tras ? 5.4 : 7.6;
    [[-1.7, -1.2], [0, -2.0], [1.7, -1.2]].forEach(([dx, dz], k) => F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [x + dx, 1.6, z - 2.8], b: [x + dx * 1.5, 0.75, z - L + dz * 0.4], r0: tras ? 1.0 : 1.3, r1: 0.08, n: 3, curva: [0, -0.6, 0], cor: PRETO }));
  }
}

function montar() {
  return solgaleo.montar({
    nome: 'necrozma_dusk_mane', semRosto: true, extra: armadura,
    cores: { branco: '#fffaf0', branco_sombra: '#f2e6c0', cinza: '#f6efdc', cinza_esc: '#ebdfbc', laranja: '#e0a42c', juba: '#f8ecb4', juba_sombra: '#e8cc78', boca: '#e8d49a', pe: '#26262c', risca: '#f6e08a' },
  });
}
module.exports = { montar };
