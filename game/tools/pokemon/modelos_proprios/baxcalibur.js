'use strict';
// Baxcalibur (#998) — dragão de gelo bípede e alto, azul-marinho: corpo em pera que afina num pescoço
// grosso até a cabeça pequena, coberta por um elmo de gelo claro (viseira com o olho amarelo, focinho
// e mandíbula de gelo com dentes); fileira de placas hexagonais de gelo no peito/barriga (a de baixo
// cinza), placas de gelo nos joelhos; bracinhos abertos com garras vermelhas; grande lâmina dorsal de
// gelo (borda clara serrilhada, miolo escuro) erguida nas costas, outra menor atrás; cauda curta e
// pés com garras claras. Mesma família de Frigibax/Arctibax (placas dorsais, mandíbula de gelo).
// Referência: arte oficial #998 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { decal, hexagono } = require('./lib/lote_a1');
const { cubo, grupo, elipsoide } = P;

const AZUL = '#3f5277';
const AZUL_ESC = '#2c3a58';
const AZUL_CL = '#566c98';
const GELO = '#d6f0ff';
const GELO_MED = '#a6d6f2';
const GELO_ESC = '#6f9cbc';
const CINZA = '#a9b2bc';
const MIOLO = '#2b2e38';
const VERMELHO = '#d8442c';
const VERMELHO_ESC = '#9a2a1c';
const AMARELO = '#f4c414';
const GARRA = '#d6dde4';

function montar() {
  const m = P.criar('baxcalibur', { semente: 998 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 0], 'raiz');
  grupo(m, 'cabeca', [0, 29, 0], 'corpo');
  grupo(m, 'braco_dir', [5.6, 20, -1.4], 'corpo');
  grupo(m, 'braco_esq', [-5.6, 20, -1.4], 'corpo');
  grupo(m, 'perna_dir', [5.6, 8, 0.5], 'corpo');
  grupo(m, 'perna_esq', [-5.6, 8, 0.5], 'corpo');
  grupo(m, 'cauda', [0, 8, 6], 'corpo');
  grupo(m, 'lamina', [0, 20, 6], 'corpo');

  // Corpo em pera: barriga larga embaixo, pescoço grosso subindo até a cabeça.
  const tronco = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 13.6, 0.6], raios: [8.4, 9.4, 7.4], chao: 5.0, passo: 1.1, cor: AZUL_ESC, cor_topo: AZUL });
  const pesc = elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 23.4, 0.0], raios: [5.6, 7.6, 5.4], passo: 1.1, cor: AZUL, cor_topo: AZUL_CL });

  // Placas hexagonais de gelo no peito e na barriga (a mais baixa, cinza e mais larga).
  const placas = [[25.6, 28.6, 2.2], [21.0, 25.0, 2.8], [16.4, 20.6, 3.3], [11.6, 15.8, 3.6], [6.6, 11.2, 4.2]];
  placas.forEach(([y0, y1, rx], i) => {
    const e = y1 > 21 ? pesc : tronco;
    decal(m, e, { nome: 'placa_' + i, grupo: 'corpo', x: [-rx, rx], y: [y0, y1], cor: AZUL, saliencia: 0.5, pintar: (p) => hexagono(p, i === 4 ? CINZA : GELO, GELO_ESC) });
  });

  // Cabeça: crânio azul pequeno, elmo de gelo por cima e na frente, focinho e mandíbula de gelo.
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 31.2, 0.4], raios: [3.2, 3.2, 3.8], passo: 1.0, cor: AZUL, cor_topo: AZUL_CL });
  const pintaElmoLado = (fx) => (p) => { // olho amarelo no vão escuro sob a viseira (fx = lado da frente)
    P.elipse(p, p.w * fx, p.h * 0.62, p.w * 0.2, p.h * 0.2, MIOLO);
    P.elipse(p, p.w * fx, p.h * 0.62, p.w * 0.12, p.h * 0.14, AMARELO);
    p.px(Math.round(p.w * fx), Math.round(p.h * 0.62), MIOLO);
  };
  cubo(m, { nome: 'elmo', grupo: 'cabeca', de: [-2.4, 31.4, -4.4], ate: [2.4, 34.4, 1.6], cor: GELO, escala: 4,
    faces: { east: { pintar: pintaElmoLado(0.7) }, west: { pintar: pintaElmoLado(0.3) },
      north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 1, 2, 2, p.h - 3, GELO_MED); p.ret(0, p.h - 2, p.w, 2, GELO_MED); } } } });
  cubo(m, { nome: 'crista_elmo', grupo: 'cabeca', de: [-1.0, 33.4, -1.6], ate: [1.0, 35.2, 5.6], cor: GELO, rot: [-22, 0, 0], origem: [0, 34, 0] });
  // Olhos frontais (vistos de frente no vão entre a viseira e o focinho).
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: s > 0 ? [1.0, 30.6, -4.7] : [-2.9, 30.6, -4.7], ate: s > 0 ? [2.9, 31.8, -3.6] : [-1.0, 31.8, -3.6], cor: MIOLO, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.36, p.h * 0.42, AMARELO); p.px(Math.round(p.w / 2), Math.round(p.h / 2), MIOLO); } } } });
  // Focinho de gelo pontudo e mandíbula de gelo com dentes.
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-2.2, 29.4, -7.0], ate: [2.2, 31.2, -2.4], cor: GELO, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, GELO_ESC); p.ret(Math.round(p.w / 2) - 1, 0, 2, p.h, GELO_MED); } } } });
  cubo(m, { nome: 'nariz', grupo: 'cabeca', de: [-1.1, 30.4, -7.8], ate: [1.1, 31.4, -6.2], cor: GELO, rot: [0, 45, 0], origem: [0, 31, -7.4] });
  cubo(m, { nome: 'mandibula', grupo: 'cabeca', de: [-2.4, 27.2, -6.0], ate: [2.4, 29.4, -1.2], cor: GELO_MED, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(0, 0, p.w, 1, MIOLO); for (let x = 1; x < p.w; x += 3) p.ret(x, 1, 1, 2, GELO); P.linha(p, 0, p.h - 1, Math.round(p.w / 2), p.h - 3, GELO_ESC); P.linha(p, p.w - 1, p.h - 1, Math.round(p.w / 2), p.h - 3, GELO_ESC); } },
      east: { pintar: (p) => p.ret(0, 0, p.w, 1, MIOLO) }, west: { pintar: (p) => p.ret(0, 0, p.w, 1, MIOLO) } } });
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'queixo_dir' : 'queixo_esq', grupo: 'cabeca', de: [s * 2.0 - 0.8, 25.6, -5.6], ate: [s * 2.0 + 0.8, 27.4, -3.6], cor: GELO_MED, rot: [0, 0, s * 20], origem: [s * 2, 27, -4.6] });

  // Braços curtos e abertos, mão com três garras vermelhas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', n = s > 0 ? 'dir' : 'esq';
    F.tubo(m, { nome: 'braco_' + n, grupo: g, esp: 1, pts: [[s * 5.0, 20.0, -1.4, 3.4], [s * 7.8, 18.6, -2.2, 3.0], [s * 10.6, 16.4, -3.2, 2.6], [s * 13.0, 14.6, -4.0, 2.2]], cor: AZUL });
    [[-0.6, 0], [0, 1], [0.7, 2]].forEach(([dz, k]) => F.ponta(m, { nome: `garra_${n}_${k}`, grupo: g, a: [s * 14.0, 14.6, -4.0 + dz * 2], b: [s * (15.6 + k * 0.2), 11.0 + k * 0.4, -4.6 + dz * 2.6], r0: 1.1, r1: 0.4, n: 2, cor: k === 1 ? VERMELHO : VERMELHO_ESC, curva: [s * -0.6, 0, -0.6] }));
  }

  // Pernas: coxa grossa com placa de gelo no joelho, canela e pé com garras claras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq', n = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'coxa_' + n, grupo: g, centro: [s * 5.4, 8.6, 0.2], raios: [3.8, 4.6, 4.4], passo: 1.1, cor: AZUL_ESC, cor_topo: AZUL });
    cubo(m, { nome: 'joelho_' + n, grupo: g, de: [s * 5.4 - 2.0, 7.0, -4.6], ate: [s * 5.4 + 2.0, 10.4, -3.4], cor: GELO, escala: 4, semBorda: true,
      faces: { north: { pintar: (p) => { p.preencher(AZUL_ESC); hexagono(p, GELO, GELO_ESC); } } } });
    cubo(m, { nome: 'canela_' + n, grupo: g, de: [s * 6.2 - 2.4, 1.2, -1.6], ate: [s * 6.2 + 2.4, 5.0, 2.2], cor: AZUL_ESC });
    cubo(m, { nome: 'pe_' + n, grupo: g, de: [s * 6.2 - 2.8, 0, -4.4], ate: [s * 6.2 + 2.8, 1.8, 2.4], cor: AZUL_ESC });
    for (let k = 0; k < 3; k++) F.ponta(m, { nome: `unha_${n}_${k}`, grupo: g, a: [s * 6.2 + (k - 1) * 1.8, 1.0, -4.0], b: [s * 6.2 + (k - 1) * 2.2, 0.5, -6.0], r0: 1.0, r1: 0.35, n: 1, cor: GARRA });
  }

  // Cauda curta e grossa saindo para trás, com ponta de gelo.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.9, pts: [[0, 9.6, 5.6, 5.0], [1.0, 7.4, 10.4, 3.8], [2.6, 5.8, 14.6, 2.6], [4.4, 5.0, 18.4, 1.4], [5.6, 5.0, 20.6, 0.5]], cor: (i) => (i < 2 ? AZUL_ESC : AZUL) });
  F.ponta(m, { nome: 'cauda_espinho', grupo: 'cauda', a: [0.6, 8.8, 10.4], b: [0.6, 11.4, 12.2], r0: 1.6, r1: 0.4, n: 1, cor: GELO_MED });

  // Lâmina dorsal: placa alta de gelo (borda clara, miolo escuro) erguida e inclinada para trás,
  // com borda serrilhada; outra menor atrás dela.
  const pintaLamina = (p) => { p.preencher(GELO); p.ret(Math.round(p.w * 0.22), Math.round(p.h * 0.16), Math.round(p.w * 0.56), Math.round(p.h * 0.6), MIOLO); p.ret(Math.round(p.w * 0.22), Math.round(p.h * 0.16), 1, Math.round(p.h * 0.6), GELO_MED); };
  const incL = { rot: [16, 0, 0], origem: [0, 20, 6] };
  cubo(m, { nome: 'lamina', grupo: 'lamina', de: [-0.8, 18.0, 5.0], ate: [0.8, 35.0, 13.0], cor: GELO, escala: 3, ...incL,
    faces: { east: { pintar: pintaLamina }, west: { pintar: pintaLamina }, north: { cor: GELO_MED }, south: { cor: GELO_MED } } });
  for (let k = 0; k < 5; k++) cubo(m, { nome: 'serra_' + k, grupo: 'lamina', de: [-0.6, 34.2 - k * 3.6, 12.2], ate: [0.6, 35.8 - k * 3.6, 13.8 + (k % 2) * 0.8], cor: GELO, rot: [16 + 45, 0, 0], origem: [0, 35 - k * 3.6, 13] });
  cubo(m, { nome: 'serra_topo', grupo: 'lamina', de: [-0.6, 34.4, 4.8], ate: [0.6, 37.4, 6.6], cor: GELO, ...incL });
  cubo(m, { nome: 'lamina_2', grupo: 'lamina', de: [-0.7, 14.0, 9.0], ate: [0.7, 26.0, 15.0], cor: GELO_MED, escala: 3, rot: [24, 0, 0], origem: [0, 16, 8],
    faces: { east: { pintar: pintaLamina }, west: { pintar: pintaLamina } } });

  // Desmaio: braços recolhidos rente ao corpo (não varam o chão).
  const desmaio = [P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, -50], [1.2, 0, 0, -50]]), P.rot('braco_dir', [[0, 0, 0, 0], [0.8, 0, 0, -30], [1.2, 0, 0, -30]])];
  // Braços: balanço curto no andar e erguidos para os lados no grito (giro em Z, sem afastar do ombro).
  const balanco = [P.rot('braco_dir', [[0, 0, 0, 0], [0.25, -14, 0, 0], [0.75, 14, 0, 0], [1, 0, 0, 0]]), P.rot('braco_esq', [[0, 0, 0, 0], [0.25, 14, 0, 0], [0.75, -14, 0, 0], [1, 0, 0, 0]])];
  const grito = [P.rot('braco_dir', [[0, 0, 0, 0], [0.3, 0, 0, 35], [0.8, 0, 0, 35], [1, 0, 0, 0]]), P.rot('braco_esq', [[0, 0, 0, 0], [0.3, 0, 0, -35], [0.8, 0, 0, -35], [1, 0, 0, 0]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['lamina'],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pernas', passo: 20, extras: { faint: desmaio, ground_walk: balanco, cry: grito },
  });
  return m;
}
module.exports = { montar };
