'use strict';
// Construtor — missões de abrigo e ferramentas do vilarejo (quests 07, 08 e r2).
// Direção de arte: docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult, cor } = require('../lib/atlas');
const { cabelo, fivela, cadarcos } = require('../lib/pinturas');

const PELE = '#ffdbac';
const CABELO = '#a0522d';
const CABELO_ESCURO = '#6e3a1e';
const CABELO_CLARO = '#c47a4a';
const BARBA = '#8a4526';
const CAMISA = '#e68c1a';
const CAMISA_ESCURA = '#c47412';
const CAMISA_CLARA = '#f2a63f';
const JARDINEIRA = '#80808c';
const JARDINEIRA_ESCURA = '#5f5f6a';
const CAPACETE = '#f2c21b';
const CAPACETE_ESCURO = '#c99d10';
const COURO = '#5a3a1e';
const COURO_CLARO = '#7a5230';
const LUVA = '#6e5230';
const BOTA = '#4a3220';
const SOLA = '#2a2a2a';
const METAL = '#6a6a70';
const METAL_CLARO = '#9a9aa2';
const MADEIRA = '#8a5a2a';
const OURO = '#d8a640';
const SOBRANCELHA = '#7a3e1e';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'animado', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'concentrado', olhos: 'semicerrados', sobrancelhas: 'brava', boca: 'linha' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'orgulhoso', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'serio', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });
// laterais e costas da cabeça: cabelo curto no alto, barba ruiva pontilhada no maxilar e sólida embaixo
const pintaLadoCabeca = (p) => {
  p.ret(0, 0, p.w, 4, CABELO);
  for (let y = p.h - 6; y < p.h; y++) for (let x = 0; x < p.w; x++) if (((x * 7 + y * 13) % 5) < 3 || y >= p.h - 3) p.px(x, y, BARBA);
};

// Sobrancelhas grossas: engrossa exatamente uma linha pra cima a partir das pintadas pela lib
// (varre de cima pra baixo, para a linha nova não virar origem de outra).
function engrossarSobrancelhas(img) {
  const alvo = cor(SOBRANCELHA);
  const ehSobrancelha = (x, y) => { const c = img.ler(x, y); return c[0] === alvo[0] && c[1] === alvo[1] && c[2] === alvo[2]; };
  for (let k = 0; k < EXPRESSOES.length; k++) {
    const y0 = k * 32;
    for (let y = y0 + 5; y <= y0 + 12; y++) for (let x = 0; x < 32; x++) {
      if (ehSobrancelha(x, y) && !ehSobrancelha(x, y - 1)) img.por(x, y - 1, alvo[0], alvo[1], alvo[2], 255);
    }
  }
}

function montar() {
  const m = criar('construtor', { semente: 23 });
  grupos(m);
  animacoes(m, { passo: 28, balanco: 0.3 });

  // ---- cabeça: pele com barba ruiva, cabelo curto por baixo do capacete
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north', 'up'],
    faces: {
      south: { cor: CABELO, pintar: (p) => { pintaCabelo()(p); p.ret(0, p.h - 3, p.w, 3, BARBA); } },
      east: { pintar: pintaLadoCabeca }, west: { pintar: pintaLadoCabeca },
      down: { pintar: (p) => { p.ret(0, 0, p.w, p.h, BARBA); p.ret(2, 0, p.w - 4, p.h - 3, PELE); } },
    } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  cubo(m, { nome: 'cabelo_nuca', grupo: 'cabeca', de: [-4.3, 28.4, 4], ate: [4.3, 31.8, 5.2], cor: CABELO, pintar: pintaCabelo({ fase: 1 }), ocultar: ['up'] });
  const costeleta = { nome: 'costeleta_dir', grupo: 'cabeca', de: [4, 27.6, -3.2], ate: [4.6, 31.8, 1.0], cor: CABELO, pintar: pintaCabelo({ fase: 2 }), ocultar: ['up'] };
  cubo(m, costeleta); cubo(m, espelhar(costeleta, 'costeleta_esq'));
  // capacete amarelo: aba em volta, aba frontal mais longa, copa e nervura central
  cubo(m, { nome: 'capacete_aba', grupo: 'cabeca', de: [-5.6, 31.2, -5.6], ate: [5.6, 31.9, 5.6], cor: CAPACETE, ocultar: ['up'],
    faces: { down: { cor: CAPACETE_ESCURO } } });
  cubo(m, { nome: 'capacete_frente', grupo: 'cabeca', de: [-4.6, 31.2, -7.6], ate: [4.6, 31.9, -5.4], cor: CAPACETE, rot: [-6, 0, 0], origem: [0, 31.5, -5.5],
    faces: { down: { cor: CAPACETE_ESCURO }, north: { cor: CAPACETE_ESCURO } } });
  cubo(m, { nome: 'capacete_copa', grupo: 'cabeca', de: [-4.8, 31.6, -4.8], ate: [4.8, 34.6, 4.8], cor: CAPACETE, ocultar: ['down'], escala: 4,
    faces: {
      north: { pintar: (p) => { p.ret(0, p.h - 3, p.w, 3, CAPACETE_ESCURO); p.ret(Math.round(p.w / 2) - 5, 3, 10, 6, '#f6f2e6'); p.ret(Math.round(p.w / 2) - 4, 4, 8, 4, '#d84a2a'); } },
      south: { pintar: (p) => { p.ret(0, p.h - 3, p.w, 3, CAPACETE_ESCURO); } },
      east: { pintar: (p) => { p.ret(0, p.h - 3, p.w, 3, CAPACETE_ESCURO); } },
      west: { pintar: (p) => { p.ret(0, p.h - 3, p.w, 3, CAPACETE_ESCURO); } },
      up: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, CAPACETE_ESCURO); } },
    } });
  cubo(m, { nome: 'capacete_nervura', grupo: 'cabeca', de: [-1.3, 34.4, -4.4], ate: [1.3, 35.3, 4.4], cor: CAPACETE, ocultar: ['down'],
    faces: { up: { cor: mult(CAPACETE, 1.05) }, east: { cor: CAPACETE_ESCURO }, west: { cor: CAPACETE_ESCURO } } });

  // ---- tronco: camisa laranja com alças da jardineira; cintura da jardineira; babador saliente
  const alcas = (p) => { p.ret(2, 0, 2, p.h - 6, JARDINEIRA); p.ret(p.w - 4, 0, 2, p.h - 6, JARDINEIRA); p.ret(0, p.h - 6, p.w, 6, JARDINEIRA); p.ret(0, p.h - 6, p.w, 1, JARDINEIRA_ESCURA); };
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: CAMISA, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => { alcas(p); p.ret(6, 0, 4, 2, PELE); p.ret(5, 0, 1, 1, CAMISA_ESCURA); p.ret(10, 0, 1, 1, CAMISA_ESCURA); p.ret(7, 2, 2, 1, CAMISA_ESCURA); p.ret(4, 2, 2, 4, OURO); } },
      south: { pintar: (p) => { p.ret(0, p.h - 6, p.w, 6, JARDINEIRA); p.ret(0, p.h - 6, p.w, 1, JARDINEIRA_ESCURA); for (let i = 0; i < p.h - 6; i++) { p.px(2 + Math.round(i * (p.w - 6) / (p.h - 7)), i, JARDINEIRA); p.px(3 + Math.round(i * (p.w - 6) / (p.h - 7)), i, JARDINEIRA); p.px(p.w - 3 - Math.round(i * (p.w - 6) / (p.h - 7)), i, JARDINEIRA); p.px(p.w - 4 - Math.round(i * (p.w - 6) / (p.h - 7)), i, JARDINEIRA); } p.ret(0, 0, p.w, 1, CAMISA_ESCURA); } },
      east: { pintar: (p) => { p.ret(0, p.h - 6, p.w, 6, JARDINEIRA); p.ret(0, p.h - 6, p.w, 1, JARDINEIRA_ESCURA); p.ret(0, 0, p.w, 1, CAMISA_ESCURA); } },
      west: { pintar: (p) => { p.ret(0, p.h - 6, p.w, 6, JARDINEIRA); p.ret(0, p.h - 6, p.w, 1, JARDINEIRA_ESCURA); p.ret(0, 0, p.w, 1, CAMISA_ESCURA); } },
    } });
  cubo(m, { nome: 'babador', grupo: 'corpo', de: [-3.2, 15.4, -2.8], ate: [3.2, 21.6, -2], cor: JARDINEIRA, escala: 4,
    faces: {
      north: { pintar: (p) => { p.moldura(JARDINEIRA_ESCURA); p.ret(4, 7, p.w - 8, 10, JARDINEIRA_ESCURA); p.ret(5, 8, p.w - 10, 8, mult(JARDINEIRA, 0.93)); p.ret(Math.round(p.w / 2) - 1, 9, 2, 6, MADEIRA); p.ret(Math.round(p.w / 2) - 1, 8, 2, 1, mult(METAL, 1.2)); p.ret(2, 2, 3, 3, OURO); p.ret(p.w - 5, 2, 3, 3, OURO); } },
      up: { cor: JARDINEIRA_ESCURA },
    } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.4, 23.2, -2.5], ate: [4.4, 24.8, 2.5], cor: CAMISA, ocultar: ['down'],
    faces: { up: { cor: CAMISA_ESCURA }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, PELE); } } } });
  // cinto de ferramentas: couro em volta do quadril, fivela, bolsa à esquerda (−X) e martelo à direita (+X)
  cubo(m, { nome: 'cinto', grupo: 'corpo', de: [-4.4, 11.0, -2.4], ate: [4.4, 13.0, 2.4], cor: COURO, ocultar: ['up'], escala: 4,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(COURO, 0.7)); fivela(p, Math.round(p.w / 2), Math.round(p.h / 2), METAL_CLARO); p.ret(3, 2, 3, 2, OURO); p.ret(p.w - 6, 2, 3, 2, OURO); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(COURO, 0.7)); p.ret(Math.round(p.w / 2) - 1, 1, 2, p.h - 2, COURO_CLARO); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(COURO, 0.7)); } }, west: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(COURO, 0.7)); } },
      down: { cor: mult(COURO, 0.7) },
    } });
  cubo(m, { nome: 'bolsa', grupo: 'corpo', de: [-6.0, 8.2, -1.8], ate: [-4.3, 11.8, 1.6], cor: COURO_CLARO, escala: 4,
    faces: {
      west: { pintar: (p) => { p.ret(0, 0, p.w, 5, COURO); p.ret(Math.round(p.w / 2) - 1, 4, 2, 2, METAL_CLARO); p.ret(0, p.h - 1, p.w, 1, COURO); } },
      north: { pintar: (p) => { p.ret(0, 0, p.w, 5, COURO); } }, south: { pintar: (p) => { p.ret(0, 0, p.w, 5, COURO); } }, up: { cor: COURO },
    } });
  cubo(m, { nome: 'martelo_cabo', grupo: 'corpo', de: [4.5, 6.6, -0.5], ate: [5.4, 12.4, 0.4], cor: MADEIRA, semBorda: true,
    faces: { down: { cor: mult(MADEIRA, 0.6) } } });
  cubo(m, { nome: 'martelo_cabeca', grupo: 'corpo', de: [4.3, 11.9, -1.6], ate: [5.7, 13.4, 1.0], cor: METAL, escala: 4,
    faces: { east: { pintar: (p) => { p.ret(0, 0, p.w, 2, METAL_CLARO); p.ret(0, 0, 3, p.h, mult(METAL, 0.8)); } }, north: { cor: METAL_CLARO }, up: { cor: METAL_CLARO } } });

  // ---- braços: manga laranja dobrada no cotovelo, antebraço de pele, luva de trabalho
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 18.4, 2], cor: PELE, ocultar: ['up'],
    pintar: (p, face) => {
      if (face === 'down') { p.preencher(LUVA); return; }
      p.ret(0, p.h - 6, p.w, 6, LUVA); p.ret(0, p.h - 6, p.w, 1, COURO); p.ret(0, p.h - 3, p.w, 1, mult(LUVA, 0.85));
      if (face === 'north') p.ret(1, p.h - 2, p.w - 2, 1, mult(LUVA, 0.8));
    } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.5, 17.6, -2.6], ate: [8.5, 24.2, 2.6], cor: CAMISA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 3, p.w, 3, CAMISA_CLARA); p.ret(0, p.h - 3, p.w, 1, CAMISA_ESCURA); p.ret(0, 0, p.w, 1, CAMISA_ESCURA); } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));

  // ---- pernas: jardineira cinza-azul com costura, botas marrons de cadarço, solado escuro
  const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [0, 3.2, -2], ate: [4, 12.2, 2], cor: JARDINEIRA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, JARDINEIRA_ESCURA); if (face === 'east') p.ret(1, 2, p.w - 2, 5, JARDINEIRA_ESCURA); } };
  cubo(m, perna); cubo(m, espelhar(perna, 'perna_esq', 'perna_esq'));
  const bota = { nome: 'bota_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.8], ate: [4.3, 3.6, 2.3], cor: BOTA, ocultar: ['down'], escala: 4,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, mult(BOTA, 0.7)); cadarcos(p, Math.round(p.w / 2), 3, 3, COURO_CLARO); } },
      up: { pintar: (p) => { p.ret(2, 0, p.w - 4, 5, mult(BOTA, 0.75)); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 2, mult(BOTA, 0.7)); p.ret(0, p.h - 2, p.w, 1, mult(BOTA, 0.8)); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 2, mult(BOTA, 0.7)); p.ret(0, p.h - 2, p.w, 1, mult(BOTA, 0.8)); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 2, mult(BOTA, 0.7)); } },
    } };
  cubo(m, bota); cubo(m, espelhar(bota, 'bota_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.5, 0, -3.1], ate: [4.5, 1.0, 2.6], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#4a3a20', sobrancelha: SOBRANCELHA, labio: '#8a4a3a', bochecha: null, barba: BARBA }, EXPRESSOES);
  engrossarSobrancelhas(rosto);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
