'use strict';
// Calyrex Cavaleiro Sombrio (#898, forma Shadow Rider) — Calyrex montado no Spectrier, os dois juntos
// (composto como calyrex_ice.js compõe Calyrex + Glastrier):
//  Spectrier: cavalo fantasma esguio preto de pescoço comprido arqueado, pernas finas e curvas com meias
//  roxas nos cascos, crina roxa em longas línguas de fumaça onduladas descendo pelos lados até perto do chão (rosto preto
//  e olho branco à mostra), clareando em lilás e terminando em baforadas, cauda lilás ondulada; uma rédea
//  azul envolvendo o pescoço e indo até as mãos do Calyrex. Geometria baseada em spectrier.js (copiada e ajustada aqui; spectrier.js não foi alterado).
//  Calyrex: sentado no dorso, inclinado à frente — corpinho branco, pernas finas abraçando os flancos, capa
//  de folhas branco-acinzentadas e lilás-azuladas nos ombros, e a cabeça (lib/c_c3.js → cabecaCalyrex, a
//  mesma do calyrex.js em escala 0,72) com o bulbo verde-água claro desta forma, coroa clara, pétalas
//  brancas, rosto de olhos azuis e colar de contas. Referência: arte oficial da forma (só olhada).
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
const { cabecaCalyrex } = require('./lib/c_c3');

const PRETO = '#2a2c30';
const PRETO_CL = '#3c3e44';
const ROXO = '#5a3fa8';
const ROXO_ESC = '#3e2a80';
const ROXO_CL = '#8a6cd0';
const LILAS = '#b8a8dc';
const BRANCO = '#f2f0f8';
const REDEA = '#2c3c9c';
const CAL = {
  bulbo: '#5cb49c', bulbo_cl: '#a6e0cc', bulbo_esc: '#2e6e5e', coroa: '#b4dcd4',
  branco: '#f6f5f8', branco_som: '#dcdae2', olho: '#4a7ac8', conta: '#1f4a3a', conta_cl: '#6a86c8',
};
const CAPA = '#d6d4dc';
const LILAS_F = '#8a90d0';
const LILAS_F_ESC = '#4e5498';

function montar() {
  const m = P.criar('calyrex_shadow', { semente: 8982 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27.4, -9.5], 'corpo');
  grupo(m, 'cauda', [0, 18.5, 9], 'corpo');
  const pernas = [['pd_dir', 2.4, -5.6], ['pd_esq', -2.4, -5.6], ['pt_dir', 2.4, 6.0], ['pt_esq', -2.4, 6.0]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 15, z], 'raiz');

  // Corpo preto alongado, garupa arredondada.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17.6, 0.4], raios: [3.8, 3.8, 9.2], passo: 0.9, cor: PRETO, cor_topo: PRETO_CL });
  elipsoide(m, { nome: 'garupa', grupo: 'corpo', centro: [0, 18.4, 6.0], raios: [3.9, 3.6, 3.8], passo: 0.9, cor: PRETO, cor_topo: PRETO_CL });

  // Pernas finas e curvas (joelho/jarrete marcados), meias roxas nos cascos.
  for (const [g, x, z] of pernas) {
    const tras = z > 0;
    tubo(m, { nome: g + '_perna', grupo: g, esp: 1, cor: [PRETO, PRETO_CL, PRETO_CL],
      pts: tras ? [[x, 16.6, z, 2.8], [x, 12.4, z + 1.6, 1.8], [x, 7.6, z + 0.4, 1.2], [x, 3.2, z - 0.4, 1.0]]
        : [[x, 16.6, z, 2.4], [x, 10.6, z - 0.9, 1.5], [x, 6.6, z - 0.2, 1.1], [x, 3.2, z + 0.3, 1.0]] });
    cubo(m, { nome: g + '_meia', grupo: g, de: [x - 0.9, 0, z - 1.1 + (tras ? -0.4 : 0.3)], ate: [x + 0.9, 3.4, z + 0.8 + (tras ? -0.4 : 0.3)], cor: ROXO, escala: 3,
      faces: { north: { pintar: (p) => p.ret(0, 0, p.w, 1, ROXO_CL) } } });
  }

  // Pescoço comprido, arqueado para cima; cabeça alta inclinada para baixo, visível de frente.
  tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1.0, cor: PRETO, pts: [[0, 18.0, -6.6, 4.0], [0, 22.4, -9.0, 3.2], [0, 26.4, -10.4, 2.7], [0, 29.0, -10.6, 2.5]] });
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-1.9, 27.4, -14.4], ate: [1.9, 31.4, -10.0], cor: PRETO, rot: [-35, 0, 0], origem: [0, 29.4, -12.0] });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.5, 24.0, -17.0], ate: [1.5, 28.0, -13.4], cor: PRETO_CL, rot: [-35, 0, 0], origem: [0, 26.0, -15.0] });
  for (const s of [1, -1]) {
    ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 1.1, 30.6, -10.6], b: [s * 1.6, 33.4, -10.0], r0: 1.4, r1: 0.3, n: 2, esp: 0.6, cor: PRETO });
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 1.92 - (s > 0 ? 0 : 0.2), 28.2, -14.2], ate: [s * 1.92 + (s > 0 ? 0.2 : 0), 29.2, -12.4], cor: BRANCO, ruido: 0,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { p.preencher(BRANCO); p.ret(0, p.h - 1, p.w, 1, ROXO_CL); } } } });
  }

  // Crina roxa: topete curto deitado para trás e mechas curtas na nuca (o rosto fica livre); o grosso da crina
  // são longas línguas de fumaça que descem ondulando pelos dois lados do pescoço e dos ombros quase até o
  // chão, escurecidas no alto e clareando em lilás, terminando em baforadas de fumaça.
  elipsoide(m, { nome: 'crina_topo', grupo: 'cabeca', centro: [0, 30.6, -9.0], raios: [2.2, 1.4, 3.0], camadas: 3, cor: ROXO, cor_topo: ROXO_CL });
  tubo(m, { nome: 'topete', grupo: 'cabeca', esp: 0.6, cor: (i) => (i < 1 ? ROXO : ROXO_CL), pts: [[0, 31.4, -11.2, 2.2], [0.4, 32.4, -9.6, 1.8], [0.8, 32.0, -8.2, 1.2], [1.2, 31.2, -7.2, 0.7]] });
  const mechas = [[1.8, -10.2, 0], [-1.8, -10.0, 1], [2.0, -8.6, 2], [-2.0, -8.4, 3]];
  for (const [x, z, k] of mechas) {
    const pts = [];
    for (let i = 0; i <= 5; i++) {
      const t = i / 5;
      pts.push([x * (1 + t * 0.5) + Math.sin(t * 7 + k) * 0.5, 30.6 - t * 6.0, z + t * 1.2 + Math.cos(t * 6 + k) * 0.5, 2.0 - t * 1.0]);
    }
    tubo(m, { nome: 'mecha_' + k, grupo: 'cabeca', esp: 0.7, cor: (i) => (i < 2 ? ROXO_ESC : ROXO), pts });
  }
  // línguas de fumaça: saem da crista do pescoço, descem ondulando pelos lados até perto do chão
  const linguas = [[29.0, -10.4, 0, 3.4], [27.0, -10.0, 1, 4.6], [24.8, -9.0, 2, 5.6], [22.6, -7.8, 3, 4.0]];
  for (const s of [1, -1]) for (const [y0, z0, k, abre] of linguas) {
    const pts = [], n = 10, fim = 3.0 + (k % 2) * 1.6;
    for (let i = 0; i <= n; i++) {
      const t = i / n, ond = Math.sin(t * 9 + k * 1.7 + (s > 0 ? 0 : 1.3));
      pts.push([s * (1.4 + t * abre + ond * 1.1 * t), y0 - t * (y0 - fim), z0 + t * (3.0 + k * 1.2) + Math.cos(t * 7 + k) * 1.0 * t, 2.3 - t * 0.9 + Math.max(0, ond) * 0.5 * t]);
    }
    const nm = `fumaca_${s > 0 ? 'dir' : 'esq'}_${k}`;
    tubo(m, { nome: nm, grupo: 'corpo', esp: 0.6, cor: (i, N) => (i < 2 ? ROXO_ESC : (i < 5 ? ROXO : (i < 8 ? ROXO_CL : LILAS))), pts });
    const e = pts[n];
    elipsoide(m, { nome: nm + '_baforada', grupo: 'corpo', centro: [e[0] + s * 0.6, e[1] - 0.2, e[2] + 0.6], raios: [1.8, 0.9, 1.6], camadas: 2, cor: LILAS, cor_topo: '#d8ccf0' });
  }

  // Cauda lilás ondulada.
  const ptsC = [];
  for (let i = 0; i <= 6; i++) { const t = i / 6; ptsC.push([Math.sin(t * 8) * 0.8, 18.6 - t * 12.0, 9.2 + t * 4.0 + Math.sin(t * 6) * 1.0, 3.6 - t * 1.8]); }
  tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.9, cor: (i) => (i < 1 ? ROXO_CL : LILAS), pts: ptsC });

  // Calyrex sentado no dorso, inclinado à frente.
  const C = 'calyrex';
  grupo(m, C, [0, 22, 3], 'corpo');
  elipsoide(m, { nome: 'cal_corpo', grupo: C, centro: [0, 26.0, 3.0], raios: [2.5, 3.4, 2.2], passo: 0.7, cor: CAL.branco, cor_topo: CAL.branco });
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    // pernas finas abraçando os flancos
    tubo(m, { nome: 'cal_perna_' + n, grupo: C, esp: 1, cor: CAL.branco, pts: [[s * 1.6, 23.6, 3.0, 1.4], [s * 4.0, 21.2, 2.4, 1.3], [s * 4.4, 17.2, 1.2, 1.1], [s * 4.1, 15.2, 0.2, 0.6]] });
    // braços para a frente segurando a rédea
    tubo(m, { nome: 'cal_braco_' + n, grupo: C, esp: 1, cor: CAL.branco, pts: [[s * 2.0, 26.6, 2.4, 0.9], [s * 2.6, 25.2, 0.2, 0.8], [s * 2.2, 24.8, -2.0, 0.8]] });
    // capa de folhas nos ombros: uma clara e uma lilás para trás e para o lado
    ponta(m, { nome: 'cal_capa_' + n, grupo: C, a: [s * 1.4, 27.4, 3.6], b: [s * 4.6, 24.8, 6.2], r0: 2.6, r1: 0.4, n: 2, esp: 0.4, cor: CAPA });
    ponta(m, { nome: 'cal_folha_' + n, grupo: C, a: [s * 1.8, 26.8, 4.0], b: [s * 7.0, 25.2, 5.6], curva: [0, -0.6, 0], r0: 2.2, r1: 0.3, n: 3, esp: 0.35, cor: (i) => (i < 1 ? LILAS_F_ESC : LILAS_F) });
  }
  // rédea azul: das mãos, pelos lados do pescoço, dando a volta na frente do peito do cavalo
  for (const s of [1, -1]) tubo(m, { nome: 'redea_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', esp: 1, cor: REDEA,
    pts: [[s * 2.2, 24.8, -2.2, 0.55], [s * 3.0, 23.4, -6.0, 0.55], [s * 2.8, 21.6, -8.8, 0.55], [s * 1.2, 21.0, -10.0, 0.55], [0, 21.0, -10.3, 0.55]] });
  cabecaCalyrex(m, { grupo: C, c: [0, 29.4, 2.6], k: 0.72, cores: CAL });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 26,
  });
  return m;
}
module.exports = { montar };
