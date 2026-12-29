'use strict';
// Koraidon (#1007, forma de batalha da arte oficial) — lagarto bípede vermelho, ereto e musculoso: peitoral
// preto grande e segmentado (a "carapaça" da roda); losangos/listras brancas nos ombros e braços; cabeça
// de focinho comprido com olhos amarelos e "barba" azul sob a mandíbula; leque de penas brancas na nuca
// com pontas rosa-roxas; duas antenas longas brancas e segmentadas que sobem e caem em arco para trás;
// cachecol azul nos ombros; barbatanas brancas em leque nas costas e sob os antebraços; coxas grossas,
// pés com garras; cauda vermelha grossa com ventre preto e espinhos brancos. Referência: arte #1007 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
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
const { cubo, grupo, espelhar, elipsoide } = P;

const VERMELHO = '#e8442c';
const VERMELHO_ESC = '#b42c1e';
const PRETO = '#33323a';
const PRETO_CLARO = '#4a4952';
const BRANCO = '#f2f0ec';
const CINZA = '#c8c6c4';
const AZUL = '#2e4fc0';
const AZUL_CLARO = '#4a7ae0';
const ROSA = '#d8408c';
const ROXO = '#7a3ab0';
const AMARELO = '#f6d22a';

function montar() {
  const m = P.criar('koraidon', { semente: 1007 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, -2], 'corpo');
  grupo(m, 'braco_dir', [5.5, 23, -1], 'corpo');
  grupo(m, 'braco_esq', [-5.5, 23, -1], 'corpo');
  grupo(m, 'perna_dir', [4, 13, 0.5], 'raiz');
  grupo(m, 'perna_esq', [-4, 13, 0.5], 'raiz');
  grupo(m, 'cauda', [0, 13, 3.5], 'corpo');

  // Tronco vermelho e peitoral preto segmentado.
  const tr = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 19, 0.5], raios: [5.2, 7.4, 4.4], passo: 1.0, cor: VERMELHO_ESC, cor_topo: VERMELHO });
  const zf = P.frente(tr, 0, 19);
  for (let k = 0; k < 6; k++) {
    const y0 = 11.6 + k * 2.4, larg = 4.4 - Math.abs(k - 2.6) * 0.45;
    cubo(m, { nome: 'peito_' + k, grupo: 'corpo', de: [-larg, y0, zf - 1.6 + Math.abs(k - 2.5) * 0.25], ate: [larg, y0 + 2.2, zf + 2.5], cor: k % 2 ? PRETO : PRETO_CLARO,
      faces: { north: { pintar: (p) => p.linhaH(0, p.w - 1, p.h - 1, '#1e1d24') } } });
  }
  // losangos brancos nos ombros
  for (const s of [1, -1]) cubo(m, { nome: 'ombro_' + s, grupo: 'corpo', de: [s * 4.2 - 1.6, 21.5, -3], ate: [s * 4.2 + 1.6, 25, 2], cor: VERMELHO, escala: 3,
    faces: { east: { pintar: (p) => { P.losango(p, p.w * 0.5, p.h * 0.5, p.w * 0.22, p.h * 0.3, BRANCO); } }, west: { pintar: (p) => { P.losango(p, p.w * 0.5, p.h * 0.5, p.w * 0.22, p.h * 0.3, BRANCO); } } } });
  // cachecol azul (tufos) em volta dos ombros/nuca
  [[3.8, 25.5, 1.5], [-3.8, 25.5, 1.5], [0, 26, 3], [5.8, 24, 2.5], [-5.8, 24, 2.5]].forEach(([x, y, z], i) =>
    ponta(m, { nome: 'cachecol_' + i, grupo: 'corpo', a: [x, y, z - 1], b: [x * 1.35, y - 3.5, z + 3.5], r0: 2.8, r1: 0.8, n: 2, cor: [AZUL, AZUL_CLARO], esp: 0.6 }));
  // barbatanas brancas em leque nas costas
  for (const s of [1, -1]) [[14, 0], [17, 1], [20, 2], [23, 1]].forEach(([y, k], i) => {
    ponta(m, { nome: `barbatana_${s > 0 ? 'd' : 'e'}${i}`, grupo: 'corpo', a: [s * 2.5, y, 3.5], b: [s * (9 + k * 1.2), y - 3 + i * 0.6, 7 + k * 0.8], r0: 3.2, r1: 0.8, n: 2, cor: [BRANCO, BRANCO, CINZA], esp: 0.3 });
  });

  // Pescoço e cabeça: focinho comprido, olhos amarelos, barba azul, leque de penas e antenas.
  tubo(m, { nome: 'pescoco', grupo: 'cabeca', pts: [[0, 24, -0.5, 4.6], [0, 28, -2, 3.8]], cor: VERMELHO, esp: 1 });
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-2.6, 27.4, -5.4], ate: [2.6, 31.6, 0.4], cor: VERMELHO, escala: 4 });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.8, 27.8, -10.2], ate: [1.8, 30.4, -5.2], cor: VERMELHO, escala: 4,
    faces: { north: { pintar: (p) => { p.px(Math.round(p.w * 0.3), 2, PRETO); p.px(Math.round(p.w * 0.7), 2, PRETO); p.retf(0, 0.85, 1, 0.15, VERMELHO_ESC); } },
      up: { pintar: (p) => p.retf(0.4, 0, 0.2, 1, BRANCO) } } });
  cubo(m, { nome: 'mandibula', grupo: 'cabeca', de: [-1.6, 26.6, -9.4], ate: [1.6, 27.9, -4.6], cor: VERMELHO_ESC });
  for (const s of [1, -1]) {
    cubo(m, { nome: 'olho_' + s, grupo: 'cabeca', de: [s * 2.6 - (s > 0 ? 0 : 0.3), 29.2, -5.6], ate: [s * 2.6 + (s > 0 ? 0.3 : 0), 30.8, -3.2], cor: AMARELO,
      faces: { east: { pintar: (p) => p.retf(0.45, 0.2, 0.2, 0.6, PRETO) }, west: { pintar: (p) => p.retf(0.35, 0.2, 0.2, 0.6, PRETO) } } });
    cubo(m, { nome: 'olho_f_' + s, grupo: 'cabeca', de: [s * 1.6 - 0.8, 29.4, -5.7], ate: [s * 1.6 + 0.8, 30.6, -5.3], cor: AMARELO, faces: { north: { pintar: (p) => p.retf(0.4, 0.1, 0.25, 0.8, PRETO) } } });
    ponta(m, { nome: 'barba_' + s, grupo: 'cabeca', a: [s * 1.6, 27.4, -5], b: [s * 3.6, 23.6, -3.6], r0: 2.0, r1: 0.6, n: 2, cor: [AZUL, AZUL_CLARO], esp: 0.6 });
  }
  // leque de penas da nuca (branco, pontas rosa → roxo)
  [[-60, 8], [-36, 10], [-12, 11], [12, 11], [36, 10], [60, 8]].forEach(([ang, L], i) => {
    const r = ang * Math.PI / 180;
    ponta(m, { nome: 'pena_' + i, grupo: 'cabeca', a: [Math.sin(r) * 1.2, 31, -1.2], b: [Math.sin(r) * L * 0.75, 31 + Math.cos(r) * L * 0.8, 1.5 + L * 0.35], r0: 3.0, r1: 1.2, n: 3, cor: [BRANCO, BRANCO, ROSA, ROXO], esp: 0.3 });
  });
  // antenas longas segmentadas: sobem, fazem arco para trás e descem
  for (const s of [1, -1]) {
    const pts = [];
    for (let i = 0; i <= 14; i++) { const t = i / 14; pts.push([s * (1.4 + 4 * t), 31.5 + 12 * Math.sin(t * Math.PI) - 12 * t * t, 26 * Math.pow(t, 0.8), 1.2 - 0.5 * t]); }
    tubo(m, { nome: 'antena_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', pts, cor: (i) => (i % 2 ? CINZA : BRANCO), esp: 1 });
  }

  // Braços para a frente, garras, barbatanas brancas sob o antebraço com pontas roxas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    cubo(m, { nome: g + '_sup', grupo: g, de: [s * 5.5 - 1.6, 17.5, -2.6], ate: [s * 5.5 + 1.6, 23.5, 0.6], cor: VERMELHO, rot: [20, 0, s * 12], origem: [s * 5.5, 23, -1] });
    cubo(m, { nome: g + '_ante', grupo: g, de: [s * 7 - 1.4, 15.5, -9], ate: [s * 7 + 1.4, 18.3, -2], cor: VERMELHO, escala: 3,
      faces: { up: { pintar: (p) => { for (let k = 0; k < 3; k++) P.losango(p, p.w / 2, p.h * (0.2 + k * 0.3), p.w * 0.3, p.h * 0.1, BRANCO); } } } });
    for (let k = -1; k <= 1; k++) cubo(m, { nome: `${g}_garra${k + 1}`, grupo: g, de: [s * 7 + k * 0.9 - 0.3, 14.6, -11], ate: [s * 7 + k * 0.9 + 0.3, 16.6, -8.8], cor: BRANCO, rot: [-30, 0, 0], origem: [s * 7, 16, -9] });
    for (let k = 0; k < 3; k++) ponta(m, { nome: `${g}_aleta${k}`, grupo: g, a: [s * 7.6, 16, -3 - k * 2.2], b: [s * (11 + k * 0.6), 13.5 - k * 0.4, -1.5 - k * 2], r0: 2.0, r1: 0.6, n: 2, cor: [BRANCO, k === 0 ? ROXO : CINZA], esp: 0.3 });
  }

  // Pernas grossas em base larga, pés com garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    const coxa = elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [s * 5, 10, 0.5], raios: [2.8, 4, 3.4], passo: 1, cor: VERMELHO_ESC, cor_topo: VERMELHO });
    void coxa;
    cubo(m, { nome: g + '_canela', grupo: g, de: [s * 6 - 1.5, 1.2, -0.5], ate: [s * 6 + 1.5, 7.5, 2.5], cor: VERMELHO, rot: [-10, 0, -s * 8], origem: [s * 6, 7, 1] });
    cubo(m, { nome: g + '_pe', grupo: g, de: [s * 6.6 - 2, 0, -3.5], ate: [s * 6.6 + 2, 1.6, 2.5], cor: VERMELHO_ESC });
    for (let k = -1; k <= 1; k++) cubo(m, { nome: `${g}_unha${k + 1}`, grupo: g, de: [s * 6.6 + k * 1.3 - 0.35, 0, -4.8], ate: [s * 6.6 + k * 1.3 + 0.35, 1.1, -3.4], cor: BRANCO });
  }

  // Cauda grossa: vermelha, ventre preto, espinhos brancos no dorso.
  const pc = [[0, 13, 3.5, 4.2], [0, 9.5, 8, 3.4], [0, 6, 12.5, 2.6], [0, 3.2, 17, 1.9], [0, 1.8, 21, 1.2], [0, 1.6, 24, 0.6]];
  tubo(m, { nome: 'cauda', grupo: 'cauda', pts: pc, cor: VERMELHO, esp: 0.9 });
  tubo(m, { nome: 'cauda_ventre', grupo: 'cauda', pts: pc.map(([x, y, z, w]) => [x, y - w * 0.35, z - 0.2, w * 0.7]), cor: PRETO, esp: 0.8 });
  for (let k = 0; k < 4; k++) {
    const [x, y, z, w] = pc[k + 1];
    ponta(m, { nome: 'espinho_cauda_' + k, grupo: 'cauda', a: [x, y + w * 0.3, z], b: [x, y + w * 0.3 + 2.6 - k * 0.4, z + 2], r0: 1.4, r1: 0.3, n: 2, cor: BRANCO, esp: 0.5 });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 22,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
  });
  return m;
}
module.exports = { montar };
