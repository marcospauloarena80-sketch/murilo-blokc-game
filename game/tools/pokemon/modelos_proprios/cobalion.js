'use strict';
// Cobalion (#638) — quadrúpede de porte nobre, azul-petróleo: peito alto com a grande barba branca que
// desce do queixo e se abre no peito; cabeça erguida com testa escura e um chifre marrom torcido que sobe
// e varre para trás; pernas finas com canela cinza-azulada, faixa escura e casco preto; espinhos marrons
// em zigue-zague nos quadris e cauda curta de espinhos cinza-azulados; manchas escuras no ombro e flanco.
// Referência: arte oficial #638 (só olhada). Também exporta o esqueleto de quadrúpede usado por Virizion.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const TEAL = '#2aa3b6';
const TEAL_ESC = '#1b7584';
const TEAL_CLARO = '#6cc3cf';
const CANELA = '#a3bfcc';
const FAIXA = '#3a4049';
const CASCO = '#2c2a2e';
const BRANCO = '#f4f4f1';
const BRANCO_SOMBRA = '#cfd6da';
const CHIFRE = '#c39a6b';
const CHIFRE_ESC = '#8c6743';
const CAUDA = '#a8c4d2';
const OLHO = '#f1e7b0';

// Pernas de quadrúpede: o = { pernas: [[nome, x, z, larguraCoxa]], alturaQuadril, coxa, canela, casco, faixa }
function pernas(m, o) {
  for (const [nome, x, z, lc] of o.pernas) {
    const y0 = o.alturaQuadril;
    grupo(m, nome, [x, y0, z], 'corpo');
    const lw = lc / 2;
    cubo(m, { nome: nome + '_coxa', grupo: nome, de: [x - lw, y0 * 0.45, z - lw * 0.9], ate: [x + lw, y0 + 1, z + lw * 0.9], cor: o.coxa });
    cubo(m, { nome: nome + '_faixa', grupo: nome, de: [x - lw * 0.8, y0 * 0.38, z - lw * 0.75], ate: [x + lw * 0.8, y0 * 0.47, z + lw * 0.75], cor: o.faixa });
    cubo(m, { nome: nome + '_canela', grupo: nome, de: [x - lw * 0.72, 2.2, z - lw * 0.66], ate: [x + lw * 0.72, y0 * 0.4, z + lw * 0.66], cor: o.canela });
    cubo(m, { nome: nome + '_casco', grupo: nome, de: [x - lw * 0.95, 0, z - lw * 1.15], ate: [x + lw * 0.95, 2.4, z + lw * 0.8], cor: o.casco,
      faces: { up: { pintar: (p) => p.moldura(P.mult(o.casco, 0.8)) } } });
  }
}

function montar() {
  const m = P.criar('cobalion', { semente: 638 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 17, 0], 'raiz');
  grupo(m, 'cabeca', [0, 31, -8.5], 'corpo');
  grupo(m, 'cauda', [0, 21, 9], 'corpo');

  pernas(m, { alturaQuadril: 17, coxa: TEAL, canela: CANELA, casco: CASCO, faixa: FAIXA,
    pernas: [['perna_df', 3.0, -6.2, 3.0], ['perna_ef', -3.0, -6.2, 3.0], ['perna_dt', 3.2, 6.4, 3.6], ['perna_et', -3.2, 6.4, 3.6]] });

  // Tronco: barril horizontal, manchas escuras no ombro e no flanco (pintura de mundo).
  const manchas = [[-4.5, 23.2], [-2.8, 22.2], [4.6, 20.6], [6.2, 21.4]];
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 20.8, 0.5], raios: [4.6, 4.2, 8.2], passo: 1.0, cor: TEAL_ESC, cor_topo: TEAL,
    mundo: (x, y, z, face) => {
      if (face === 'up' || face === 'down' || Math.abs(x) < 3.2) return null;
      for (const [mz, my] of manchas) if (Math.hypot(z - mz, (y - my) * 1.3) < 0.9) return '#164e58';
      return null;
    } });
  // Quadris um pouco mais altos e redondos.
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 21.0, 5.4], raios: [4.9, 4.6, 4.2], passo: 1.0, cor: TEAL_ESC, cor_topo: TEAL });
  // Peito alto e pescoço erguido.
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 23.5, -5.8], raios: [5.0, 6.2, 4.8], passo: 1.0, cor: TEAL_ESC, cor_topo: TEAL });
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', pts: [[0, 25, -6.6, 5.4], [0, 29, -7.6, 4.6], [0, 32, -8.2, 4.0]], cor: TEAL, esp: 1 });

  // Barba branca: do queixo até o peito, abrindo em tufos.
  elipsoide(m, { nome: 'barba_peito', grupo: 'corpo', centro: [0, 23.0, -9.4], raios: [4.6, 6.2, 3.4], passo: 1.0, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  F.tubo(m, { nome: 'barba_pescoco', grupo: 'corpo', pts: [[0, 30.5, -11.0, 2.8], [0, 27.5, -11.6, 3.8], [0, 24.0, -12.0, 4.2]], cor: BRANCO, esp: 0.8 });
  for (const [x, y, rz, l] of [[-3.6, 18.8, 30, 4.2], [3.4, 18.6, -28, 4.0], [0.2, 17.2, 0, 4.4], [-2.0, 17.6, 15, 3.8], [2.0, 17.6, -12, 3.6]]) {
    F.ponta(m, { nome: 'barba_tufo_' + (x + 5).toFixed(0), grupo: 'corpo', a: [x, y + l, -10.2], b: [x - Math.sin(rz * Math.PI / 180) * 1.5, y, -9.8], r0: 2.2, r1: 0.5, n: 2, cor: BRANCO });
  }

  // Cabeça: crânio, focinho claro, testa escura, olhos de lado.
  const cab = 'cabeca';
  cubo(m, { nome: 'cranio', grupo: cab, de: [-2.5, 30.8, -11.2], ate: [2.5, 35.2, -6], cor: TEAL,
    faces: {
      east: { pintar: (p) => { P.elipse(p, p.w * 0.3, p.h * 0.4, p.w * 0.13, p.h * 0.13, OLHO); P.elipse(p, p.w * 0.27, p.h * 0.42, p.w * 0.06, p.h * 0.08, '#2a2a20'); p.retf(0, 0.18, 0.55, 0.08, '#1e2a30'); } },
      west: { pintar: (p) => { P.elipse(p, p.w * 0.7, p.h * 0.4, p.w * 0.13, p.h * 0.13, OLHO); P.elipse(p, p.w * 0.73, p.h * 0.42, p.w * 0.06, p.h * 0.08, '#2a2a20'); p.retf(0.45, 0.18, 0.55, 0.08, '#1e2a30'); } },
      north: { pintar: (p) => { p.retf(0, 0, 1, 0.3, '#242a33'); p.retf(0.15, 0.3, 0.7, 0.06, '#242a33'); } },
      up: { pintar: (p) => p.retf(0, 0, 1, 0.5, '#242a33') },
    } });
  cubo(m, { nome: 'focinho', grupo: cab, de: [-1.8, 30.6, -14.6], ate: [1.8, 33.4, -11], cor: TEAL_CLARO,
    faces: { north: { pintar: (p) => { p.px(1, 1, '#1d4c55'); p.px(p.w - 2, 1, '#1d4c55'); p.linhaH(1, p.w - 2, p.h - 2, '#3c8d99'); } } } });
  cubo(m, { nome: 'queixo', grupo: cab, de: [-1.6, 29.6, -13.2], ate: [1.6, 30.8, -10.4], cor: BRANCO });
  // Orelhas/aletas escuras no alto, dos lados.
  for (const s of [1, -1]) F.ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, a: [s * 2.0, 32.4, -7.0], b: [s * 4.6, 34.2, -5.0], r0: 1.6, r1: 0.4, n: 2, cor: '#283039' });
  // Chifre marrom torcido: sobe da testa e varre para trás, com anéis.
  F.tubo(m, { nome: 'chifre', grupo: cab, pts: [[0, 34.6, -9.8, 2.4], [0.3, 37.6, -9.6, 2.2], [0.6, 40.4, -8, 1.9], [0.8, 42.6, -5.2, 1.6], [0.8, 44, -1.8, 1.25], [0.6, 44.6, 1.6, 0.9], [0.3, 44.6, 4.4, 0.5]],
    cor: (i) => (i % 2 ? CHIFRE_ESC : CHIFRE), esp: 0.9, pintar: (p) => { for (let y = 0; y < p.h; y += 3) p.linhaH(0, p.w - 1, y, CHIFRE_ESC); } });
  // Segunda ponta menor (chifre trás).
  F.ponta(m, { nome: 'chifre_b', grupo: cab, a: [-0.6, 35, -7.2], b: [-1.2, 38.2, -3.8], r0: 1.4, r1: 0.4, n: 2, cor: CHIFRE });

  // Espinhos marrons em zigue-zague nos quadris (para trás e para cima).
  for (const s of [1, -1]) {
    const lado = s > 0 ? 'dir' : 'esq';
    F.ponta(m, { nome: 'raio_a_' + lado, grupo: 'corpo', a: [s * 4.3, 22.0, -0.6], b: [s * 5.2, 29.0, 5.0], r0: 0.9, r1: 0.3, n: 2, cor: CHIFRE, esp: 6.5 });
    F.ponta(m, { nome: 'raio_b_' + lado, grupo: 'corpo', a: [s * 4.5, 21.6, 2.4], b: [s * 5.4, 25.6, 10.0], r0: 0.9, r1: 0.3, n: 2, cor: CHIFRE, esp: 6.0 });
    F.ponta(m, { nome: 'raio_c_' + lado, grupo: 'corpo', a: [s * 4.4, 20.4, 3.6], b: [s * 4.9, 19.2, 7.6], r0: 0.7, r1: 0.3, n: 2, cor: CHIFRE_ESC, esp: 4.0 });
  }
  // Cauda: leque de espinhos cinza-azulados.
  [[25.6, 14.4], [23.4, 16.0], [21.0, 15.8], [19.0, 14.4], [27.4, 12.2]].forEach(([y, z], i) =>
    F.ponta(m, { nome: 'cauda_' + i, grupo: 'cauda', a: [0, 21.6, 9.4], b: [0, y, z], r0: 0.6, r1: 0.25, n: 2, cor: i % 2 ? CAUDA : '#c2d8e2', esp: 4.5 }));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 22,
    pernas: [['perna_df', 1], ['perna_et', 1], ['perna_ef', -1], ['perna_dt', -1]],
  });
  return m;
}
module.exports = { montar, pernas };
