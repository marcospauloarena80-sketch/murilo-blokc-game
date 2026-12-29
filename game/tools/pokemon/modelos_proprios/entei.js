'use strict';
// Entei (#244) — cão-leão vulcânico, quadrúpede robusto: corpo e patas marrom-avermelhados com pelagem
// em franjas; máscara vermelha em V na cara (focinho pontudo descendo), olhos vermelhos; duas presas/
// bigodes cinza-prateados grandes caindo dos lados do focinho; coroa amarela em labareda no alto da
// cabeça e tufos marrons para trás; peitilho creme no peito com franja branca embaixo; nuvem de fumaça
// cinza-esverdeada sobre o dorso terminando numa cauda de fumaça encaracolada; leque de lâminas
// prateadas saindo dos flancos para trás; argolas pretas nas quatro patas; patas dianteiras marrons
// com tufo sobre o pé branco, traseiras marrom-escuras; pés brancos com dedos cinza.
// Referência: arte oficial #244 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a3_formas');
const { cubo, grupo, elipsoide } = P;

const MARROM = '#a65a2c';
const MARROM_CL = '#c0713a';
const MARROM_ESC = '#7c3f1f';
const MARROM_PATA = '#5c3a34';
const CREME = '#f4e2a6';
const BRANCO = '#f2f2f6';
const VERMELHO = '#d42a2a';
const VERMELHO_ESC = '#9e1c22';
const PRATA = '#c6ccd6';
const PRATA_ESC = '#97a0ae';
const LAMINA = '#b4c0d4';
const LAMINA_CL = '#d8e0ee';
const AMARELO = '#f6d644';
const AMARELO_ESC = '#d8a828';
const FUMACA = '#c4cabb';
const FUMACA_CL = '#dde2d4';
const ARGOLA = '#2e2e34';
const ARGOLA_CL = '#5a5a64';
const PE = '#e2e2ea';
const DEDO = '#9a9aa8';

// Franja de pelo (dentes para baixo) numa face.
function franja(p, c, passo = 4, alt = 3) {
  for (let x = 0; x < p.w; x++) { const h = alt - Math.abs((x % passo) - passo / 2) * (alt / (passo / 2)); p.ret(x, p.h - Math.round(h) - 1, 1, Math.round(h) + 1, c); }
}

function perna(m, g, x, z, tras) {
  const s = Math.sign(x);
  const corBaixo = tras ? MARROM_PATA : MARROM;
  const w = tras ? 2.3 : 1.9;
  // coxa
  if (tras) elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 13.5, z + 0.6], raios: [2.6, 4.6, 3.6], passo: 1.2, cor: MARROM_ESC, cor_topo: MARROM });
  else elipsoide(m, { nome: g + '_ombro', grupo: g, centro: [x, 13.5, z], raios: [2.5, 4.0, 3.0], passo: 1.2, cor: MARROM, cor_topo: MARROM_CL });
  cubo(m, { nome: g + '_canela', grupo: g, de: [x - w, 6.2, z - 1.7], ate: [x + w, 12.0, z + 1.7], cor: MARROM, faces: { north: { pintar: (p) => franja(p, MARROM_ESC, 4, 2) } } });
  // argola preta
  cubo(m, { nome: g + '_argola', grupo: g, de: [x - w - 0.5, 4.2, z - 2.2], ate: [x + w + 0.5, 6.6, z + 2.2], cor: ARGOLA, escala: 3,
    faces: { north: { pintar: (p) => p.ret(0, 1, p.w, 1, ARGOLA_CL) }, east: { pintar: (p) => p.ret(0, 1, p.w, 1, ARGOLA_CL) }, west: { pintar: (p) => p.ret(0, 1, p.w, 1, ARGOLA_CL) } } });
  cubo(m, { nome: g + '_baixo', grupo: g, de: [x - w + 0.2, 1.6, z - 1.5], ate: [x + w - 0.2, 4.4, z + 1.5], cor: corBaixo });
  // tufo de pelo sobre o pé (dianteiras)
  if (!tras) cubo(m, { nome: g + '_tufo', grupo: g, de: [x - w - 0.2, 1.4, z - 2.0], ate: [x + w + 0.2, 3.6, z + 1.0], cor: MARROM, faces: { north: { pintar: (p) => franja(p, MARROM_ESC, 3, 3) }, east: { pintar: (p) => franja(p, MARROM_ESC, 3, 3) }, west: { pintar: (p) => franja(p, MARROM_ESC, 3, 3) } } });
  // pé branco com dedos cinza
  cubo(m, { nome: g + '_pe', grupo: g, de: [x - w - 0.3, 0, z - 3.4], ate: [x + w + 0.3, 1.8, z + 1.4], cor: PE, escala: 3,
    faces: { north: { pintar: (p) => { for (let k = 1; k < 3; k++) p.ret(Math.round(p.w * k / 3), 0, 1, p.h, DEDO); } },
      up: { pintar: (p) => { for (let k = 1; k < 3; k++) p.ret(Math.round(p.w * k / 3), p.h - Math.round(p.h * 0.45), 1, Math.round(p.h * 0.45), DEDO); } } } });
  void s;
}

function montar() {
  const m = P.criar('entei', { semente: 244 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 15, 0], 'raiz');
  grupo(m, 'cabeca', [0, 26, -10], 'corpo');
  grupo(m, 'asa_dir', [4.5, 21, 1], 'corpo');
  grupo(m, 'asa_esq', [-4.5, 21, 1], 'corpo');
  grupo(m, 'cauda', [0, 21, 14], 'corpo');
  const pernas = [['perna_fd', 4.1, -6.4, false], ['perna_fe', -4.1, -6.4, false], ['perna_td', 4.3, 9.6, true], ['perna_te', -4.3, 9.6, true]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 15, z], 'corpo');

  // Tronco marrom (barriga um pouco mais escura).
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17.0, 2.0], raios: [5.6, 5.0, 11.2], passo: 1.1, cor: MARROM_ESC, cor_topo: MARROM });
  // Peito/pescoço: creme no centro da frente, franja branca embaixo.
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 19.5, -7.2], raios: [5.4, 6.8, 4.6], passo: 1.0, cor: MARROM, cor_topo: MARROM_CL,
    mundo: (x, y, z, face) => (face !== 'up' && z < -8.6 && Math.abs(x) < 3.0 - (y - 14) * 0.08 && y > 13.2 && y < 23.5 ? CREME : null) });
  for (let i = 0; i < 7; i++) {
    const x = -3.0 + i * 1.0;
    F.ponta(m, { nome: 'franja_' + i, grupo: 'corpo', a: [x, 14.2, -10.6 + Math.abs(x) * 0.25], b: [x * 1.05, 10.6 - (i % 2) * 1.2, -10.4 + Math.abs(x) * 0.25], r0: 1.4, r1: 0.3, n: 2, esp: 0.6, cor: BRANCO });
  }
  // Pescoço e juba marrom atrás da cabeça, em tufos.
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 24.0, -8.2], raios: [4.0, 4.4, 4.0], passo: 1.0, cor: MARROM, cor_topo: MARROM_CL });
  for (const [x, y, z, bx, by, bz] of [[0, 27, -6, 0, 29.5, -1.5], [2.4, 26, -6.5, 4.2, 26.5, -2.5], [-2.4, 26, -6.5, -4.2, 26.5, -2.5], [3.4, 23, -7, 6.0, 21.5, -4.5], [-3.4, 23, -7, -6.0, 21.5, -4.5]])
    F.ponta(m, { nome: `juba_${x}_${y}`.replace(/[.-]/g, 'm'), grupo: 'corpo', a: [x, y, z], b: [bx, by, bz], r0: 2.6, r1: 0.5, n: 2, cor: MARROM_ESC });
  // Franjas marrons nos ombros (pelo pendendo sobre as patas da frente).
  for (const s of [1, -1]) for (let i = 0; i < 3; i++)
    F.ponta(m, { nome: `ombro_${s > 0 ? 'd' : 'e'}_${i}`, grupo: 'corpo', a: [s * 5.2, 16.5, -8.6 + i * 1.8], b: [s * 5.9, 11.8 - (i % 2), -9.0 + i * 1.8], r0: 1.8, r1: 0.3, n: 2, esp: 0.6, cor: MARROM_ESC });

  // ---------- Cabeça ----------
  const C = 'cabeca';
  cubo(m, { nome: 'cranio', grupo: C, de: [-3.1, 26.0, -13.6], ate: [3.1, 31.6, -7.0], cor: MARROM, faces: { up: { cor: MARROM_CL } } });
  // focinho/queixo marrom com a boca escura
  cubo(m, { nome: 'queixo', grupo: C, de: [-2.0, 23.4, -14.6], ate: [2.0, 26.4, -10.4], cor: MARROM_ESC, faces: { north: { pintar: (p) => { p.ret(1, 0, p.w - 2, Math.round(p.h * 0.45), '#3a1414'); } } } });
  // máscara vermelha: placa frontal em V (vermelho no centro, sobrancelhas para fora) + capuz no alto
  cubo(m, { nome: 'mascara', grupo: C, de: [-3.4, 26.2, -14.4], ate: [3.4, 31.9, -13.5], cor: VERMELHO, escala: 5, semBorda: true,
    faces: { north: { pintar: (p) => {
      for (let y = 0; y < p.h; y++) {
        const t = y / (p.h - 1);
        const meia = Math.max(1.5, (p.w / 2) * (1 - t * 0.85));
        for (let x = 0; x < p.w; x++) if (Math.abs(x + 0.5 - p.w / 2) > meia) p.px(x, y, MARROM);
      }
      // olhos vermelhos com brilho, na borda do V
      for (const fx of [0.16, 0.84]) {
        P.elipse(p, p.w * fx, p.h * 0.36, p.w * 0.11, p.h * 0.1, '#fff4d8');
        P.elipse(p, p.w * fx, p.h * 0.38, p.w * 0.07, p.h * 0.08, '#c0181c');
        P.elipse(p, p.w * fx, p.h * 0.39, p.w * 0.03, p.h * 0.05, '#2a0808');
      }
      P.linha(p, p.w * 0.05, p.h * 0.22, p.w * 0.3, p.h * 0.3, VERMELHO_ESC);
      P.linha(p, p.w * 0.95, p.h * 0.22, p.w * 0.7, p.h * 0.3, VERMELHO_ESC);
    } } } });
  cubo(m, { nome: 'mascara_topo', grupo: C, de: [-3.3, 31.4, -14.4], ate: [3.3, 32.4, -8.6], cor: VERMELHO, faces: { up: { cor: VERMELHO } } });
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'mascara_lado_dir' : 'mascara_lado_esq', grupo: C, de: [s > 0 ? 3.0 : -3.5, 28.6, -14.2], ate: [s > 0 ? 3.5 : -3.0, 32.2, -9.6], cor: VERMELHO });
  // nariz vermelho pontudo descendo
  F.ponta(m, { nome: 'nariz', grupo: C, a: [0, 28.8, -14.4], b: [0, 24.6, -16.2], r0: 2.4, r1: 0.6, n: 3, esp: 0.8, cor: (i) => (i < 2 ? VERMELHO : VERMELHO_ESC) });
  // presas/bigodes prateados caindo dos lados
  for (const s of [1, -1]) F.tubo(m, { nome: s > 0 ? 'presa_dir' : 'presa_esq', grupo: C, esp: 0.55,
    pts: [[s * 2.6, 27.8, -14.0, 2.2], [s * 4.0, 25.0, -15.0, 2.2], [s * 4.4, 21.8, -14.6, 1.7], [s * 3.9, 19.6, -13.6, 0.9]], cor: (i) => (i === 0 ? PRATA_ESC : PRATA) });
  // coroa amarela em labareda
  // labareda principal varrendo para trás e para cima, com duas línguas laterais menores
  F.tubo(m, { nome: 'coroa_0', grupo: C, esp: 0.7, pts: [[0, 31.4, -13.0, 3.6], [0, 33.6, -11.4, 3.4], [0, 35.6, -8.8, 2.6], [0, 37.0, -5.6, 1.6], [0, 37.4, -3.0, 0.6]], cor: (k) => (k === 0 ? AMARELO_ESC : AMARELO) });
  for (const s of [1, -1]) {
    F.tubo(m, { nome: s > 0 ? 'coroa_dir' : 'coroa_esq', grupo: C, esp: 0.7, pts: [[s * 1.8, 31.6, -12.4, 2.4], [s * 2.8, 33.8, -10.6, 2.0], [s * 3.6, 35.2, -7.8, 1.2], [s * 3.8, 35.4, -5.8, 0.5]], cor: AMARELO });
  }
  F.ponta(m, { nome: 'coroa_frente', grupo: C, a: [0.4, 32.0, -13.4], b: [1.0, 34.6, -15.0], r0: 1.8, r1: 0.4, n: 2, cor: AMARELO });
  // tufos marrons para trás da cabeça
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'tufo_cab_dir' : 'tufo_cab_esq', grupo: C, a: [s * 2.4, 30.0, -8.6], b: [s * 4.6, 31.6, -4.0], r0: 2.2, r1: 0.4, n: 2, cor: MARROM_ESC });

  // ---------- Fumaça no dorso e cauda de fumaça ----------
  elipsoide(m, { nome: 'fumaca', grupo: 'corpo', centro: [0, 24.0, 4.4], raios: [5.4, 4.8, 8.4], passo: 1.1, cor: FUMACA, cor_topo: FUMACA_CL });
  elipsoide(m, { nome: 'fumaca_b', grupo: 'corpo', centro: [0, 27.2, 1.6], raios: [4.4, 3.4, 4.6], passo: 1.0, cor: FUMACA, cor_topo: FUMACA_CL });
  elipsoide(m, { nome: 'fumaca_c', grupo: 'corpo', centro: [0, 27.0, 8.6], raios: [4.2, 3.4, 4.2], passo: 1.0, cor: FUMACA, cor_topo: FUMACA_CL });
  elipsoide(m, { nome: 'cauda_a', grupo: 'cauda', centro: [0, 20.6, 15.2], raios: [3.0, 3.0, 3.6], passo: 1.0, cor: FUMACA, cor_topo: FUMACA_CL });
  elipsoide(m, { nome: 'cauda_b', grupo: 'cauda', centro: [0, 19.0, 19.0], raios: [2.2, 2.2, 2.6], passo: 1.0, cor: FUMACA, cor_topo: FUMACA_CL });
  F.tubo(m, { nome: 'cauda_ponta', grupo: 'cauda', esp: 1, pts: [[0, 19.2, 20.8, 2.6], [0, 21.0, 23.0, 2.0], [0, 23.4, 23.6, 1.4], [0, 24.6, 22.0, 0.8]], cor: FUMACA });

  // ---------- Lâminas prateadas saindo dos flancos ----------
  const laminas = [[[4.0, 23.4, -2.4], [12.8, 28.0, 4.4], 3.6], [[4.6, 22.0, 1.0], [14.0, 23.0, 9.4], 3.8], [[4.4, 20.4, 4.6], [11.4, 17.2, 12.0], 3.2]];
  for (const s of [1, -1]) laminas.forEach(([a, b, r], i) => F.ponta(m, { nome: `lamina_${s > 0 ? 'dir' : 'esq'}_${i}`, grupo: s > 0 ? 'asa_dir' : 'asa_esq',
    a: [a[0] * s, a[1], a[2]], b: [b[0] * s, b[1], b[2]], r0: r, r1: 0.4, n: 2, esp: 0.45, sobra: 0.6, cor: (k) => (k === 0 ? LAMINA : LAMINA_CL) }));

  // ---------- Patas ----------
  for (const [g, x, z, tras] of pernas) perna(m, g, x, z, tras);

  // Desmaio: dobra as lâminas da esquerda (lado que vai ao chão) para cima e baixa o corpo até o flanco
  // encostar no chão (o gerador ergue a raiz pela ponta da lâmina).
  const ergue = Math.max(0, -P.caixa(m).min[0]) * 0.9;
  const desce = Math.max(0, ergue - 6.4);
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 22,
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]],
    extras: { faint: [P.rot('asa_esq', [[0, 0, 0, 0], [0.8, 0, 0, -70], [1.2, 0, 0, -70]]), P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])] },
  });
  return m;
}
module.exports = { montar };
