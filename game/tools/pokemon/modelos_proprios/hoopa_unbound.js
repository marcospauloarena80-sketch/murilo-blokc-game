'use strict';
// Hoopa (#720, forma Libertada) — gênio grande de pé: pernas cinza-azuladas com listra magenta e
// tornozeleiras douradas, pés de unhas douradas; cinto dourado com saiote de franjas magenta; tronco
// coberto pelo colete magenta bojudo com o grande buraco escuro de aro dourado no ventre e bolsões nos
// ombros com cones cinza-escuros e furos; cabeça pequena cinza-azulada com bocarra de dentes, olhos
// amarelo-esverdeados bravos, chifres pretos grandes curvados para fora com aros dourados; juba magenta
// enorme subindo em labaredas; cauda longa cinza-azulada com bandeirola magenta na ponta; e os seis braços
// soltos flutuando em volta (antebraço, bracelete dourado, mão de garras escuras), dois com aros dourados.
// Referência: arte oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const AZUL = '#a2b2da';
const AZUL_CL = '#c2d0f0';
const AZUL_ESC = '#6e7598';
const MAGENTA = '#c43e7c';
const MAGENTA_CL = '#de5c96';
const MAGENTA_ESC = '#8e2458';
const OURO = '#ecd44c';
const OURO_ESC = '#c4a62a';
const PRETO = '#25212a';
const CHIFRE = '#3a3640';
const VERDE = '#c8e05a';

function montar() {
  const m = P.criar('hoopa_unbound', { semente: 7202 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 0], 'raiz');
  grupo(m, 'cabeca', [0, 29, -1], 'corpo');
  grupo(m, 'perna_dir', [4, 16, 1.4], 'corpo');
  grupo(m, 'perna_esq', [-4, 16, 1.4], 'corpo');
  grupo(m, 'cauda', [0, 16, 4], 'corpo');

  // Pernas: coxa, canela inclinada, pé com unhas douradas; listra magenta na frente, tornozeleira.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    A.segs(m, { nome: g, grupo: g, esp: 1, cor: AZUL, pts: [[4.0 * s, 16.4, 1.4, 4.0], [5.0 * s, 9.4, -1.4, 3.2], [5.2 * s, 3.4, 1.6, 2.4], [5.2 * s, 1.2, 0.8, 2.2]],
      pintar: () => (p, face) => { if (face === 'north') p.ret(Math.round(p.w * 0.35), 0, Math.max(1, Math.round(p.w * 0.3)), p.h, MAGENTA); } });
    A.anel(m, { nome: g + '_tornozelo', grupo: g, c: [5.2 * s, 3.2, 1.4], r: 1.7, e: 0.7, eixo: 'y', cor: OURO, cor2: OURO_ESC, n: 10 });
    cubo(m, { nome: g + '_pe', grupo: g, de: [5.2 * s - 1.6, 0, -2.4], ate: [5.2 * s + 1.6, 1.6, 2.0], cor: AZUL_ESC });
    F.ponta(m, { nome: g + '_unha', grupo: g, a: [5.2 * s, 0.8, -2.2], b: [5.2 * s, 1.6, -4.8], r0: 1.4, r1: 0.2, cor: OURO, n: 2, curva: [0, 0.6, 0] });
  }

  // Cinto dourado e saiote de franjas magenta.
  A.anel(m, { nome: 'cinto', grupo: 'corpo', c: [0, 17.6, 0.6], r: 5.4, e: 1.0, eixo: 'y', cor: OURO, cor2: OURO_ESC, n: 22 });
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 17.4, 0.6], raios: [5.0, 2.4, 4.4], camadas: 3, cor: AZUL_ESC, cor_topo: AZUL });
  for (let i = 0; i < 12; i++) {
    const a = (i / 12) * Math.PI * 2, x = Math.sin(a) * 5.0, z = 0.6 - Math.cos(a) * 4.4;
    F.ponta(m, { nome: 'franja_' + i, grupo: 'corpo', a: [x, 17.0, z], b: [x * 1.25, 12.6 + (i % 2) * 1.2, 0.6 + (z - 0.6) * 1.25], r0: 1.8, r1: 0.3, cor: i % 2 ? MAGENTA : MAGENTA_CL, n: 2, esp: 0.4 });
  }

  // Tronco: colete magenta bojudo, peito cinza-azulado no meio, grande buraco no ventre.
  elipsoide(m, { nome: 'colete', grupo: 'corpo', centro: [0, 23.4, 0.4], raios: [6.6, 5.6, 5.0], passo: 0.9, cor: MAGENTA_ESC, cor_topo: MAGENTA });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 25.4, -1.2], raios: [3.6, 3.0, 4.0], camadas: 5, cor: AZUL, cor_topo: AZUL_CL });
  cubo(m, { nome: 'buraco', grupo: 'corpo', de: [-2.8, 19.6, -5.2], ate: [2.8, 25.0, -4.0], cor: MAGENTA, semBorda: true, ruido: 0, escala: 5,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OURO); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.38, p.h * 0.38, PRETO); } } } });
  // Bolsões dos ombros: magenta, com cone cinza-escuro para fora e furo de aro dourado na frente.
  for (const s of [1, -1]) {
    elipsoide(m, { nome: s > 0 ? 'bolsao_dir' : 'bolsao_esq', grupo: 'corpo', centro: [6.6 * s, 26.2, 0.2], raios: [3.4, 3.6, 3.6], passo: 0.9, cor: MAGENTA_ESC, cor_topo: MAGENTA_CL });
    F.ponta(m, { nome: s > 0 ? 'cone_dir' : 'cone_esq', grupo: 'corpo', a: [9.4 * s, 26.6, 0.4], b: [12.8 * s, 27.6, 0.8], r0: 2.4, r1: 0.3, cor: CHIFRE, n: 3 });
    cubo(m, { nome: s > 0 ? 'furo_dir' : 'furo_esq', grupo: 'corpo', de: [6.6 * s - 1.4, 25.2, -3.8], ate: [6.6 * s + 1.4, 28.0, -3.0], cor: MAGENTA, semBorda: true, ruido: 0, escala: 5,
      faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OURO); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.34, p.h * 0.34, PRETO); } } } });
    // franjas magenta nas laterais do colete
    F.ponta(m, { nome: s > 0 ? 'aba_dir' : 'aba_esq', grupo: 'corpo', a: [6.2 * s, 22.6, -0.4], b: [8.4 * s, 19.0, -0.8], r0: 2.4, r1: 0.4, cor: MAGENTA, n: 2, esp: 0.5 });
  }

  // Cabeça pequena: bocarra de dentes, olhos bravos; chifres pretos grandes com aros dourados.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 31.0, -1.6], raios: [2.8, 2.8, 2.8], passo: 0.7, cor: AZUL, cor_topo: AZUL_CL });
  A.decal(m, cab, { nome: 'rosto', grupo: 'cabeca', x: [-2.4, 2.4], y: [29.0, 32.6], cor: AZUL, saliencia: 0.4, escala: 6, pintar: (p) => {
    // boca larga com dentes
    P.elipse(p, p.w / 2, p.h * 0.72, p.w * 0.46, p.h * 0.26, PRETO);
    for (let x = Math.round(p.w * 0.12); x < p.w * 0.88; x += 3) { p.ret(x, Math.round(p.h * 0.52), 2, 2, '#ffffff'); p.ret(x + 1, Math.round(p.h * 0.86), 2, 2, '#ffffff'); }
    // olhos
    for (const s of [-1, 1]) {
      const cx = p.w / 2 + s * p.w * 0.25;
      P.elipse(p, cx, p.h * 0.28, p.w * 0.12, p.h * 0.12, VERDE); P.elipse(p, cx, p.h * 0.3, p.w * 0.04, p.h * 0.08, PRETO);
      for (let k = 0; k < p.w * 0.26; k++) p.px(Math.round(cx - s * p.w * 0.14 + s * k), Math.round(p.h * 0.1 + k * 0.25), PRETO);
    }
  } });
  for (const s of [1, -1]) {
    const pts = [[2.4 * s, 31.6, -0.8, 1.8], [5.6 * s, 31.2, -1.0, 1.6], [8.4 * s, 32.4, -1.4, 1.3], [9.8 * s, 34.8, -1.6, 0.9], [10.0 * s, 37.0, -1.4, 0.4]];
    F.tubo(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: 'cabeca', esp: 1, cor: CHIFRE, pts });
    A.anel(m, { nome: s > 0 ? 'aro_chifre_dir' : 'aro_chifre_esq', grupo: 'cabeca', c: [4.4 * s, 31.4, -0.9], r: 1.5, e: 0.5, eixo: 'z', cor: OURO, cor2: OURO_ESC, n: 10 });
  }
  // Juba magenta enorme em labaredas.
  elipsoide(m, { nome: 'juba', grupo: 'cabeca', centro: [0, 34.4, 0.4], raios: [3.8, 3.0, 3.4], passo: 0.9, cor: MAGENTA_ESC, cor_topo: MAGENTA });
  [[0, 36.0, -0.6, 0.4, 44.0, -2.0, 3.2], [-1.8, 35.6, 0.6, -3.6, 42.0, 1.0, 2.8], [1.8, 35.6, 0.6, 3.4, 41.4, 0.0, 2.8], [0, 35.6, 2.2, -0.6, 41.0, 5.0, 2.8], [-3.2, 34.4, 1.0, -6.0, 38.4, 2.4, 2.2], [3.2, 34.4, 1.0, 6.0, 38.2, 1.6, 2.2], [0, 33.4, 3.0, 0.4, 36.6, 6.4, 2.4]]
    .forEach(([ax, ay, az, bx, by, bz, r], i) => F.ponta(m, { nome: 'labareda_' + i, grupo: 'cabeca', a: [ax, ay, az], b: [bx, by, bz], r0: r, r1: 0.4, cor: i % 2 ? MAGENTA : MAGENTA_CL, n: 3, curva: [0, 0, 0.6] }));
  // Gola de franjas magenta em volta do pescoço.
  for (let i = 0; i < 8; i++) {
    const a = (i / 8) * Math.PI * 2, x = Math.sin(a) * 3.0, z = -1.0 - Math.cos(a) * 3.0;
    F.ponta(m, { nome: 'gola_' + i, grupo: 'cabeca', a: [x * 0.6, 28.8, -1 + (z + 1) * 0.6], b: [x * 1.3, 28.6, -1 + (z + 1) * 1.3], r0: 1.6, r1: 0.3, cor: MAGENTA_CL, n: 1, esp: 0.5 });
  }

  // Cauda longa cinza-azulada com bandeirola magenta na ponta.
  A.segs(m, { nome: 'cauda', grupo: 'cauda', esp: 1, cor: (i) => (i % 2 ? AZUL : AZUL_ESC), pts: [[0, 16.6, 3.6, 3.4], [3.0, 14.6, 8.0, 2.8], [7.4, 15.6, 11.6, 2.2], [11.8, 17.6, 13.8, 1.6], [15.6, 19.4, 14.8, 1.0]] });
  F.ponta(m, { nome: 'bandeirola', grupo: 'cauda', a: [14.8, 19.0, 14.6], b: [19.6, 21.6, 15.4], r0: 2.8, r1: 0.3, cor: MAGENTA, n: 2, esp: 0.3 });

  // Seis braços soltos flutuando em volta: antebraço, bracelete dourado, mão com garras.
  const bracos = [
    ['braco_1', [8.6, 31.6, -2.0], [12.4, 35.0, -3.0], false], ['braco_2', [-8.6, 31.6, -2.0], [-12.4, 35.0, -3.0], false],
    ['braco_3', [11.0, 23.4, -2.4], [15.6, 22.0, -4.0], true], ['braco_4', [-11.0, 23.4, -2.4], [-15.6, 22.0, -4.0], true],
    ['braco_5', [9.4, 16.4, -2.0], [13.0, 13.0, -3.4], false], ['braco_6', [-9.4, 16.4, -2.0], [-13.0, 13.0, -3.4], false],
  ];
  for (const [g, a, b, aro] of bracos) {
    grupo(m, g, a, 'corpo');
    F.tubo(m, { nome: g + '_ante', grupo: g, esp: 1, cor: AZUL, pts: [[a[0], a[1], a[2], 2.2], [b[0], b[1], b[2], 2.0]] });
    const t = 0.25, w = [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];
    F.tubo(m, { nome: g + '_bracelete', grupo: g, esp: 1, cor: OURO, pts: [[...w, 2.8], [w[0] + (b[0] - a[0]) * 0.12, w[1] + (b[1] - a[1]) * 0.12, w[2] + (b[2] - a[2]) * 0.12, 2.8]] });
    const d = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], L = Math.hypot(...d), u = d.map(v => v / L);
    const mao = [b[0] + u[0] * 1.2, b[1] + u[1] * 1.2, b[2] + u[2] * 1.2];
    elipsoide(m, { nome: g + '_mao', grupo: g, centro: mao, raios: [1.6, 1.6, 1.4], camadas: 3, cor: AZUL_ESC, cor_topo: AZUL });
    [-0.9, 0, 0.9].forEach((k, i) => F.ponta(m, { nome: `${g}_garra_${i}`, grupo: g, a: [mao[0] + u[0] * 1.0, mao[1] + u[1] * 1.0 + k, mao[2] + u[2] * 1.0], b: [mao[0] + u[0] * 2.8, mao[1] + u[1] * 2.8 + k * 1.3 - 0.6, mao[2] + u[2] * 2.8 - 0.6], r0: 0.6, r1: 0.15, cor: PRETO, n: 1 }));
    if (aro) A.anel(m, { nome: g + '_aro', grupo: g, c: [mao[0] + Math.sign(mao[0]) * 1.6, mao[1] - 3.4, mao[2]], r: 3.0, e: 0.6, eixo: 'z', cor: OURO, cor2: OURO_ESC, n: 16 });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 18,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_1', 1], ['braco_2', -1], ['braco_3', 1], ['braco_4', -1], ['braco_5', 1], ['braco_6', -1]] });
  return m;
}
module.exports = { montar };
