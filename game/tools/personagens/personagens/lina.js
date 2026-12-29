'use strict';
// Professora Lina — pesquisadora do vilarejo (laboratório, missões 01–06 e r1).
// Direção de arte: docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult, cor } = require('../lib/atlas');
const { cabelo } = require('../lib/pinturas');

const PELE = '#f1c27d';
const CABELO = '#2c1b10';
const CABELO_ESCURO = '#1a100a';
const CABELO_CLARO = '#4a2e1a';
const JALECO = '#f4f1ec';
const JALECO_SOMBRA = '#ddd8d0';
const BLUSA = '#d98cbf';
const BLUSA_ESCURA = '#b86f9f';
const CALCA = '#34495e';
const CALCA_ESCURA = '#273849';
const SAPATO = '#6b4a2e';
const SOLA = '#3a2a1e';
const OURO = '#d8a640';
const ARMACAO = '#2a1e14';
const MADEIRA = '#a0722e';
const PAPEL = '#fbfaf6';
const CINZA = '#8a8a90';
const VERDE = '#3f8a4a';
const AZUL = '#2f5fa8';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'explicando', olhos: 'abertos', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'pensativa', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'linha' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'orgulhosa', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'sorriso' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });

// Óculos pintados por cima do rosto: armação escura em volta de cada olho, ponte e hastes,
// dobradiça dourada. Olhos da lib em x 5 e 19 (8 x 7 texels) a partir de y 12.
const LENTE_RGB = cor('#bfe4f2');
const BRILHO_RGB = cor('#f4fbff');
function pintarOculos(img) {
  const PELE_RGB = cor(PELE);
  const arm = cor(ARMACAO);
  const ouro = cor(OURO);
  const por = (x, y, c) => img.por(x, y, c[0], c[1], c[2], 255);
  for (let k = 0; k < EXPRESSOES.length; k++) {
    const y0 = k * 32;
    for (const x0 of [4, 18]) {
      // lente (NPCS-ACABAMENTO): vidro azulado nas bordas internas da armação e reflexo
      // diagonal claro no canto de cima, por cima do olho, em todas as expressões
      for (let y = y0 + 11; y <= y0 + 19; y++) for (let x = x0 + 1; x <= x0 + 8; x++) {
        const c = img.ler(x, y);
        const peleAqui = Math.abs(c[0] - PELE_RGB[0]) + Math.abs(c[1] - PELE_RGB[1]) + Math.abs(c[2] - PELE_RGB[2]) < 60;
        if (peleAqui) por(x, y, c.slice(0, 3).map((v, i) => Math.round(v * 0.55 + LENTE_RGB[i] * 0.45)));
      }
      por(x0 + 7, y0 + 11, BRILHO_RGB); por(x0 + 8, y0 + 11, BRILHO_RGB); por(x0 + 8, y0 + 12, BRILHO_RGB);
      por(x0 + 1, y0 + 18, BRILHO_RGB);
      for (let x = x0; x <= x0 + 9; x++) { por(x, y0 + 10, arm); por(x, y0 + 20, arm); }
      for (let y = y0 + 10; y <= y0 + 20; y++) { por(x0, y, arm); por(x0 + 9, y, arm); }
    }
    for (let x = 14; x <= 17; x++) por(x, y0 + 14, arm);
    for (let x = 0; x <= 3; x++) por(x, y0 + 14, arm);
    for (let x = 28; x <= 31; x++) por(x, y0 + 14, arm);
    por(4, y0 + 14, ouro); por(27, y0 + 14, ouro);
  }
}

function montar() {
  const m = criar('lina', { semente: 17 });
  grupos(m);
  animacoes(m, { passo: 26, balanco: 0.3 });

  // ---- cabeça: pele, cabelo preso para trás (faixa no alto e atrás nas laterais), coque baixo com palito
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
  // franja repartida de lado: mecha maior à esquerda do observador (lado −X), ponta curta à direita
  cubo(m, { nome: 'franja', grupo: 'cabeca', de: [-4.7, 29.2, -4.8], ate: [1.6, 31.0, -3.7], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [0, 0, -5], origem: [-4.7, 30.4, -4.2] });
  cubo(m, { nome: 'franja_ponta', grupo: 'cabeca', de: [1.2, 29.8, -4.8], ate: [4.7, 30.9, -3.7], cor: CABELO, pintar: pintaCabelo({ fase: 1 }) });
  const lateral = { nome: 'lateral_dir', grupo: 'cabeca', de: [4, 25.6, -1.6], ate: [5.0, 31.2, 4.6], cor: CABELO, pintar: pintaCabelo({ fase: 2 }) };
  cubo(m, lateral); cubo(m, espelhar(lateral, 'lateral_esq'));
  cubo(m, { nome: 'coque', grupo: 'cabeca', de: [-2.5, 26.0, 4.2], ate: [2.5, 30.4, 7.6], cor: CABELO, pintar: pintaCabelo({ fase: 1, claro: CABELO_CLARO }) });
  cubo(m, { nome: 'coque_base', grupo: 'cabeca', de: [-3.4, 27.0, 3.8], ate: [3.4, 29.6, 5.0], cor: CABELO, pintar: pintaCabelo() });
  cubo(m, { nome: 'palito', grupo: 'cabeca', de: [-4.8, 28.9, 5.6], ate: [4.8, 29.5, 6.2], cor: MADEIRA, rot: [0, 0, 18], origem: [0, 29.2, 5.9], semBorda: true,
    pintar: (p, face) => { if (face === 'up' || face === 'down') return; p.ret(0, 0, 2, p.h, mult(MADEIRA, 0.7)); p.ret(p.w - 2, 0, 2, p.h, mult(MADEIRA, 0.7)); } });
  // hastes dos óculos: finas, douradas, dos olhos até as orelhas
  const haste = { nome: 'haste_dir', grupo: 'cabeca', de: [4.0, 28.6, -4.3], ate: [4.5, 29.1, 1.2], cor: OURO, semBorda: true, ruido: 0 };
  cubo(m, haste); cubo(m, espelhar(haste, 'haste_esq'));
  // aros dos óculos em relevo (NPCS-ACABAMENTO): saltam 0,3 u do rosto e casam com a armação
  // pintada (texels 4–13 e 18–27, linhas 10–20 da textura do rosto)
  const aro = (nome, de, ate) => { const c = { nome, grupo: 'cabeca', de, ate, cor: ARMACAO, semBorda: true, ruido: 0 }; cubo(m, c); cubo(m, espelhar(c, nome.replace('_dir', '_esq'))); };
  aro('aro_cima_dir', [0.5, 29.25, -4.3], [3.0, 29.5, -4.0]);
  aro('aro_baixo_dir', [0.5, 26.75, -4.3], [3.0, 27.0, -4.0]);
  aro('aro_fora_dir', [2.75, 26.75, -4.3], [3.0, 29.5, -4.0]);
  aro('aro_dentro_dir', [0.5, 26.75, -4.3], [0.75, 29.5, -4.0]);
  cubo(m, { nome: 'aro_ponte', grupo: 'cabeca', de: [-0.5, 28.25, -4.3], ate: [0.5, 28.5, -4.0], cor: ARMACAO, semBorda: true, ruido: 0 });

  // ---- tronco: blusa rosa na frente (decote), jaleco branco nas laterais e costas
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: JALECO, ocultar: ['up'],
    faces: {
      north: { cor: BLUSA, pintar: (p) => { p.ret(7, 0, 2, 2, PELE); p.ret(6, 0, 1, 1, PELE); p.ret(9, 0, 1, 1, PELE); p.ret(7, 2, 2, 1, BLUSA_ESCURA); p.ret(8, 6, 1, p.h - 6, BLUSA_ESCURA); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, JALECO_SOMBRA); p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, JALECO_SOMBRA); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, JALECO_SOMBRA); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 1, JALECO_SOMBRA); } },
    } });
  // painéis frontais do jaleco: lapela sombreada; crachá no direito, broche Poké Bola e bolso com canetas no esquerdo
  cubo(m, { nome: 'jaleco_dir', grupo: 'corpo', de: [1.5, 12, -3.3], ate: [4.6, 24, -2], cor: JALECO,
    faces: {
      north: { pintar: (p) => { p.ret(p.w - 1, 0, 1, p.h, JALECO_SOMBRA); p.ret(p.w - 3, 0, 2, 5, JALECO_SOMBRA); p.ret(1, 7, 4, 5, PAPEL); p.ret(1, 7, 4, 1, BLUSA); p.ret(2, 9, 2, 2, CINZA); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, p.h, JALECO_SOMBRA); } }, up: { cor: JALECO_SOMBRA },
    } });
  cubo(m, { nome: 'jaleco_esq', grupo: 'corpo', de: [-4.6, 12, -3.3], ate: [-1.5, 24, -2], cor: JALECO,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, 1, p.h, JALECO_SOMBRA); p.ret(1, 0, 2, 5, JALECO_SOMBRA); p.pokebola(3, 8, 2); p.ret(1, 15, 4, 6, JALECO_SOMBRA); p.ret(1, 15, 4, 1, mult(JALECO_SOMBRA, 0.85)); p.ret(2, 12, 1, 4, AZUL); p.ret(4, 12, 1, 4, VERDE); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, p.h, JALECO_SOMBRA); } }, up: { cor: JALECO_SOMBRA },
    } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.5, 23.2, -2.6], ate: [4.5, 25, 2.6], cor: JALECO, ocultar: ['down'],
    faces: { up: { cor: JALECO_SOMBRA }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, BLUSA); } } } });
  // abas do jaleco até o meio da coxa (presas ao corpo)
  const abaFrente = { nome: 'aba_dir', grupo: 'corpo', de: [1.7, 6.5, -3.6], ate: [5.1, 12.2, -2.4], cor: JALECO,
    faces: { north: { pintar: (p) => { p.ret(p.w - 1, 0, 1, p.h, JALECO_SOMBRA); p.ret(0, p.h - 1, p.w, 1, JALECO_SOMBRA); } }, west: { cor: JALECO_SOMBRA }, down: { cor: JALECO_SOMBRA } } };
  cubo(m, abaFrente); cubo(m, espelhar(abaFrente, 'aba_esq'));
  const abaLado = { nome: 'aba_lado_dir', grupo: 'corpo', de: [3.9, 6.5, -2.4], ate: [5.5, 12.2, 2.6], cor: JALECO, ocultar: ['up'],
    faces: { east: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, JALECO_SOMBRA); p.ret(1, 2, 1, p.h - 4, JALECO_SOMBRA); } }, down: { cor: JALECO_SOMBRA } } };
  cubo(m, abaLado); cubo(m, espelhar(abaLado, 'aba_lado_esq'));
  cubo(m, { nome: 'aba_tras', grupo: 'corpo', de: [-5.5, 6.5, 2], ate: [5.5, 12.2, 3.4], cor: JALECO, ocultar: ['up'],
    faces: { south: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, JALECO_SOMBRA); p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h - 1, JALECO_SOMBRA); } }, down: { cor: JALECO_SOMBRA } } });

  // ---- braços: manga do jaleco até abaixo do cotovelo, antebraço e mão de pele
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 17.4, 2], cor: PELE, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 1, p.w, 1, mult(PELE, 0.9)); } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.6, 16.8, -2.4], ate: [8.4, 24.2, 2.4], cor: JALECO, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; p.ret(0, p.h - 2, p.w, 2, JALECO_SOMBRA); p.ret(0, 0, p.w, 1, JALECO_SOMBRA); } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));
  // prancheta na mão esquerda (−X): tábua de madeira com folha e prendedor, virada para a frente
  cubo(m, { nome: 'prancheta', grupo: 'braco_esq', de: [-9.2, 9.8, -3.7], ate: [-4.2, 17.2, -2.9], cor: MADEIRA, escala: 4,
    faces: {
      north: { pintar: (p) => { p.ret(2, 3, p.w - 4, p.h - 5, PAPEL); for (let y = 8; y < p.h - 4; y += 4) p.ret(4, y, p.w - 8, 1, CINZA); p.ret(Math.round(p.w / 2) - 4, 0, 8, 4, CINZA); p.ret(Math.round(p.w / 2) - 2, 1, 4, 2, mult(CINZA, 0.6)); } },
      south: { pintar: (p) => { p.ret(1, 1, p.w - 2, 1, mult(MADEIRA, 0.8)); } },
    } });

  // ---- pernas: calça azul-petróleo, sapato baixo marrom
  const calca = { nome: 'calca_dir', grupo: 'perna_dir', de: [0, 2.2, -2], ate: [4, 12.2, 2], cor: CALCA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, CALCA_ESCURA); if (face === 'north') p.ret(0, p.h - 1, p.w, 1, CALCA_ESCURA); } };
  cubo(m, calca); cubo(m, espelhar(calca, 'calca_esq', 'perna_esq'));
  const sapato = { nome: 'sapato_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.8], ate: [4.3, 2.4, 2.3], cor: SAPATO, ocultar: ['down'],
    faces: { up: { pintar: (p) => { p.ret(2, 0, p.w - 4, 3, mult(SAPATO, 0.75)); } }, north: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(SAPATO, 1.2)); } } } };
  cubo(m, sapato); cubo(m, espelhar(sapato, 'sapato_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.0], ate: [4.4, 1.0, 2.4], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#4a3020', sobrancelha: CABELO, labio: '#a0505a', bochecha: '#e8a890' }, EXPRESSOES);
  pintarOculos(rosto);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
