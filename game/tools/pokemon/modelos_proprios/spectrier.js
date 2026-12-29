'use strict';
// Spectrier (#897) — cavalo fantasma esguio: corpo e pescoço pretos, pernas finas com "meias" roxas nos
// cascos; crina roxa longa que cai para a frente sobre o rosto em mechas onduladas que terminam
// esfumaçadas (lilás); orelhas pretas; olho branco aparecendo entre as mechas; cauda lilás ondulada.
// Referência: arte oficial #897 (só olhada).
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

const PRETO = '#2a2c30';
const PRETO_CL = '#3c3e44';
const ROXO = '#5a3fa8';
const ROXO_ESC = '#3e2a80';
const ROXO_CL = '#8a6cd0';
const LILAS = '#b8a8dc';
const BRANCO = '#f2f0f8';

function montar() {
  const m = P.criar('spectrier', { semente: 897 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 0], 'raiz');
  grupo(m, 'cabeca', [0, 24, -8.5], 'corpo');
  grupo(m, 'cauda', [0, 18.5, 9], 'corpo');
  const pernas = [['pd_dir', 2.4, -5.6], ['pd_esq', -2.4, -5.6], ['pt_dir', 2.4, 6.0], ['pt_esq', -2.4, 6.0]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 15, z], 'raiz');

  // Corpo preto alongado, garupa arredondada.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17.6, 0.4], raios: [3.8, 3.8, 9.2], passo: 0.9, cor: PRETO, cor_topo: PRETO_CL });
  elipsoide(m, { nome: 'garupa', grupo: 'corpo', centro: [0, 18.4, 6.0], raios: [3.9, 3.6, 3.8], passo: 0.9, cor: PRETO, cor_topo: PRETO_CL });

  // Pernas finas pretas com meias roxas.
  for (const [g, x, z] of pernas) {
    const tras = z > 0;
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 1.4, 9.0, z - 1.6], ate: [x + 1.4, 16.4, z + 1.6], cor: PRETO, rot: [tras ? -6 : 4, 0, 0], origem: [x, 15, z] });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 0.9, 3.0, z - 0.9], ate: [x + 0.9, 9.6, z + 0.9], cor: PRETO_CL });
    cubo(m, { nome: g + '_meia', grupo: g, de: [x - 1.1, 0, z - 1.3], ate: [x + 1.1, 3.4, z + 1.1], cor: ROXO, escala: 3,
      faces: { north: { pintar: (p) => p.ret(0, 0, p.w, 1, ROXO_CL) } } });
  }

  // Pescoço subindo para a frente; cabeça inclinada para baixo.
  tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1.0, cor: PRETO, pts: [[0, 18.0, -6.6, 4.2], [0, 22.0, -8.6, 3.4], [0, 25.4, -9.6, 2.8]] });
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-1.9, 24.0, -13.4], ate: [1.9, 28.0, -9.0], cor: PRETO, rot: [-35, 0, 0], origem: [0, 26.0, -11.0] });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.5, 20.6, -16.0], ate: [1.5, 24.6, -12.4], cor: PRETO_CL, rot: [-35, 0, 0], origem: [0, 22.6, -14.0] });
  for (const s of [1, -1]) {
    ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 1.1, 27.2, -9.6], b: [s * 1.6, 30.0, -9.0], r0: 1.4, r1: 0.3, n: 2, esp: 0.6, cor: PRETO });
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 1.92 - (s > 0 ? 0 : 0.2), 24.8, -13.2], ate: [s * 1.92 + (s > 0 ? 0.2 : 0), 25.8, -11.4], cor: BRANCO, ruido: 0,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { p.preencher(BRANCO); p.ret(0, p.h - 1, p.w, 1, ROXO_CL); } } } });
  }

  // Crina roxa: topete sobre a testa e mechas longas onduladas caindo para a frente e para os lados.
  elipsoide(m, { nome: 'crina_topo', grupo: 'cabeca', centro: [0, 27.0, -8.6], raios: [2.4, 1.6, 3.4], camadas: 3, cor: ROXO, cor_topo: ROXO_CL });
  const mechas = [[1.6, -10.4, 0], [-1.6, -10.2, 1], [2.4, -8.6, 2], [-2.4, -8.4, 3], [0.4, -11.0, 4], [2.2, -6.8, 5], [-2.2, -6.6, 6]];
  for (const [x, z, k] of mechas) {
    const pts = [];
    for (let i = 0; i <= 5; i++) {
      const t = i / 5, y = 27.0 - t * (16.0 + (k % 3) * 2.0);
      pts.push([x * (1 + t * 0.6) + Math.sin(t * 7 + k) * 0.8, y, z - t * 2.6 + Math.cos(t * 6 + k) * 0.6, 2.0 - t * 1.1]);
    }
    tubo(m, { nome: 'mecha_' + k, grupo: 'cabeca', esp: 0.7, cor: (i) => (i < 2 ? ROXO_ESC : (i < 4 ? ROXO : LILAS)), pts });
  }
  // topete: mecha larga caindo da testa pela frente do rosto (cobre um dos olhos, como na arte)
  tubo(m, { nome: 'topete', grupo: 'cabeca', esp: 0.5, cor: (i) => (i < 2 ? ROXO : ROXO_CL), pts: [[-0.6, 28.4, -10.6, 2.6], [-1.2, 26.4, -13.2, 2.8], [-1.6, 23.4, -15.0, 2.4], [-1.2, 20.0, -16.0, 1.6], [-1.8, 16.6, -16.4, 0.8]] });
  // crina ao longo do pescoço (cai pelo lado)
  for (const s of [1, -1]) tubo(m, { nome: 'crina_pesc_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', esp: 0.6, cor: (i) => (i < 1 ? ROXO : ROXO_ESC),
    pts: [[s * 1.6, 25.0, -8.2, 2.4], [s * 2.6, 22.0, -6.6, 2.6], [s * 3.2, 18.4, -5.6, 2.0], [s * 3.6, 14.6, -5.4, 0.8]] });

  // Cauda lilás ondulada.
  const ptsC = [];
  for (let i = 0; i <= 6; i++) { const t = i / 6; ptsC.push([Math.sin(t * 8) * 0.8, 18.6 - t * 12.0, 9.2 + t * 4.0 + Math.sin(t * 6) * 1.0, 3.6 - t * 1.8]); }
  tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.9, cor: (i) => (i < 1 ? ROXO_CL : LILAS), pts: ptsC });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 26,
  });
  return m;
}
module.exports = { montar };
