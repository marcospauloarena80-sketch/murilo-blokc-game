'use strict';
// Wo-Chien (#1001) — Tesouro da Ruína, caracol-lesma: corpo baixo em monte de pelo verde-musgo quase preto
// com franja desfiada no chão; na frente, a "cabeça" é um monte cônico de folhas sobrepostas (verdes e
// castanho-claras, pontas para baixo, uma folha grande verde embaixo), com olhos laranja em fenda (pupila
// escura) espiando no alto, duas folhinhas castanhas em laço no topo e dois chifres-galho verde-acinzentados
// curvos (com um galho lateral e folhinhas verdes). Atrás, a "concha" de tabuinhas de madeira marrom em
// espiral (cone de anéis de tábuas, inclinado para trás, tabuinha do topo com inscrições escuras) e uma
// faixa de tábuas que desce enrolando pelo lado esquerdo do monte; uma folha verde caída no monte.
// Referência: arte oficial #1001 e render HOME (só olhadas).
const P = require('./lib/proprio');
const A = require('./lib/a4_formas');
const { fuso } = require('./lib/d_formas');
const { cubo, grupo, elipsoide } = P;

const MUSGO = '#3a4232';
const MUSGO_CLARO = '#4c5741';
const MUSGO_ESC = '#2a3024';
const FOLHA = '#6f9150';
const FOLHA_ESC = '#4f6c39';
const CASTANHO = '#cfae6d';
const CASTANHO_ESC = '#a3854c';
const VAO = '#3f4a30';
const GALHO = '#aab4a2';
const GALHO_ESC = '#7f8a78';
const MADEIRA = '#8d6d55';
const MADEIRA_CLARA = '#a6876b';
const MADEIRA_ESC = '#5c4535';
const LARANJA = '#f3881b';

const lerp = (tab, y) => {
  if (y <= tab[0][0]) return tab[0][1];
  for (let i = 1; i < tab.length; i++) if (y <= tab[i][0]) { const [y0, a] = tab[i - 1], [y1, b] = tab[i]; return a + (b - a) * (y - y0) / (y1 - y0); }
  return tab[tab.length - 1][1];
};
const hash = (a, b) => { const v = Math.sin(a * 127.1 + b * 311.7) * 43758.5453; return v - Math.floor(v); };

function montar() {
  const m = P.criar('wo_chien', { semente: 1001, largura: 512, altura: 512 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 3, 0], 'raiz');
  grupo(m, 'cabeca', [0, 5, -5], 'corpo');
  grupo(m, 'chifre_dir', [1.3, 14.4, -5.0], 'cabeca');
  grupo(m, 'chifre_esq', [-1.3, 14.4, -5.0], 'cabeca');
  grupo(m, 'concha', [0, 6.5, 4.5], 'corpo');

  // ---- Monte de pelo ----
  const pelo = (x, y, z) => {
    const h = hash(Math.round(x * 2), Math.round(z * 2) + Math.round(y * 3));
    if (y < 1.0) return MUSGO_ESC;
    return h > 0.82 ? MUSGO_CLARO : h < 0.12 ? MUSGO_ESC : null;
  };
  const monte = elipsoide(m, { nome: 'monte', grupo: 'corpo', centro: [0, 2.0, 1.6], raios: [7.6, 7.2, 9.8], chao: 0, passo: 0.7, cor: MUSGO, mundo: pelo, escala: 2 });
  // Franja desfiada no chão.
  for (let i = 0; i < 18; i++) {
    const a = i / 18 * Math.PI * 2 + 0.1, sx = Math.sin(a), cz = -Math.cos(a);
    const x = sx * 7.4, z = 1.2 + cz * 9.4;
    A.ponta(m, { nome: 'franja_' + i, grupo: 'corpo', a: [x, 2.0, z], b: [x + sx * 1.4, 0.1, z + cz * 1.4], r0: 1.6, r1: 0.3, n: 2, cor: i % 2 ? MUSGO_ESC : MUSGO, esp: 0.5 });
  }

  // ---- Cabeça: monte de folhas ----
  const PERF = [[2.6, 4.6], [6, 4.4], [10, 3.5], [13, 2.5], [15.0, 1.3]];
  const ZC = -4.6;
  const R = (y) => { const r = lerp(PERF, y); return [r, r * 0.92]; };
  const folhas = (x, y, z) => {
    const r = Math.max(0.3, lerp(PERF, y));
    const g = P.angulo(x, z - ZC);
    const fr = (15.2 - y) / 2.1, lin = Math.floor(fr), v = fr - lin;
    const arc = g * Math.PI / 180 * r / 2.7 + lin * 0.5, col = Math.floor(arc), u = arc - col;
    // folha grande verde embaixo, na frente-direita
    if (y < 6.2 && g > -10 && g < 45) {
      const lu = (g - 17) / 26, lv = (6.2 - y) / 4.2;
      if (Math.abs(lu) < 1 - lv * 0.7) return Math.abs(lu) < 0.06 ? FOLHA_ESC : FOLHA;
    }
    const meia = 0.5 * (1 - Math.pow(v, 1.6));
    if (Math.abs(u - 0.5) > meia) { const c2 = Math.floor(g * Math.PI / 180 * r / 2.7 + (lin - 1) * 0.5); return hash(lin - 1, c2) > 0.5 ? CASTANHO_ESC : FOLHA_ESC; }
    const tan = hash(lin, col) > 0.5;
    if (Math.abs(u - 0.5) < 0.05) return tan ? CASTANHO_ESC : FOLHA_ESC;
    if (Math.abs(u - 0.5) > meia - 0.07) return tan ? CASTANHO_ESC : FOLHA_ESC;
    return tan ? CASTANHO : FOLHA;
  };
  fuso(m, { nome: 'monte_folhas', grupo: 'cabeca', y0: 2.2, y1: 15.0, n: 20, r: R, centro: [0, ZC], cor: VAO, mundo: folhas, escala: 3 });
  // Folhas soltas na borda (silhueta recortada), alternando verde e castanho.
  const folhaForma = (L, W) => (x, y) => Math.abs(x) / W + Math.abs(y + L * 0.45) / (L * 0.55) <= 1;
  let k = 0;
  const FILEIRAS = [14.4, 12.6, 10.8, 9.0, 7.2, 5.4].map((y, i) => { const gs = []; for (let g = -108 + (i % 2) * 12; g <= 108; g += 24) gs.push(g); gs.push(150, -150, 180); return [y, i % 2, gs]; });
  for (const [y, n0, gs] of FILEIRAS) {
    for (const g of gs) {
      const a = g * Math.PI / 180, [rx, rz] = R(y);
      const t = Math.min(0.62 / Math.max(1e-6, Math.abs(Math.cos(a))), 1 / Math.max(1e-6, Math.abs(Math.sin(a))), 0.86 / Math.max(1e-6, Math.max(Math.abs(Math.sin(a)), Math.abs(Math.cos(a)))));
      const tt = Math.max(t, 0.86);
      const base = [Math.sin(a) * (rx * tt + 0.1), y, ZC - Math.cos(a) * (rz * tt + 0.1)];
      if (y > 12 && Math.abs(g) > 16 && Math.abs(g) < 64) continue; // olhos espiam entre as folhas
      const tan = hash(y, g) > 0.5;
      const L = y > 13 ? 2.4 : 3.2, W = y > 13 ? 1.1 : 1.45;
      A.placa(m, { nome: 'folha_' + k, grupo: 'cabeca', base, rot: [28, -g, 0], s: 1, ext: [-W, W, -L, 0], h: 0.4, passo: 0.2, esp: 0.3,
        dentro: folhaForma(L, W), cor: tan ? CASTANHO : FOLHA, escala: 3,
        cores: (lx) => (Math.abs(lx) < 0.12 ? (tan ? CASTANHO_ESC : FOLHA_ESC) : null) });
      k++;
    }
  }
  // Laço de folhinhas castanhas no topo.
  for (const s of [1, -1]) {
    A.placa(m, { nome: 'laco_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', base: [s * 0.2, 14.6, ZC - 0.6], rot: [0, 0, s * -38], s, ext: [-0.8, 0.8, 0, 2.0], h: 0.25, passo: 0.12, esp: 0.3,
      dentro: (x, y) => Math.abs(x) / 0.8 + Math.abs(y - 1.0) / 1.0 <= 1, cor: CASTANHO, escala: 3 });
  }
  // Olhos laranja em fenda, espiando entre as folhas.
  for (const s of [1, -1]) {
    const y = 13.2, x = s * 1.75;
    const z = ZC - R(y)[1] * 0.9;
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [x - 1.0, y - 0.55, z - 0.5], ate: [x + 1.0, y + 0.55, z + 0.6], cor: GALHO_ESC, escala: 10, ruido: 0, semBorda: true,
      rot: [0, -30 * s, s * -8], origem: [x, y, z], faces: { north: { pintar: (p) => {
        p.preencher('#2b2a22');
        P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.46, p.h * 0.36, LARANJA);
        p.ret(Math.round(p.w * 0.12), Math.round(p.h * 0.5), Math.round(p.w * 0.76), Math.max(1, Math.round(p.h * 0.14)), '#1a1612');
        p.ret(0, 0, p.w, Math.round(p.h * 0.22), GALHO_ESC);
      } } } });
  }
  // Chifres-galho curvos com galho lateral e folhinhas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'chifre_dir' : 'chifre_esq';
    const pts = [[s * 1.3, 14.2, ZC, 0.6], [s * 2.0, 16.3, ZC - 0.3, 0.55], [s * 2.7, 18.4, ZC - 0.3, 0.5], [s * 3.6, 20.0, ZC - 0.1, 0.45], [s * 4.8, 20.6, ZC, 0.4], [s * 5.7, 20.0, ZC, 0.32]];
    A.tubo(m, { nome: 'chifre_' + g, grupo: g, pts, cor: GALHO, esp: 1, sobra: 0.18 });
    A.tubo(m, { nome: 'galho_' + g, grupo: g, pts: [[s * 2.2, 16.9, ZC - 0.3, 0.42], [s * 3.4, 17.3, ZC - 0.5, 0.38], [s * 4.3, 16.8, ZC - 0.6, 0.34], [s * 4.6, 15.8, ZC - 0.6, 0.3]], cor: GALHO, esp: 1, sobra: 0.15 });
    for (const [x, y, gz] of [[3.0, 18.9, 40], [4.9, 16.2, -30]]) {
      A.placa(m, { nome: `folhinha_${g}_${x}`, grupo: g, base: [s * x, y, ZC - 0.4], rot: [0, 0, s * gz], s, ext: [0, 1.4, -0.6, 0.6], h: 0.2, passo: 0.1, esp: 0.25,
        dentro: (lx, ly) => Math.abs(ly) / 0.6 + Math.abs(lx - 0.7) / 0.7 <= 1, cor: FOLHA, escala: 3 });
    }
  }

  // ---- Concha de tabuinhas em espiral ----
  const ORG = [0, 8.2, 4.8];
  const aneis = [[0, 3.4, 5.0, 4.3], [3.3, 6.4, 4.0, 3.3], [6.3, 9.2, 3.1, 2.4], [9.1, 11.2, 2.1, 1.7]];
  aneis.forEach(([a, b, r0, r1], i) => {
    const pint = (x, y, z) => {
      const g = P.angulo(x, z - ORG[2]) + i * 13;
      const tb = Math.floor((g + 360) / 22);
      if (((g + 360) % 22) < 1.4) return MADEIRA_ESC;
      if (y - ORG[1] < a + 0.35) return MADEIRA_ESC;
      if (i === 3 && Math.abs(g - 160) < 40) {
        const gx = (g - 160) / 40, gy = (y - ORG[1] - a) / (b - a);
        if ((Math.abs(gx + 0.3) < 0.08 && gy > 0.3 && gy < 0.8) || (Math.abs(gy - 0.55) < 0.07 && gx > -0.3 && gx < 0.25) || (Math.abs(gx - 0.2) < 0.08 && gy > 0.45 && gy < 0.9)) return '#2a1f18';
      }
      return hash(tb, i) > 0.55 ? MADEIRA_CLARA : null;
    };
    fuso(m, { nome: 'anel_' + i, grupo: 'concha', y0: ORG[1] + a, y1: ORG[1] + b, n: 3, r: (y) => { const t = (y - ORG[1] - a) / (b - a); const r = r0 + (r1 - r0) * t; return [r, r]; },
      centro: [ORG[0] + (i % 2 ? 0.25 : -0.25), ORG[2]], cor: MADEIRA, mundo: pint, escala: 3, rot: [22, 0, 0], origem: ORG });
  });
  // Faixa de tábuas descendo em espiral pelo lado esquerdo (−X) do monte.
  const sup = (g, y) => {
    const t = (y - 2.0) / 7.2, f = Math.sqrt(Math.max(0.05, 1 - t * t)), a = g * Math.PI / 180;
    return [Math.sin(a) * 7.6 * f * 0.95, 1.6 - Math.cos(a) * 9.8 * f * 0.95];
  };
  let n = 0;
  for (let g = -170; g <= -40; g += 10) {
    const y = 0.3 + (1 - (g + 170) / 130) * 1.8; // desce do pé da concha (atrás) até o chão (frente-esquerda)
    const [x, z] = sup(g, y + 2.2);
    const nx = Math.sin(g * Math.PI / 180), nz = -Math.cos(g * Math.PI / 180);
    cubo(m, { nome: 'tabua_' + n++, grupo: 'corpo', de: [x - 0.85, y, z - 0.3], ate: [x + 0.85, y + 2.2, z + 0.3], cor: n % 3 ? MADEIRA : MADEIRA_CLARA, rot: [0, -g, 0], origem: [x + nx * 0.5, y, z + nz * 0.5], escala: 3,
      pintar: (p) => { p.ret(0, 0, 1, p.h, MADEIRA_ESC); p.ret(0, p.h - 1, p.w, 1, MADEIRA_ESC); } });
  }
  // Folha verde caída no monte.
  A.placa(m, { nome: 'folha_monte', grupo: 'corpo', base: [-4.2, 7.0, 2.0], rot: [-70, 60, 0], s: 1, ext: [-1.2, 1.2, -1.2, 1.2], h: 0.25, passo: 0.12, esp: 0.3,
    dentro: (x, y) => Math.abs(x) / 1.2 + Math.abs(y) / 1.2 <= 1, cor: FOLHA, escala: 3 });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', antenas: ['chifre_dir', 'chifre_esq'], andar: 'deslizar' });
  return m;
}
module.exports = { montar };
