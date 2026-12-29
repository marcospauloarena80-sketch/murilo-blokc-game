'use strict';
// Vendedor do Ginásio Pedra (rock_vendedor): barba cheia, capacete de mineiro com lanterna, avental
// de couro sobre camisa cinza, picareta pequena nas costas, botas. Direção de arte:
// docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult, cor } = require('../lib/atlas');
const { cabelo, costura, fivela } = require('../lib/pinturas');

const PELE = '#e0ac69';
const CABELO = '#6b4423';
const CABELO_ESCURO = '#4a2e16';
const GRISALHO = '#9a8a7a';
const BARBA = '#5e3a1e';
const CAMISA = '#9a9a9a';
const CAMISA_ESCURA = '#7a7a7a';
const AVENTAL = '#7a6a55';
const AVENTAL_ESCURO = '#5c4f3e';
const AVENTAL_CLARO = '#948368';
const CALCA = '#3a3026';
const CALCA_ESCURA = '#2a221a';
const CAPACETE = '#6a6a70';
const CAPACETE_ESCURO = '#4e4e54';
const LANTERNA = '#ffe066';
const LANTERNA_ESCURA = '#c9a020';
const BOTA = '#3a2a1e';
const SOLA = '#262019';
const MADEIRA = '#8a5a2a';
const METAL = '#5a5a60';
const METAL_CLARO = '#8c8c94';
const MOEDA = '#d8a640';
const SOBRANCELHA = '#5a3a20';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'vendedor', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'animado', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o' },
  { nome: 'serio', olhos: 'bravos', sobrancelhas: 'brava', boca: 'linha' },
  { nome: 'satisfeito', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: GRISALHO, ...o });
// laterais da cabeça: cabelo grisalho no alto, barba cheia nas 7 linhas de baixo
const pintaLadoCabeca = (p) => {
  p.ret(0, 0, p.w, 4, CABELO);
  for (let y = p.h - 7; y < p.h; y++) for (let x = 0; x < p.w; x++) if (((x * 7 + y * 13) % 5) < 4 || y >= p.h - 4) p.px(x, y, BARBA);
};

// Sobrancelhas grossas e bigode cheio por cima do rosto da lib (a barba da lib poupa a boca).
function retocarRosto(img) {
  const alvo = cor(SOBRANCELHA);
  const barba = cor(BARBA);
  const ehSobrancelha = (x, y) => { const c = img.ler(x, y); return c[0] === alvo[0] && c[1] === alvo[1] && c[2] === alvo[2]; };
  for (let k = 0; k < EXPRESSOES.length; k++) {
    const y0 = k * 32;
    for (let y = y0 + 12; y >= y0 + 5; y--) for (let x = 0; x < 32; x++) {
      if (ehSobrancelha(x, y) && !ehSobrancelha(x, y - 1)) img.por(x, y - 1, alvo[0], alvo[1], alvo[2], 255);
    }
    // bigode: duas linhas acima da boca (y 25), caindo nas pontas
    for (let x = 9; x <= 22; x++) { img.por(x, y0 + 22, barba[0], barba[1], barba[2], 255); img.por(x, y0 + 23, barba[0], barba[1], barba[2], 255); }
    for (const x of [8, 23]) img.por(x, y0 + 23, barba[0], barba[1], barba[2], 255);
    for (const x of [7, 24]) img.por(x, y0 + 24, barba[0], barba[1], barba[2], 255);
  }
}

function montar() {
  const m = criar('rock_vendedor', { semente: 31 });
  grupos(m);
  animacoes(m, { passo: 26, balanco: 0.28 });

  // ---- cabeça: barba nas laterais, embaixo e no queixo (cubo próprio); cabelo grisalho sob o capacete
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north', 'up'],
    faces: {
      south: { cor: CABELO, pintar: (p) => { pintaCabelo({ fase: 1 })(p); p.ret(0, p.h - 3, p.w, 3, BARBA); } },
      east: { pintar: pintaLadoCabeca }, west: { pintar: pintaLadoCabeca },
      down: { pintar: (p) => { p.preencher(BARBA); p.ret(2, p.h - 3, p.w - 4, 3, PELE); } },
    } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  cubo(m, { nome: 'barba_queixo', grupo: 'cabeca', de: [-3.6, 22.0, -4.6], ate: [3.6, 24.4, -1.2], cor: BARBA, pintar: (p, face) => { if (face === 'up') return; pintaCabelo({ fase: 2 })(p); for (let x = 0; x < p.w; x++) for (let y = 0; y < p.h; y++) if (((x * 7 + y * 13) % 5) < 2) p.px(x, y, mult(BARBA, 0.85)); } });
  cubo(m, { nome: 'cabelo_topo', grupo: 'cabeca', de: [-4.5, 29.6, -4.5], ate: [4.5, 31.2, 4.5], cor: CABELO, pintar: pintaCabelo({ fase: 1 }) });
  // capacete de mineiro: copa cinza com domo, aba curta na frente e lanterna amarela
  cubo(m, { nome: 'capacete', grupo: 'cabeca', de: [-5.0, 30.8, -5.0], ate: [5.0, 34.0, 5.0], cor: CAPACETE, ocultar: ['down'], escala: 4,
    pintar: (p, face) => { if (face === 'up') { p.ret(0, Math.round(p.h / 2) - 1, p.w, 2, CAPACETE_ESCURO); return; } p.ret(0, p.h - 2, p.w, 2, CAPACETE_ESCURO); p.ret(0, 0, p.w, 1, mult(CAPACETE, 1.15)); if (face === 'north') { p.ret(Math.round(p.w / 2) - 1, 0, 2, p.h - 2, CAPACETE_ESCURO); } } });
  cubo(m, { nome: 'capacete_domo', grupo: 'cabeca', de: [-3.4, 33.8, -3.4], ate: [3.4, 34.6, 3.4], cor: CAPACETE, ocultar: ['down'], faces: { up: { pintar: (p) => { p.ret(0, Math.round(p.h / 2) - 1, p.w, 2, CAPACETE_ESCURO); } } } });
  cubo(m, { nome: 'capacete_aba', grupo: 'cabeca', de: [-4.6, 30.6, -6.6], ate: [4.6, 31.4, -4.8], cor: CAPACETE, rot: [-8, 0, 0], origem: [0, 31.0, -4.8], faces: { down: { cor: CAPACETE_ESCURO } } });
  cubo(m, { nome: 'lanterna', grupo: 'cabeca', de: [-1.5, 31.3, -6.4], ate: [1.5, 33.1, -4.9], cor: LANTERNA_ESCURA, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(1, 1, p.w - 2, p.h - 2, LANTERNA); p.ret(2, 2, 2, 2, '#fff6c0'); } }, up: { cor: CAPACETE_ESCURO }, down: { cor: CAPACETE_ESCURO } } });

  // ---- tronco: avental de couro na frente (peitilho com alças, bolso e cinto) sobre camisa cinza
  const cinto = (p) => { p.ret(0, p.h - 4, p.w, 3, AVENTAL_ESCURO); };
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: CAMISA, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => {
        p.ret(7, 0, 2, 2, PELE); p.ret(2, 0, 2, 4, AVENTAL_ESCURO); p.ret(12, 0, 2, 4, AVENTAL_ESCURO);
        p.ret(2, 4, 12, p.h - 4, AVENTAL); p.ret(2, 4, 12, 1, AVENTAL_ESCURO); costura(p, 3, 5, 3, p.h - 5, AVENTAL_CLARO); costura(p, 12, 5, 12, p.h - 5, AVENTAL_CLARO);
        p.ret(5, 9, 6, 5, AVENTAL_ESCURO); p.ret(5, 9, 6, 1, mult(AVENTAL_ESCURO, 0.8)); p.ret(7, 11, 2, 2, MOEDA);
        cinto(p); fivela(p, 8, p.h - 3, MOEDA);
      } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, CAMISA_ESCURA); p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, CAMISA_ESCURA); p.ret(0, 4, p.w, 1, AVENTAL_ESCURO); cinto(p); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, CAMISA_ESCURA); p.ret(0, 4, p.w, 1, AVENTAL_ESCURO); cinto(p); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 1, CAMISA_ESCURA); p.ret(0, 4, p.w, 1, AVENTAL_ESCURO); cinto(p); } },
    } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.4, 23.2, -2.5], ate: [4.4, 24.8, 2.5], cor: CAMISA, ocultar: ['down'],
    faces: { up: { cor: CAMISA_ESCURA }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, PELE); } } } });
  // saia do avental (frente e laterais) até o meio da coxa, presa ao corpo; bolsa de moedas no cinto
  cubo(m, { nome: 'avental_frente', grupo: 'corpo', de: [-4.6, 6.0, -3.4], ate: [4.6, 12.2, -2.2], cor: AVENTAL, ocultar: ['up'],
    faces: { north: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, AVENTAL_ESCURO); costura(p, 1, 1, 1, p.h - 2, AVENTAL_CLARO); costura(p, p.w - 2, 1, p.w - 2, p.h - 2, AVENTAL_CLARO); p.ret(2, 3, 6, 4, AVENTAL_ESCURO); } }, down: { cor: AVENTAL_ESCURO } } });
  const aventalLado = { nome: 'avental_lado_dir', grupo: 'corpo', de: [3.9, 6.0, -2.3], ate: [5.1, 12.2, 0.8], cor: AVENTAL, ocultar: ['up'],
    faces: { east: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, AVENTAL_ESCURO); } }, down: { cor: AVENTAL_ESCURO } } };
  cubo(m, aventalLado); cubo(m, espelhar(aventalLado, 'avental_lado_esq'));
  cubo(m, { nome: 'bolsa_moedas', grupo: 'corpo', de: [-3.6, 9.6, -4.6], ate: [-0.2, 12.4, -3.4], cor: AVENTAL_ESCURO, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(0, 0, p.w, 3, mult(AVENTAL_ESCURO, 0.75)); p.disco(Math.round(p.w / 2), Math.round(p.h / 2) + 1, 2, MOEDA); } }, up: { cor: mult(AVENTAL_ESCURO, 0.75) } } });
  // picareta pequena atravessada nas costas: cabo de madeira e cabeça de metal, girados juntos
  cubo(m, { nome: 'picareta_cabo', grupo: 'corpo', de: [-0.5, 5.0, 2.6], ate: [0.5, 21.0, 3.6], cor: MADEIRA, rot: [0, 0, 28], origem: [0, 13, 3.1], semBorda: true,
    pintar: (p, face) => { if (face === 'up' || face === 'down') return; p.ret(0, p.h - 5, p.w, 5, mult(MADEIRA, 0.75)); } });
  cubo(m, { nome: 'picareta_cabeca', grupo: 'corpo', de: [-3.8, 20.2, 2.3], ate: [3.8, 21.6, 3.9], cor: METAL, rot: [0, 0, 28], origem: [0, 13, 3.1], escala: 4,
    pintar: (p, face) => { if (face === 'up' || face === 'down') { p.preencher(METAL_CLARO); return; } p.ret(0, 0, 3, p.h, METAL_CLARO); p.ret(p.w - 3, 0, 3, p.h, METAL_CLARO); } });

  // ---- braços: manga curta cinza, antebraço de pele, luva de couro
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 19.2, 2], cor: PELE, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') { p.preencher(AVENTAL_ESCURO); return; } p.ret(0, p.h - 6, p.w, 6, AVENTAL_ESCURO); p.ret(0, p.h - 6, p.w, 1, AVENTAL_CLARO); } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.7, 18.6, -2.3], ate: [8.3, 24.2, 2.3], cor: CAMISA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 2, p.w, 2, CAMISA_ESCURA); p.ret(0, 0, p.w, 1, CAMISA_ESCURA); } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));

  // ---- pernas: calça escura, botas de couro com biqueira
  const calca = { nome: 'calca_dir', grupo: 'perna_dir', de: [0, 3.6, -2], ate: [4, 12.2, 2], cor: CALCA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, CALCA_ESCURA); } };
  cubo(m, calca); cubo(m, espelhar(calca, 'calca_esq', 'perna_esq'));
  const bota = { nome: 'bota_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.8], ate: [4.3, 4.2, 2.3], cor: BOTA, ocultar: ['down'],
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(BOTA, 1.3)); p.ret(0, p.h - 2, p.w, 2, METAL_CLARO); } },
      up: { pintar: (p) => { p.ret(1, 0, p.w - 2, 3, mult(BOTA, 0.8)); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(BOTA, 1.3)); } }, west: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(BOTA, 1.3)); } },
    } };
  cubo(m, bota); cubo(m, espelhar(bota, 'bota_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.0], ate: [4.4, 1.0, 2.4], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#3a2416', sobrancelha: SOBRANCELHA, labio: '#7a3030', bochecha: null, barba: BARBA }, EXPRESSOES);
  retocarRosto(rosto);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
