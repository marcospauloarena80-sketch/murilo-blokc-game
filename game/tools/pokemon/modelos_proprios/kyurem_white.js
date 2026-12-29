'use strict';
// Kyurem Branco (#646, fusão com Reshiram) — dragão cinza de pé com armadura de gelo azul-clara: cabeça
// azul-gelo com cristas de gelo espetadas, olho amarelo e uma faixa amarela na testa, maxilar cinza; juba
// branca longa (herança de Reshiram) voando para trás; pescoço e peito brancos com penas em ponta;
// ombreiras grandes de gelo angulosas; braços cinza com antebraços e garras de gelo; asas de penas brancas
// varridas para trás; coxas cinza, canelas e garras de gelo; cauda cinza grossa com a turbina de anéis
// escuros no meio e uma chama de penas brancas até a ponta. Referência: arte oficial #646 Branco (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const D = require('./lib/a4_dragao');
const { cubo, grupo, elipsoide } = P;

const CINZA = '#8f949e';
const CINZA_CL = '#aab0ba';
const CINZA_ESC = '#686c76';
const GELO = '#b6dcec';
const GELO_CL = '#d6eef6';
const GELO_ESC = '#86b4cc';
const BRANCO = '#f6f6fa';
const BRANCO_SOMBRA = '#d6d8e2';
const AMARELO = '#f4c82a';
const OLHO = '#f0a01e';
const ANEL = '#55596a';
const PRETO = '#1c1c24';

function montar() {
  const m = P.criar('kyurem_white', { semente: 6461 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 1], 'raiz');
  grupo(m, 'pescoco', [0, 24, -1], 'corpo');
  grupo(m, 'cabeca', [0, 31, -5], 'pescoco');
  grupo(m, 'braco_dir', [6.0, 22, -1.6], 'corpo');
  grupo(m, 'braco_esq', [-6.0, 22, -1.6], 'corpo');
  grupo(m, 'asa_dir', [3.2, 24, 3.6], 'corpo');
  grupo(m, 'asa_esq', [-3.2, 24, 3.6], 'corpo');
  grupo(m, 'perna_dir', [4.6, 12, 2.0], 'corpo');
  grupo(m, 'perna_esq', [-4.6, 12, 2.0], 'corpo');
  grupo(m, 'cauda', [0, 13, 6], 'corpo');

  // Tronco cinza com o peito branco de penas.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17.6, 1.2], raios: [5.6, 7.2, 5.2], passo: 1.0, cor: CINZA_ESC, cor_topo: CINZA_CL, escala: 2,
    mundo: (x, y, z) => (z < -1.5 && y > 17 && Math.abs(x) < 3.4 + (y - 17) * 0.3 ? BRANCO : null) });
  for (let i = 0; i < 7; i++) {
    const a = (-60 + i * 20) * Math.PI / 180, bx = Math.sin(a) * 3.4, bz = -1.6 - Math.cos(a) * 4.0;
    F.ponta(m, { nome: 'peito_pena_' + i, grupo: 'corpo', a: [bx, 19.6, bz], b: [bx * 1.2, 15.4, bz - 1.6], r0: 2.0, r1: 0.3, n: 2, esp: 0.5, cor: i % 2 ? BRANCO : BRANCO_SOMBRA });
  }
  // Pescoço branco.
  F.tubo(m, { nome: 'pescoco', grupo: 'pescoco', esp: 1, pts: [[0, 23.0, -0.8, 4.6], [0, 27.4, -2.8, 3.8], [0, 31.0, -4.6, 3.2]], cor: BRANCO });

  // Cabeça azul-gelo: focinho, maxilar cinza, olho amarelo, faixa amarela, cristas de gelo.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 32.6, -6.0], raios: [2.8, 2.6, 3.4], camadas: 5, cor: GELO_ESC, cor_topo: GELO });
  F.ponta(m, { nome: 'focinho', grupo: 'cabeca', a: [0, 32.6, -8.6], b: [0, 32.0, -12.4], r0: 2.8, r1: 1.2, n: 3, cor: GELO });
  cubo(m, { nome: 'maxilar', grupo: 'cabeca', de: [-1.6, 30.0, -11.6], ate: [1.6, 31.4, -6.4], cor: CINZA, rot: [-6, 0, 0], origem: [0, 30.8, -9], faces: { up: { cor: '#a03a46' } } });
  for (const s of [1, -1]) {
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [2.3 * s - 0.5, 32.2, -9.0], ate: [2.3 * s + 0.5, 33.8, -7.0], cor: GELO, escala: 6, semBorda: true, rot: [0, 25 * s, 0], origem: [2.3 * s, 33, -8],
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.48, p.h * 0.4, PRETO); P.elipse(p, p.w / 2, p.h * 0.52, p.w * 0.36, p.h * 0.28, OLHO); P.elipse(p, p.w / 2, p.h * 0.52, p.w * 0.1, p.h * 0.22, PRETO); } } } });
  }
  // faixa amarela subindo na testa até a crista.
  cubo(m, { nome: 'faixa', grupo: 'cabeca', de: [-0.7, 33.2, -9.2], ate: [0.7, 35.0, -7.4], cor: AMARELO, rot: [-30, 0, 0], origem: [0, 34.1, -8.3] });
  [[0, 6.0, -8.0, 0], [1.6, 4.6, -6.0, 18], [-1.6, 4.6, -6.0, -18], [0.8, 4.0, -4.0, 8], [-0.8, 4.0, -4.0, -8]].forEach(([x, h, z, inc], i) =>
    F.ponta(m, { nome: 'crista_' + i, grupo: 'cabeca', a: [x, 34.4, z], b: [x + inc * 0.08, 34.4 + h, z + 2.4], r0: 2.0, r1: 0.3, n: 3, esp: 0.6, cor: i ? GELO : GELO_CL }));
  // Juba branca longa voando para trás.
  [[0, 0, 15, 3.6], [1.8, 1.0, 12, 2.8], [-1.8, 1.0, 12, 2.8], [1.0, -1.6, 10, 2.4], [-1.0, -1.6, 10, 2.4]].forEach(([x, dy, L, w], i) =>
    F.tubo(m, { nome: 'juba_' + i, grupo: 'cabeca', esp: 0.5, pts: [[x, 34.2 + dy * 0.3, -5.0, w], [x * 1.4, 36.0 + dy, -1.0, w * 0.85], [x * 1.9, 37.0 + dy, -5 + L * 0.7, w * 0.6], [x * 2.2, 38.6 + dy, -5 + L, 0.6]],
      cor: i ? BRANCO_SOMBRA : BRANCO }));

  // Ombreiras de gelo angulosas.
  for (const s of [1, -1]) {
    cubo(m, { nome: s > 0 ? 'ombreira_dir' : 'ombreira_esq', grupo: 'corpo', de: [4.4 * s - 2.4, 21.0, -3.6], ate: [4.4 * s + 2.4, 26.4, 2.4], cor: GELO, rot: [12, 0, -20 * s], origem: [4.4 * s, 23.6, -0.6],
      faces: { up: { cor: GELO_CL }, north: { cor: GELO_CL }, down: { cor: GELO_ESC } } });
    F.ponta(m, { nome: s > 0 ? 'ombreira_ponta_dir' : 'ombreira_ponta_esq', grupo: 'corpo', a: [6.0 * s, 25.4, -0.4], b: [9.6 * s, 27.6, 1.6], r0: 2.6, r1: 0.4, n: 2, esp: 0.6, cor: GELO_CL });
  }
  // Braços: cinza em cima, antebraço e garras de gelo.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g + '_sup', grupo: g, esp: 1, pts: [[6.0 * s, 22.0, -1.2, 2.8], [7.4 * s, 18.0, -3.4, 2.6]], cor: CINZA });
    F.tubo(m, { nome: g + '_ante', grupo: g, esp: 1, pts: [[7.4 * s, 18.0, -3.4, 3.0], [7.8 * s, 14.4, -6.0, 2.8]], cor: GELO });
    for (const dx of [-0.8, 0, 0.8]) F.ponta(m, { nome: `${g}_garra_${dx}`, grupo: g, a: [7.8 * s + dx, 13.8, -6.4], b: [7.8 * s + dx * 1.6, 11.6, -7.6], r0: 0.8, r1: 0.2, n: 2, cor: GELO_CL });
  }

  // Asas de penas brancas varridas para trás.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    D.asaPenas(m, { nome: g, grupo: g, base: [3.2 * s, 24, 3.6], rot: [0, -55, 0], s, dir: [0.9, 0.42], comp: 15, larg: 2.2, penas: 6, incl: 0.9,
      compPena: (t) => 3 + 6 * t, cor: BRANCO, corPena: BRANCO, corPonta: BRANCO_SOMBRA, esp: 0.9 });
  }

  // Pernas: coxa cinza, canela de gelo, garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [4.8 * s, 11.2, 2.0], raios: [3.2, 4.4, 4.0], passo: 1.0, cor: CINZA_ESC, cor_topo: CINZA });
    F.tubo(m, { nome: g + '_canela', grupo: g, esp: 1, pts: [[5.0 * s, 8.6, 0.8, 3.0], [5.2 * s, 4.6, 3.2, 2.6], [5.2 * s, 1.4, 1.8, 2.4]], cor: GELO });
    cubo(m, { nome: g + '_pe', grupo: g, de: [5.2 * s - 1.8, 0, -1.8], ate: [5.2 * s + 1.8, 1.6, 2.8], cor: GELO_ESC });
    for (const dx of [-1.1, 0, 1.1]) F.ponta(m, { nome: `${g}_garra_${dx}`, grupo: g, a: [5.2 * s + dx, 0.8, -1.6], b: [5.2 * s + dx * 1.4, 0.3, -3.8], r0: 0.9, r1: 0.25, n: 2, cor: GELO_CL });
    F.ponta(m, { nome: g + '_esporao', grupo: g, a: [5.2 * s, 2.0, 2.8], b: [5.2 * s, 4.6, 5.4], r0: 1.2, r1: 0.3, n: 2, cor: GELO_CL });
  }

  // Cauda: base cinza grossa, turbina de anéis escuros e chama de penas brancas até a ponta.
  F.tubo(m, { nome: 'cauda_base', grupo: 'cauda', esp: 1, pts: [[0, 14.0, 5.0, 5.0], [0, 11.4, 9.0, 4.2], [0, 10.4, 11.0, 4.0]], cor: CINZA });
  D.turbina(m, { nome: 'turbina', grupo: 'cauda', centro: [0, 10.2, 0], z0: 10.6, z1: 19.0, raio: 3.8, cor: CINZA_CL, corAnel: ANEL, borda: CINZA,
    aneis: [[12.4, 13.4], [14.6, 15.0], [16.2, 17.2]], tampa: CINZA_ESC,
    pintarTras: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.45, p.h * 0.45, ANEL); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.25, p.h * 0.25, CINZA_CL); } });
  F.tubo(m, { nome: 'cauda_ponta', grupo: 'cauda', esp: 0.7, pts: [[0, 10.4, 18.6, 3.6], [0, 11.0, 23.0, 3.2], [0, 12.4, 27.4, 2.4], [0, 14.4, 31.0, 1.2]], cor: (i) => (i ? BRANCO : BRANCO_SOMBRA) });
  for (let i = 0; i < 6; i++) {
    const z = 19.6 + i * 2.0, y = 11.4 + i * 0.5;
    F.ponta(m, { nome: 'chama_' + i, grupo: 'cauda', a: [0, y + 0.8, z], b: [0, y + 4.6 - i * 0.3, z + 2.8], r0: 2.0, r1: 0.3, n: 2, esp: 0.5, cor: i % 2 ? BRANCO : BRANCO_SOMBRA });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 18,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  return m;
}
module.exports = { montar };
