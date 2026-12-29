'use strict';
// Urshifu (#892), Estilo Golpe Decisivo (forma base) — urso lutador bípede em guarda: corpo cinza robusto
// em pera, pernas grossas dobradas com pés de garras amarelas; manto de pelo preto que desce do peito
// até entre as pernas como uma faixa, com saia de tufos pretos pontudos em volta do quadril; peito branco
// em V; braços grossos cinza com punhos amarelos erguidos à frente do rosto; cabeça cinza com focinho
// amarelo de bico, olhos estreitos; capuz preto espetado e a pluma branca-acinzentada que sobe e ondula.
// montar({ rapido: true }) = Estilo Golpe Fluido: capuz cinza e mechas brancas caindo dos dois lados do
// rosto, manto cinza-escuro (ver urshifu_rapid_strike.js). Referência: arte oficial #892 (só olhada).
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

const CINZA = '#6e7080';
const CINZA_CL = '#8a8c9c';
const CINZA_ESC = '#4a4c58';
const PRETO = '#26262c';
const PRETO_CL = '#3a3a44';
const BRANCO = '#f0f0f2';
const PLUMA = '#c8cad0';
const AMARELO = '#d8dc3a';
const AMARELO_ESC = '#a8aa22';

function montar(o = {}) {
  const rap = !!o.rapido;
  const MANTO = rap ? '#2c2c34' : PRETO;
  const MANTO_CL = rap ? '#55586a' : PRETO_CL;
  const CAPUZ = rap ? '#7c7e8c' : PRETO;
  const m = P.criar(o.nome || 'urshifu', { semente: rap ? 8921 : 892 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, -1], 'corpo');
  grupo(m, 'braco_dir', [6.4, 23, 0], 'corpo');
  grupo(m, 'braco_esq', [-6.4, 23, 0], 'corpo');
  grupo(m, 'perna_dir', [3.6, 12, 0.5], 'raiz');
  grupo(m, 'perna_esq', [-3.6, 12, 0.5], 'raiz');

  // Tronco em pera, cinza; peito branco em V; manto/faixa escura descendo pela frente.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 19.0, 0.6], raios: [6.6, 7.4, 5.4], passo: 1.0, cor: CINZA, cor_topo: CINZA_CL, escala: 2 });
  elipsoide(m, { nome: 'ombros', grupo: 'corpo', centro: [0, 24.0, 0.6], raios: [6.8, 3.2, 4.8], passo: 1.0, cor: CINZA_CL });
  // peito branco (placa em V) e faixa do manto
  cubo(m, { nome: 'peito', grupo: 'corpo', de: [-5.4, 18.4, -6.4], ate: [5.4, 26.4, -4.0], cor: BRANCO, escala: 4, rot: [8, 0, 0], origem: [0, 22, -4.4],
    faces: { north: { pintar: (p) => { for (let y = Math.round(p.h * 0.45); y < p.h; y++) { const w = Math.round(((y - p.h * 0.45) / (p.h * 0.55)) * p.w * 0.22); p.ret(Math.round(p.w / 2) - w, y, w * 2, 1, MANTO); } } } } });
  cubo(m, { nome: 'faixa', grupo: 'corpo', de: [-2.2, 6.0, -5.6], ate: [2.2, 20.4, -4.0], cor: MANTO, escala: 3, rot: [4, 0, 0], origem: [0, 18, -4.6],
    faces: { north: { pintar: (p) => { for (let y = 0; y < p.h; y += 5) p.ret(0, y, p.w, 1, MANTO_CL); } } } });
  ponta(m, { nome: 'faixa_ponta', grupo: 'corpo', a: [0, 7.0, -5.0], b: [0, 3.0, -5.4], r0: 4.0, r1: 0.6, n: 2, esp: 0.4, cor: MANTO });
  // saia de tufos escuros pontudos em volta do quadril (para fora e para baixo)
  for (let i = 0; i < 9; i++) {
    const a = (-120 + i * 30) * Math.PI / 180, cx = Math.sin(a) * 5.6, cz = -Math.cos(a) * 4.6 + 0.6;
    ponta(m, { nome: 'saia_' + i, grupo: 'corpo', a: [cx, 15.6, cz], b: [Math.sin(a) * 10.0, 8.0 + (i % 2) * 2.0, -Math.cos(a) * 7.6 + 0.6], r0: 5.2, r1: 0.6, n: 2, esp: 0.3, cor: i % 2 ? MANTO_CL : MANTO });
  }
  // capa de pelo escuro nas costas
  elipsoide(m, { nome: 'costas_pelo', grupo: 'corpo', centro: [0, 20.0, 3.6], raios: [5.6, 6.4, 3.0], passo: 1.0, cor: MANTO, cor_topo: MANTO_CL });

  // Pernas: coxas cinza grossas, canelas escuras, pés com garras amarelas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq', x = s * 5.0;
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 10.4, 0.2], raios: [3.8, 4.4, 4.0], passo: 1.0, cor: CINZA, cor_topo: CINZA_CL });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 2.0, 2.0, -1.2], ate: [x + 2.0, 8.0, 2.6], cor: CINZA_ESC, rot: [8, 0, 0], origem: [x, 8, 0.6] });
    cubo(m, { nome: g + '_pe', grupo: g, de: [x - 2.2, 0, -3.4], ate: [x + 2.2, 2.2, 2.4], cor: CINZA_ESC });
    for (let k = 0; k < 3; k++) cubo(m, { nome: `${g}_garra${k}`, grupo: g, de: [x - 1.9 + k * 1.4, 0, -5.0], ate: [x - 0.9 + k * 1.4, 1.4, -3.2], cor: AMARELO, ruido: 0 });
  }

  // Braços: ombro grosso, antebraço subindo, punho amarelo fechado à frente do rosto.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', x = s * 7.6;
    elipsoide(m, { nome: g + '_ombro', grupo: g, centro: [x, 22.6, 0.4], raios: [2.8, 3.4, 3.2], passo: 1.0, cor: CINZA_CL });
    cubo(m, { nome: g + '_braco', grupo: g, de: [x - 2.2, 16.4, -2.6], ate: [x + 2.2, 22.0, 2.0], cor: CINZA, rot: [-30, 0, 0], origem: [x, 21, 0] });
    cubo(m, { nome: g + '_antebraco', grupo: g, de: [s * 6.2 - 2.0, 17.6, -9.0], ate: [s * 6.2 + 2.0, 22.4, -4.4], cor: CINZA, rot: [-55, s * -6, 0], origem: [s * 6.2, 19.2, -6.4] });
    cubo(m, { nome: g + '_punho', grupo: g, de: [s * 5.6 - 2.2, 21.8, -10.6], ate: [s * 5.6 + 2.2, 25.8, -7.0], cor: AMARELO, escala: 3,
      faces: { north: { pintar: (p) => { for (let k = 1; k < 4; k++) p.ret(Math.round(p.w * k / 4), 0, 1, Math.round(p.h * 0.6), AMARELO_ESC); } } } });
    // pelo escuro no punho
    cubo(m, { nome: g + '_pulseira', grupo: g, de: [s * 5.8 - 2.0, 20.4, -8.4], ate: [s * 5.8 + 2.0, 22.2, -6.0], cor: PRETO });
  }

  // Cabeça: cinza arredondada, focinho amarelo em bico, olhos estreitos, capuz espetado.
  const cab = elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 29.0, -1.6], raios: [3.6, 3.4, 3.4], passo: 0.8, cor: CINZA_CL });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.8, 26.2, -7.6], ate: [1.8, 28.8, -4.0], cor: AMARELO, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(0, Math.round(p.h * 0.62), p.w, 1, AMARELO_ESC); p.ret(Math.round(p.w * 0.35), 0, Math.round(p.w * 0.3), 2, PRETO); } } } });
  ponta(m, { nome: 'bico', grupo: 'cabeca', a: [0, 27.0, -7.4], b: [0, 26.0, -8.8], r0: 2.4, r1: 0.6, n: 1, esp: 0.8, cor: AMARELO });
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 1.7 - 0.9, 29.2, P.frente(cab, s * 1.7, 29.6) - 0.3], ate: [s * 1.7 + 0.9, 30.2, P.frente(cab, s * 1.7, 29.6) + 0.6], cor: PRETO, rot: [0, -22 * s, 0], origem: [s * 1.7, 29.6, -4.8],
    faces: { north: { pintar: (p) => { p.preencher(PRETO); p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.4), Math.round(p.w * 0.4), Math.max(1, Math.round(p.h * 0.3)), '#e8e070'); } } } });
  // capuz: calota escura sobre o topo e a nuca, com espinhos para trás
  elipsoide(m, { nome: 'capuz', grupo: 'cabeca', centro: [0, 30.8, -0.6], raios: [4.0, 2.6, 4.0], passo: 0.8, cor: CAPUZ, chao: 29.6 });
  cubo(m, { nome: 'capuz_aba', grupo: 'cabeca', de: [-3.8, 30.0, -5.2], ate: [3.8, 31.4, -3.6], cor: CAPUZ });
  [[2.2, 0.6], [-2.2, 0.6], [0, 1.0], [3.4, -1.4], [-3.4, -1.4]].forEach(([x, k], i) =>
    ponta(m, { nome: 'capuz_esp_' + i, grupo: 'cabeca', a: [x, 30.6, 0.8], b: [x * 1.4, 32.8 + k, 5.4], r0: 3.0, r1: 0.4, n: 2, esp: 0.6, cor: CAPUZ }));
  if (!rap) {
    // pluma clara: sobe do alto da cabeça e ondula para trás
    tubo(m, { nome: 'pluma', grupo: 'cabeca', esp: 0.35, escala: 3, cor: (i) => (i < 2 ? PLUMA : BRANCO),
      pts: [[0.6, 31.6, 0, 1.6], [1.4, 35.0, 1.0, 2.0], [1.6, 37.4, 3.4, 2.2], [3.4, 38.6, 5.2, 1.6], [5.0, 38.8, 7.0, 0.8]] });
    ponta(m, { nome: 'pluma_ramo', grupo: 'cabeca', a: [0.8, 35.6, 2.0], b: [-2.0, 37.6, 4.0], r0: 1.4, r1: 0.3, n: 2, esp: 0.35, cor: PLUMA });
  } else {
    // mechas brancas caindo dos dois lados do rosto e da nuca (Golpe Fluido)
    for (const s of [1, -1]) {
      tubo(m, { nome: 'mecha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', esp: 0.9, cor: BRANCO,
        pts: [[s * 3.2, 30.8, -3.0, 3.0], [s * 4.6, 28.4, -2.6, 3.4], [s * 5.4, 25.6, -1.6, 2.8], [s * 6.2, 23.0, -0.4, 1.0]] });
    }
    tubo(m, { nome: 'mecha_nuca', grupo: 'cabeca', esp: 0.5, cor: BRANCO, pts: [[0, 30.0, 2.6, 4.0], [0, 27.0, 4.6, 3.6], [0, 24.0, 5.6, 1.6]] });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 20,
  });
  return m;
}
module.exports = { montar };
