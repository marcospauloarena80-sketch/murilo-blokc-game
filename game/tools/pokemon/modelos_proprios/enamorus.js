'use strict';
// Enamorus (#905), Forma Encarnada (forma base) — figura rosa esguia em pé sobre uma nuvem cinza-branca
// fofa; cauda-serpente tubular marrom-arroxeada enrolada duas vezes no tronco, com corações magenta
// contornados de escuro, que sobe até a mão esquerda erguida e termina numa cabeça de cobra arredondada e cai atrás até a nuvem; peito com recorte
// magenta pontudo; pernas com pintinhas magenta; cabeça rosa de orelhas pontudas, chifrinhos rosa,
// olhos amarelos, topete branco e a antena branca em laço de coração. ajudantes exportados (coracao,
// nuvem, laco) são usados por enamorus_therian.js. Referência: arte oficial #905 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
// F.tubo gira errado segmentos que descem (dy < 0): monta cada segmento sempre de baixo para cima.
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const ponta = (m, o) => {
  const n = o.n || 3, cv = o.curva || [0, 0, 0], pts = [];
  for (let i = 0; i <= n; i++) { const t = i / n; pts.push([0, 1, 2].map(e => o.a[e] + (o.b[e] - o.a[e]) * t + cv[e] * t * t).concat([o.r0 + (o.r1 - o.r0) * t])); }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
};
const { cubo, grupo, elipsoide } = P;
// Tubo de rotação correta (lib/a4_formas) para a cobra enrolada (segmentos que andam em X e Z ao mesmo tempo).
const A4 = require('./lib/a4_formas');

const ROSA = '#e0789a';
const ROSA_CL = '#f0a0bc';
const MAGENTA = '#c8204e';
const MARROM = '#7a4a5e';
const MARROM_ESC = '#4e2a3a';
const NUVEM = '#e4e4ea';
const NUVEM_ESC = '#b4b4c0';
const BRANCO = '#fafafc';
const AMARELO = '#f0c43a';

// Coração rosa contornado de escuro, pintado no centro de uma face.
function coracao(p) {
  const cx = p.w / 2, cy = p.h * 0.45, r = Math.min(p.w, p.h) * 0.42;
  const dentro = (x, y, k) => { const u = (x - cx) / (r * k), v = -(y - cy) / (r * k); return Math.pow(u * u + v * v - 0.5, 3) - u * u * v * v * v * 0.9 <= 0; };
  for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) { if (dentro(x + 0.5, y + 0.5, 1.15)) p.px(x, y, MARROM_ESC); }
  for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) { if (dentro(x + 0.5, y + 0.5, 0.85)) p.px(x, y, MAGENTA); }
}
const pintCauda = { north: { pintar: coracao }, south: { pintar: coracao }, east: { pintar: coracao }, west: { pintar: coracao } };

// Nuvem fofa: bolotas cinza-brancas.
function nuvem(m, g, bolas) {
  bolas.forEach(([x, y, z, r], i) => elipsoide(m, { nome: 'nuvem_' + i, grupo: g, centro: [x, y, z], raios: [r, r * 0.75, r], passo: 0.9, cor: NUVEM_ESC, cor_topo: NUVEM }));
}
// Antena em laço de coração (traço branco fino), num plano vertical XY a partir de (x, y, z).
function laco(m, g, x, y, z, esc = 1) {
  const pts = [];
  for (let i = 0; i <= 20; i++) {
    const t = i / 20 * Math.PI * 2;
    pts.push([x + esc * 2.4 * Math.pow(Math.sin(t), 3), y + esc * (2.0 * Math.cos(t) - 0.8 * Math.cos(2 * t) - 0.3 * Math.cos(3 * t) + 2.8), z, 0.45]);
  }
  tubo(m, { nome: 'laco', grupo: g, esp: 1, cor: BRANCO, pts });
  cubo(m, { nome: 'laco_haste', grupo: g, de: [x - 0.25, y - 0.4, z - 0.25], ate: [x + 0.25, y + 1.2, z + 0.25], cor: BRANCO });
}

function montar() {
  const m = P.criar('enamorus', { semente: 905 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'cabeca', [0, 25, 0], 'corpo');
  grupo(m, 'cauda', [0, 18, 0], 'corpo');
  grupo(m, 'nuvem', [0, 4, 0], 'raiz');

  nuvem(m, 'nuvem', [[0, 5.2, 0, 7.0], [5.8, 4.4, 1.0, 5.0], [-5.8, 4.4, 0.6, 5.2], [1.6, 4.2, -5.0, 4.8], [-2.0, 4.2, 5.0, 5.0], [3.6, 7.0, 3.4, 3.8], [-3.6, 7.2, -3.0, 3.6]]);

  // Pernas rosa esguias (coxa mais grossa afinando até o pé) com pintas magenta, em pé sobre a nuvem.
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    A4.tubo(m, { nome: 'perna_' + n, grupo: 'corpo', esp: 1, escala: 3, cor: ROSA, pts: [[s * 1.7, 15.8, 0.1, 2.5], [s * 1.9, 12.2, -0.2, 1.9], [s * 1.6, 8.6, 0.0, 1.5]],
      faces: { north: { pintar: (p) => { for (let k = 0; k < 2; k++) P.elipse(p, p.w * (k % 2 ? 0.3 : 0.65), p.h * (0.3 + k * 0.4), 0.9, 1.3, MAGENTA); } } } });
    elipsoide(m, { nome: 'pe_' + n, grupo: 'corpo', centro: [s * 1.6, 8.6, -0.5], raios: [1.0, 0.6, 1.4], camadas: 2, cor: ROSA });
  }
  // Tronco esguio com o recorte magenta pontudo no peito.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 19.0, 0], raios: [2.8, 4.6, 2.2], passo: 0.8, cor: ROSA, cor_topo: ROSA_CL });
  cubo(m, { nome: 'peito', grupo: 'corpo', de: [-2.2, 14.6, -2.4], ate: [2.2, 19.6, -1.6], cor: ROSA, escala: 4,
    faces: { north: { pintar: (p) => { for (let y = 0; y < p.h; y++) { const w = Math.round(p.w * 0.5 * (1 - y / p.h)); p.ret(Math.round(p.w / 2) - w, y, w * 2, 1, MAGENTA); } P.elipse(p, p.w / 2, p.h * 0.75, 1.2, 1.8, MAGENTA); } } } });
  // braços finos: o direito na cintura, o esquerdo erguido segurando a cabeça da cobra.
  A4.tubo(m, { nome: 'braco_dir', grupo: 'corpo', esp: 1, cor: ROSA, pts: [[2.8, 21.8, 0, 1.3], [4.4, 19.0, 0.4, 1.1], [3.2, 16.8, 0.2, 1.0]] });
  A4.tubo(m, { nome: 'braco_esq', grupo: 'corpo', esp: 1, cor: ROSA, pts: [[-2.8, 21.8, 0, 1.3], [-5.0, 23.6, -0.4, 1.1], [-6.4, 26.8, -1.6, 1.0]] });
  // Cabeça.
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 26.2, -0.2], raios: [3.0, 2.9, 2.7], passo: 0.6, cor: ROSA, cor_topo: ROSA_CL });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.2, 24.2, -3.1], ate: [2.2, 27.2, -2.3], cor: ROSA, escala: 5,
    faces: { north: { pintar: (p) => { for (const fx of [0.25, 0.75]) { P.elipse(p, p.w * fx, p.h * 0.45, p.w * 0.16, p.h * 0.18, AMARELO); p.px(Math.round(p.w * fx), Math.round(p.h * 0.45), '#3a2a20'); } p.ret(Math.round(p.w * 0.38), Math.round(p.h * 0.75), Math.round(p.w * 0.24), 2, '#9ad0e8'); } } } });
  for (const s of [1, -1]) {
    ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.2, 26.4, 0], b: [s * 4.8, 27.6, 0.6], r0: 1.6, r1: 0.3, n: 2, esp: 0.5, cor: ROSA });
    A4.ponta(m, { nome: 'chifre_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 1.2, 27.8, -1.0], b: [s * 3.0, 30.6, -1.2], curva: [s * 0.6, -0.4, 0], r0: 1.3, r1: 0.25, n: 3, cor: (i) => (i < 1 ? ROSA : MAGENTA) });
  }
  elipsoide(m, { nome: 'topete', grupo: 'cabeca', centro: [0, 28.4, 0.4], raios: [1.8, 1.0, 1.6], camadas: 3, cor: BRANCO });
  laco(m, 'cabeca', 0, 29.2, 0.4, 1.0);

  // Cauda-serpente: corpo de cobra tubular e liso, marrom-arroxeado com corações magenta contornados,
  // dando duas voltas no tronco, subindo pelo lado esquerdo até a mão erguida e terminando numa cabeça de
  // cobra arredondada com olhos; o outro trecho cai atrás até a nuvem.
  const coracaoSeg = (i) => (i % 2 ? undefined : pintCauda);
  const pts = [];
  for (let i = 0; i <= 32; i++) { const a = i / 16 * Math.PI * 2; pts.push([Math.sin(a) * 3.9, 17.6 + i * 0.14, -Math.cos(a) * 3.4, 2.0]); }
  pts.push([-2.6, 22.6, -3.6, 1.9], [-4.6, 24.0, -3.0, 1.8], [-6.2, 26.0, -2.4, 1.7], [-6.8, 27.8, -2.4, 1.7]);
  pts.forEach((q, i) => { if (i) A4.tubo(m, { nome: 'cauda_anel_' + i, grupo: 'cauda', esp: 1, escala: 3, cor: MARROM, faces: coracaoSeg(i), pts: [pts[i - 1], q] }); });
  // cabeça da cobra: arredondada, focinho para a frente, olhos claros de pupila escura e coração no alto.
  const cab = elipsoide(m, { nome: 'cobra_cabeca', grupo: 'cauda', centro: [-6.9, 29.8, -3.6], raios: [2.6, 2.1, 3.2], passo: 0.5, cor: MARROM_ESC, cor_topo: MARROM,
    faces: { up: { pintar: (p) => { if (p.w > 6) coracao(p); } } } });
  for (const sx of [1, -1]) {
    const x = -6.9 + sx * 1.3, y = 30.3, z = P.frente(cab, x, y);
    cubo(m, { nome: 'cobra_olho_' + (sx > 0 ? 'a' : 'b'), grupo: 'cauda', de: [x - 0.7, y - 0.6, z - 0.3], ate: [x + 0.7, y + 0.6, z + 0.3], cor: ROSA_CL, escala: 6, ruido: 0,
      faces: { north: { pintar: (p) => { p.preencher(ROSA_CL); p.ret(Math.floor(p.w / 2) - 1, 1, 2, p.h - 2, '#2a1a24'); } } } });
  }
  cubo(m, { nome: 'cobra_boca', grupo: 'cauda', de: [-8.2, 28.6, P.frente(cab, -6.9, 28.9) - 0.2], ate: [-5.6, 29.1, P.frente(cab, -6.9, 28.9) + 0.3], cor: MAGENTA });
  A4.tubo(m, { nome: 'cauda_tras', grupo: 'cauda', esp: 1, escala: 3, cor: MARROM, faces: pintCauda, pts: [[-1.8, 17.6, 3.2, 2.0], [-4.4, 14.2, 4.6, 1.8], [-6.0, 10.4, 5.2, 1.4], [-6.6, 7.4, 5.8, 0.9]] });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'flutuar' });
  // Desmaio próprio: a nuvem fica no chão e o corpo tomba deitado por cima dela.
  m.animacoes = m.animacoes.filter(x => x.nome !== 'faint');
  P.animacao(m, 'faint', 1.2, false, [
    P.rot('corpo', [[0, 0, 0, 0], [0.25, 0, 0, -8], [0.8, 0, 0, 82], [1.2, 0, 0, 80]]),
    P.pos('corpo', [[0, 0, 0, 0], [0.8, 6, -3.4, 0], [1.2, 6, -3.6, 0]]),
    P.esc('nuvem', [[0, 1, 1, 1], [0.8, 1.06, 0.9, 1.06], [1.2, 1.06, 0.9, 1.06]]),
    P.rot('cabeca', [[0, 0, 0, 0], [0.8, -12, 0, 0], [1.2, -12, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar, coracao, nuvem, laco, tubo, ponta, pintCauda, ROSA, ROSA_CL, MAGENTA, MARROM, BRANCO, AMARELO };
