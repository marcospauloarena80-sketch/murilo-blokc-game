'use strict';
// Kyurem Negro (#646, fusão com Zekrom) — dragão de pé, ereto e agachado nas pernas: corpo cinza-claro
// (quase gelo) com placas de armadura negras por cima — costas, ombros, lados das coxas e a cauda; peito e
// ventre cinza-claros. Cabeça cinza com crista preta e poucos cristais grandes de gelo azul-pálido atrás, a marca amarela
// no olho e maxilar claro; pescoço negro com espinhos de gelo; estilhaços de gelo nos ombros; braço
// direito todo de gelo (antebraço grande, garras de gelo) e o esquerdo cinza com armadura negra; asa
// esquerda de Zekrom (dedos negros) e a direita de gelo; pernas cinza-claras com garras de gelo; cauda
// negra grossa com o tambor-gerador de Zekrom e ponta afiada. Referência: arte oficial Kyurem Negro (só
// olhada). Geometria própria (antes era kyurem.js com { negro: true }, deitado e escuro demais); o
// esqueleto ereto segue kyurem_white.js, que é a fusão-espelho. Usa asa() e gerador() de zekrom.js.
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const Z = require('./zekrom');
const { cubo, grupo, elipsoide } = P;

const CLARO = '#c6c9d0';
const CLARO_CL = '#dcdee4';
const CINZA = '#9a9ea8';
const NEGRO = '#2e3036';
const NEGRO_CL = '#474a52';
const GELO = '#b6dcec';
const GELO_CL = '#d8f0f8';
const GELO_ESC = '#86b4cc';
const AMARELO = '#f4c82a';
const OLHO = '#f0a01e';
const PRETO = '#1c1c24';

function A4crista(m) {
  F.ponta(m, { nome: 'crista_negra', grupo: 'cabeca', a: [0, 34.4, -7.6], b: [0, 38.6, -3.4], r0: 2.2, r1: 0.4, n: 3, esp: 0.5, cor: NEGRO });
  [[0, 9.0, -4.6, 0], [2.2, 7.4, -4.0, 26], [-2.2, 7.4, -4.0, -26]].forEach(([x, h, z, inc], i) =>
    F.ponta(m, { nome: 'coroa_' + i, grupo: 'cabeca', a: [x, 33.8, z], b: [x + inc * 0.12, 33.8 + h, z + 2.4], r0: 3.4, r1: 0.4, n: 3, esp: 0.55, cor: i ? GELO : GELO_CL }));
}

function montar() {
  const m = P.criar('kyurem_black', { semente: 6462 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 1], 'raiz');
  grupo(m, 'pescoco', [0, 24, -1], 'corpo');
  grupo(m, 'cabeca', [0, 31, -5], 'pescoco');
  grupo(m, 'braco_dir', [6.0, 22, -1.6], 'corpo');
  grupo(m, 'braco_esq', [-6.0, 22, -1.6], 'corpo');
  grupo(m, 'asa_dir', [3.4, 24, 3.6], 'corpo');
  grupo(m, 'asa_esq', [-3.4, 24, 3.6], 'corpo');
  grupo(m, 'perna_dir', [4.6, 12, 2.0], 'corpo');
  grupo(m, 'perna_esq', [-4.6, 12, 2.0], 'corpo');
  grupo(m, 'cauda', [0, 13, 6], 'corpo');

  // Tronco cinza-claro; armadura negra nas costas e nos lados altos (ombros); peito/ventre claros.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17.6, 1.2], raios: [5.6, 7.2, 5.2], passo: 1.0, cor: CINZA, cor_topo: CLARO_CL, escala: 2,
    mundo: (x, y, z) => {
      if (z > 2.2 || (Math.abs(x) > 3.6 && y > 19)) return NEGRO;
      if (z < -1 && Math.abs(Math.abs(x) - (y - 12) * 0.32) < 0.35 && y < 21) return NEGRO_CL; // vincos diagonais das placas do ventre
      return null;
    } });
  // Pescoço negro com espinhos de gelo na nuca.
  F.tubo(m, { nome: 'pescoco', grupo: 'pescoco', esp: 1, pts: [[0, 23.0, -0.8, 4.4], [0, 27.4, -2.8, 3.6], [0, 31.0, -4.6, 3.0]], cor: NEGRO });
  for (let i = 0; i < 3; i++) F.ponta(m, { nome: 'nuca_gelo_' + i, grupo: 'pescoco', a: [0, 24.6 + i * 2.2, 0.2 - i * 1.2], b: [0, 26.4 + i * 2.4, 3.0 - i * 1.0], r0: 1.4, r1: 0.25, n: 2, esp: 0.6, cor: i % 2 ? GELO : GELO_CL });

  // Cabeça cinza: focinho, maxilar claro, olho com marca amarela, crista preta e cristais de gelo.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 32.6, -6.0], raios: [2.8, 2.6, 3.4], camadas: 5, cor: CINZA, cor_topo: CLARO });
  F.ponta(m, { nome: 'focinho', grupo: 'cabeca', a: [0, 32.6, -8.6], b: [0, 32.0, -12.4], r0: 2.8, r1: 1.2, n: 3, cor: CINZA });
  cubo(m, { nome: 'maxilar', grupo: 'cabeca', de: [-1.6, 30.0, -11.6], ate: [1.6, 31.4, -6.4], cor: CLARO, rot: [-6, 0, 0], origem: [0, 30.8, -9], faces: { up: { cor: '#a03a46' } } });
  for (const s of [1, -1]) {
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [2.3 * s - 0.5, 32.0, -9.4], ate: [2.3 * s + 0.5, 34.2, -6.6], cor: AMARELO, escala: 6, semBorda: true, rot: [0, 25 * s, 0], origem: [2.3 * s, 33, -8],
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { p.preencher(AMARELO); P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.3, p.h * 0.22, PRETO); P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.18, p.h * 0.14, OLHO); } } } });
  }
  // crista preta no alto da cabeça e poucos cristais de gelo grandes atrás dela
  A4crista(m);

  // Ombros: armadura negra com estilhaços de gelo.
  for (const s of [1, -1]) {
    elipsoide(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', centro: [5.0 * s, 22.6, -0.6], raios: [2.6, 2.4, 2.8], camadas: 4, cor: NEGRO, cor_topo: NEGRO_CL });
    for (let i = 0; i < 2; i++) F.ponta(m, { nome: `ombro_gelo_${s > 0 ? 'dir' : 'esq'}_${i}`, grupo: 'corpo', a: [5.4 * s, 23.6 - i * 1.2, -1.6 + i * 2.4], b: [(8.6 + i) * s, 27.4 - i * 1.4, -0.6 + i * 3.4], r0: 1.8, r1: 0.3, n: 2, esp: 0.7, cor: i ? GELO : GELO_CL });
  }
  // Braço direito de gelo (antebraço grande, garras longas); esquerdo cinza com armadura negra.
  F.tubo(m, { nome: 'braco_dir_sup', grupo: 'braco_dir', esp: 1, pts: [[6.0, 22.0, -1.2, 3.0], [7.8, 17.6, -3.4, 3.0]], cor: GELO });
  F.tubo(m, { nome: 'braco_dir_ante', grupo: 'braco_dir', esp: 1, pts: [[7.8, 17.6, -3.4, 3.8], [8.4, 13.0, -6.4, 3.4]], cor: GELO_CL, pintar: (p) => p.linhaV(Math.round(p.w / 2), 0, p.h - 1, GELO_ESC) });
  for (const dx of [-1.0, 0, 1.0]) F.ponta(m, { nome: `braco_dir_garra_${dx}`, grupo: 'braco_dir', a: [8.4 + dx, 12.2, -6.8], b: [8.4 + dx * 1.6, 9.2, -8.4], r0: 1.0, r1: 0.2, n: 2, cor: GELO_CL });
  F.ponta(m, { nome: 'braco_dir_estilhaco', grupo: 'braco_dir', a: [8.4, 16.0, -3.6], b: [10.6, 18.4, -1.6], r0: 1.4, r1: 0.2, n: 2, cor: GELO });
  F.tubo(m, { nome: 'braco_esq_sup', grupo: 'braco_esq', esp: 1, pts: [[-6.0, 22.0, -1.2, 2.8], [-7.4, 18.0, -3.4, 2.6]], cor: NEGRO });
  F.tubo(m, { nome: 'braco_esq_ante', grupo: 'braco_esq', esp: 1, pts: [[-7.4, 18.0, -3.4, 2.6], [-7.8, 14.4, -6.0, 2.4]], cor: CLARO });
  for (const dx of [-0.8, 0, 0.8]) F.ponta(m, { nome: `braco_esq_garra_${dx}`, grupo: 'braco_esq', a: [-7.8 + dx, 13.8, -6.4], b: [-7.8 + dx * 1.6, 11.6, -7.6], r0: 0.8, r1: 0.2, n: 2, cor: GELO });

  // Asas: esquerda de Zekrom (dedos negros), direita de gelo em bloco com espetos.
  Z.asa(m, 'asa_esq', -1, [-3.4, 24, 4.0], NEGRO, NEGRO_CL, 0.95);
  F.tubo(m, { nome: 'asa_gelo', grupo: 'asa_dir', esp: 0.7, pts: [[3.6, 23.6, 3.4, 3.4], [6.2, 27.6, 5.6, 4.4], [8.4, 31.4, 7.8, 4.2]], cor: GELO, pintar: (p) => p.linhaV(Math.round(p.w / 2), 0, p.h - 1, GELO_ESC) });
  F.ponta(m, { nome: 'asa_gelo_espinho', grupo: 'asa_dir', a: [5.6, 27.4, 4.8], b: [9.4, 28.6, 2.0], r0: 1.4, r1: 0.2, n: 2, cor: GELO_ESC });
  F.ponta(m, { nome: 'asa_gelo_ponta', grupo: 'asa_dir', a: [8.4, 31.0, 7.6], b: [9.4, 36.4, 9.4], r0: 2.6, r1: 0.3, n: 2, esp: 0.7, cor: GELO_CL });

  // Pernas agachadas: coxa clara com placa negra do lado de fora, canela clara, garras de gelo.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [4.8 * s, 11.2, 2.0], raios: [3.2, 4.4, 4.2], passo: 1.0, cor: CINZA, cor_topo: CLARO,
      mundo: (x, y, z) => (x * s > 5.4 || z > 4.4 ? NEGRO : null) });
    F.tubo(m, { nome: g + '_canela', grupo: g, esp: 1, pts: [[5.0 * s, 8.6, 0.8, 3.0], [5.2 * s, 4.6, 3.2, 2.6], [5.2 * s, 1.4, 1.8, 2.4]], cor: CLARO });
    cubo(m, { nome: g + '_pe', grupo: g, de: [5.2 * s - 1.8, 0, -1.8], ate: [5.2 * s + 1.8, 1.6, 2.8], cor: CINZA });
    for (const dx of [-1.1, 0, 1.1]) F.ponta(m, { nome: `${g}_garra_${dx}`, grupo: g, a: [5.2 * s + dx, 0.8, -1.6], b: [5.2 * s + dx * 1.4, 0.3, -3.8], r0: 0.9, r1: 0.25, n: 2, cor: GELO_CL });
    F.ponta(m, { nome: g + '_esporao', grupo: g, a: [5.2 * s, 2.0, 2.8], b: [5.2 * s, 4.6, 5.4], r0: 1.2, r1: 0.3, n: 2, cor: GELO });
  }

  // Cauda negra: base grossa, tambor-gerador de Zekrom e ponta afiada com aletas.
  F.tubo(m, { nome: 'cauda_base', grupo: 'cauda', esp: 1, pts: [[0, 14.0, 5.0, 5.0], [0, 11.6, 9.0, 4.4], [0, 10.6, 11.0, 4.0]], cor: NEGRO,
    pintar: (p) => p.ret(0, Math.round(p.h / 2), p.w, 1, CINZA) });
  Z.gerador(m, 'cauda', [0, 10.4, 14.2], 4.4, 2.6, { cor: NEGRO, corClara: NEGRO_CL, brilho: '#8fd4ff' });
  F.tubo(m, { nome: 'cauda_ponta', grupo: 'cauda', esp: 1, pts: [[0, 10.2, 17.4, 3.4], [0, 9.6, 21.4, 2.6], [0, 9.0, 25.0, 1.6], [0, 8.6, 28.4, 0.4]], cor: (i) => (i % 2 ? NEGRO_CL : NEGRO) });
  for (const s of [1, -1]) F.ponta(m, { nome: 'cauda_aleta_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cauda', a: [s * 1.2, 9.8, 21.0], b: [s * 3.6, 9.4, 24.4], r0: 1.2, r1: 0.2, n: 2, cor: NEGRO });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 18, voa: true,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  return m;
}
module.exports = { montar };
