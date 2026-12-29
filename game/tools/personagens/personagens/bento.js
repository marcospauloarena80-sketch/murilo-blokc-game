'use strict';
// Vendedor Bento — loja do Ginásio Normal ("Loja do Ginásio").
// Direção de arte: docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult, cor } = require('../lib/atlas');
const { cabelo, cadarcos } = require('../lib/pinturas');

const PELE = '#c68642';
const CABELO = '#1b1b1b';
const CABELO_ESCURO = '#0e0e0e';
const CABELO_CLARO = '#333333';
const BARBA = '#161616';
const CAMISETA = '#9a9aa8';
const CAMISETA_SOMBRA = '#7e7e8c';
const VERMELHO = '#b8262a';
const VERMELHO_ESCURO = '#8e1c20';
const BRANCO = '#f2f0ee';
const CALCA = '#2c2c35';
const CALCA_ESCURA = '#1f1f27';
const PRETO = '#1a1a1e';
const CINZA = '#55555e';
const SOLA = '#f4f4f4';
const PAPEL = '#fbfaf6';
const OURO = '#e0b040';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'vendedor', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'animado', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'serio', olhos: 'bravos', sobrancelhas: 'brava', boca: 'linha' },
  { nome: 'satisfeito', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });

// Cavanhaque pintado por cima do rosto: queixo (linhas 29–31) cheio e cantos (linha 28)
// ligando aos cantos da boca; nunca sobre a boca.
function pintarCavanhaque(img) {
  const c = cor(BARBA);
  const por = (x, y) => img.por(x, y, c[0], c[1], c[2], 255);
  for (let k = 0; k < EXPRESSOES.length; k++) {
    const y0 = k * 32;
    for (let x = 13; x <= 18; x++) for (let y = 29; y <= 31; y++) por(x, y0 + y);
    for (const x of [12, 19]) { por(x, y0 + 29); por(x, y0 + 30); }
    for (const x of [12, 13, 18, 19]) por(x, y0 + 28);
  }
}

function montar() {
  const m = criar('bento', { semente: 23 });
  grupos(m);
  animacoes(m, { passo: 30, balanco: 0.3 });

  // ---- cabeça: pele, cabelo preto rente (topo, faixa alta nas laterais e costas), viseira vermelha
  const ladoCabeca = (p) => { p.ret(0, 0, p.w, 4, CABELO); };
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north'],
    faces: {
      up: { cor: CABELO, pintar: pintaCabelo() },
      south: { cor: CABELO, pintar: (p) => { pintaCabelo({ fase: 1 })(p); p.ret(0, p.h - 5, p.w, 5, PELE); p.ret(0, p.h - 5, p.w, 1, mult(PELE, 0.9)); } },
      east: { pintar: ladoCabeca }, west: { pintar: ladoCabeca },
    } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  cubo(m, { nome: 'cabelo_topo', grupo: 'cabeca', de: [-4.4, 30.6, -4.4], ate: [4.4, 32.5, 4.4], cor: CABELO, pintar: pintaCabelo(), ocultar: ['down'] });
  cubo(m, { nome: 'cabelo_domo', grupo: 'cabeca', de: [-3.6, 32.4, -3.6], ate: [3.6, 33.1, 3.6], cor: CABELO, pintar: pintaCabelo({ fase: 2 }), ocultar: ['down'] });
  cubo(m, { nome: 'cabelo_nuca', grupo: 'cabeca', de: [-4.4, 27.5, 4], ate: [4.4, 31.0, 4.9], cor: CABELO, pintar: pintaCabelo({ fase: 1 }) });
  // viseira: aro fino em volta da testa (sem copa) com listra branca e aba frontal inclinada
  cubo(m, { nome: 'viseira_aro', grupo: 'cabeca', de: [-4.75, 29.9, -4.75], ate: [4.75, 31.3, 4.75], cor: VERMELHO, ocultar: ['up', 'down'],
    pintar: (p, face) => { p.ret(0, 1, p.w, 1, BRANCO); if (face === 'south') p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, VERMELHO_ESCURO); } });
  cubo(m, { nome: 'viseira_aba', grupo: 'cabeca', de: [-4.4, 30.2, -9.6], ate: [4.4, 31.0, -4.7], cor: VERMELHO, rot: [-10, 0, 0], origem: [0, 30.6, -4.7],
    faces: { down: { cor: VERMELHO_ESCURO }, up: { pintar: (p) => { p.ret(0, 0, p.w, 1, VERMELHO_ESCURO); p.ret(Math.round(p.w / 2) - 1, 2, 2, p.h - 3, BRANCO); } } } });

  // ---- tronco: camiseta cinza na frente, colete vermelho com listra branca nas laterais e costas
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: VERMELHO, ocultar: ['up'],
    faces: {
      north: { cor: CAMISETA, pintar: (p) => { p.ret(7, 0, 2, 2, PELE); p.ret(6, 0, 1, 1, PELE); p.ret(9, 0, 1, 1, PELE); p.ret(7, 2, 2, 1, CAMISETA_SOMBRA); p.ret(0, p.h - 2, p.w, 2, PRETO); } },
      south: { pintar: (p) => { p.ret(0, 6, p.w, 2, BRANCO); p.ret(0, 0, p.w, 1, VERMELHO_ESCURO); p.ret(Math.round(p.w / 2) - 1, 9, 1, p.h - 11, VERMELHO_ESCURO); p.ret(0, p.h - 2, p.w, 2, PRETO); } },
      east: { pintar: (p) => { p.ret(0, 6, p.w, 2, BRANCO); p.ret(0, 0, p.w, 1, VERMELHO_ESCURO); p.ret(0, p.h - 2, p.w, 2, PRETO); } },
      west: { pintar: (p) => { p.ret(0, 6, p.w, 2, BRANCO); p.ret(0, 0, p.w, 1, VERMELHO_ESCURO); p.ret(0, p.h - 2, p.w, 2, PRETO); } },
    } });
  // painéis frontais do colete: listra branca no peito; crachá no direito, Poké Bola no esquerdo
  cubo(m, { nome: 'colete_dir', grupo: 'corpo', de: [1.5, 12.4, -3.2], ate: [4.6, 24, -2], cor: VERMELHO,
    faces: {
      north: { pintar: (p) => { p.ret(0, 6, p.w, 2, BRANCO); p.ret(p.w - 1, 0, 1, p.h, VERMELHO_ESCURO); p.ret(1, 11, 4, 4, PAPEL); p.ret(1, 11, 4, 1, VERMELHO_ESCURO); p.ret(2, 13, 2, 1, CINZA); p.ret(0, p.h - 1, p.w, 1, VERMELHO_ESCURO); } },
      west: { cor: VERMELHO_ESCURO }, up: { cor: VERMELHO_ESCURO }, east: { pintar: (p) => { p.ret(0, 6, p.w, 2, BRANCO); } },
    } });
  cubo(m, { nome: 'colete_esq', grupo: 'corpo', de: [-4.6, 12.4, -3.2], ate: [-1.5, 24, -2], cor: VERMELHO,
    faces: {
      north: { pintar: (p) => { p.ret(0, 6, p.w, 2, BRANCO); p.ret(0, 0, 1, p.h, VERMELHO_ESCURO); p.pokebola(3, 12, 2); p.ret(0, p.h - 1, p.w, 1, VERMELHO_ESCURO); } },
      east: { cor: VERMELHO_ESCURO }, up: { cor: VERMELHO_ESCURO }, west: { pintar: (p) => { p.ret(0, 6, p.w, 2, BRANCO); } },
    } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.4, 23.3, -2.5], ate: [4.4, 24.8, 2.5], cor: CAMISETA, ocultar: ['down'],
    faces: { up: { cor: CAMISETA_SOMBRA }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, PELE); } } } });
  // pochete preta na frente do quadril, com Poké Bola, fivela e alça
  cubo(m, { nome: 'pochete', grupo: 'corpo', de: [-3.2, 10.4, -3.6], ate: [3.2, 13.6, -2.2], cor: PRETO, escala: 4,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, CINZA); p.pokebola(Math.round(p.w / 2), Math.round(p.h / 2) + 1, 4); p.ret(2, 2, 3, p.h - 4, CINZA); p.ret(p.w - 5, 2, 3, p.h - 4, CINZA); } },
      up: { pintar: (p) => { p.ret(0, 0, p.w, 2, CINZA); p.ret(Math.round(p.w / 2) - 2, 2, 4, p.h - 2, OURO); } },
      east: { cor: PRETO, pintar: (p) => { p.ret(0, Math.round(p.h / 2) - 1, p.w, 2, CINZA); } },
      west: { cor: PRETO, pintar: (p) => { p.ret(0, Math.round(p.h / 2) - 1, p.w, 2, CINZA); } },
    } });

  // ---- braços: manga curta cinza, antebraço de pele, munhequeira vermelha
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 19.2, 2], cor: PELE, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 5, p.w, 2, VERMELHO); p.ret(0, p.h - 4, p.w, 1, BRANCO); } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.7, 18.6, -2.3], ate: [8.3, 24.2, 2.3], cor: CAMISETA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 1, p.w, 1, CAMISETA_SOMBRA); p.ret(0, 0, p.w, 1, CAMISETA_SOMBRA); } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));

  // ---- pernas: calça escura com costura, tênis branco com biqueira e faixa vermelha
  const calca = { nome: 'calca_dir', grupo: 'perna_dir', de: [0, 2.8, -2], ate: [4, 12.2, 2], cor: CALCA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, CALCA_ESCURA); if (face === 'east' || face === 'west') p.ret(1, 1, 2, 3, CALCA_ESCURA); } };
  cubo(m, calca); cubo(m, espelhar(calca, 'calca_esq', 'perna_esq'));
  const tenis = { nome: 'tenis_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.9], ate: [4.3, 3.0, 2.3], cor: BRANCO, ocultar: ['down'], escala: 4,
    faces: {
      north: { cor: VERMELHO, pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, BRANCO); } },
      up: { pintar: (p) => { p.ret(2, 0, p.w - 4, 7, VERMELHO); cadarcos(p, Math.round(p.w / 2), 8, 3, mult(BRANCO, 0.8)); } },
      east: { pintar: (p) => { p.ret(p.w - 7, 0, 7, 3, VERMELHO); p.ret(2, 3, p.w - 6, 2, VERMELHO); p.ret(0, p.h - 1, p.w, 1, mult(BRANCO, 0.85)); } },
      west: { pintar: (p) => { p.ret(0, 0, 7, 3, VERMELHO); p.ret(4, 3, p.w - 6, 2, VERMELHO); p.ret(0, p.h - 1, p.w, 1, mult(BRANCO, 0.85)); } },
      south: { pintar: (p) => { p.ret(2, 1, p.w - 4, 2, VERMELHO); } },
    } };
  cubo(m, tenis); cubo(m, espelhar(tenis, 'tenis_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.1], ate: [4.4, 1, 2.5], cor: SOLA, ruido: 0.01, faces: { east: { pintar: (p) => { p.ret(0, 0, p.w, 1, CINZA); } }, west: { pintar: (p) => { p.ret(0, 0, p.w, 1, CINZA); } } } };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#2a1a10', sobrancelha: BARBA, labio: '#6a3a30', bochecha: null }, EXPRESSOES);
  pintarCavanhaque(rosto);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
