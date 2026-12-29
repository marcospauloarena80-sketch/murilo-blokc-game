'use strict';
// Fezandipiti (#1016) — faisão alto e elegante: pescoço longo branco, cabeça branca redonda com capuz preto em domo
// e coroa de chifres dourados em crescente, máscara rosa-violeta sobre o olho escuro de risco vermelho, bico
// rosa curvo, barbelas rosa longas; corpo preto coberto pelas asas pretas de pontas marrom-alaranjadas (a asa
// direita entreaberta); laço rosa no peito com duas correntes de anéis rosados redondos pendendo; pernas finas
// laranja com garras pretas; cauda longa marrom-alaranjada com faixa branca e ponta enrolada.
// Referência: arte oficial #1016 (só olhada).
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
const { cubo, grupo, elipsoide } = P;
// Tubo de rotação correta (lib/a4_formas) para pescoço curvo, penas das asas e elos redondos.
const A4 = require('./lib/a4_formas');

const PRETO = '#2e2c34';
const PRETO_CLARO = '#46434e';
const BRANCO = '#f2f0f2';
const BRANCO_SOMBRA = '#d8d4dc';
const ROSA = '#d65cb8';
const ROSA_ESC = '#a83a8e';
const LARANJA = '#e0782a';
const MARROM = '#a44a1e';
const DOURADO = '#d8b030';
const DOURADO_ESC = '#a88420';
const GARRA = '#1e1c22';
const OLHO_VERM = '#d0402a';
const VIOLETA = '#b84aa6';

// Elo de corrente redondo (anel de tubo) centrado em c, no plano XY (de frente).
function elo(m, nome, g, c, r, e, cor) {
  const pts = [];
  for (let i = 0; i <= 10; i++) { const a = i / 10 * Math.PI * 2; pts.push([c[0] + Math.cos(a) * r, c[1] + Math.sin(a) * r, c[2], e]); }
  return A4.tubo(m, { nome, grupo: g, esp: 1, cor, pts });
}

function montar() {
  const m = P.criar('fezandipiti', { semente: 1016 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 0], 'raiz');
  grupo(m, 'cabeca', [0, 21, -1], 'corpo');
  grupo(m, 'asa_dir', [4.2, 19, 0], 'corpo');
  grupo(m, 'asa_esq', [-4.2, 19, 0], 'corpo');
  grupo(m, 'perna_dir', [1.8, 9, 1], 'raiz');
  grupo(m, 'perna_esq', [-1.8, 9, 1], 'raiz');
  grupo(m, 'cauda', [0, 11, 5], 'corpo');

  // Corpo preto.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 14.6, 1.4], raios: [5.4, 6.2, 6.2], passo: 1.0, cor: PRETO, cor_topo: PRETO_CLARO });

  // Pescoço branco longo em curva (sobe e avança), cabeça branca arredondada com capuz preto em domo,
  // máscara rosa-violeta sobre os olhos, olho escuro de pálpebra baixa com risco vermelho embaixo, bico
  // rosa curvo; coroa de chifres dourados em crescente; plumas e barbelas rosa longas.
  A4.tubo(m, { nome: 'pescoco', grupo: 'cabeca', esp: 1, cor: (i) => (i < 1 ? BRANCO_SOMBRA : BRANCO),
    pts: [[0, 17.6, -2.6, 4.4], [0, 21.4, -2.2, 3.6], [0, 24.8, -2.6, 3.1], [0, 27.8, -3.8, 2.9], [0, 30.0, -5.2, 2.8], [0, 31.2, -6.0, 2.8]] });
  const cabC = [0, 32.4, -6.6];
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: cabC, raios: [3.2, 3.0, 3.9], passo: 0.45, cor: BRANCO, escala: 4,
    mundo: (x, y, z) => {
      const ly = y - cabC[1], lz = z - cabC[2], ax = Math.abs(x);
      if (ly > 1.1) return PRETO;                                   // capuz
      if (ly > 0.1 && ly <= 1.1) return lz < 1.8 ? ROSA : PRETO;    // máscara rosa-violeta sobre os olhos
      if (ax > 1.1 && ly > -0.95 && ly <= 0.1 && lz > -3.3 && lz < -0.2) return ly < -0.55 ? OLHO_VERM : PRETO; // olho + risco vermelho
      return null;
    } });
  // domo do capuz um pouco mais largo que a cabeça
  elipsoide(m, { nome: 'capuz', grupo: 'cabeca', centro: [0, 34.6, -6.0], raios: [3.4, 1.8, 4.0], camadas: 4, cor: PRETO, cor_topo: PRETO_CLARO });
  // bico rosa curvo para baixo
  A4.ponta(m, { nome: 'bico', grupo: 'cabeca', a: [0, 32.0, -10.0], b: [0, 30.6, -12.4], curva: [0, -0.6, 0.4], r0: 1.5, r1: 0.35, n: 3, cor: (i) => (i < 2 ? ROSA : ROSA_ESC) });
  // plumas rosa no alto do capuz, deitadas para trás
  for (const s2 of [1, -1]) A4.tubo(m, { nome: 'pluma_' + (s2 > 0 ? 'dir' : 'esq'), grupo: 'cabeca', esp: 0.5, cor: VIOLETA,
    pts: [[s2 * 1.0, 34.4, -9.0, 1.2], [s2 * 1.4, 35.4, -7.0, 1.0], [s2 * 1.8, 35.6, -5.0, 0.6]] });
  // coroa: chifres dourados em crescente ao redor do capuz (curvando para cima)
  [[-60, 0], [-20, 1], [25, 1], [65, 0], [180, 1]].forEach(([ang, k], i) => {
    const a = ang * Math.PI / 180, dx = Math.sin(a), dz = -Math.cos(a);
    const base = [dx * 2.9, 34.8, -6.0 + dz * 3.3];
    A4.ponta(m, { nome: 'chifre_' + i, grupo: 'cabeca', a: base, b: [base[0] + dx * 3.0, 37.8 + k * 0.6, base[2] + dz * 2.4], curva: [dx * 1.2, -1.4, dz * 1.2],
      r0: 1.5, r1: 0.3, n: 4, esp: 0.7, cor: (j) => (j < 1 ? DOURADO_ESC : DOURADO) });
  });
  // barbelas rosa longas: descem dos lados da cabeça e terminam numa ponta recortada
  for (const s2 of [1, -1]) {
    const L = s2 < 0 ? 1 : 0.7; // a esquerda é a mais longa (como na arte)
    A4.tubo(m, { nome: 'barbela_' + (s2 > 0 ? 'dir' : 'esq'), grupo: 'cabeca', esp: 0.5, cor: (i) => (i < 3 ? ROSA : VIOLETA),
      pts: [[s2 * 2.8, 33.2, -4.6, 1.6], [s2 * 4.2, 31.6, -3.0, 1.5], [s2 * 5.2, 31.6 - 3.2 * L, -2.4, 1.4], [s2 * 5.8, 31.6 - 6.0 * L, -2.8, 1.3], [s2 * 6.8, 31.6 - 7.4 * L, -3.4, 1.8], [s2 * 8.0, 31.6 - 7.0 * L, -3.6, 0.6]] });
  }

  // Laço rosa no peito (dois laços e nó) e duas correntes de anéis rosados redondos pendendo.
  for (const s2 of [1, -1]) elipsoide(m, { nome: 'laco_' + (s2 > 0 ? 'dir' : 'esq'), grupo: 'corpo', centro: [s2 * 2.2, 17.8, -5.0], raios: [2.2, 1.5, 0.9], camadas: 3, cor: ROSA_ESC, cor_topo: ROSA });
  elipsoide(m, { nome: 'laco_no', grupo: 'corpo', centro: [0, 17.8, -5.6], raios: [0.9, 1.1, 0.8], camadas: 3, cor: ROSA_ESC });
  for (const s2 of [1, -1]) for (let k = 0; k < 3; k++) {
    const c = [s2 * (1.8 + k * 0.6), 14.6 - k * 2.3, -5.4 - k * 0.3];
    elo(m, `elo_${s2 > 0 ? 'd' : 'e'}${k}`, 'corpo', c, 1.25, 0.6, k % 2 ? ROSA_ESC : ROSA);
  }

  // Asas pretas grandes como capa: ombro arredondado e penas longas curvas (sobrepostas ao longo do corpo),
  // pretas com a ponta marrom e a borda laranja; a direita mais aberta.
  for (const s2 of [1, -1]) {
    const g = s2 > 0 ? 'asa_dir' : 'asa_esq';
    const ab = s2 > 0 ? 3.6 : 1.2;
    elipsoide(m, { nome: g + '_ombro', grupo: g, centro: [s2 * 5.2, 18.0, 1.0], raios: [2.2, 3.4, 5.6], passo: 0.9, cor: PRETO, cor_topo: PRETO_CLARO });
    for (let k = 0; k < 7; k++) {
      const z0 = -3.6 + k * 1.9, comp = 9.0 + k * 1.1, x0 = s2 * 6.0;
      const pts = [];
      for (let i = 0; i <= 5; i++) {
        const t = i / 5;
        pts.push([x0 + s2 * (Math.sin(t * Math.PI) * 1.6 + t * ab * (1 + k * 0.2)), 20.4 - t * comp, z0 + t * (2.0 + k * 0.5), 1.0 - t * 0.35]);
      }
      A4.tubo(m, { nome: `${g}_pena${k}`, grupo: g, esp: 3.6, escala: 2, pts, cor: (i, N) => (i < N - 2 ? PRETO : (i < N - 1 ? MARROM : LARANJA)) });
    }
  }

  // Pernas finas laranja com faixa branca e garras pretas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    cubo(m, { nome: g + '_coxa', grupo: g, de: [s * 1.8 - 1.0, 6.6, 0], ate: [s * 1.8 + 1.0, 10.2, 2], cor: BRANCO });
    cubo(m, { nome: g + '_canela', grupo: g, de: [s * 1.8 - 0.6, 1, 0.4], ate: [s * 1.8 + 0.6, 6.8, 1.6], cor: LARANJA });
    cubo(m, { nome: g + '_pe', grupo: g, de: [s * 1.8 - 1.4, 0, -1.6], ate: [s * 1.8 + 1.4, 1.2, 2], cor: LARANJA });
    for (let k = -1; k <= 1; k++) cubo(m, { nome: `${g}_garra${k + 1}`, grupo: g, de: [s * 1.8 + k * 0.9 - 0.3, 0, -3.2], ate: [s * 1.8 + k * 0.9 + 0.3, 0.8, -1.6], cor: GARRA });
  }

  // Cauda longa: marrom-alaranjada, faixa branca, ponta laranja enrolada para cima.
  tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 11, 6, 5.4], [0, 8.4, 10.5, 5.6], [0, 5.6, 15, 5.0], [0, 3.4, 19.5, 4.4], [0, 2.2, 23, 3.6], [0, 2.6, 25.4, 2.6], [0, 4.4, 26.6, 1.8], [0, 5.6, 25.2, 1.2]],
    cor: [MARROM, MARROM, LARANJA, BRANCO, LARANJA, LARANJA, LARANJA], esp: 0.3 });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 24, voa: true,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  return m;
}
module.exports = { montar };
