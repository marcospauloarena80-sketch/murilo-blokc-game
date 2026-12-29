'use strict';
// Iron Valiant (#1006) — Paradoxo futuro que funde Gardevoir e Gallade: robô esguio de pé. Capacete verde
// em "cabelo" de Gardevoir com lóbulos laterais caindo (miolo rosa embaixo) e uma crista-lâmina verde bem
// alta; rosto branco com olhos vermelho-rosa; pontas brancas laterais; pescoço e cintura pretos e finos;
// tronco branco com ombreiras pintadas de rosa pontilhado; vestido longo de painéis verdes e brancos que
// se abrem até o chão (pontas rosa); pernas brancas finas com joelhos redondos aparecendo na fenda da
// frente; braço esquerdo com a longa lâmina rosa (pontilhada) apontando para baixo e para fora.
// Referência: arte oficial #1006 (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#f6f7f9';
const BRANCO_ESC = '#cdd1d8';
const VERDE = '#3f9e4a';
const VERDE_ESC = '#2b6e36';
const VERDE_CL = '#6cc46a';
const ROSA = '#ec3f86';
const ROSA_CL = '#ff9cc4';
const PRETO = '#2a2430';
const OLHO = '#d0204a';

const pontil = A.pontos(ROSA_CL, 12, 5);

function montar() {
  const m = P.criar('iron_valiant', { semente: 1006 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 17, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27.6, 0], 'corpo');
  grupo(m, 'braco_dir', [4.4, 25.6, 0], 'corpo');
  grupo(m, 'braco_esq', [-4.4, 25.6, 0], 'corpo');
  grupo(m, 'perna_dir', [1.6, 15, 0], 'corpo');
  grupo(m, 'perna_esq', [-1.6, 15, 0], 'corpo');
  grupo(m, 'vestido', [0, 17, 0], 'corpo');

  // Pernas brancas finas com joelho redondo e pé pontudo com frisos rosa.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    A.tubo(m, { nome: 'coxa_' + g, grupo: g, esp: 1, cor: BRANCO, pts: [[1.6 * s, 15.4, 0, 2.0], [1.7 * s, 9.6, -0.2, 1.8]] });
    elipsoide(m, { nome: 'joelho_' + g, grupo: g, centro: [1.7 * s, 9.4, -0.3], raios: [1.4, 1.4, 1.4], camadas: 3, cor: BRANCO_ESC });
    A.tubo(m, { nome: 'canela_' + g, grupo: g, esp: 1, cor: BRANCO, pts: [[1.7 * s, 9.2, -0.2, 1.8], [1.8 * s, 1.2, 0, 1.4]] });
    cubo(m, { nome: 'pe_' + g, grupo: g, de: [1.8 * s - 0.9, 0, -2.4], ate: [1.8 * s + 0.9, 1.4, 0.8], cor: BRANCO,
      faces: { north: { pintar: (p) => { p.ret(1, 0, 1, p.h, ROSA); p.ret(p.w - 2, 0, 1, p.h, ROSA); } } } });
  }

  // Quadril branco, cintura preta fina, tronco branco esguio com a fenda escura no peito.
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 16.8, 0.2], raios: [3.4, 1.6, 2.6], camadas: 3, cor: BRANCO });
  A.tubo(m, { nome: 'cintura', grupo: 'corpo', esp: 0.8, cor: PRETO, pts: [[0, 17.6, 0.2, 1.8], [0, 21.4, 0.2, 1.5]] });
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 23.6, 0.2], raios: [3.0, 3.0, 2.0], passo: 0.8, cor: BRANCO_ESC, cor_topo: BRANCO,
    mundo: (x, y, z) => (z < -1 && Math.abs(x) < 0.5 + (y - 21) * 0.12 && y < 25.6 ? PRETO : null) });
  A.tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1, cor: PRETO, pts: [[0, 25.8, 0.2, 1.0], [0, 27.8, 0.0, 0.9]] });
  // Ombreiras brancas com a placa rosa pontilhada por cima.
  for (const s of [1, -1]) {
    elipsoide(m, { nome: 'ombro_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', centro: [3.9 * s, 25.4, 0.2], raios: [1.8, 1.5, 1.7], camadas: 3, cor: BRANCO });
    cubo(m, { nome: 'placa_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', de: [3.0 * s - 1.4, 24.0, -2.2], ate: [3.0 * s + 1.4, 26.4, -1.4], cor: ROSA, semBorda: true, escala: 4, pintar: pontil, rot: [0, 0, 18 * s], origem: [3 * s, 25, -1.8] });
  }

  // Vestido: seis painéis em cone, da cintura ao chão (verde na frente e atrás, branco nos lados).
  const paineis = [[-30, VERDE, 4.6], [30, VERDE, 4.6], [-80, BRANCO, 5.2], [80, BRANCO, 5.2], [-135, VERDE, 4.8], [135, VERDE, 4.8], [180, BRANCO, 4.0]];
  paineis.forEach(([ang, cor, w], i) => {
    const a = ang * Math.PI / 180, dx = Math.sin(a), dz = -Math.cos(a);
    const ponta = cor === BRANCO && Math.abs(ang) < 120;
    const pint = (ult) => (p) => {
      // segmentos que descem ficam girados 180° em Z: a linha 0 da face é a ponta de baixo.
      P.degrade(p, cor === VERDE ? (ult ? VERDE_ESC : VERDE) : (ult ? BRANCO_ESC : BRANCO), cor === VERDE ? (ult ? VERDE : VERDE_CL) : BRANCO);
      if (cor === VERDE) p.ret(p.w - 1, 0, 1, p.h, BRANCO);
      if (!ult) return;
      if (ponta) { p.ret(0, 0, p.w, Math.round(p.h * 0.3), ROSA); pontil(p); }
      else if (cor === VERDE) p.ret(0, 0, p.w, Math.round(p.h * 0.18), '#9a8a5a');
    };
    const fc = (i, n) => { const q = pint(i === n - 1); return { north: { pintar: q }, south: { pintar: q }, east: { pintar: q }, west: { pintar: q } }; };
    A.tubo(m, { nome: 'painel_' + i, grupo: 'vestido', esp: 0.2, escala: 3, cor, faces: fc,
      pts: [[dx * 2.6, 17.8, dz * 2.2 + 0.2, w * 0.6], [dx * 5.0, 10.0, dz * 4.2 + 0.2, w], [dx * 6.6, 1.2, dz * 5.6 + 0.2, w * 0.8]] });
  });

  // Cabeça: rosto branco, olhos vermelhos; capacete verde com lóbulos laterais (miolo rosa) e crista alta.
  const cab = elipsoide(m, { nome: 'rosto', grupo: 'cabeca', centro: [0, 29.6, -0.4], raios: [2.3, 2.4, 2.2], camadas: 5, cor: BRANCO });
  A.decal(m, cab, { nome: 'olhos', grupo: 'cabeca', x: [-1.9, 1.9], y: [28.8, 30.6], cor: BRANCO, pintar: (p) => {
    for (const cx of [0.28, 0.72]) { P.elipse(p, p.w * cx, p.h * 0.52, p.w * 0.13, p.h * 0.36, PRETO); P.elipse(p, p.w * cx, p.h * 0.56, p.w * 0.09, p.h * 0.26, OLHO); }
  } });
  elipsoide(m, { nome: 'capacete', grupo: 'cabeca', centro: [0, 31.0, 0.8], raios: [3.4, 2.8, 3.2], passo: 0.7, cor: VERDE, cor_topo: VERDE_CL, chao: 29.8,
    mundo: (x, y, z) => (z < -1.4 && y < 31.4 && Math.abs(x) < 1.4 ? BRANCO : null) });
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    A.tubo(m, { nome: 'lobulo_' + n, grupo: 'cabeca', esp: 1, cor: (i) => (i === 2 ? ROSA : VERDE), pts: [[2.6 * s, 31.0, 0.2, 2.4], [3.0 * s, 28.6, -0.4, 2.4], [2.7 * s, 26.6, -0.6, 1.9], [2.3 * s, 25.4, -0.6, 1.2]] });
    A.ponta(m, { nome: 'ponta_' + n, grupo: 'cabeca', a: [3.2 * s, 30.4, 0.2], b: [5.6 * s, 31.2, 0.6], r0: 1.3, r1: 0.3, n: 2, cor: BRANCO });
  }
  // Crista-lâmina: fina em X, alta, levemente inclinada para trás.
  [[31.8, 34.0, 2.6], [34.0, 36.4, 2.0], [36.4, 38.4, 1.4], [38.4, 39.8, 0.8]].forEach(([a, b, d], i) =>
    cubo(m, { nome: 'crista_' + i, grupo: 'cabeca', de: [-0.55, a, 0.2 - d / 2 + i * 0.5], ate: [0.55, b, 0.2 + d / 2 + i * 0.5], cor: i % 2 ? VERDE_CL : VERDE, rot: [-8, 0, 0], origem: [0, 31.8, 0.2] }));

  // Braços: branco fino; o esquerdo carrega a longa lâmina rosa.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    A.tubo(m, { nome: 'braco_' + g, grupo: g, esp: 1, cor: BRANCO, pts: [[4.4 * s, 25.4, 0.2, 1.4], [5.8 * s, 21.6, -0.2, 1.3]] });
    elipsoide(m, { nome: 'cotovelo_' + g, grupo: g, centro: [5.8 * s, 21.5, -0.2], raios: [0.9, 0.9, 0.9], camadas: 2, cor: BRANCO_ESC });
    A.tubo(m, { nome: 'antebraco_' + g, grupo: g, esp: 1, cor: BRANCO, pts: [[5.8 * s, 21.4, -0.2, 1.4], [6.8 * s, 17.6, -0.8, 1.6]] });
  }
  A.tubo(m, { nome: 'lamina', grupo: 'braco_esq', esp: 0.3, escala: 3, cor: ROSA, faces: { north: { pintar: pontil }, south: { pintar: pontil } },
    pts: [[-6.8, 18.2, -1.0, 1.6], [-11.0, 15.0, -1.2, 2.6], [-17.0, 10.8, -1.4, 2.4], [-21.6, 7.4, -1.6, 1.2], [-23.4, 6.2, -1.6, 0.4]] });
  cubo(m, { nome: 'guarda', grupo: 'braco_esq', de: [-7.8, 16.6, -1.8], ate: [-6.2, 18.8, 0.2], cor: ROSA });

  // Desmaio: a lâmina vai para cima do corpo; o corpo desce até o flanco encostar no chão.
  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 6.0);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]]),
    P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, -160], [1.2, 0, 0, -160]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    andar: 'pernas', passo: 16, extras: { faint: desmaio },
  });
  return m;
}
module.exports = { montar };
