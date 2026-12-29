'use strict';
// Sandy Shocks (#989) — paradoxo antigo do Magneton: três esferas azul-acinzentadas (uma em cima, duas
// embaixo lado a lado), cada uma com um olho grande amarelo de pupila preta e parafusos de cabeça em cruz
// nos lados; a de cima tem a marca roxa e três pontos sob o olho. Ímãs em ferradura cinza-aço: dois
// "braços" saindo da esfera de cima e duas "pernas" compridas e arqueadas sob as esferas de baixo, todos
// com pontas pintadas de vermelho e azul e cobertos por tufos espetados de areia de ferro preta.
// Referência: arte oficial #989 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide, frente } = P;

const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : o.cor;
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});

const ESFERA = '#b4cad8';
const ESFERA_ESC = '#8aa2b4';
const ESFERA_CLARO = '#d4e2ec';
const ACO = '#a2a6ae';
const ACO_ESC = '#70747e';
const VERMELHO = '#d03838';
const AZUL = '#4a8ee0';
const PRETO = '#26262c';
const PRETO_2 = '#3a3a42';
const AMARELO = '#f0e04a';
const ROXO = '#7a4a9a';

// Tufo espetado de areia de ferro: núcleo e espinhos em várias direções.
function tufo(m, g, nome, [x, y, z], r) {
  cubo(m, { nome: nome + '_nucleo', grupo: g, de: [x - r * 0.7, y - r * 0.6, z - r * 0.7], ate: [x + r * 0.7, y + r * 0.6, z + r * 0.7], cor: PRETO });
  const dirs = [[0, 0, 0], [0, 0, 45], [0, 0, -45], [0, 0, 90], [45, 0, 0], [-45, 0, 0], [0, 45, 30], [0, -45, -30], [60, 0, 60], [-60, 0, -60]];
  dirs.forEach((rot, i) => cubo(m, { nome: `${nome}_espinho_${i}`, grupo: g, de: [x - r * 0.22, y - r * 1.8, z - r * 0.18], ate: [x + r * 0.22, y + r * 1.8, z + r * 0.18],
    cor: i % 2 ? PRETO : PRETO_2, rot, origem: [x, y, z] }));
}
// Parafuso de cabeça em cruz, na lateral (lado s = ±1 em X).
function parafuso(m, g, nome, [x, y, z], s) {
  cubo(m, { nome: nome + '_haste', grupo: g, de: [x - 0.8 + s * 0.4, y - 0.5, z - 0.5], ate: [x + 0.8 + s * 0.4, y + 0.5, z + 0.5], cor: ACO_ESC });
  cubo(m, { nome: nome + '_cabeca', grupo: g, de: [x + s * 1.2 - 0.4, y - 1.2, z - 1.2], ate: [x + s * 1.2 + 0.4, y + 1.2, z + 1.2], cor: ACO, escala: 6,
    faces: { east: { pintar: (p) => { p.ret(0, Math.floor(p.h / 2), p.w, 1, ACO_ESC); p.ret(Math.floor(p.w / 2), 0, 1, p.h, ACO_ESC); } }, west: { pintar: (p) => { p.ret(0, Math.floor(p.h / 2), p.w, 1, ACO_ESC); p.ret(Math.floor(p.w / 2), 0, 1, p.h, ACO_ESC); } } } });
}
// Esfera com olho voltado para a frente.
function bola(m, g, nome, c, r, extra) {
  const e = elipsoide(m, { nome, grupo: g, centro: c, raios: [r, r, r], passo: 0.7, cor: ESFERA_ESC, cor_topo: ESFERA_CLARO, escala: 3 });
  const z = frente(e, c[0], c[1]) + 0.2;
  cubo(m, { nome: nome + '_olho', grupo: g, de: [c[0] - r * 0.62, c[1] - r * 0.62, z - 0.4], ate: [c[0] + r * 0.62, c[1] + r * 0.62, z + 1.4], cor: ESFERA, semBorda: true, ruido: 0, escala: 6,
    faces: { north: { pintar: (p) => {
      p.preencher(ESFERA);
      P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, PRETO);
      P.elipse(p, p.w / 2, p.h / 2, p.w * 0.45, p.h * 0.45, AMARELO);
      P.elipse(p, p.w * 0.5, p.h * 0.5, p.w * 0.1, p.h * 0.1, PRETO);
      if (extra) extra(p);
    } } } });
  return e;
}
// Ímã em ferradura: duas barras paralelas (caminho pts, deslocadas por ±off) com a ponta vermelha numa e
// azul na outra e um tufo preto na ponta de cada uma.
function ima(m, g, nome, pts, off, tufoR) {
  [[1, VERMELHO], [-1, AZUL]].forEach(([s, ponta]) => {
    const q = pts.map(p => [p[0] + off[0] * s, p[1] + off[1] * s, p[2] + off[2] * s, p[3]]);
    tubo(m, { nome: `${nome}_${s > 0 ? 'a' : 'b'}`, grupo: g, pts: q, cor: (i, n) => (i === n - 1 ? ponta : (i % 2 ? ACO : ACO_ESC)), esp: 1 });
    tufo(m, g, `${nome}_${s > 0 ? 'a' : 'b'}_tufo`, q[q.length - 1].slice(0, 3), tufoR);
  });
}

function montar() {
  const m = P.criar('sandy_shocks', { semente: 989 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 21, 0], 'raiz');
  grupo(m, 'cabeca', [0, 26, 0], 'corpo');
  grupo(m, 'braco_dir', [4, 30, 0], 'cabeca');
  grupo(m, 'braco_esq', [-4, 30, 0], 'cabeca');
  grupo(m, 'perna_dir', [4.6, 17, 0], 'corpo');
  grupo(m, 'perna_esq', [-4.6, 17, 0], 'corpo');

  // Esferas.
  bola(m, 'cabeca', 'bola_alta', [0, 30, 0], 4.8, (p) => {
    p.ret(Math.round(p.w * 0.6), Math.round(p.h * 0.08), Math.round(p.w * 0.22), 2, ROXO);
  });
  // três pontos sob o olho de cima
  const zA = -4.8;
  [-1.4, 0, 1.4].forEach((x, k) => cubo(m, { nome: 'ponto_' + k, grupo: 'cabeca', de: [x - 0.4, 25.9 + (k === 1 ? -0.3 : 0), zA + 1.6], ate: [x + 0.4, 26.7 + (k === 1 ? -0.3 : 0), zA + 2.4], cor: PRETO }));
  bola(m, 'corpo', 'bola_dir', [4.8, 21, 0], 4.8);
  bola(m, 'corpo', 'bola_esq', [-4.8, 21, 0], 4.8);
  parafuso(m, 'cabeca', 'paraf_alto_dir', [4.8, 30, 0], 1);
  parafuso(m, 'cabeca', 'paraf_alto_esq', [-4.8, 30, 0], -1);
  parafuso(m, 'corpo', 'paraf_dir', [9.6, 21, 0], 1);
  parafuso(m, 'corpo', 'paraf_esq', [-9.6, 21, 0], -1);

  // Braços (ímãs da esfera de cima): o direito sobe para fora, o esquerdo abre para baixo.
  ima(m, 'braco_dir', 'ima_braco_dir', [[3.6, 33.4, 0, 2.6], [7.0, 35.6, 0, 2.6], [10.6, 37.8, 0, 2.6], [13.4, 39.6, 0, 2.6]], [0, 0, 2.2], 2.4);
  ima(m, 'braco_esq', 'ima_braco_esq', [[-4.2, 31.6, 0, 2.6], [-8.2, 31.0, 0, 2.6], [-12.0, 29.6, 0, 2.6], [-14.6, 28.0, 0, 2.6]], [0, 0, 2.2], 2.4);
  tufo(m, 'braco_dir', 'tufo_curva_dir', [3.4, 34.2, 0], 2.0);
  tufo(m, 'braco_esq', 'tufo_curva_esq', [-3.4, 34.4, 0], 2.0);

  // Pernas: ímãs compridos e arqueados descendo de cada esfera de baixo até o chão.
  ima(m, 'perna_dir', 'ima_perna_dir', [[5.6, 17.0, 0, 2.8], [7.6, 12.0, 0, 2.8], [8.8, 7.0, 0, 2.8], [9.0, 2.6, 0, 2.8]], [2.2, 0, 0], 2.2);
  ima(m, 'perna_esq', 'ima_perna_esq', [[-5.6, 17.0, 0, 2.8], [-9.4, 13.4, 0, 2.8], [-12.0, 8.6, 0, 2.8], [-13.6, 4.6, 0, 2.8]], [0, 0, 2.6], 2.2);
  // a perna esquerda tem um segundo apoio curto no chão sob a esfera
  tubo(m, { nome: 'apoio_esq', grupo: 'perna_esq', pts: [[-3.6, 17.0, 0, 2.6], [-3.2, 9.0, 0, 2.6], [-3.0, 2.6, 0, 2.6]], cor: (i) => (i ? VERMELHO : ACO), esp: 1 });
  tufo(m, 'perna_esq', 'apoio_esq_tufo', [-3.0, 2.2, 0], 2.0);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pernas', passo: 14,
  });
  return m;
}
module.exports = { montar };
