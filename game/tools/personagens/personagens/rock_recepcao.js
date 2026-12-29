'use strict';
// Recepcionista do Ginásio Pedra (rock_recepcao): trança longa, bandana ocre, colete cáqui com
// emblema de pedra, prancheta. Direção de arte: docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult } = require('../lib/atlas');
const { cabelo, cadarcos } = require('../lib/pinturas');

const PELE = '#c68642';
const CABELO = '#2b1a10';
const CABELO_ESCURO = '#1a0f08';
const CABELO_CLARO = '#4a3020';
const COLETE = '#c9a27a';
const COLETE_SOMBRA = '#a9875f';
const CAMISA = '#4a2e1a';
const CAMISA_ESCURA = '#36200f';
const CALCA = '#5a4632';
const CALCA_ESCURA = '#43341f';
const OCRE = '#b07a3a';
const OCRE_ESCURO = '#8a5d28';
const PEDRA = '#7d7a75';
const PEDRA_ESCURA = '#5a5753';
const PEDRA_CLARA = '#a3a09a';
const BOTA = '#3a2a1e';
const SOLA = '#262019';
const PAPEL = '#f3ecd8';
const CINZA = '#8a8a90';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'atenciosa', olhos: 'abertos', sobrancelhas: 'erguida', boca: 'sorriso' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'explicando', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'aberta' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'firme', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });

// Emblema do ginásio: losango de pedra com borda escura e brilho no alto.
function emblemaPedra(p, cx, cy, r) {
  for (let dy = -r; dy <= r; dy++) for (let dx = -r; dx <= r; dx++) {
    const d = Math.abs(dx) + Math.abs(dy);
    if (d <= r) p.px(cx + dx, cy + dy, d === r ? PEDRA_ESCURA : PEDRA);
  }
  p.px(cx - 1, cy - 1, PEDRA_CLARA);
  p.px(cx, cy - 1, PEDRA_CLARA);
}

function montar() {
  const m = criar('rock_recepcao', { semente: 23 });
  grupos(m);
  animacoes(m, { passo: 26, balanco: 0.3 });

  // ---- cabeça: cabelo preso para trás sob a bandana (testa de fora), trança longa nas costas
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north'],
    faces: {
      up: { cor: CABELO, pintar: pintaCabelo() },
      south: { cor: CABELO, pintar: pintaCabelo({ fase: 1 }) },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 4, CABELO); p.ret(0, 0, 4, p.h, CABELO); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 4, CABELO); p.ret(p.w - 4, 0, 4, p.h, CABELO); } },
    } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  cubo(m, { nome: 'cabelo_topo', grupo: 'cabeca', de: [-4.5, 32.0, -4.5], ate: [4.5, 33.6, 4.5], cor: CABELO, pintar: pintaCabelo() });
  // bandana ocre em volta da testa, nó atrás com duas pontas caindo
  cubo(m, { nome: 'bandana', grupo: 'cabeca', de: [-4.7, 30.6, -4.7], ate: [4.7, 32.2, 4.7], cor: OCRE, ocultar: ['up', 'down'], escala: 4,
    pintar: (p, face) => { p.ret(0, p.h - 1, p.w, 1, OCRE_ESCURO); if (face === 'north') emblemaPedra(p, Math.round(p.w / 2), Math.round(p.h / 2), 3); } });
  cubo(m, { nome: 'bandana_no', grupo: 'cabeca', de: [-1.2, 30.4, 4.5], ate: [1.2, 32.4, 6.0], cor: OCRE_ESCURO });
  const ponta = { nome: 'bandana_ponta_dir', grupo: 'cabeca', de: [0.3, 26.6, 4.7], ate: [1.9, 30.6, 5.6], cor: OCRE, rot: [12, 0, 8], origem: [1.1, 30.6, 5.1], pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, OCRE_ESCURO); } };
  cubo(m, ponta); cubo(m, espelhar(ponta, 'bandana_ponta_esq'));
  const lateral = { nome: 'lateral_dir', grupo: 'cabeca', de: [4, 25.4, -3.0], ate: [5.2, 30.0, 4.6], cor: CABELO, pintar: pintaCabelo({ fase: 2 }) };
  cubo(m, lateral); cubo(m, espelhar(lateral, 'lateral_esq'));
  // trança: nuca larga, quatro gomos alternados, laço ocre e ponta
  cubo(m, { nome: 'tranca_nuca', grupo: 'cabeca', de: [-2.0, 22.5, 4.2], ate: [2.0, 26.5, 6.6], cor: CABELO, pintar: pintaCabelo({ fase: 1 }) });
  const gomos = [
    { nome: 'tranca_1', de: [-1.6, 19.0, 4.5], ate: [1.6, 22.9, 6.4], rot: [0, 0, 6], origem: [0, 22.9, 5.4], fase: 0 },
    { nome: 'tranca_2', de: [-1.6, 15.4, 4.5], ate: [1.6, 19.3, 6.4], rot: [0, 0, -6], origem: [0, 19.3, 5.4], fase: 2 },
    { nome: 'tranca_3', de: [-1.6, 11.8, 4.5], ate: [1.6, 15.7, 6.4], rot: [0, 0, 6], origem: [0, 15.7, 5.4], fase: 1 },
  ];
  for (const g of gomos) cubo(m, { nome: g.nome, grupo: 'cabeca', de: g.de, ate: g.ate, rot: g.rot, origem: g.origem, cor: CABELO, pintar: pintaCabelo({ fase: g.fase }) });
  cubo(m, { nome: 'tranca_laco', grupo: 'cabeca', de: [-1.4, 10.8, 4.6], ate: [1.4, 12.0, 6.3], cor: OCRE, semBorda: true });
  cubo(m, { nome: 'tranca_ponta', grupo: 'cabeca', de: [-1.1, 8.6, 4.8], ate: [1.1, 11.0, 6.1], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }) });

  // ---- tronco: colete cáqui com emblema de pedra e crachá sobre camisa marrom-escura; cinto ocre
  const cinto = (p) => { p.ret(0, p.h - 3, p.w, 3, OCRE_ESCURO); p.ret(0, p.h - 3, p.w, 1, mult(OCRE_ESCURO, 0.8)); };
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: COLETE, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => {
        p.ret(6, 0, 4, 4, CAMISA); p.ret(5, 0, 1, 2, CAMISA); p.ret(10, 0, 1, 2, CAMISA); p.ret(7, 0, 2, 1, PELE);
        p.ret(7, 4, 2, p.h - 7, CAMISA); p.px(8, 7, OCRE); p.px(8, 11, OCRE); p.px(8, 15, OCRE);
        emblemaPedra(p, 3, 8, 2); p.ret(11, 7, 4, 3, PAPEL); p.ret(11, 7, 4, 1, OCRE);
        p.ret(1, 16, 4, 4, COLETE_SOMBRA); p.ret(11, 16, 4, 4, COLETE_SOMBRA);
        cinto(p); p.ret(7, p.h - 3, 2, 3, PEDRA_CLARA);
      } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, CAMISA); p.ret(Math.round(p.w / 2) - 1, 1, 1, p.h - 4, COLETE_SOMBRA); cinto(p); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, CAMISA); cinto(p); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 1, CAMISA); cinto(p); } },
    } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.4, 23.2, -2.5], ate: [4.4, 24.8, 2.5], cor: CAMISA, ocultar: ['down'],
    faces: { up: { cor: CAMISA_ESCURA }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, PELE); } } } });

  // ---- braços: camisa de manga comprida com punho escuro, mãos de pele
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 24, 2], cor: CAMISA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') { p.preencher(PELE); return; } p.ret(0, p.h - 4, p.w, 4, PELE); p.ret(0, p.h - 6, p.w, 2, CAMISA_ESCURA); p.ret(0, 0, p.w, 1, CAMISA_ESCURA); } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  // prancheta de pedra com folha, na mão esquerda (−X), virada para a frente
  cubo(m, { nome: 'prancheta', grupo: 'braco_esq', de: [-9.2, 9.8, -3.7], ate: [-4.2, 17.2, -2.9], cor: PEDRA, escala: 4,
    faces: {
      north: { pintar: (p) => { p.ret(2, 3, p.w - 4, p.h - 5, PAPEL); for (let y = 8; y < p.h - 4; y += 4) p.ret(4, y, p.w - 8, 1, CINZA); p.ret(Math.round(p.w / 2) - 4, 0, 8, 4, PEDRA_ESCURA); p.ret(Math.round(p.w / 2) - 2, 1, 4, 2, OCRE); } },
      south: { pintar: (p) => { p.ret(1, 1, p.w - 2, 1, PEDRA_ESCURA); } },
    } });

  // ---- pernas: calça marrom, botas de couro com cadarço
  const calca = { nome: 'calca_dir', grupo: 'perna_dir', de: [0, 3.6, -2], ate: [4, 12.2, 2], cor: CALCA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, CALCA_ESCURA); } };
  cubo(m, calca); cubo(m, espelhar(calca, 'calca_esq', 'perna_esq'));
  const bota = { nome: 'bota_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.8], ate: [4.3, 4.2, 2.3], cor: BOTA, ocultar: ['down'],
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(BOTA, 1.3)); cadarcos(p, Math.round(p.w / 2), 1, 2, OCRE); } },
      up: { pintar: (p) => { p.ret(1, 0, p.w - 2, 3, mult(BOTA, 0.8)); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(BOTA, 1.3)); } }, west: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(BOTA, 1.3)); } },
    } };
  cubo(m, bota); cubo(m, espelhar(bota, 'bota_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.0], ate: [4.4, 1.0, 2.4], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#3a2416', sobrancelha: CABELO, labio: '#8a3a3a', bochecha: '#d9906a' }, EXPRESSOES);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
