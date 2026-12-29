'use strict';
// Terrakion (#639) — quadrúpede robusto cinza de peito largo e cabeça baixa: capacete marrom-escuro com
// uma crista de quatro pontas e dois chifres enormes, chatos, que descem para os lados como abas; rosto
// cinza com olhos laranja zangados, dentes cerrados brancos e queixo escuro; faixa bege descendo do
// pescoço pelo peito entre as patas; costas mais escuras com um espinho cinza-escuro atrás; placas laranja
// em dois degraus nos quadris; patas grossas com "polainas" bege e cascos pretos.
// Referência: arte oficial #639 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const CINZA = '#a6a8b0';
const CINZA_CL = '#c0c2c9';
const CINZA_ESC = '#6c6e78';
const MARROM = '#66564c';
const MARROM_CL = '#7e6c60';
const MARROM_ESC = '#4a3e37';
const BEGE = '#b8a088';
const BEGE_ESC = '#8e7864';
const LARANJA = '#ee7a3a';
const LARANJA_ESC = '#c45a24';
const OLHO = '#e8742c';
const PRETO = '#1e1a1c';
const BRANCO = '#f6f6f6';

function montar() {
  const m = P.criar('terrakion', { semente: 639 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'cabeca', [0, 18, -9], 'corpo');
  const PERNAS = [['perna_fd', 1, -6.0], ['perna_fe', -1, -6.0], ['perna_td', 1, 8.0], ['perna_te', -1, 8.0]];
  for (const [g, s, z] of PERNAS) grupo(m, g, [5.6 * s, 13, z], 'corpo');

  // Tronco: cinza, costas escuras; peito largo com a faixa bege no meio.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 15.5, 1.5], raios: [7.0, 6.4, 10.6], passo: 1.0, cor: CINZA, cor_topo: CINZA_CL, escala: 2,
    mundo: (x, y, z) => (y > 20.6 && z > -4 ? CINZA_ESC : null) });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 14.0, -6.6], raios: [6.6, 6.6, 4.4], passo: 1.0, cor: CINZA, cor_topo: CINZA_CL, escala: 2,
    mundo: (x, y, z) => {
      const meia = 1.6 + (17.5 - y) * 0.22;
      if (z < -5 && y < 18.5 && Math.abs(x) < meia) return Math.abs(Math.abs(x) - meia * 0.45) < 0.2 ? BEGE_ESC : BEGE;
      return null;
    } });
  // Espinho cinza-escuro nas costas, atrás.
  F.ponta(m, { nome: 'espinho', grupo: 'corpo', a: [0, 20.6, 7.4], b: [0, 26.0, 11.6], r0: 3.4, r1: 0.4, n: 3, esp: 0.45, cor: CINZA_ESC });
  // Placas laranja nos quadris (dois degraus).
  for (const s of [1, -1]) {
    cubo(m, { nome: s > 0 ? 'placa_dir' : 'placa_esq', grupo: 'corpo', de: s > 0 ? [6.2, 16.4, 4.0] : [-7.8, 16.4, 4.0], ate: s > 0 ? [7.8, 18.4, 9.6] : [-6.2, 18.4, 9.6], cor: LARANJA,
      faces: { down: { cor: LARANJA_ESC } } });
    cubo(m, { nome: s > 0 ? 'placa2_dir' : 'placa2_esq', grupo: 'corpo', de: s > 0 ? [6.6, 18.4, 5.0] : [-7.4, 18.4, 5.0], ate: s > 0 ? [7.4, 19.6, 8.6] : [-6.6, 19.6, 8.6], cor: LARANJA });
  }

  // Cabeça: rosto cinza, capacete marrom com crista e chifres em aba.
  elipsoide(m, { nome: 'rosto', grupo: 'cabeca', centro: [0, 17.4, -11.6], raios: [4.0, 3.8, 3.6], passo: 0.8, cor: CINZA, cor_topo: CINZA_CL, escala: 2 });
  elipsoide(m, { nome: 'capacete', grupo: 'cabeca', centro: [0, 20.6, -10.6], raios: [5.0, 2.8, 5.0], passo: 0.8, cor: MARROM, cor_topo: MARROM_CL, escala: 2 });
  cubo(m, { nome: 'aba', grupo: 'cabeca', de: [-4.6, 19.2, -15.6], ate: [4.6, 20.4, -11.0], cor: MARROM, rot: [-10, 0, 0], origem: [0, 19.8, -13], faces: { down: { cor: MARROM_ESC } } });
  // Olhos laranja zangados sob a aba, dentes cerrados e queixo escuro.
  cubo(m, { nome: 'olhos', grupo: 'cabeca', de: [-3.6, 17.6, -15.0], ate: [3.6, 19.4, -13.0], cor: CINZA, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => {
      for (const s of [0.2, 0.8]) {
        P.elipse(p, p.w * s, p.h * 0.55, p.w * 0.13, p.h * 0.38, PRETO);
        P.elipse(p, p.w * s, p.h * 0.6, p.w * 0.1, p.h * 0.28, OLHO);
        P.elipse(p, p.w * s, p.h * 0.62, p.w * 0.035, p.h * 0.2, PRETO);
        for (let x = 0; x < p.w * 0.3; x++) { const k = s < 0.5 ? x : p.w * 0.3 - x; p.ret(Math.round(p.w * s - p.w * 0.15 + x), 0, 1, Math.max(1, Math.round(1 + k * 0.22)), CINZA_ESC); }
      }
    } } } });
  cubo(m, { nome: 'dentes', grupo: 'cabeca', de: [-2.8, 15.0, -15.0], ate: [2.8, 17.0, -13.0], cor: BRANCO, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => { p.preencher(BRANCO); p.ret(0, Math.round(p.h / 2), p.w, 1, '#55555c'); for (let x = 2; x < p.w; x += 4) p.ret(x, 0, 1, p.h, '#8a8a92'); p.ret(0, 0, p.w, 1, PRETO); p.ret(0, p.h - 1, p.w, 1, PRETO); } } } });
  elipsoide(m, { nome: 'queixo', grupo: 'cabeca', centro: [0, 14.6, -12.4], raios: [2.8, 1.4, 2.4], camadas: 2, cor: CINZA_ESC });
  // Crista de quatro pontas.
  [[-2.6, 4.2, -14], [-0.9, 5.6, -6], [0.9, 5.6, 6], [2.6, 4.2, 14]].forEach(([x, h, rz], i) =>
    F.ponta(m, { nome: 'crista_' + i, grupo: 'cabeca', a: [x, 22.4, -10.4 + Math.abs(x) * 0.3], b: [x + rz * 0.06, 22.4 + h, -8.6], r0: 2.2, r1: 0.3, n: 3, esp: 0.6, cor: i % 2 ? MARROM_ESC : MARROM }));
  // Chifres enormes em aba, saindo dos lados do capacete e caindo para fora e para trás.
  for (const s of [1, -1]) {
    F.tubo(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: 'cabeca', esp: 0.42,
      pts: [[4.0 * s, 20.6, -11.0, 3.6], [8.6 * s, 21.6, -9.6, 3.8], [12.6 * s, 20.4, -7.4, 3.4], [15.0 * s, 17.4, -5.6, 2.6], [16.0 * s, 13.6, -4.6, 1.4]],
      cor: (i) => (i < 2 ? MARROM : MARROM_CL) });
  }

  // Patas: coxa cinza grossa, polaina bege, tornozelo escuro e casco preto.
  for (const [g, s, z] of PERNAS) {
    const x = 6.0 * s;
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 2.4, 6.0, z - 2.6], ate: [x + 2.4, 14.0, z + 2.6], cor: CINZA, faces: { up: { cor: CINZA_CL } } });
    cubo(m, { nome: g + '_polaina', grupo: g, de: [x - 2.8, 3.0, z - 3.0], ate: [x + 2.8, 6.6, z + 3.0], cor: BEGE, faces: { down: { cor: BEGE_ESC } } });
    cubo(m, { nome: g + '_tornozelo', grupo: g, de: [x - 2.0, 1.8, z - 2.0], ate: [x + 2.0, 3.2, z + 2.0], cor: CINZA_ESC });
    cubo(m, { nome: g + '_casco', grupo: g, de: [x - 2.4, 0, z - 3.0], ate: [x + 2.4, 2.0, z + 1.8], cor: PRETO, faces: { up: { cor: '#3a3438' } } });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 22,
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]],
  });
  return m;
}
module.exports = { montar };
