'use strict';
// Thundurus (#642, Forma Avatar/Incarnate) — gênio musculoso azul sentado numa nuvem cinza-clara: tronco
// largo com manchas roxas, juba branca espetada atrás da cabeça, máscara branca em estrela (sobrancelhas e
// bigode), olhos laranja, chifre roxo na testa; braços fortes (o direito segura a cauda, o esquerdo apoia
// na nuvem); a cauda é uma corrente roxa de bolas cinza-chumbo com espinhos que atravessa o peito em
// diagonal, com um ramo de bolas menores. Referência: arte oficial #642 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const AZUL = '#62acd9';
const AZUL_ESC = '#3f86b8';
const AZUL_CLARO = '#8ccaee';
const ROXO = '#5b4596';
const ROXO_ESC = '#3d2d6e';
const BRANCO = '#f4f6fa';
const BRANCO_SOMBRA = '#c9d0dc';
const NUVEM = '#e4e4ec';
const NUVEM_ESC = '#a9a9bc';
const BOLA = '#3f3f47';
const BOLA_CLARA = '#5a5a64';
const LARANJA = '#f0a028';

function bola(m, nome, g, c, r) {
  elipsoide(m, { nome, grupo: g, centro: c, raios: [r, r, r], passo: Math.max(0.7, r / 3), cor: BOLA, cor_topo: BOLA_CLARA });
  // espinhos: para fora em duas direções
  for (const [dx, dy, dz, k] of [[0.2, 1, -0.3, 'a'], [-0.7, -0.3, -0.7, 'b'], [0.9, -0.2, 0.3, 'c']]) {
    const n = Math.hypot(dx, dy, dz);
    F.ponta(m, { nome: nome + '_esp_' + k, grupo: g, a: [c[0] + dx / n * r * 0.7, c[1] + dy / n * r * 0.7, c[2] + dz / n * r * 0.7],
      b: [c[0] + dx / n * r * 1.7, c[1] + dy / n * r * 1.7, c[2] + dz / n * r * 1.7], r0: r * 0.55, r1: 0.15, n: 2, cor: '#2e2e35', esp: 1 });
  }
}

function montar() {
  const m = P.criar('thundurus', { semente: 642 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 9, 0], 'raiz');
  grupo(m, 'nuvem', [0, 0, 0], 'raiz');
  grupo(m, 'cabeca', [0, 21, -0.5], 'corpo');
  grupo(m, 'braco_dir', [7, 19, 0], 'corpo');
  grupo(m, 'braco_esq', [-7, 19, 0], 'corpo');
  grupo(m, 'cauda', [-7, 8.5, -3.5], 'corpo');

  // Nuvem: bolotas cinza-claras e um fiapo embaixo.
  for (const [c, r, i] of [[[0, 5.2, 0.5], [9.2, 3.8, 7.2], 0], [[-5.6, 6.4, -1.8], [5.0, 3.4, 4.8], 1], [[5.6, 6.8, 1.4], [5.2, 3.4, 5.0], 2], [[0.6, 7.6, 3.8], [6.2, 3.0, 4.6], 3], [[1, 6.2, -4.4], [5.4, 2.8, 3.6], 4]]) {
    elipsoide(m, { nome: 'nuvem_' + i, grupo: 'nuvem', centro: c, raios: r, chao: 0.8, passo: 1.0, cor: NUVEM_ESC, cor_topo: NUVEM });
  }
  F.tubo(m, { nome: 'fiapo', grupo: 'nuvem', pts: [[0.5, 2.6, 0.5, 3.0], [-0.6, 1.8, 1.8, 2.0], [0.8, 1.4, 2.8, 1.0]], cor: NUVEM_ESC, esp: 1 });

  // Tronco musculoso com manchas roxas.
  const manchas = [[-3.2, 16.5, -4], [3.6, 13.5, -4.2], [5.2, 17, 2], [-5.4, 12.5, 2.5], [1, 11.5, -4.6], [-2, 18.5, 4]];
  const roxo = (x, y, z) => { for (const [a, b, c] of manchas) if (Math.hypot(x - a, y - b, z - c) < 1.35) return ROXO; return null; };
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 14.8, 0], raios: [5.4, 6.2, 4.4], chao: 9.0, passo: 0.9, cor: AZUL_ESC, cor_topo: AZUL, mundo: roxo });
  // peitorais
  for (const s of [1, -1]) elipsoide(m, { nome: 'peitoral_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', centro: [s * 2.8, 17.4, -2.6], raios: [3.0, 2.4, 2.4], passo: 0.8, cor: AZUL, cor_topo: AZUL_CLARO });

  // Braços: ombro largo, bíceps; o direito dobra para segurar a cauda, o esquerdo desce até a nuvem.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    elipsoide(m, { nome: 'ombro_' + g, grupo: g, centro: [s * 6.4, 19, 0], raios: [2.8, 2.8, 2.8], passo: 0.9, cor: AZUL_ESC, cor_topo: AZUL, mundo: (x, y, z) => (Math.hypot(x - s * 8.4, y - 19.6, z + 0.5) < 1.0 ? ROXO : null) });
    elipsoide(m, { nome: 'biceps_' + g, grupo: g, centro: [s * 7.6, 15.6, 0], raios: [2.2, 3.0, 2.2], passo: 0.9, cor: AZUL_ESC, cor_topo: AZUL });
  }
  F.tubo(m, { nome: 'antebraco_dir', grupo: 'braco_dir', pts: [[8.4, 13.4, -0.4, 3.4], [7.4, 14.4, -3.8, 3.0], [5.0, 15.6, -6.0, 2.8]], cor: AZUL, esp: 1 });
  elipsoide(m, { nome: 'punho_dir', grupo: 'braco_dir', centro: [4.2, 15.8, -6.6], raios: [1.9, 1.8, 1.9], camadas: 4, cor: AZUL_ESC, cor_topo: AZUL });
  F.tubo(m, { nome: 'antebraco_esq', grupo: 'braco_esq', pts: [[-8.6, 13.2, 0, 3.2], [-9.2, 10.6, -1.0, 2.8], [-9.0, 9.0, -1.6, 2.6]], cor: AZUL, esp: 1 });
  elipsoide(m, { nome: 'punho_esq', grupo: 'braco_esq', centro: [-9.0, 8.6, -1.8], raios: [1.9, 1.6, 1.9], camadas: 4, cor: AZUL_ESC, cor_topo: AZUL });

  // Cabeça.
  const cab = 'cabeca';
  const C = [0, 24.6, -0.8];
  elipsoide(m, { nome: 'cabeca', grupo: cab, centro: C, raios: [4.0, 4.2, 3.8], passo: 0.8, cor: AZUL_ESC, cor_topo: AZUL });
  const fz = C[2] - 3.8;
  // olhos laranja com pupila escura
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, de: [s * 1.7 - 1.0, 24.6, fz - 0.3], ate: [s * 1.7 + 1.0, 26.0, fz + 1.0], cor: LARANJA, escala: 6, ruido: 0, semBorda: true,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w * (s > 0 ? 0.35 : 0.65), p.h * 0.55, p.w * 0.17, p.h * 0.3, '#3a2410'); p.ret(0, 0, p.w, 1, '#2a2a30'); } } } });
  // Máscara em estrela branca: sobrancelhas que sobem para fora, bigode que desce para fora, ponta central.
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    F.ponta(m, { nome: 'sobrancelha_' + l, grupo: cab, a: [s * 0.6, 26.0, fz - 0.4], b: [s * 5.6, 29.4, fz + 1.4], r0: 1.6, r1: 0.3, n: 2, cor: BRANCO, esp: 0.8 });
    F.ponta(m, { nome: 'bigode_' + l, grupo: cab, a: [s * 0.6, 23.4, fz - 0.6], b: [s * 6.0, 20.6, fz + 1.0], r0: 2.0, r1: 0.3, n: 2, cor: BRANCO, esp: 0.8 });
  }
  F.ponta(m, { nome: 'barba', grupo: cab, a: [0, 23.6, fz - 0.6], b: [0, 19.6, fz - 0.2], r0: 2.4, r1: 0.4, n: 2, cor: BRANCO, esp: 0.8 });
  cubo(m, { nome: 'nariz', grupo: cab, de: [-0.8, 23.4, fz - 1.4], ate: [0.8, 25.0, fz - 0.2], cor: AZUL_CLARO });
  cubo(m, { nome: 'boca', grupo: cab, de: [-1.2, 22.0, fz - 1.0], ate: [1.2, 22.8, fz - 0.4], cor: '#26304a' });
  // Chifre roxo na testa, curvando para trás.
  F.ponta(m, { nome: 'chifre', grupo: cab, a: [0, 27.8, -3.4], b: [0, 31.6, -2.6], r0: 1.8, r1: 0.3, n: 3, cor: ROXO, curva: [0, 0, 1.6] });
  elipsoide(m, { nome: 'juba_base', grupo: cab, centro: [0, 27.2, 1.6], raios: [5.0, 3.6, 2.6], passo: 0.8, cor: '#e6eaf2', cor_topo: BRANCO });
  // Juba branca espetada atrás da cabeça.
  [[-4.6, 31.0, 2.6], [-2.4, 33.6, 2.0], [0, 34.6, 1.6], [2.4, 33.6, 2.0], [4.6, 31.0, 2.6], [-6.0, 27.6, 2.4], [6.0, 27.6, 2.4]].forEach(([x, y, z], i) =>
    F.ponta(m, { nome: 'juba_' + i, grupo: cab, a: [x * 0.55, 26.0, 1.4], b: [x, y, z], r0: 3.6, r1: 0.5, n: 2, cor: i % 2 ? '#e6eaf2' : BRANCO, esp: 0.55 }));

  // Cauda: corrente de bolas cravejadas, cruzando o peito em diagonal; ramo de bolas menores.
  const grandes = [[[-7.0, 8.6, -4.0], 2.6], [[-4.2, 13.0, -6.8], 2.4], [[0.4, 17.4, -7.4], 2.2], [[5.8, 21.2, -6.0], 2.0], [[10.4, 24.2, -3.4], 1.7]];
  const ramo = [[[3.8, 14.4, -8.2], 1.3], [[6.4, 11.8, -7.8], 1.2], [[8.6, 9.6, -7.0], 1.1]];
  const pts = grandes.map(([c]) => [...c, 1.0]);
  F.tubo(m, { nome: 'cauda_haste', grupo: 'cauda', pts, cor: ROXO_ESC, esp: 1 });
  F.tubo(m, { nome: 'cauda_ramo', grupo: 'cauda', pts: [[0.4, 17.4, -7.4, 0.7], ...ramo.map(([c]) => [...c, 0.7])], cor: ROXO_ESC, esp: 1 });
  grandes.forEach(([c, r], i) => bola(m, 'bola_' + i, 'cauda', c, r));
  ramo.forEach(([c, r], i) => bola(m, 'bolinha_' + i, 'cauda', c, r));

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
