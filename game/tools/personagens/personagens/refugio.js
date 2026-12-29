'use strict';
// Refúgio — anfitriã do Refúgio do vilarejo (cura ao interagir). O nome em jogo continua "Refúgio".
// Direção de arte: docs/superpowers/specs/2026-11-07-npcs-apoio-design.md §2.
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult, cor, ruido } = require('../lib/atlas');
const { cabelo } = require('../lib/pinturas');

const PELE = '#c68642';
const CABELO = '#1c1c1c';
const CABELO_ESCURO = '#0f0f0f';
const GRISALHO = '#9a9a9a';
const LENCO = '#e6d980';
const LENCO_ESCURO = '#c4b85c';
const LENCO_CLARO = '#f3ebaa';
const TUNICA = '#f1e8cf';
const TUNICA_SOMBRA = '#d9cfb2';
const XALE = '#c98a3a';
const XALE_ESCURO = '#a56f2a';
const SAIA = '#5d4037';
const SAIA_ESCURA = '#48312a';
const SAIA_CLARA = '#705046';
const FAIXA = '#5d4037';
const CONTA = '#8a5a2a';
const CONTA_CLARA = '#b07a3a';
const VERDE = '#3f8a4a';
const VERDE_CLARO = '#6ab36f';
const SOLA = '#4a3328';
const TIRA = '#6b4a2e';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'acolhedora', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'sorriso_largo' },
  { nome: 'serena', olhos: 'serenos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'preocupada', olhos: 'abertos', sobrancelhas: 'triste', boca: 'linha' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'carinhosa', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso' },
];

// Cabelo preto com fios grisalhos: fios da lib e colunas cinzentas espalhadas.
const pintaCabelo = (o = {}) => (p) => {
  cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: GRISALHO, ...o });
  for (let x = 0; x < p.w; x++) for (let y = 0; y < p.h; y++) if ((x + (o.fase || 0)) % 4 === 1 && ruido(p.x0 + x, p.y0 + y, 53) < 0.55) p.px(x, y, GRISALHO);
};
// Estampa do lenço: pontinhos escuros em diagonal e bainha clara.
const pintaLenco = (p) => { for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) if ((x + y) % 4 === 0 && (x - y) % 4 === 0) p.px(x, y, LENCO_ESCURO); };

// Rugas leves: pés de galinha nos cantos de fora dos olhos e vincos do sorriso.
function pintarRugas(img, base) {
  const c = cor(mult(base, 0.82));
  const por = (x, y) => img.por(x, y, c[0], c[1], c[2], 255);
  for (let k = 0; k < EXPRESSOES.length; k++) {
    const y0 = k * 32;
    por(3, y0 + 19); por(2, y0 + 20); por(28, y0 + 19); por(29, y0 + 20);
    por(11, y0 + 23); por(10, y0 + 24); por(20, y0 + 23); por(21, y0 + 24);
  }
}

function montar() {
  const m = criar('refugio', { semente: 29 });
  grupos(m);
  animacoes(m, { passo: 12, balanco: 0.25 });

  // ---- cabeça: pele, cabelo grisalho preso sob o lenço amarelo (faixa, topo, cauda atrás, nó e pontas)
  const ladoCabeca = (p) => { p.ret(0, 0, p.w, 4, CABELO); };
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north', 'up'],
    faces: {
      south: { cor: CABELO, pintar: pintaCabelo({ fase: 1 }) },
      east: { pintar: ladoCabeca }, west: { pintar: ladoCabeca },
    } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  cubo(m, { nome: 'franja', grupo: 'cabeca', de: [-4.5, 29.2, -4.7], ate: [4.5, 30.3, -3.8], cor: CABELO, pintar: pintaCabelo({ fase: 2 }), ocultar: ['up'] });
  const lateral = { nome: 'lateral_dir', grupo: 'cabeca', de: [4, 27.0, -2.4], ate: [4.5, 30.0, 1.0], cor: CABELO, pintar: pintaCabelo() };
  cubo(m, lateral); cubo(m, espelhar(lateral, 'lateral_esq'));
  cubo(m, { nome: 'lenco_faixa', grupo: 'cabeca', de: [-4.75, 29.9, -4.75], ate: [4.75, 31.2, 4.75], cor: LENCO, ocultar: ['up', 'down'], pintar: (p) => { pintaLenco(p); p.ret(0, p.h - 1, p.w, 1, LENCO_CLARO); } });
  cubo(m, { nome: 'lenco_topo', grupo: 'cabeca', de: [-4.6, 31.1, -4.6], ate: [4.6, 33.2, 4.6], cor: LENCO, ocultar: ['down'], pintar: pintaLenco });
  cubo(m, { nome: 'lenco_domo', grupo: 'cabeca', de: [-3.4, 33.1, -3.4], ate: [3.4, 33.8, 3.4], cor: LENCO, ocultar: ['down'], pintar: pintaLenco });
  cubo(m, { nome: 'lenco_cauda', grupo: 'cabeca', de: [-4.6, 25.2, 4.0], ate: [4.6, 30.4, 5.2], cor: LENCO, pintar: (p, face) => { pintaLenco(p); if (face === 'south') p.ret(0, p.h - 1, p.w, 1, LENCO_CLARO); } });
  cubo(m, { nome: 'lenco_no', grupo: 'cabeca', de: [-1.8, 25.2, 5.0], ate: [1.8, 28.2, 7.0], cor: LENCO_ESCURO, faces: { south: { pintar: (p) => { p.ret(0, Math.round(p.h / 2) - 1, p.w, 1, mult(LENCO_ESCURO, 0.8)); } } } });
  const ponta = { nome: 'lenco_ponta_dir', grupo: 'cabeca', de: [0.5, 20.0, 5.1], ate: [2.6, 25.6, 6.4], cor: LENCO, pintar: (p, face) => { pintaLenco(p); if (face !== 'up') p.ret(0, p.h - 1, p.w, 1, LENCO_CLARO); }, rot: [0, 0, -16], origem: [1.5, 25.6, 5.7] };
  cubo(m, ponta); cubo(m, espelhar(ponta, 'lenco_ponta_esq'));

  // ---- tronco: túnica creme com colar de contas, emblema verde de coração/folha e faixa marrom na cintura
  const faixa = (p) => { p.ret(0, p.h - 4, p.w, 4, FAIXA); p.ret(0, p.h - 4, p.w, 1, mult(FAIXA, 0.8)); };
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: TUNICA, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => {
        p.ret(7, 0, 2, 2, PELE); p.ret(6, 0, 1, 1, PELE); p.ret(9, 0, 1, 1, PELE);
        // colar de contas em arco
        for (const [x, y] of [[3, 1], [4, 2], [5, 3], [6, 4], [7, 5], [9, 5], [10, 4], [11, 3], [12, 2], [13, 1]]) { p.px(x, y, CONTA); p.px(x, y + 1, CONTA_CLARA); }
        p.ret(7, 6, 2, 2, CONTA); p.px(8, 6, CONTA_CLARA);
        // emblema: coração verde com folha clara
        p.ret(6, 8, 2, 2, VERDE); p.ret(9, 8, 2, 2, VERDE); p.ret(5, 10, 7, 2, VERDE); p.ret(6, 12, 5, 1, VERDE); p.ret(7, 13, 3, 1, VERDE); p.px(8, 14, VERDE);
        p.px(8, 7, VERDE_CLARO); p.px(9, 6, VERDE_CLARO); p.ret(7, 10, 1, 2, VERDE_CLARO);
        faixa(p); p.ret(7, p.h - 3, 2, 2, mult(FAIXA, 1.3));
      } },
      south: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h - 4, TUNICA_SOMBRA); faixa(p); } },
      east: { pintar: faixa }, west: { pintar: faixa },
    } });
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.4, 23.3, -2.5], ate: [4.4, 24.8, 2.5], cor: TUNICA, ocultar: ['down'],
    faces: { up: { cor: TUNICA_SOMBRA }, north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 0, 4, p.h, PELE); } } } });
  // xale ocre: drape nas costas e duas pontas caindo na frente, com franja pintada
  const franjaXale = (p) => { p.ret(0, p.h - 2, p.w, 2, XALE_ESCURO); for (let x = 0; x < p.w; x += 2) p.px(x, p.h - 1, XALE); };
  cubo(m, { nome: 'xale_tras', grupo: 'corpo', de: [-5.0, 17.6, 2.0], ate: [5.0, 24.4, 3.2], cor: XALE, ocultar: ['down'],
    faces: { south: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h - 2, XALE_ESCURO); franjaXale(p); } }, east: { pintar: franjaXale }, west: { pintar: franjaXale }, up: { cor: XALE_ESCURO } } });
  const xaleFrente = { nome: 'xale_frente_dir', grupo: 'corpo', de: [1.6, 15.8, -3.2], ate: [4.6, 24.4, -2], cor: XALE,
    faces: { north: { pintar: (p) => { p.ret(0, 0, 1, p.h, XALE_ESCURO); franjaXale(p); } }, west: { cor: XALE_ESCURO }, east: { pintar: franjaXale }, down: { cor: XALE_ESCURO }, up: { cor: XALE_ESCURO } } };
  cubo(m, xaleFrente); cubo(m, espelhar(xaleFrente, 'xale_frente_esq'));
  // saia longa marrom até o tornozelo, presa ao corpo, com pregas e bainha
  cubo(m, { nome: 'saia', grupo: 'corpo', de: [-4.7, 1.6, -2.7], ate: [4.7, 12.2, 2.7], cor: SAIA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; for (let x = 1; x < p.w; x += 3) p.ret(x, 0, 1, p.h, SAIA_ESCURA); for (let x = 2; x < p.w; x += 6) p.ret(x, 0, 1, p.h, SAIA_CLARA); p.ret(0, p.h - 2, p.w, 1, SAIA_CLARA); p.ret(0, p.h - 1, p.w, 1, SAIA_ESCURA); } });

  // ---- braços: manga da túnica até o punho (xale cobre o ombro), mão de pele
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 19.6, 2], cor: TUNICA, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') { p.preencher(PELE); return; } p.ret(0, p.h - 4, p.w, 4, PELE); p.ret(0, p.h - 5, p.w, 1, TUNICA_SOMBRA); } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const ombro = { nome: 'xale_ombro_dir', grupo: 'braco_dir', de: [3.6, 19.2, -2.4], ate: [8.4, 24.2, 2.4], cor: XALE, ocultar: ['up'],
    pintar: (p, face) => { if (face === 'down') return; franjaXale(p); p.ret(0, 0, p.w, 1, XALE_ESCURO); } };
  cubo(m, ombro); cubo(m, espelhar(ombro, 'xale_ombro_esq', 'braco_esq'));

  // ---- pernas por dentro da saia: canela escura, sandália de tiras com sola de couro
  const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [0.3, 1.4, -1.7], ate: [3.7, 12, 1.7], cor: SAIA_ESCURA, ocultar: ['up'], ruido: 0 };
  cubo(m, perna); cubo(m, espelhar(perna, 'perna_esq', 'perna_esq'));
  const pe = { nome: 'pe_dir', grupo: 'perna_dir', de: [-0.1, 0.6, -2.7], ate: [4.1, 1.8, 2.2], cor: PELE, ocultar: ['down'],
    faces: {
      up: { pintar: (p) => { p.ret(0, 1, p.w, 1, TIRA); p.ret(Math.round(p.w / 2) - 1, 1, 1, p.h - 3, TIRA); p.ret(0, p.h - 2, p.w, 1, TIRA); } },
      north: { pintar: (p) => { p.ret(0, 0, p.w, 1, TIRA); } }, east: { pintar: (p) => { p.ret(1, 0, 1, p.h, TIRA); p.ret(p.w - 2, 0, 1, p.h, TIRA); } }, west: { pintar: (p) => { p.ret(1, 0, 1, p.h, TIRA); p.ret(p.w - 2, 0, 1, p.h, TIRA); } },
    } };
  cubo(m, pe); cubo(m, espelhar(pe, 'pe_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.3, 0, -2.9], ate: [4.3, 0.6, 2.4], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#3a2416', sobrancelha: '#3a3a3a', labio: '#7a3a3a', bochecha: '#d9937a' }, EXPRESSOES);
  pintarRugas(rosto, PELE);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
