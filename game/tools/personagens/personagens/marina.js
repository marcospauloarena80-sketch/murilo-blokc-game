'use strict';
// Marina — treinadora do Ginásio Normal (2ª etapa). Prancha: docs/qa/treinadores/referencias/prancha_marina.webp
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult, mistura } = require('../lib/atlas');
const { cabelo, cadarcos, fivela, costura } = require('../lib/pinturas');

const PELE = '#e8b48a';
const CABELO = '#5a3218';
const CABELO_CLARO = '#7a4a28';
const CABELO_ESCURO = '#3e2314';
const ROSA = '#d94f7a';
const ROSA_ESCURO = '#b8365e';
const BRANCO = '#efe8e8';
const BRANCO_SOMBRA = '#d9cfd1';
const PRETO = '#262428';
const CINZA = '#3a3a3e';
const OURO = '#e8b531';
const SOLA = '#f6f2f2';
const MOCHILA = '#d8405f';
const LACO = '#e0507a';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'animada', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'determinada', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
  { nome: 'alegre', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });

function montar() {
  const m = criar('marina', { semente: 3 });
  grupos(m);
  animacoes(m, { passo: 32 });

  // ---- cabeça
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north'],
    faces: { up: { cor: CABELO }, south: { cor: CABELO, pintar: pintaCabelo() }, east: { cor: PELE, pintar: (p) => { p.ret(0, 0, p.w, 5, CABELO); } }, west: { cor: PELE, pintar: (p) => { p.ret(0, 0, p.w, 5, CABELO); } } } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  // calota de cabelo sob o boné, franja repartida
  cubo(m, { nome: 'cabelo_topo', grupo: 'cabeca', de: [-4.5, 30.3, -4.5], ate: [4.5, 32.6, 4.5], cor: CABELO, pintar: pintaCabelo(), ocultar: ['up'] });
  const franjaDir = { nome: 'franja_dir', grupo: 'cabeca', de: [0.8, 29.0, -4.7], ate: [4.6, 30.6, -3.6], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [0, 0, -6], origem: [4.6, 30.5, -4] };
  cubo(m, franjaDir);
  cubo(m, espelhar(franjaDir, 'franja_esq'));
  cubo(m, { nome: 'franja_meio', grupo: 'cabeca', de: [-1.2, 29.9, -4.7], ate: [1.2, 30.6, -3.7], cor: CABELO, pintar: pintaCabelo() });
  // laterais (cobrem as orelhas e caem até o meio do tronco), duas camadas
  const latAlta = { nome: 'lateral_dir_alta', grupo: 'cabeca', de: [4, 21, -3.2], ate: [6.2, 31, 4.6], cor: CABELO, pintar: pintaCabelo() };
  cubo(m, latAlta); cubo(m, espelhar(latAlta, 'lateral_esq_alta'));
  // mechas que caem à frente dos ombros (sobre a jaqueta) e atrás deles, sem atravessar os braços
  const mechaFrente = { nome: 'mecha_dir_frente', grupo: 'cabeca', de: [3.0, 13, -4.6], ate: [5.7, 21.5, -2.6], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO, fase: 1 }), rot: [0, 0, -6], origem: [4, 21.5, -3.6] };
  cubo(m, mechaFrente); cubo(m, espelhar(mechaFrente, 'mecha_esq_frente'));
  const mechaTras = { nome: 'mecha_dir_tras', grupo: 'cabeca', de: [3.2, 12.5, 2.4], ate: [5.6, 21.5, 4.8], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO, fase: 2 }), rot: [0, 0, -8], origem: [4.4, 21.5, 3.6] };
  cubo(m, mechaTras); cubo(m, espelhar(mechaTras, 'mecha_esq_tras'));
  const mecha = { nome: 'mecha_dir_ponta', grupo: 'cabeca', de: [2.4, 10.6, -4.4], ate: [4.4, 13.4, -2.8], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [0, 0, -12], origem: [3.4, 13.4, -3.6] };
  cubo(m, mecha); cubo(m, espelhar(mecha, 'mecha_esq_ponta'));
  // massa das costas: acima da mochila e dos lados dela
  cubo(m, { nome: 'costas_topo', grupo: 'cabeca', de: [-4.5, 21, 4], ate: [4.5, 31, 7.2], cor: CABELO, pintar: pintaCabelo({ fase: 2 }) });
  const costasLado = { nome: 'costas_dir', grupo: 'cabeca', de: [2.3, 12.5, 4], ate: [4.6, 21.5, 7], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [0, 0, -5], origem: [3.5, 21.5, 5.5] };
  cubo(m, costasLado); cubo(m, espelhar(costasLado, 'costas_esq'));
  cubo(m, { nome: 'costas_ponta', grupo: 'cabeca', de: [-3, 11, 5], ate: [3, 13.5, 7.4], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [10, 0, 0], origem: [0, 13.5, 6] });
  // laço rosa no alto das costas
  const pintaLaco = (p) => { p.moldura(ROSA_ESCURO); costura(p, 1, Math.round(p.h / 2), p.w - 2, Math.round(p.h / 2), ROSA_ESCURO); };
  cubo(m, { nome: 'laco_no', grupo: 'cabeca', de: [-1.1, 30.6, 4.4], ate: [1.1, 33, 6.6], cor: ROSA_ESCURO });
  const lacoDir = { nome: 'laco_dir', grupo: 'cabeca', de: [0.8, 30.8, 4.6], ate: [5.2, 33.6, 6.4], cor: LACO, pintar: pintaLaco, rot: [0, 0, 22], origem: [1, 32, 5.5] };
  cubo(m, lacoDir); cubo(m, espelhar(lacoDir, 'laco_esq'));
  // boné: copa branca com painel rosa no topo e Poké Bola na frente; aba rosa
  const faixaRosa = (p) => { p.ret(0, 0, p.w, 3, ROSA); p.ret(0, 3, p.w, 1, ROSA_ESCURO); };
  cubo(m, { nome: 'bone_copa', grupo: 'cabeca', de: [-4.8, 31.4, -4.8], ate: [4.8, 34.8, 4.8], cor: BRANCO, ocultar: ['down'], escala: 4,
    faces: {
      up: { cor: ROSA, pintar: (p) => { p.ret(Math.round(p.w / 2) - 1, 0, 2, p.h, ROSA_ESCURO); p.ret(0, Math.round(p.h / 2) - 1, p.w, 2, ROSA_ESCURO); } },
      north: { pintar: (p) => { faixaRosa(p); p.pokebola(Math.round(p.w / 2), Math.round(p.h / 2) + 2, 5); } },
      south: { pintar: (p) => { faixaRosa(p); p.ret(Math.round(p.w / 2) - 3, 4, 6, p.h - 4, BRANCO_SOMBRA); } },
      east: { pintar: faixaRosa }, west: { pintar: faixaRosa },
    } });
  cubo(m, { nome: 'bone_domo', grupo: 'cabeca', de: [-3.6, 34.6, -3.6], ate: [3.6, 35.4, 3.6], cor: ROSA, ocultar: ['down'], faces: { up: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 1, 0, 2, p.h, ROSA_ESCURO); } } } });
  cubo(m, { nome: 'bone_aba', grupo: 'cabeca', de: [-4.4, 31.4, -9.4], ate: [4.4, 32.5, -4.6], cor: ROSA, rot: [-9, 0, 0], origem: [0, 31.9, -4.6], faces: { down: { cor: ROSA_ESCURO }, up: { pintar: (p) => { p.ret(0, 0, p.w, 1, ROSA_ESCURO); } } } });

  // ---- tronco
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: BRANCO,
    faces: {
      north: { cor: PRETO, pintar: (p) => { p.pokebola(8, 7, 3); p.ret(0, 0, 16, 1, mult(PRETO, 0.7)); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); p.ret(4, 0, 1, p.h, BRANCO_SOMBRA); p.ret(11, 0, 1, p.h, BRANCO_SOMBRA); } },
      up: { pintar: (p) => { p.ret(1, 1, 2, p.h - 2, CINZA); p.ret(p.w - 3, 1, 2, p.h - 2, CINZA); } },
    } });
  // painéis abertos da jaqueta com borda rosa
  const painel = { nome: 'jaqueta_dir', grupo: 'corpo', de: [1.9, 13.2, -3.1], ate: [4.4, 24, -2], cor: BRANCO,
    faces: { north: { pintar: (p) => { p.ret(0, 0, 1, p.h, ROSA); p.ret(0, p.h - 2, p.w, 2, ROSA); p.ret(2, 10, 2, 1, BRANCO_SOMBRA); } }, west: { pintar: (p) => { p.ret(0, 0, p.w, p.h, ROSA); } } } };
  cubo(m, painel); cubo(m, espelhar(painel, 'jaqueta_esq'));
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.5, 23.2, -2.6], ate: [4.5, 25, 2.6], cor: BRANCO, ocultar: ['down'], faces: { up: { cor: ROSA }, north: { pintar: (p) => { p.ret(0, 0, p.w, 1, ROSA); } } } });
  // shorts curtos com cinto e fivela
  cubo(m, { nome: 'shorts', grupo: 'corpo', de: [-4.4, 9.6, -2.4], ate: [4.4, 14, 2.4], cor: PRETO, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, CINZA); fivela(p, Math.round(p.w / 2), 1, OURO); p.ret(Math.round(p.w / 2) - 1, 2, 1, p.h - 2, mult(PRETO, 0.7)); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 2, CINZA); p.ret(Math.round(p.w / 2) - 1, 2, 1, p.h - 2, mult(PRETO, 0.7)); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 2, CINZA); } }, west: { pintar: (p) => { p.ret(0, 0, p.w, 2, CINZA); } },
    } });
  // mochila rosa/vermelha com tampa, Poké Bola e bolso
  cubo(m, { nome: 'mochila', grupo: 'corpo', de: [-3, 13.4, 2], ate: [3, 21, 5], cor: MOCHILA, faces: { south: { pintar: (p) => { p.ret(1, 1, p.w - 2, p.h - 2, mult(MOCHILA, 1.05)); } } } });
  cubo(m, { nome: 'mochila_tampa', grupo: 'corpo', de: [-3.4, 17.4, 2], ate: [3.4, 21.5, 5.6], cor: mult(MOCHILA, 0.92), escala: 4, faces: { south: { pintar: (p) => { p.pokebola(Math.round(p.w / 2), Math.round(p.h / 2), 6, '#f2f2f2', '#ffffff', '#3a1a22'); p.ret(0, p.h - 2, p.w, 2, mult(MOCHILA, 0.7)); } } } });
  cubo(m, { nome: 'mochila_bolso', grupo: 'corpo', de: [-2, 14, 5], ate: [2, 17.2, 5.9], cor: mult(MOCHILA, 0.9), faces: { south: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(MOCHILA, 0.7)); } } } });

  // ---- braços: manga branca com punho rosa, antebraço de pele, luva preta com faixa rosa
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 19.2, 2], cor: PELE,
    pintar: (p, face) => {
      if (face === 'up' || face === 'down') { if (face === 'down') p.preencher(PELE); return; }
      p.ret(0, p.h - 6, p.w, 6, PRETO); p.ret(0, p.h - 6, p.w, 1, ROSA); p.ret(0, p.h - 1, p.w, 1, PELE);
      if (face === 'north') p.ret(1, p.h - 4, 1, 2, mult(PRETO, 1.5));
    } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.7, 18.6, -2.3], ate: [8.3, 24.2, 2.3], cor: BRANCO, ocultar: ['up'],
    pintar: (p, face) => { if (face !== 'down') { p.ret(0, p.h - 2, p.w, 2, ROSA); p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); } } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));

  // ---- pernas: coxa (shorts), perna de fora, tênis rosa e branco
  const coxa = { nome: 'coxa_dir', grupo: 'perna_dir', de: [0, 7.5, -2], ate: [4, 12.2, 2], cor: PRETO, ocultar: ['up'] };
  cubo(m, coxa); cubo(m, espelhar(coxa, 'coxa_esq', 'perna_esq'));
  const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [0.2, 2.6, -1.8], ate: [3.8, 7.6, 1.8], cor: PELE, ocultar: ['up'] };
  cubo(m, perna); cubo(m, espelhar(perna, 'perna_esq', 'perna_esq'));
  const coldre = { nome: 'coldre', grupo: 'perna_dir', de: [4, 8.2, -1.4], ate: [5.3, 11.6, 1.6], cor: CINZA, faces: { east: { pintar: (p) => { p.ret(1, 1, 2, 2, OURO); p.ret(0, Math.round(p.h / 2), p.w, 1, mult(CINZA, 0.7)); } } } };
  cubo(m, coldre);
  const tenis = { nome: 'tenis_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.9], ate: [4.3, 3.1, 2.3], cor: ROSA, ocultar: ['down'], escala: 4,
    faces: {
      north: { cor: BRANCO, pintar: (p) => { p.ret(0, 0, p.w, 2, ROSA); } },
      up: { pintar: (p) => { p.ret(2, 0, p.w - 4, 8, BRANCO); cadarcos(p, Math.round(p.w / 2), 1, 3, BRANCO_SOMBRA); p.ret(1, 8, p.w - 2, 1, ROSA_ESCURO); } },
      east: { pintar: (p) => { p.ret(p.w - 7, 0, 7, 3, BRANCO); p.ret(0, p.h - 2, p.w, 1, BRANCO); p.ret(3, 3, p.w - 8, 1, ROSA_ESCURO); } },
      west: { pintar: (p) => { p.ret(0, 0, 7, 3, BRANCO); p.ret(0, p.h - 2, p.w, 1, BRANCO); p.ret(5, 3, p.w - 8, 1, ROSA_ESCURO); } },
      south: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 1, BRANCO); p.ret(2, 1, p.w - 4, 2, ROSA_ESCURO); } },
    } };
  cubo(m, tenis); cubo(m, espelhar(tenis, 'tenis_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.1], ate: [4.4, 1, 2.5], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#3a2416', sobrancelha: '#4a2a16', labio: '#8a3a3a', bochecha: '#e9a08a' }, EXPRESSOES);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
