'use strict';
// Enfermeira Dora — Centro Pokémon do Ginásio Normal (cura). Uniforme próprio: verde-menta,
// avental branco, touca com coração rosa, estetoscópio (sem cruz vermelha, sem referência oficial).
// Direção de arte: docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult } = require('../lib/atlas');
const { cabelo } = require('../lib/pinturas');

const PELE = '#e0ac69';
const CABELO = '#7a3b1a';
const CABELO_ESCURO = '#55260f';
const CABELO_CLARO = '#a3552a';
const MENTA = '#8fd3c3';
const MENTA_ESCURA = '#6fb3a3';
const BRANCO = '#ffffff';
const BRANCO_SOMBRA = '#e4e4ea';
const CALCA = '#d8d8e0';
const CALCA_ESCURA = '#c2c2cc';
const ROSA = '#e85d8a';
const ROSA_ESCURO = '#c23d6a';
const TUBO = '#3a3a40';
const METAL = '#c0c0c8';
const METAL_ESCURO = '#8a8a94';
const SOLA = '#cfcfd4';
const TAMANCO = '#f4f4f6';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'cuidadosa', olhos: 'serenos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'atenta', olhos: 'abertos', sobrancelhas: 'erguida', boca: 'linha' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'aliviada', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'sorriso' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });

// Coração de pixels centrado em (cx, cy), 7 de largura por 6 de altura.
function coracao(p, cx, cy, c) {
  p.ret(cx - 3, cy, 2, 1, c); p.ret(cx + 2, cy, 2, 1, c);
  p.ret(cx - 3, cy + 1, 7, 2, c);
  p.ret(cx - 2, cy + 3, 5, 1, c);
  p.ret(cx - 1, cy + 4, 3, 1, c);
  p.px(cx, cy + 5, c);
}

function montar() {
  const m = criar('dora', { semente: 29 });
  grupos(m);
  animacoes(m, { passo: 26, balanco: 0.3 });

  // ---- cabeça: cabelo ruivo preso em coque alto atrás, franja, touca branca com coração rosa
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north'],
    faces: {
      up: { cor: CABELO, pintar: pintaCabelo() },
      south: { cor: CABELO, pintar: pintaCabelo({ fase: 1 }) },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 5, CABELO); p.ret(0, 0, 4, p.h, CABELO); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 5, CABELO); p.ret(p.w - 4, 0, 4, p.h, CABELO); } },
    } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  cubo(m, { nome: 'cabelo_topo', grupo: 'cabeca', de: [-4.5, 30.4, -4.5], ate: [4.5, 32.7, 4.5], cor: CABELO, pintar: pintaCabelo() });
  cubo(m, { nome: 'cabelo_domo', grupo: 'cabeca', de: [-3.6, 32.5, -3.6], ate: [3.6, 33.3, 3.6], cor: CABELO, pintar: pintaCabelo({ fase: 2 }), ocultar: ['down'] });
  // franja em duas mechas repartidas ao meio
  const franja = { nome: 'franja_dir', grupo: 'cabeca', de: [0.6, 29.0, -4.7], ate: [4.6, 30.9, -3.6], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [0, 0, -5], origem: [4.6, 30.6, -4.1] };
  cubo(m, franja); cubo(m, espelhar(franja, 'franja_esq'));
  cubo(m, { nome: 'franja_meio', grupo: 'cabeca', de: [-1.2, 29.9, -4.7], ate: [1.2, 30.7, -3.7], cor: CABELO, pintar: pintaCabelo() });
  const lateral = { nome: 'lateral_dir', grupo: 'cabeca', de: [4, 25.6, -2.8], ate: [5.0, 31.2, 4.6], cor: CABELO, pintar: pintaCabelo({ fase: 2 }) };
  cubo(m, lateral); cubo(m, espelhar(lateral, 'lateral_esq'));
  cubo(m, { nome: 'coque_base', grupo: 'cabeca', de: [-3.4, 28.2, 3.8], ate: [3.4, 31.4, 5.0], cor: CABELO, pintar: pintaCabelo() });
  cubo(m, { nome: 'coque', grupo: 'cabeca', de: [-2.8, 28.8, 4.4], ate: [2.8, 33.2, 7.4], cor: CABELO, pintar: pintaCabelo({ fase: 1, claro: CABELO_CLARO }) });
  // touca branca achatada sobre a frente da cabeça, coração rosa na frente e em cima
  // inclinada para a frente (rot x negativa abaixa a frente), com a aba saindo 1 u à frente do cabelo
  cubo(m, { nome: 'touca', grupo: 'cabeca', de: [-4.7, 32.3, -6.2], ate: [4.7, 35.0, 0.6], cor: BRANCO, escala: 4, ocultar: ['down'], rot: [-12, 0, 0], origem: [0, 32.5, -0.3],
    faces: {
      north: { pintar: (p) => { coracao(p, Math.round(p.w / 2), 0, ROSA); p.ret(0, p.h - 1, p.w, 1, BRANCO_SOMBRA); } },
      up: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); p.ret(0, 0, 1, p.h, BRANCO_SOMBRA); p.ret(p.w - 1, 0, 1, p.h, BRANCO_SOMBRA); coracao(p, Math.round(p.w / 2), Math.round(p.h / 2) - 3, ROSA); } },
      east: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, BRANCO_SOMBRA); } }, west: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, BRANCO_SOMBRA); } },
      south: { cor: BRANCO_SOMBRA },
    } });
  cubo(m, { nome: 'touca_borda', grupo: 'cabeca', de: [-5.0, 32.0, -6.5], ate: [5.0, 32.6, 0.9], cor: ROSA, semBorda: true, ruido: 0.01, ocultar: ['up'], rot: [-12, 0, 0], origem: [0, 32.5, -0.3] });

  // ---- tronco: blusa verde-menta com alças do avental; avental branco com bolso e poção; estetoscópio
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: MENTA, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => { p.ret(3, 0, 2, p.h, BRANCO); p.ret(11, 0, 2, p.h, BRANCO); p.ret(7, 0, 2, 1, PELE); p.ret(6, 1, 4, 1, MENTA_ESCURA); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, MENTA_ESCURA); p.ret(3, 0, 2, 6, BRANCO); p.ret(11, 0, 2, 6, BRANCO); p.ret(0, 18, p.w, 3, BRANCO); p.ret(6, 17, 4, 5, BRANCO); p.ret(7, 19, 2, 1, BRANCO_SOMBRA); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, MENTA_ESCURA); p.ret(0, 18, p.w, 3, BRANCO); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 1, MENTA_ESCURA); p.ret(0, 18, p.w, 3, BRANCO); } },
    } });
  // peitilho do avental: estetoscópio pintado (tubo escuro em Y), bolso com frasco de poção rosa
  cubo(m, { nome: 'avental', grupo: 'corpo', de: [-3.4, 12, -2.9], ate: [3.4, 22.6, -2], cor: BRANCO, escala: 4, ocultar: ['south'],
    faces: {
      north: { pintar: (p) => {
        const c = Math.round(p.w / 2);
        p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); p.ret(0, 0, 1, p.h, BRANCO_SOMBRA); p.ret(p.w - 1, 0, 1, p.h, BRANCO_SOMBRA);
        // estetoscópio: dois tubos descendo das costas do pescoço, juntando-se no peito
        for (let y = 0; y < 9; y++) { p.ret(5, y, 2, 1, TUBO); p.ret(p.w - 7, y, 2, 1, TUBO); }
        for (let i = 0; i < 7; i++) { p.ret(6 + i, 9 + i, 2, 1, TUBO); p.ret(p.w - 8 - i, 9 + i, 2, 1, TUBO); }
        p.ret(c - 1, 16, 2, 3, TUBO);
        // bolso com borda e frasco de poção rosa com tampa cinza
        p.ret(4, p.h - 14, p.w - 8, 12, BRANCO_SOMBRA); p.ret(4, p.h - 14, p.w - 8, 1, mult(BRANCO_SOMBRA, 0.85));
        p.ret(c - 2, p.h - 18, 4, 2, METAL_ESCURO); p.ret(c - 3, p.h - 16, 6, 7, ROSA); p.ret(c - 2, p.h - 15, 1, 4, mult(ROSA, 1.25)); p.ret(c - 3, p.h - 10, 6, 1, ROSA_ESCURO);
      } },
      up: { cor: BRANCO_SOMBRA }, east: { cor: BRANCO_SOMBRA }, west: { cor: BRANCO_SOMBRA }, down: { cor: BRANCO_SOMBRA },
    } });
  cubo(m, { nome: 'estetoscopio', grupo: 'corpo', de: [-0.9, 18.4, -3.5], ate: [0.5, 19.8, -2.9], cor: METAL, semBorda: true, ruido: 0,
    faces: { north: { pintar: (p) => { p.ret(1, 1, p.w - 2, p.h - 2, METAL_ESCURO); } } } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.5, 23.2, -2.6], ate: [4.5, 25, 2.6], cor: BRANCO, ocultar: ['down'],
    faces: {
      up: { cor: BRANCO_SOMBRA },
      north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, PELE); p.ret(3, 2, 2, p.h - 2, TUBO); p.ret(p.w - 5, 2, 2, p.h - 2, TUBO); } },
      south: { pintar: (p) => { p.ret(3, 1, 2, p.h - 1, TUBO); p.ret(p.w - 5, 1, 2, p.h - 1, TUBO); p.ret(3, 1, p.w - 6, 1, TUBO); } },
    } });
  // aba do avental até o meio da coxa (presa ao corpo)
  cubo(m, { nome: 'avental_aba', grupo: 'corpo', de: [-4.0, 6.4, -2.9], ate: [4.0, 12.2, -2.2], cor: BRANCO, ocultar: ['up', 'south'],
    faces: { north: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, BRANCO_SOMBRA); p.ret(0, 0, 1, p.h, BRANCO_SOMBRA); p.ret(p.w - 1, 0, 1, p.h, BRANCO_SOMBRA); } }, down: { cor: BRANCO_SOMBRA }, east: { cor: BRANCO_SOMBRA }, west: { cor: BRANCO_SOMBRA } } });

  // ---- braços: manga curta verde-menta com punho branco, antebraço e mão de pele
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 18.4, 2], cor: PELE, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 1, p.w, 1, mult(PELE, 0.9)); } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.7, 18.0, -2.3], ate: [8.3, 24.2, 2.3], cor: MENTA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') { p.preencher(BRANCO); return; } p.ret(0, p.h - 2, p.w, 2, BRANCO); p.ret(0, 0, p.w, 1, MENTA_ESCURA); } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));

  // ---- pernas: calça branca, tamancos brancos com tira
  const calca = { nome: 'calca_dir', grupo: 'perna_dir', de: [0, 2.4, -2], ate: [4, 12.2, 2], cor: CALCA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, CALCA_ESCURA); if (face !== 'down') p.ret(0, p.h - 1, p.w, 1, CALCA_ESCURA); } };
  cubo(m, calca); cubo(m, espelhar(calca, 'calca_esq', 'perna_esq'));
  const tamanco = { nome: 'tamanco_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.8], ate: [4.3, 2.7, 2.3], cor: TAMANCO, ocultar: ['down'],
    faces: {
      up: { pintar: (p) => { p.ret(2, 0, p.w - 4, 3, PELE); p.ret(1, 3, p.w - 2, 1, MENTA); } },
      north: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); p.ret(1, 1, p.w - 2, 1, MENTA); } },
      east: { pintar: (p) => { p.ret(2, 1, p.w - 4, 1, MENTA); } }, west: { pintar: (p) => { p.ret(2, 1, p.w - 4, 1, MENTA); } },
    } };
  cubo(m, tamanco); cubo(m, espelhar(tamanco, 'tamanco_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.0], ate: [4.4, 1.0, 2.4], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#2f7a5a', sobrancelha: '#6a3218', labio: '#9a4a4a', bochecha: '#e49a80' }, EXPRESSOES);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
