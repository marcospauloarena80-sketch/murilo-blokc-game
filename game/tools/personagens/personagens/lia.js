'use strict';
// Recepcionista Lia — recepção do Ginásio Normal (orientação, 4 falas).
// Direção de arte: docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult } = require('../lib/atlas');
const { cabelo } = require('../lib/pinturas');

const PELE = '#f1c27d';
const CABELO = '#3b2a1a';
const CABELO_ESCURO = '#241810';
const CABELO_CLARO = '#5a4228';
const BLUSA = '#e8e8ee';
const BLUSA_SOMBRA = '#cfcfd8';
const COLETE = '#4a4a55';
const COLETE_ESCURO = '#36363f';
const COLETE_CLARO = '#5c5c68';
const VERMELHO = '#c62828';
const VERMELHO_ESCURO = '#9a1c1c';
const PRETO = '#1a1a1e';
const SOLA = '#2a2a2e';
const PAPEL = '#f7f7fa';
const TELA = '#2a3a4a';
const TELA_CLARA = '#6aa0c8';
const CINZA = '#8a8a90';
const OURO = '#d8a640';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'atenciosa', olhos: 'abertos', sobrancelhas: 'erguida', boca: 'sorriso_largo' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'explicando', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'aberta' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'orgulhosa', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });

function montar() {
  const m = criar('lia', { semente: 23 });
  grupos(m);
  animacoes(m, { passo: 26, balanco: 0.3 });

  // ---- cabeça: cabelo preso para trás, rabo de cavalo lateral (+X) com elástico vermelho, tiara vermelha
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
  // franja repartida de lado (mecha maior no lado −X, ponta curta no +X)
  cubo(m, { nome: 'franja', grupo: 'cabeca', de: [-4.7, 29.3, -4.8], ate: [2.2, 31.0, -3.7], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [0, 0, -4], origem: [-4.7, 30.4, -4.2] });
  cubo(m, { nome: 'franja_ponta', grupo: 'cabeca', de: [1.8, 29.9, -4.8], ate: [4.7, 30.9, -3.7], cor: CABELO, pintar: pintaCabelo({ fase: 1 }) });
  const lateral = { nome: 'lateral_dir', grupo: 'cabeca', de: [4, 25.4, -3.0], ate: [5.0, 31.2, 4.6], cor: CABELO, pintar: pintaCabelo({ fase: 2 }) };
  cubo(m, lateral); cubo(m, espelhar(lateral, 'lateral_esq'));
  // rabo de cavalo lateral: base atrás da orelha direita, mecha caindo e ponta virada para fora
  cubo(m, { nome: 'rabo_base', grupo: 'cabeca', de: [3.6, 26.4, 2.4], ate: [6.2, 30.2, 5.6], cor: CABELO, pintar: pintaCabelo({ fase: 1 }) });
  cubo(m, { nome: 'elastico', grupo: 'cabeca', de: [3.4, 27.4, 2.2], ate: [6.4, 28.6, 5.8], cor: VERMELHO, semBorda: true, ruido: 0, ocultar: ['up', 'down'] });
  cubo(m, { nome: 'rabo', grupo: 'cabeca', de: [4.2, 17.6, 3.0], ate: [6.6, 27.0, 5.4], cor: CABELO, pintar: pintaCabelo({ fase: 2 }), rot: [0, 0, -9], origem: [5.4, 27.0, 4.2] });
  cubo(m, { nome: 'rabo_ponta', grupo: 'cabeca', de: [4.0, 13.8, 2.8], ate: [6.4, 18.2, 5.2], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [0, 0, -16], origem: [5.2, 18.2, 4.0] });
  // tiara vermelha: faixa no alto da cabeça com hastes descendo pelas laterais
  cubo(m, { nome: 'tiara', grupo: 'cabeca', de: [-5.1, 32.3, -3.9], ate: [5.1, 33.7, -2.5], cor: VERMELHO, semBorda: true, ruido: 0.01,
    faces: { up: { pintar: (p) => { p.ret(0, 0, p.w, 1, VERMELHO_ESCURO); } }, north: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, VERMELHO_ESCURO); } } } });
  const tiaraLado = { nome: 'tiara_dir', grupo: 'cabeca', de: [4.6, 27.2, -3.9], ate: [5.5, 32.6, -2.5], cor: VERMELHO, semBorda: true, ruido: 0.01, ocultar: ['up'] };
  cubo(m, tiaraLado); cubo(m, espelhar(tiaraLado, 'tiara_esq'));
  // fone de ouvido com microfone (lado −X): peça na orelha, haste até a bochecha e microfone
  cubo(m, { nome: 'fone', grupo: 'cabeca', de: [-5.7, 26.8, -1.2], ate: [-4.9, 29.4, 1.2], cor: PRETO, semBorda: true, ruido: 0,
    faces: { west: { pintar: (p) => { p.ret(1, 1, p.w - 2, p.h - 2, mult(PRETO, 2.2)); } } } });
  cubo(m, { nome: 'fone_haste', grupo: 'cabeca', de: [-5.1, 25.6, -5.3], ate: [-4.5, 26.2, -1.0], cor: PRETO, semBorda: true, ruido: 0 });
  cubo(m, { nome: 'fone_mic', grupo: 'cabeca', de: [-3.4, 25.2, -5.5], ate: [-2.2, 26.4, -4.7], cor: PRETO, semBorda: true, ruido: 0,
    faces: { north: { pintar: (p) => { p.ret(0, 0, 1, 1, mult(PRETO, 3)); } } } });

  // ---- tronco: blusa branca na frente, colete cinza nas laterais e costas (gola da blusa de fora)
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: COLETE, ocultar: ['up'],
    faces: {
      north: { cor: BLUSA, pintar: (p) => { p.ret(7, 0, 2, 2, PELE); p.ret(6, 0, 1, 1, PELE); p.ret(9, 0, 1, 1, PELE); for (let y = 4; y < p.h; y += 3) p.ret(8, y, 1, 1, BLUSA_SOMBRA); p.ret(0, p.h - 1, p.w, 1, COLETE); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 2, BLUSA); p.ret(Math.round(p.w / 2) - 1, 2, 1, p.h - 2, COLETE_ESCURO); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 2, BLUSA); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 2, BLUSA); } },
    } });
  // painéis do colete: crachá no direito (+X, à esquerda de quem olha), broche Poké Bola no esquerdo
  cubo(m, { nome: 'colete_dir', grupo: 'corpo', de: [1.4, 12, -3.0], ate: [4.5, 23, -2], cor: COLETE,
    faces: {
      north: { pintar: (p) => { p.ret(p.w - 1, 0, 1, p.h, COLETE_ESCURO); p.ret(p.w - 3, 0, 2, 4, COLETE_CLARO); p.ret(1, 7, 4, 3, PAPEL); p.ret(1, 7, 4, 1, VERMELHO); p.ret(2, 9, 2, 1, CINZA); } },
      west: { cor: COLETE_ESCURO }, up: { cor: COLETE_ESCURO },
    } });
  cubo(m, { nome: 'colete_esq', grupo: 'corpo', de: [-4.5, 12, -3.0], ate: [-1.4, 23, -2], cor: COLETE,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, 1, p.h, COLETE_ESCURO); p.ret(1, 0, 2, 4, COLETE_CLARO); p.pokebola(3, 8, 2); p.ret(1, p.h - 8, 4, 1, COLETE_ESCURO); } },
      east: { cor: COLETE_ESCURO }, up: { cor: COLETE_ESCURO },
    } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.5, 23.2, -2.6], ate: [4.5, 25, 2.6], cor: BLUSA, ocultar: ['down'],
    faces: { up: { cor: BLUSA_SOMBRA }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, PELE); } } } });
  // laço vermelho no pescoço: duas asas e nó central
  cubo(m, { nome: 'laco', grupo: 'corpo', de: [-2.0, 21.8, -3.6], ate: [2.0, 23.8, -2.6], cor: VERMELHO, escala: 4, ocultar: ['south'],
    faces: {
      north: { pintar: (p) => { const c = Math.round(p.w / 2); p.ret(c - 2, 0, 4, p.h, VERMELHO_ESCURO); p.ret(c - 1, 1, 2, p.h - 2, VERMELHO); p.ret(0, 0, 1, p.h, VERMELHO_ESCURO); p.ret(p.w - 1, 0, 1, p.h, VERMELHO_ESCURO); p.ret(1, 1, c - 4, 1, mult(VERMELHO, 1.2)); p.ret(c + 3, 1, p.w - c - 4, 1, mult(VERMELHO, 1.2)); } },
      up: { cor: VERMELHO_ESCURO }, down: { cor: VERMELHO_ESCURO },
    } });
  cubo(m, { nome: 'laco_ponta', grupo: 'corpo', de: [-0.9, 19.6, -3.5], ate: [0.9, 21.9, -2.7], cor: VERMELHO, ocultar: ['south', 'up'],
    faces: { north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, VERMELHO_ESCURO); } } } });
  // saia lápis cinza-escura com cinto e costura central
  cubo(m, { nome: 'saia', grupo: 'corpo', de: [-4.6, 7.0, -2.6], ate: [4.6, 13.2, 2.6], cor: COLETE, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, COLETE_ESCURO); p.ret(Math.round(p.w / 2) - 1, 1, 2, 1, OURO); p.ret(0, p.h - 1, p.w, 1, COLETE_ESCURO); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 2, COLETE_ESCURO); p.ret(Math.round(p.w / 2) - 1, 2, 1, p.h - 2, COLETE_ESCURO); p.ret(0, p.h - 1, p.w, 1, COLETE_ESCURO); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 2, COLETE_ESCURO); p.ret(0, p.h - 1, p.w, 1, COLETE_ESCURO); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 2, COLETE_ESCURO); p.ret(0, p.h - 1, p.w, 1, COLETE_ESCURO); } },
      down: { cor: COLETE_ESCURO },
    } });

  // ---- braços: manga comprida da blusa branca, mão de pele
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 24, 2], cor: BLUSA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') { p.preencher(PELE); return; } p.ret(0, p.h - 6, p.w, 6, PELE); p.ret(0, p.h - 7, p.w, 1, BLUSA_SOMBRA); p.ret(0, 0, p.w, 1, BLUSA_SOMBRA); } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  // tablet branco na mão esquerda (−X), tela virada para a frente
  cubo(m, { nome: 'tablet', grupo: 'braco_esq', de: [-9.0, 10.2, -3.7], ate: [-4.4, 16.8, -3.0], cor: PAPEL, escala: 4,
    faces: {
      north: { pintar: (p) => { p.ret(2, 2, p.w - 4, p.h - 4, TELA); p.ret(4, 4, p.w - 8, 3, TELA_CLARA); for (let y = 9; y < p.h - 5; y += 3) p.ret(4, y, p.w - 9, 1, TELA_CLARA); p.ret(Math.round(p.w / 2) - 1, p.h - 2, 2, 1, CINZA); } },
      south: { pintar: (p) => { p.ret(1, 1, p.w - 2, p.h - 2, mult(PAPEL, 0.92)); } },
    } });

  // ---- pernas: pele abaixo da saia, sapatilhas pretas
  const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [0.1, 2.4, -1.9], ate: [3.9, 7.4, 1.9], cor: PELE, ocultar: ['up'] };
  cubo(m, perna); cubo(m, espelhar(perna, 'perna_esq', 'perna_esq'));
  const sapatilha = { nome: 'sapatilha_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.8], ate: [4.3, 2.5, 2.3], cor: PRETO, ocultar: ['down'],
    faces: { up: { pintar: (p) => { p.ret(2, 0, p.w - 4, 3, PELE); p.ret(2, 3, p.w - 4, 1, mult(PRETO, 2)); } }, north: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(PRETO, 2.5)); } } } };
  cubo(m, sapatilha); cubo(m, espelhar(sapatilha, 'sapatilha_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.0], ate: [4.4, 1.0, 2.4], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#5a3a1e', sobrancelha: CABELO, labio: '#b04a5a', bochecha: '#efa894' }, EXPRESSOES);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
