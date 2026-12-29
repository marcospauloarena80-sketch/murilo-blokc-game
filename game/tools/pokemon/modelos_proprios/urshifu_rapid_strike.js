'use strict';
// Urshifu (#892) Estilo Golpe Fluido — lutador ESGUIO de kung fu (não o urso atarracado do Golpe Decisivo):
// tronco estreito cinza-escuro quase preto, peito e colarinho brancos grandes; saia de pelo preto com
// mechas compridas e onduladas que se abrem para os lados; braço direito dele erguido acima da cabeça e o
// esquerdo à frente do peito, com patas cinza de garras amarelo-esverdeadas (não punhos-luva); cabeça com
// capuz cinza, máscara escura, focinho amarelo em bico e mechas brancas caindo dos dois lados do rosto.
// Feito à parte de urshifu.js (forma base aprovada, que não é alterada). Referência: arte oficial (só olhada).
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

const CINZA = '#4a4a54';
const CINZA_CL = '#5c5c68';
const CINZA_ESC = '#34343c';
const MANTO = '#1e1e24';
const MANTO_CL = '#30303a';
const CAPUZ = '#7a7a86';
const BRANCO = '#f0f0f2';
const AMARELO = '#cfd84a';
const AMARELO_ESC = '#9ea422';

// Pata cinza com 4 garras amarelo-esverdeadas apontando na direção dir.
function pata(m, g, nome, c, dir) {
  elipsoide(m, { nome, grupo: g, centro: c, raios: [1.7, 1.6, 1.6], camadas: 4, cor: CINZA_CL, cor_topo: CINZA_CL });
  const L = Math.hypot(...dir), u = dir.map(v => v / L);
  // vetor lateral (perpendicular a dir, no plano horizontal quando possível)
  let w = [u[2], 0, -u[0]]; const lw = Math.hypot(...w) || 1; w = lw < 0.2 ? [1, 0, 0] : w.map(v => v / lw);
  for (let k = 0; k < 4; k++) {
    const o = (k - 1.5) * 0.85, a = [c[0] + u[0] * 1.3 + w[0] * o, c[1] + u[1] * 1.3 + w[1] * o, c[2] + u[2] * 1.3 + w[2] * o];
    ponta(m, { nome: `${nome}_garra${k}`, grupo: g, a, b: [a[0] + u[0] * 1.6, a[1] + u[1] * 1.6, a[2] + u[2] * 1.6], r0: 0.75, r1: 0.25, n: 1, cor: AMARELO, ruido: 0 });
  }
}

function montar() {
  const m = P.criar('urshifu_rapid_strike', { semente: 8921 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, -1], 'corpo');
  grupo(m, 'braco_dir', [5.2, 24, 0], 'corpo');
  grupo(m, 'braco_esq', [-5.2, 24, 0], 'corpo');
  grupo(m, 'perna_dir', [2.8, 12, 0.5], 'raiz');
  grupo(m, 'perna_esq', [-2.8, 12, 0.5], 'raiz');

  // Tronco esguio cinza-escuro; peito/colarinho branco grande; faixa preta descendo pela frente.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 19.0, 0.6], raios: [4.8, 7.4, 4.0], passo: 1.0, cor: CINZA, cor_topo: CINZA_CL, escala: 2 });
  elipsoide(m, { nome: 'ombros', grupo: 'corpo', centro: [0, 24.2, 0.6], raios: [5.4, 2.8, 3.8], passo: 1.0, cor: CINZA_CL });
  elipsoide(m, { nome: 'colarinho', grupo: 'corpo', centro: [0.6, 24.4, -1.2], raios: [4.6, 3.0, 3.4], passo: 0.8, cor: BRANCO, chao: 21.6 });
  cubo(m, { nome: 'peito', grupo: 'corpo', de: [-4.0, 18.6, -4.8], ate: [4.0, 25.6, -2.8], cor: BRANCO, escala: 4, rot: [8, 0, 0], origem: [0, 22, -3.6],
    faces: { north: { pintar: (p) => { for (let y = Math.round(p.h * 0.5); y < p.h; y++) { const w = Math.round(((y - p.h * 0.5) / (p.h * 0.5)) * p.w * 0.26); p.ret(Math.round(p.w / 2) - w, y, w * 2, 1, MANTO); } } } } });
  cubo(m, { nome: 'faixa', grupo: 'corpo', de: [-1.8, 7.0, -4.4], ate: [1.8, 19.6, -3.0], cor: MANTO, escala: 3, rot: [4, 0, 0], origem: [0, 18, -3.6],
    faces: { north: { pintar: (p) => { for (let y = 0; y < p.h; y += 5) p.ret(0, y, p.w, 1, MANTO_CL); } } } });
  ponta(m, { nome: 'faixa_ponta', grupo: 'corpo', a: [0, 8.0, -3.8], b: [0, 3.6, -4.2], r0: 3.4, r1: 0.5, n: 2, esp: 0.4, cor: MANTO });
  // saia de pelo preto: tufos em volta do quadril; os laterais viram mechas longas onduladas para fora
  for (let i = 0; i < 9; i++) {
    const ang = -120 + i * 30, a = ang * Math.PI / 180, lado = Math.abs(Math.sin(a)) > 0.8;
    const cx = Math.sin(a) * 4.2, cz = -Math.cos(a) * 3.6 + 0.6;
    const R = lado ? 12.0 : 7.6, yb = lado ? 6.6 : 7.0 + (i % 2) * 2.0;
    ponta(m, { nome: 'saia_' + i, grupo: 'corpo', a: [cx, 15.4, cz], b: [Math.sin(a) * R, yb, -Math.cos(a) * R * 0.8 + 0.6], curva: lado ? [0, -3.4, 1.2] : [0, 0, 0],
      r0: 4.6, r1: 0.5, n: lado ? 4 : 2, esp: lado ? 0.7 : 0.35, cor: (j) => (j % 2 ? MANTO_CL : MANTO) });
  }
  for (const s of [1, -1]) ponta(m, { nome: 'cauda_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', a: [s * 3.0, 13.6, 2.4], b: [s * 11.0, 3.0, 5.0], curva: [s * 1.6, -2.0, 0], r0: 3.6, r1: 0.4, n: 4, esp: 0.6, cor: MANTO });
  // capa de pelo preto nas costas
  elipsoide(m, { nome: 'costas_pelo', grupo: 'corpo', centro: [0, 19.6, 3.0], raios: [4.2, 6.6, 2.4], passo: 1.0, cor: MANTO, cor_topo: MANTO_CL });

  // Pernas finas: coxa cinza-escura, canela preta, pés com garras amarelas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq', x = s * 3.2;
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 10.6, 0.4], raios: [2.8, 4.0, 3.0], passo: 1.0, cor: CINZA, cor_topo: CINZA_CL });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.4, 2.0, -0.8], ate: [x + 1.4, 8.0, 2.0], cor: CINZA_ESC, rot: [8, 0, 0], origem: [x, 8, 0.6] });
    cubo(m, { nome: g + '_pe', grupo: g, de: [x - 1.7, 0, -2.8], ate: [x + 1.7, 2.0, 2.0], cor: CINZA_ESC });
    for (let k = 0; k < 3; k++) cubo(m, { nome: `${g}_garra${k}`, grupo: g, de: [x - 1.5 + k * 1.1, 0, -4.2], ate: [x - 0.7 + k * 1.1, 1.2, -2.6], cor: AMARELO, ruido: 0 });
  }

  // Braço direito dele erguido acima da cabeça (pata aberta ao alto).
  elipsoide(m, { nome: 'braco_dir_ombro', grupo: 'braco_dir', centro: [5.4, 24.0, 0.4], raios: [2.2, 2.6, 2.4], passo: 1.0, cor: CINZA_CL });
  tubo(m, { nome: 'braco_dir_b', grupo: 'braco_dir', esp: 1, cor: CINZA, pts: [[5.8, 24.6, 0.2, 3.0], [7.6, 29.6, -0.6, 2.6], [7.0, 34.4, -1.4, 2.4]] });
  cubo(m, { nome: 'braco_dir_pulseira', grupo: 'braco_dir', de: [5.6, 33.6, -2.8], ate: [8.4, 35.0, 0.0], cor: MANTO });
  pata(m, 'braco_dir', 'braco_dir_pata', [6.8, 36.4, -1.6], [-0.4, 1, -0.3]);
  // Braço esquerdo à frente do peito, pata com garras apontando para a frente.
  elipsoide(m, { nome: 'braco_esq_ombro', grupo: 'braco_esq', centro: [-5.4, 24.0, 0.4], raios: [2.2, 2.6, 2.4], passo: 1.0, cor: CINZA_CL });
  tubo(m, { nome: 'braco_esq_b', grupo: 'braco_esq', esp: 1, cor: CINZA, pts: [[-6.0, 19.6, -1.6, 2.6], [-6.0, 24.0, 0.2, 3.0]] });
  tubo(m, { nome: 'braco_esq_ante', grupo: 'braco_esq', esp: 1, cor: CINZA, pts: [[-6.0, 19.6, -1.6, 2.6], [-4.4, 21.0, -6.8, 2.4]] });
  cubo(m, { nome: 'braco_esq_pulseira', grupo: 'braco_esq', de: [-5.8, 19.8, -7.8], ate: [-3.0, 22.2, -6.4], cor: MANTO });
  pata(m, 'braco_esq', 'braco_esq_pata', [-4.2, 21.2, -9.2], [0.2, 0, -1]);

  // Cabeça: cinza com máscara escura, focinho amarelo em bico, capuz cinza com espinhos para trás.
  const cab = elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 29.0, -1.6], raios: [3.2, 3.2, 3.2], passo: 0.8, cor: CINZA });
  const zf = P.frente(cab, 0, 29.6);
  cubo(m, { nome: 'mascara', grupo: 'cabeca', de: [-3.0, 28.8, zf - 0.4], ate: [3.0, 30.6, zf + 0.6], cor: MANTO, ruido: 0, escala: 4,
    faces: { north: { pintar: (p) => { for (const fx of [0.22, 0.78]) p.ret(Math.round(p.w * fx) - 2, Math.round(p.h * 0.4), 4, Math.max(1, Math.round(p.h * 0.3)), '#e8e070'); } } } });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.6, 26.4, zf - 2.8], ate: [1.6, 28.8, zf + 0.2], cor: AMARELO, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(0, Math.round(p.h * 0.62), p.w, 1, AMARELO_ESC); p.ret(Math.round(p.w * 0.35), 0, Math.round(p.w * 0.3), 2, MANTO); } } } });
  ponta(m, { nome: 'bico', grupo: 'cabeca', a: [0, 27.2, zf - 2.6], b: [0, 26.2, zf - 4.0], r0: 2.2, r1: 0.6, n: 1, esp: 0.8, cor: AMARELO });
  elipsoide(m, { nome: 'capuz', grupo: 'cabeca', centro: [0, 30.8, -0.8], raios: [3.8, 2.6, 3.8], passo: 0.8, cor: CAPUZ, chao: 29.8 });
  cubo(m, { nome: 'capuz_aba', grupo: 'cabeca', de: [-3.6, 30.4, zf - 0.4], ate: [3.6, 31.8, zf + 1.2], cor: CAPUZ });
  [[1.8, 0.8], [-1.8, 0.8], [0, 1.4], [3.0, -1.0], [-3.0, -1.0]].forEach(([x, k], i) =>
    ponta(m, { nome: 'capuz_esp_' + i, grupo: 'cabeca', a: [x, 30.8, 0.6], b: [x * 1.4, 33.0 + k, 5.0], r0: 2.6, r1: 0.4, n: 2, esp: 0.6, cor: i % 2 ? MANTO : CAPUZ }));
  // mechas brancas caindo dos dois lados do rosto e da nuca
  for (const s of [1, -1]) {
    tubo(m, { nome: 'mecha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', esp: 0.8, cor: BRANCO,
      pts: [[s * 3.0, 30.8, -2.6, 2.8], [s * 4.6, 28.4, -2.0, 3.2], [s * 5.6, 25.8, -0.8, 2.6], [s * 6.6, 23.2, 0.4, 1.0]] });
  }
  tubo(m, { nome: 'mecha_nuca', grupo: 'cabeca', esp: 0.5, cor: BRANCO, pts: [[0, 30.0, 2.4, 3.6], [0, 27.0, 4.2, 3.2], [0, 24.4, 5.0, 1.4]] });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 20,
  });
  return m;
}
module.exports = { montar };
