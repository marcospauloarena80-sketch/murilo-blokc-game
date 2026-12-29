'use strict';
// Suicune (#245) — fera da aurora, quadrúpede esguio e elegante: corpo azul-claro com losangos brancos;
// focinho e peito brancos com dois "bigodes" brancos longos pendendo do queixo; crista azul-petróleo
// alta em forma de diamante/leque na testa; juba roxa ondulante que nasce na nuca e flutua para trás
// sobre as costas; duas fitas brancas (caudas) longas que fazem laços atrás e ao lado do corpo; patas
// finas com pés azuis. Referência: arte oficial #245 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
// F.tubo gira para o lado errado os segmentos que DESCEM (dy < 0) com deslocamento em x (o giro X de 180°
// inverte o sinal do giro Z). Um segmento invertido (b→a) é a mesma peça, então cada segmento é montado
// sempre de baixo para cima.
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

const AZUL = '#8fd6e6';
const AZUL_ESC = '#5fb0c8';
const BRANCO = '#f4f8f6';
const BRANCO_SOMBRA = '#d4e2e2';
const ROXO = '#9a78b8';
const ROXO_ESC = '#73569a';
const ROXO_CLARO = '#b494d0';
const CRISTA = '#3c98aa';
const CRISTA_CLARA = '#6cc0cc';
const OLHO = '#c03030';

// Losangos brancos no corpo (mundo), só nos flancos/costas.
function manchas(x, y, z) {
  const pts = [[-4, 18.5], [0.5, 19.5], [5, 18.2], [2.5, 16.4], [-2, 16.2], [7.5, 17.0]];
  for (const [zc, yc] of pts) if (Math.abs(z - zc) / 1.4 + Math.abs(y - yc) / 1.0 <= 1 && Math.abs(x) > 1.5) return BRANCO;
  return null;
}

function montar() {
  const m = P.criar('suicune', { semente: 245 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'cabeca', [0, 21, -8.5], 'corpo');
  grupo(m, 'juba', [0, 23, -6], 'cabeca');
  grupo(m, 'cauda', [0, 17.5, 9], 'corpo');
  const pernas = [['pd_dir', 3.2, -5.6], ['pd_esq', -3.2, -5.6], ['pt_dir', 3.2, 7.0], ['pt_esq', -3.2, 7.0]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 14, z], 'raiz');

  // Tronco esguio e peito branco.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17.2, 1.0], raios: [4.2, 3.8, 9.8], passo: 0.9, cor: AZUL, escala: 2, mundo: manchas });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 17.6, -7.2], raios: [3.6, 4.4, 3.2], passo: 0.9, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  // pescoço
  cubo(m, { nome: 'pescoco', grupo: 'corpo', de: [-2.2, 18.4, -10.2], ate: [2.2, 23.0, -6.2], cor: AZUL, rot: [20, 0, 0], origem: [0, 20, -8] });

  // Patas finas e compridas; pés azul-escuros arredondados.
  for (const [g, x, z] of pernas) {
    const tras = z > 0;
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 1.6, 9.0, z - 2.0], ate: [x + 1.6, 16.0, z + 2.0], cor: AZUL,
      faces: { [x > 0 ? 'east' : 'west']: { pintar: (p) => P.losango(p, p.w / 2, p.h * 0.4, p.w * 0.25, p.h * 0.15, BRANCO) } } });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.0, 1.4, z - 1.0], ate: [x + 1.0, 9.6, z + 1.0], cor: AZUL, rot: [tras ? 8 : -4, 0, 0], origem: [x, 9.4, z] });
    cubo(m, { nome: g + '_pe', grupo: g, de: [x - 1.4, 0, z - 2.4], ate: [x + 1.4, 1.6, z + 1.0], cor: AZUL_ESC,
      faces: { north: { pintar: (p) => { p.ret(Math.round(p.w / 3), 0, 1, p.h, '#3e8ca4'); p.ret(Math.round(p.w * 2 / 3), 0, 1, p.h, '#3e8ca4'); } } } });
  }

  // Cabeça: crânio azul, focinho branco fino, olhos vermelhos, bigodes brancos pendentes.
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 22.8, -10.2], raios: [2.8, 2.6, 3.0], passo: 0.8, cor: AZUL });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.6, 20.6, -15.4], ate: [1.6, 22.8, -11.6], cor: BRANCO, escala: 4,
    faces: { north: { pintar: (p) => p.ret(Math.round(p.w * 0.38), 0, Math.round(p.w * 0.24), Math.round(p.h * 0.3), '#4a5a6a') } } });
  cubo(m, { nome: 'testa', grupo: 'cabeca', de: [-1.8, 22.6, -13.8], ate: [1.8, 24.4, -11.0], cor: BRANCO });
  for (const s of [1, -1]) {
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 1.95 - 0.6, 22.6, -13.4], ate: [s * 1.95 + 0.6, 23.6, -12.0], cor: OLHO,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { p.preencher('#f8f8f8'); P.elipse(p, p.w * 0.35, p.h / 2, p.w * 0.3, p.h * 0.45, OLHO); } } } });
    tubo(m, { nome: 'bigode_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', pts: [[s * 1.2, 20.8, -13.4, 0.9], [s * 1.8, 18.0, -13.0, 0.8], [s * 2.2, 14.6, -11.8, 0.6], [s * 2.0, 12.4, -10.4, 0.3]], cor: BRANCO, esp: 0.6 });
    // orelhas pequenas
    ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.0, 24.2, -9.2], b: [s * 3.4, 25.8, -8.0], r0: 1.2, r1: 0.3, cor: AZUL_ESC, n: 2 });
  }
  // Crista: leque alto azul-petróleo, de diamante, inclinado para trás, com nervuras claras.
  const crista = (p) => { p.preencher(CRISTA); for (const fx of [0.3, 0.5, 0.7]) p.ret(Math.round(p.w * fx), 0, 1, p.h, CRISTA_CLARA); };
  [[0, 6.6, 3.6], [-22, 5.0, 2.2], [22, 5.0, 2.2]].forEach(([ang, alt, larg], i) => {
    const c = { nome: 'crista_' + i, grupo: 'cabeca', de: [-larg / 2, 24.0, -12.0], ate: [larg / 2, 24.0 + alt, -11.0], cor: CRISTA, rot: [-30, 0, ang], origem: [0, 24.0, -11.5], escala: 3,
      faces: { north: { pintar: crista }, south: { pintar: crista } } };
    cubo(m, c);
    ponta(m, { nome: 'crista_ponta_' + i, grupo: 'cabeca', a: [Math.sin(-ang * Math.PI / 180) * alt * 0.9, 24.0 + alt * 0.87 * Math.cos(30 * Math.PI / 180), -11.5 + alt * 0.5], b: [Math.sin(-ang * Math.PI / 180) * (alt + 2.4), 24.0 + (alt + 2.4) * 0.8, -11.5 + (alt + 2.4) * 0.55], r0: larg * 0.8, r1: 0.3, cor: CRISTA, n: 2, esp: 0.4 });
  });

  // Juba roxa: massa ondulada que nasce na nuca e flutua para trás, alta, sobre as costas.
  const pts = [[0, 24.2, -8.4, 4.6], [0, 26.6, -4.6, 5.6], [0, 27.2, -0.4, 6.0], [0, 26.4, 3.6, 5.4], [0, 27.4, 7.4, 4.4], [0, 26.0, 11.0, 3.0], [0, 26.8, 13.8, 1.4]];
  tubo(m, { nome: 'juba', grupo: 'juba', pts, cor: (i) => [ROXO_ESC, ROXO, ROXO_CLARO, ROXO, ROXO_CLARO, ROXO, ROXO_CLARO][i], esp: 0.8, escala: 2 });
  // camada de baixo da juba, mais escura e larga (dá volume)
  tubo(m, { nome: 'juba_baixo', grupo: 'juba', pts: [[0, 22.6, -6.6, 4.0], [0, 23.6, -2.0, 5.0], [0, 23.2, 2.6, 4.8], [0, 24.0, 7.0, 3.4]], cor: ROXO_ESC, esp: 1.1 });
  // mechas nas pontas
  [[1.8, 25.2, 12.0], [-1.6, 25.6, 9.8], [0, 28.6, 10.6]].forEach(([x, y, z], i) => ponta(m, { nome: 'mecha_' + i, grupo: 'juba', a: [x, y, z], b: [x * 1.6, y + (i === 2 ? 1.6 : -1.2), z + 4.0], r0: 1.8, r1: 0.3, cor: ROXO, n: 2 }));

  // Caudas: duas fitas brancas longas fazendo laços para trás e para os lados.
  for (const s of [1, -1]) {
    tubo(m, { nome: 'fita_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cauda', pts: [[s * 0.6, 17.6, 9.2, 1.4], [s * 2.0, 19.6, 12.6, 1.5], [s * 3.6, 22.8, 13.4, 1.5], [s * 5.6, 22.4, 10.0, 1.4], [s * 6.2, 17.6, 7.6, 1.4], [s * 6.0, 13.2, 9.4, 1.3], [s * 5.6, 12.0, 13.6, 1.1], [s * 5.0, 15.4, 17.0, 0.9]],
      cor: (i) => (i % 2 ? BRANCO : BRANCO_SOMBRA), esp: 0.35 });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 24,
    extras: { ground_idle: [P.rot('juba', [[0, 0, 0, 0], [1.2, -4, 3, 0], [2.4, 0, 0, 0]])] },
  });
  return m;
}
module.exports = { montar };
