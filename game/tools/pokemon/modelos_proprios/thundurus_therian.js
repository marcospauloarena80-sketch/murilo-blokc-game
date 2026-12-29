'use strict';
// Thundurus Forma Totem (#642, Therian) — forma animal: corpo esguio e ereto azul-celeste com manchas roxas,
// ventre/quadris e pernas curtas roxas; cabeça de fera com chifre roxo pontudo, olho amarelo, bigodes
// brancos e uma grande crista branca de "penas" varrida para trás; braços abertos com tufos de nuvem
// branca nas mãos e garras roxas; cauda roxa grossa que vira uma corrente de bolas cinza-chumbo
// cravejadas, enrolando atrás. Sem nuvem (voa). Referência: arte oficial #642-therian (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const AZUL = '#6ec1e6';
const AZUL_ESC = '#4a9ccc';
const ROXO = '#5c46a6';
const ROXO_ESC = '#3e2e7a';
const BRANCO = '#f4f6fa';
const BRANCO_SOMBRA = '#cfd5e0';
const BOLA = '#3f3f47';
const BOLA_CLARA = '#5a5a64';

function bola(m, nome, g, c, r) {
  elipsoide(m, { nome, grupo: g, centro: c, raios: [r, r, r], passo: Math.max(0.7, r / 3), cor: BOLA, cor_topo: BOLA_CLARA });
  F.ponta(m, { nome: nome + '_esp', grupo: g, a: [c[0], c[1] + r * 0.7, c[2]], b: [c[0], c[1] + r * 1.8, c[2] + 0.3], r0: r * 0.5, r1: 0.15, n: 2, cor: '#2e2e35', esp: 1 });
}

function montar() {
  const m = P.criar('thundurus_therian', { semente: 6421 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 22, -2], 'corpo');
  grupo(m, 'braco_dir', [4.5, 19, -1], 'corpo');
  grupo(m, 'braco_esq', [-4.5, 19, -1], 'corpo');
  grupo(m, 'perna_dir', [2.4, 6, 0], 'corpo');
  grupo(m, 'perna_esq', [-2.4, 6, 0], 'corpo');
  grupo(m, 'cauda', [0, 8, 3.5], 'corpo');

  const manchas = [[-3, 18.5, -3.3], [3.2, 16, -3.0], [2.5, 20.5, 2.6], [-3.4, 14.5, 2.4], [0.6, 13, -3.6], [-1.8, 21, -2.6]];
  const roxo = (x, y, z) => { for (const [a, b, c] of manchas) if (Math.hypot(x - a, y - b, z - c) < 1.4) return ROXO; return null; };
  // Pernas curtas roxas com pés de três dedos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    cubo(m, { nome: 'coxa_' + g, grupo: g, de: [s * 2.4 - 1.5, 1.8, -1.4], ate: [s * 2.4 + 1.5, 6.6, 1.6], cor: ROXO });
    cubo(m, { nome: 'pe_' + g, grupo: g, de: [s * 2.4 - 1.5, 0, -3.0], ate: [s * 2.4 + 1.5, 1.8, 1.4], cor: ROXO_ESC,
      faces: { north: { pintar: (p) => { p.px(Math.round(p.w / 3), p.h - 1, '#1e1640'); p.px(Math.round(2 * p.w / 3), p.h - 1, '#1e1640'); } } } });
  }
  // Quadris roxos e tronco azul esguio, levemente inclinado para frente.
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 8.6, 0.6], raios: [4.4, 3.6, 3.8], passo: 0.9, cor: ROXO_ESC, cor_topo: ROXO });
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 16, -0.6], raios: [3.8, 6.2, 3.4], passo: 0.9, cor: AZUL_ESC, cor_topo: AZUL,
    mundo: (x, y, z) => (y < 11.6 ? ROXO : roxo(x, y, z)) });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 19.6, -1.6], raios: [4.0, 2.8, 3.0], passo: 0.8, cor: AZUL, mundo: roxo });

  // Braços abertos com tufos de nuvem e garras roxas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: 'braco_' + g, grupo: g, pts: [[s * 3.8, 19.4, -1, 2.6], [s * 6.6, 18.0, -2.4, 2.4], [s * 9.0, 16.6, -3.6, 2.2]], cor: AZUL, esp: 1 });
    for (const [dx, dy, dz, r, i] of [[0, 0, 0, 2.2, 0], [1.4, -1.6, 0.6, 1.8, 1], [0.4, 1.6, 0.8, 1.6, 2], [-0.8, -2.6, 0.2, 1.4, 3]])
      elipsoide(m, { nome: `nuvem_${g}_${i}`, grupo: g, centro: [s * (10.4 + dx), 16.2 + dy, -3.6 + dz], raios: [r, r, r], passo: 0.8, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
    for (let k = 0; k < 3; k++) F.ponta(m, { nome: `garra_${g}_${k}`, grupo: g, a: [s * 10.6, 16.6 + (k - 1) * 1.4, -5.2], b: [s * 11.4, 17.2 + (k - 1) * 1.8, -6.8], r0: 0.8, r1: 0.2, n: 2, cor: ROXO });
  }

  // Cabeça de fera: crânio, focinho, chifre, bigodes e crista branca.
  const cab = 'cabeca';
  elipsoide(m, { nome: 'cranio', grupo: cab, centro: [0, 24.2, -2.6], raios: [3.0, 2.8, 3.0], passo: 0.8, cor: AZUL_ESC, cor_topo: AZUL });
  cubo(m, { nome: 'focinho', grupo: cab, de: [-1.8, 22.2, -7.4], ate: [1.8, 24.8, -4.6], cor: AZUL,
    faces: { north: { pintar: (p) => { p.linhaH(0, p.w - 1, p.h - 2, '#22324a'); p.px(1, 1, '#22324a'); p.px(p.w - 2, 1, '#22324a'); } } } });
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    cubo(m, { nome: 'olho_' + l, grupo: cab, de: [s * 2.0 - 0.9, 24.6, -5.6], ate: [s * 2.0 + 0.9, 25.8, -4.6], cor: '#f6d23a', ruido: 0, escala: 6,
      faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.2, p.h * 0.35, '#3a2a10'); p.ret(0, 0, p.w, 1, '#1e2230'); } } } });
    F.ponta(m, { nome: 'bigode_' + l, grupo: cab, a: [s * 1.8, 23.2, -6.4], b: [s * 7.4, 23.6, -4.8], r0: 2.2, r1: 0.5, n: 3, cor: BRANCO, esp: 0.6, curva: [0, -1.6, 0] });
    F.ponta(m, { nome: 'presa_' + l, grupo: cab, a: [s * 1.2, 22.4, -6.8], b: [s * 1.2, 21.2, -6.8], r0: 0.6, r1: 0.15, n: 1, cor: BRANCO });
  }
  F.ponta(m, { nome: 'chifre', grupo: cab, a: [0, 26.4, -3.6], b: [0.4, 32.6, -5.0], r0: 2.0, r1: 0.25, n: 3, cor: ROXO });
  // Crista branca de penas, varrida para trás e para cima.
  [[33.2, 4.0, 0], [31.4, 7.2, 1], [28.4, 9.0, 2], [25.0, 9.4, 3], [34.4, 0.6, 4]].forEach(([y, z, i]) =>
    F.ponta(m, { nome: 'crista_' + i, grupo: cab, a: [0, 25.6, -1.2], b: [0, y, z], r0: 0.9, r1: 0.4, n: 3, cor: i % 2 ? '#e8ecf4' : BRANCO, esp: 4.6, curva: [0, 1.2, 0] }));

  for (const sx of [1, -1]) [[31.0, 5.0, 0], [28.0, 8.0, 1], [33.0, 2.0, 2]].forEach(([y, z, i]) =>
    F.ponta(m, { nome: `crista_lado_${sx > 0 ? 'dir' : 'esq'}_${i}`, grupo: cab, a: [sx * 1.6, 25.6, -1.0], b: [sx * 4.6, y, z], r0: 1.6, r1: 0.5, n: 2, cor: i % 2 ? '#e8ecf4' : BRANCO, esp: 2.0 }));

  // Cauda: tronco roxo que sai do quadril para trás e uma corrente de bolas enrolando para a esquerda.
  F.tubo(m, { nome: 'cauda_base', grupo: 'cauda', pts: [[0, 8.0, 3.0, 3.6], [-0.6, 7.6, 6.8, 3.0], [-2.4, 8.6, 10.0, 2.4]], cor: ROXO, esp: 1 });
  const bolas = [[[-3.8, 9.4, 11.8], 2.5], [[-6.8, 10.8, 13.8], 2.2], [[-9.8, 9.6, 13.4], 2.1], [[-11.6, 7.0, 11.6], 2.0], [[-12.0, 4.2, 9.0], 1.9], [[-10.8, 2.4, 6.2], 1.7]];
  F.tubo(m, { nome: 'cauda_haste', grupo: 'cauda', pts: [[-2.4, 8.6, 10.0, 0.9], ...bolas.map(([c]) => [...c, 0.8])], cor: ROXO_ESC, esp: 1 });
  bolas.forEach(([c, r], i) => bola(m, 'bola_' + i, 'cauda', c, r));

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', bracos: [['braco_dir', 1], ['braco_esq', -1]],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
