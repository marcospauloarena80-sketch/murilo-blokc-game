'use strict';
// Enfermeira do Ginásio Pedra (rock_enfermeira): cabelo preto curto e volumoso, touca com emblema
// de pedra, túnica branca com faixa cinza-pedra, bolsa de primeiros socorros cinza, sandálias.
// Direção de arte: docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult } = require('../lib/atlas');
const { cabelo } = require('../lib/pinturas');

const PELE = '#8d5524';
const CABELO = '#1b1b1b';
const CABELO_ESCURO = '#0e0e0e';
const CABELO_CLARO = '#3a3a3a';
const BRANCO = '#f6f6f4';
const BRANCO_SOMBRA = '#dcdcd8';
const PEDRA = '#7d7a75';
const PEDRA_ESCURA = '#5a5753';
const PEDRA_CLARA = '#a3a09a';
const CALCA = '#d8d8e0';
const CALCA_ESCURA = '#bcbcc6';
const COURO = '#6b4a2e';
const SOLA = '#4a3220';
const OCRE = '#b07a3a';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'cuidadosa', olhos: 'serenos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'atenta', olhos: 'abertos', sobrancelhas: 'erguida', boca: 'linha' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'aliviada', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'sorriso' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });

function emblemaPedra(p, cx, cy, r) {
  for (let dy = -r; dy <= r; dy++) for (let dx = -r; dx <= r; dx++) {
    const d = Math.abs(dx) + Math.abs(dy);
    if (d <= r) p.px(cx + dx, cy + dy, d === r ? PEDRA_ESCURA : PEDRA);
  }
  p.px(cx - 1, cy - 1, PEDRA_CLARA);
  p.px(cx, cy - 1, PEDRA_CLARA);
}

// alça da bolsa: diagonal do ombro esquerdo (−X, à direita do observador na frente) ao quadril direito (+X)
function diagonal(p, x0, y0, x1, y1, c, espessura) {
  const dx = x1 - x0, dy = y1 - y0, n = Math.max(Math.abs(dx), Math.abs(dy));
  for (let i = 0; i <= n; i++) for (let e = 0; e < espessura; e++) p.px(Math.round(x0 + dx * i / n) + e, Math.round(y0 + dy * i / n), c);
}

function montar() {
  const m = criar('rock_enfermeira', { semente: 29 });
  grupos(m);
  animacoes(m, { passo: 26, balanco: 0.3 });

  // ---- cabeça: cabelo curto e volumoso (calota, laterais e costas cheias, tufos no alto), touca branca
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north', 'up'],
    faces: {
      south: { cor: CABELO, pintar: pintaCabelo({ fase: 1 }) },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 5, CABELO); p.ret(0, 0, 5, p.h - 2, CABELO); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 5, CABELO); p.ret(p.w - 5, 0, 5, p.h - 2, CABELO); } },
    } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  cubo(m, { nome: 'cabelo_topo', grupo: 'cabeca', de: [-4.9, 30.2, -4.9], ate: [4.9, 32.0, 4.9], cor: CABELO, pintar: pintaCabelo() });
  const lado = { nome: 'cabelo_lado_dir', grupo: 'cabeca', de: [4, 25.6, -3.6], ate: [5.9, 31.8, 4.8], cor: CABELO, pintar: pintaCabelo({ fase: 2 }) };
  cubo(m, lado); cubo(m, espelhar(lado, 'cabelo_lado_esq'));
  cubo(m, { nome: 'cabelo_costas', grupo: 'cabeca', de: [-4.9, 24.8, 4], ate: [4.9, 32.0, 6.4], cor: CABELO, pintar: pintaCabelo({ fase: 1 }) });
  cubo(m, { nome: 'franja', grupo: 'cabeca', de: [-4.8, 30.4, -4.9], ate: [4.8, 31.6, -3.7], cor: CABELO, pintar: pintaCabelo({ fase: 2 }) });
  const tufos = [
    { nome: 'tufo_1', de: [-5.3, 31.4, -1.2], ate: [-2.0, 33.2, 2.0], rot: [0, 0, 14], origem: [-3.6, 31.6, 0.4] },
    { nome: 'tufo_2', de: [2.0, 31.4, -1.2], ate: [5.3, 33.2, 2.0], rot: [0, 0, -14], origem: [3.6, 31.6, 0.4] },
    { nome: 'tufo_3', de: [-5.3, 31.2, 1.6], ate: [-2.0, 33.0, 4.8], rot: [0, 0, 16], origem: [-3.6, 31.4, 3.2] },
    { nome: 'tufo_4', de: [2.0, 31.2, 1.6], ate: [5.3, 33.0, 4.8], rot: [0, 0, -16], origem: [3.6, 31.4, 3.2] },
    { nome: 'tufo_5', de: [-1.6, 31.6, 3.6], ate: [1.6, 33.4, 6.2], rot: [-18, 0, 0], origem: [0, 31.8, 4.9] },
  ];
  for (const t of tufos) cubo(m, { nome: t.nome, grupo: 'cabeca', de: t.de, ate: t.ate, rot: t.rot, origem: t.origem, cor: CABELO, pintar: pintaCabelo() });
  // touca branca com faixa de pedra e emblema na frente, à frente dos tufos (visível de frente)
  cubo(m, { nome: 'touca', grupo: 'cabeca', de: [-4.9, 31.8, -5.1], ate: [4.9, 34.8, 2.6], cor: BRANCO, ocultar: ['down'], escala: 4,
    pintar: (p, face) => { if (face === 'up') return; p.ret(0, p.h - 3, p.w, 3, PEDRA); if (face === 'north') emblemaPedra(p, Math.round(p.w / 2), 5, 4); } });

  // ---- tronco: túnica branca com gola cinza, faixa de pedra na cintura e alça da bolsa
  const faixa = (p) => { p.ret(0, p.h - 6, p.w, 4, PEDRA); p.ret(0, p.h - 6, p.w, 1, PEDRA_ESCURA); };
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: BRANCO, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => { p.ret(5, 0, 6, 1, PEDRA); p.ret(7, 1, 2, 2, PELE); emblemaPedra(p, 4, 7, 2); diagonal(p, 13, 0, 1, p.h - 7, COURO, 2); faixa(p); p.ret(7, p.h - 5, 2, 2, OCRE); } },
      south: { pintar: (p) => { p.ret(5, 0, 6, 1, PEDRA); diagonal(p, 1, 0, 13, p.h - 7, COURO, 2); faixa(p); p.ret(7, p.h - 6, 1, 4, PEDRA_ESCURA); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); faixa(p); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); p.ret(0, 0, 2, p.h - 6, COURO); faixa(p); } },
    } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.4, 23.2, -2.5], ate: [4.4, 24.8, 2.5], cor: BRANCO, ocultar: ['down'],
    faces: { up: { cor: PEDRA }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, PELE); p.ret(0, 0, p.w, 1, PEDRA); } } } });
  // saia da túnica até o meio da coxa (presa ao corpo), barra de pedra
  const barra = (p) => { p.ret(0, p.h - 2, p.w, 2, PEDRA); p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); };
  cubo(m, { nome: 'tunica_frente', grupo: 'corpo', de: [-5.0, 7.2, -3.3], ate: [5.0, 12.2, -2.2], cor: BRANCO, ocultar: ['up'],
    faces: { north: { pintar: (p) => { barra(p); p.ret(Math.round(p.w / 2) - 1, 1, 1, p.h - 3, BRANCO_SOMBRA); } }, down: { cor: PEDRA } } });
  cubo(m, { nome: 'tunica_tras', grupo: 'corpo', de: [-5.0, 7.2, 2.2], ate: [5.0, 12.2, 3.3], cor: BRANCO, ocultar: ['up'],
    faces: { south: { pintar: barra }, down: { cor: PEDRA } } });
  const tunicaLado = { nome: 'tunica_lado_dir', grupo: 'corpo', de: [3.9, 7.2, -2.3], ate: [5.1, 12.2, 2.3], cor: BRANCO, ocultar: ['up'],
    faces: { east: { pintar: barra }, down: { cor: PEDRA } } };
  cubo(m, tunicaLado); cubo(m, espelhar(tunicaLado, 'tunica_lado_esq'));
  // bolsa de primeiros socorros cinza no quadril direito (+X), com tampa e marca branca
  cubo(m, { nome: 'bolsa', grupo: 'corpo', de: [4.8, 8.2, -1.8], ate: [6.8, 12.6, 2.0], cor: PEDRA, escala: 4,
    faces: {
      east: { pintar: (p) => { p.ret(0, 0, p.w, 5, PEDRA_ESCURA); p.ret(Math.round(p.w / 2) - 1, 4, 2, 2, OCRE); p.disco(Math.round(p.w / 2), Math.round(p.h / 2) + 2, 2, BRANCO); } },
      north: { pintar: (p) => { p.ret(0, 0, p.w, 5, PEDRA_ESCURA); } }, south: { pintar: (p) => { p.ret(0, 0, p.w, 5, PEDRA_ESCURA); } }, up: { cor: PEDRA_ESCURA },
    } });

  // ---- braços: manga curta branca com faixa de pedra, antebraço de pele
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 19.2, 2], cor: PELE, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 1, p.w, 1, mult(PELE, 0.9)); } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.7, 18.6, -2.3], ate: [8.3, 24.2, 2.3], cor: BRANCO, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 2, p.w, 2, PEDRA); p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));

  // ---- pernas: calça clara, pés de pele com tiras de sandália, solado de couro
  const calca = { nome: 'calca_dir', grupo: 'perna_dir', de: [0, 2.4, -2], ate: [4, 12.2, 2], cor: CALCA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, CALCA_ESCURA); p.ret(0, p.h - 1, p.w, 1, CALCA_ESCURA); } };
  cubo(m, calca); cubo(m, espelhar(calca, 'calca_esq', 'perna_esq'));
  const pe = { nome: 'pe_dir', grupo: 'perna_dir', de: [0.1, 1.0, -2.0], ate: [3.9, 2.4, 2.0], cor: PELE, ocultar: ['up', 'down'],
    pintar: (p, face) => { if (face === 'north') { p.ret(0, 1, p.w, 1, COURO); } else if (face === 'east' || face === 'west') { p.ret(2, 0, 2, p.h, COURO); } } };
  cubo(m, pe); cubo(m, espelhar(pe, 'pe_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.3, 0, -2.8], ate: [4.3, 1.0, 2.3], cor: COURO, ruido: 0.02, faces: { down: { cor: SOLA } } };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#2b1a10', sobrancelha: CABELO, labio: '#6a2f2f', bochecha: '#a86a4a' }, EXPRESSOES);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
