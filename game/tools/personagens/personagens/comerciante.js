'use strict';
// Comerciante — loja de moedas e troca de pedra por ferrite no vilarejo.
// Direção de arte: docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult, cor } = require('../lib/atlas');
const { cabelo, costura } = require('../lib/pinturas');

const PELE = '#e0ac69';
const CABELO = '#5a3825';
const CABELO_ESCURO = '#3c2416';
const CABELO_CLARO = '#7a4f33';
const GRISALHO = '#8c7a66';
const BIGODE = '#4a2e1c';
const CREME = '#efe6d2';
const CREME_SOMBRA = '#d9cfb8';
const COLETE = '#99733f';
const COLETE_ESCURO = '#7a5a2e';
const AVENTAL = '#3f7a4a';
const AVENTAL_ESCURO = '#2f5e38';
const AVENTAL_CLARO = '#4f9459';
const CALCA = '#616161';
const CALCA_ESCURA = '#4a4a4a';
const BOINA = '#6b4a2e';
const BOINA_ESCURA = '#4e361f';
const COURO = '#5a3a1e';
const SAPATO = '#5a3a1e';
const SOLA = '#2e2218';
const BOLSA = '#c9a24a';
const BOLSA_ESCURA = '#9c7a30';
const OURO = '#e8c24a';
const BOTAO = '#d8a640';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'negociando', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'pensativo', olhos: 'abertos', sobrancelhas: 'erguida', boca: 'linha' },
  { nome: 'satisfeito', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });
// laterais da cabeça: cabelo curto no alto com têmporas grisalhas na parte da frente
// (east: a frente fica em x alto; west: a frente fica em x baixo)
const pintaLado = (frenteNoFim) => (p) => {
  p.ret(0, 0, p.w, 5, CABELO);
  for (let x = 0; x < p.w; x++) for (let y = 0; y < 5; y++) {
    const naFrente = frenteNoFim ? x >= p.w - 6 : x < 6;
    if (naFrente && ((x * 5 + y * 3) % 4) < 2) p.px(x, y, GRISALHO);
  }
};

// Bigode pintado por cima do rosto: duas linhas cheias sob o nariz (y 22–23) e pontas caídas
// em y 24 nas bordas, poupando a boca (y 25).
function pintarBigode(img) {
  const escuro = cor(BIGODE);
  const claro = cor(CABELO);
  const por = (x, y, c) => img.por(x, y, c[0], c[1], c[2], 255);
  for (let k = 0; k < EXPRESSOES.length; k++) {
    const y0 = k * 32;
    for (let x = 10; x <= 21; x++) { por(x, y0 + 22, claro); por(x, y0 + 23, escuro); }
    for (const x of [10, 11, 20, 21]) por(x, y0 + 24, escuro);
    por(15, y0 + 22, escuro); por(16, y0 + 22, escuro);
  }
}

function montar() {
  const m = criar('comerciante', { semente: 29 });
  grupos(m);
  animacoes(m, { passo: 24, balanco: 0.3 });

  // ---- cabeça: cabelo castanho curto com têmporas grisalhas, nuca, boina marrom
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north', 'up'],
    faces: {
      south: { cor: CABELO, pintar: pintaCabelo({ fase: 1 }) },
      east: { pintar: pintaLado(true) }, west: { pintar: pintaLado(false) },
    } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  cubo(m, { nome: 'cabelo_nuca', grupo: 'cabeca', de: [-4.3, 28.2, 4], ate: [4.3, 31.6, 5.0], cor: CABELO, pintar: pintaCabelo({ fase: 2 }), ocultar: ['up'] });
  const lateral = { nome: 'lateral_dir', grupo: 'cabeca', de: [4, 28.6, -2.6], ate: [4.6, 31.6, 4.4], cor: CABELO, pintar: (p, face) => { pintaCabelo()(p); if (face === 'east') p.ret(p.w - 5, 0, 5, p.h, GRISALHO); }, ocultar: ['up'] };
  cubo(m, lateral); cubo(m, espelhar(lateral, 'lateral_esq'));
  // boina: copa achatada e larga, botão no topo, aba curta à frente
  cubo(m, { nome: 'boina', grupo: 'cabeca', de: [-5.2, 31.2, -4.6], ate: [5.2, 33.2, 5.8], cor: BOINA, ocultar: ['down'], escala: 4, rot: [4, 0, 0], origem: [0, 31.4, -4.6],
    faces: {
      up: { pintar: (p) => { for (let i = 0; i < p.w; i += 6) p.ret(i, 0, 1, p.h, BOINA_ESCURA); p.ret(Math.round(p.w / 2) - 1, Math.round(p.h / 2) - 1, 3, 3, BOINA_ESCURA); } },
      north: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, BOINA_ESCURA); } }, south: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, BOINA_ESCURA); } },
      east: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, BOINA_ESCURA); } }, west: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, BOINA_ESCURA); } },
    } });
  cubo(m, { nome: 'boina_topo', grupo: 'cabeca', de: [-4.0, 33.0, -3.0], ate: [4.0, 33.8, 4.8], cor: BOINA, ocultar: ['down'], rot: [4, 0, 0], origem: [0, 31.4, -4.6] });
  cubo(m, { nome: 'boina_aba', grupo: 'cabeca', de: [-3.4, 31.2, -6.6], ate: [3.4, 31.9, -4.8], cor: BOINA_ESCURA, rot: [-8, 0, 0], origem: [0, 31.5, -4.9] });

  // ---- tronco: camisa creme no meio, colete mostarda nas laterais e costas; cinto pintado embaixo
  const cinto = (p) => { p.ret(0, p.h - 2, p.w, 2, COURO); p.ret(0, p.h - 2, p.w, 1, mult(COURO, 0.7)); };
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: COLETE, ocultar: ['up'],
    faces: {
      north: { cor: CREME, pintar: (p) => { p.ret(7, 0, 2, 2, PELE); p.ret(6, 0, 1, 1, CREME_SOMBRA); p.ret(9, 0, 1, 1, CREME_SOMBRA); for (let y = 4; y < 12; y += 3) p.px(8, y, BOTAO); p.ret(0, 0, 2, p.h, COLETE); p.ret(p.w - 2, 0, 2, p.h, COLETE); p.ret(5, 0, 1, 9, AVENTAL_ESCURO); p.ret(10, 0, 1, 9, AVENTAL_ESCURO); cinto(p); } },
      south: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h - 2, COLETE_ESCURO); p.ret(0, 0, p.w, 1, COLETE_ESCURO); cinto(p); p.ret(3, 1, 1, 5, AVENTAL_ESCURO); p.ret(p.w - 4, 1, 1, 5, AVENTAL_ESCURO); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, COLETE_ESCURO); cinto(p); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 1, COLETE_ESCURO); cinto(p); } },
    } });
  // painéis do colete abertos, com botões e bolsinho
  const painel = { nome: 'colete_dir', grupo: 'corpo', de: [1.6, 12.4, -3.1], ate: [4.5, 23.6, -2], cor: COLETE,
    faces: {
      north: { pintar: (p) => { p.ret(p.w - 1, 0, 1, p.h, COLETE_ESCURO); p.ret(0, 0, p.w, 1, COLETE_ESCURO); p.ret(1, 4, 3, 1, COLETE_ESCURO); p.ret(1, 4, 3, 3, mult(COLETE, 0.9)); } },
      west: { cor: COLETE_ESCURO }, up: { cor: COLETE_ESCURO },
    } };
  cubo(m, painel); cubo(m, espelhar(painel, 'colete_esq'));
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.4, 23.2, -2.5], ate: [4.4, 24.8, 2.5], cor: CREME, ocultar: ['down'],
    faces: { up: { cor: CREME_SOMBRA }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, PELE); } } } });
  // avental verde: babador com alça no pescoço, saia do avental até a coxa (presa ao corpo), bolso e emblema de moeda
  cubo(m, { nome: 'avental_babador', grupo: 'corpo', de: [-2.6, 16.2, -3.9], ate: [2.6, 22.6, -3.2], cor: AVENTAL, escala: 4,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, AVENTAL_ESCURO); p.ret(3, 0, 2, 2, AVENTAL_ESCURO); p.ret(p.w - 5, 0, 2, 2, AVENTAL_ESCURO); p.disco(Math.round(p.w / 2), Math.round(p.h / 2) + 2, 5, OURO); p.disco(Math.round(p.w / 2), Math.round(p.h / 2) + 2, 3, mult(OURO, 0.8)); p.ret(Math.round(p.w / 2) - 1, Math.round(p.h / 2), 2, 5, OURO); } },
      up: { cor: AVENTAL_ESCURO },
    } });
  cubo(m, { nome: 'avental_saia', grupo: 'corpo', de: [-4.3, 7.4, -3.9], ate: [4.3, 16.4, -3.2], cor: AVENTAL, escala: 4,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, AVENTAL_ESCURO); p.ret(0, 0, p.w, 1, COURO); p.ret(3, 6, p.w - 6, 10, AVENTAL_ESCURO); p.ret(4, 7, p.w - 8, 8, AVENTAL_CLARO); p.ret(Math.round(p.w / 2), 6, 1, 10, AVENTAL_ESCURO); p.ret(0, p.h - 1, p.w, 1, AVENTAL_ESCURO); } },
      down: { cor: AVENTAL_ESCURO }, east: { cor: AVENTAL_ESCURO }, west: { cor: AVENTAL_ESCURO },
    } });
  // bolsa de moedas no quadril direito (+X), amarrada com cordão
  cubo(m, { nome: 'bolsa_moedas', grupo: 'corpo', de: [4.2, 8.4, -1.4], ate: [6.0, 11.8, 1.8], cor: BOLSA, escala: 4,
    faces: {
      east: { pintar: (p) => { p.ret(0, 0, p.w, 2, BOLSA_ESCURA); p.ret(0, 3, p.w, 1, COURO); p.ret(Math.round(p.w / 2) - 1, 2, 2, 3, COURO); p.disco(Math.round(p.w / 2), Math.round(p.h / 2) + 2, 2, OURO); } },
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, BOLSA_ESCURA); p.ret(0, 3, p.w, 1, COURO); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 2, BOLSA_ESCURA); p.ret(0, 3, p.w, 1, COURO); } },
      up: { cor: BOLSA_ESCURA }, down: { cor: BOLSA_ESCURA },
    } });

  // ---- braços: manga creme dobrada até o cotovelo, antebraço e mão de pele
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 18.0, 2], cor: PELE, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 1, p.w, 1, mult(PELE, 0.9)); } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.6, 17.2, -2.4], ate: [8.4, 24.2, 2.4], cor: CREME, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 3, p.w, 3, CREME_SOMBRA); p.ret(0, p.h - 3, p.w, 1, mult(CREME_SOMBRA, 0.85)); p.ret(0, 0, p.w, 1, CREME_SOMBRA); } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));

  // ---- pernas: calça cinza com costura, sapatos marrons
  const calca = { nome: 'calca_dir', grupo: 'perna_dir', de: [0, 2.4, -2], ate: [4, 12.2, 2], cor: CALCA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, CALCA_ESCURA); if (face === 'north') p.ret(0, p.h - 1, p.w, 1, CALCA_ESCURA); } };
  cubo(m, calca); cubo(m, espelhar(calca, 'calca_esq', 'perna_esq'));
  const sapato = { nome: 'sapato_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.8], ate: [4.3, 2.6, 2.3], cor: SAPATO, ocultar: ['down'],
    faces: { up: { pintar: (p) => { p.ret(2, 0, p.w - 4, 3, mult(SAPATO, 0.75)); costura(p, 1, 3, p.w - 2, 3, mult(SAPATO, 1.3)); } }, north: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(SAPATO, 1.25)); } } } };
  cubo(m, sapato); cubo(m, espelhar(sapato, 'sapato_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.0], ate: [4.4, 1.0, 2.4], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#3a2a1a', sobrancelha: '#4a2e1c', labio: '#7a3a30', bochecha: '#d9906a' }, EXPRESSOES);
  pintarBigode(rosto);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
