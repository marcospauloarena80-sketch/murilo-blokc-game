'use strict';
// Shaymin, Forma Céu (#492) — corço esguio e branco: corpo enxuto com sombra cinza embaixo, gola de
// pelo branco em pontas no peito, pescoço erguido; cabeça de focinho pontudo com narizinho preto, olho
// verde e um topete verde espetado; duas "asas" grandes brancas saindo dos lados da cabeça, em leque de
// penas pontudas com sombra cinza; um lenço vermelho de duas pétalas no lado esquerdo do pescoço;
// pernas compridas e finas com "botas" verdes de borda serrilhada; rabicho branco atrás.
// Referência: arte oficial #492 Céu (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#f6f6fa';
const CINZA = '#c4c4cc';
const CINZA_ESC = '#9e9ea8';
const VERDE = '#86bf5a';
const VERDE_CL = '#a2d474';
const VERDE_ESC = '#5e9a3e';
const VERMELHO = '#d8524a';
const VERMELHO_ESC = '#a83a36';
const VERDE_OLHO = '#3aa648';
const PRETO = '#18161c';

function montar() {
  const m = P.criar('shaymin_sky', { semente: 4922 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 19, -4.6], 'corpo');
  grupo(m, 'asa_dir', [2.4, 22.6, -4.4], 'cabeca');
  grupo(m, 'asa_esq', [-2.4, 22.6, -4.4], 'cabeca');
  grupo(m, 'cauda', [0, 13.6, 6.6], 'corpo');
  const PERNAS = [['perna_fd', 1, -3.0], ['perna_fe', -1, -3.0], ['perna_td', 1, 4.6], ['perna_te', -1, 4.6]];
  for (const [g, s, z] of PERNAS) grupo(m, g, [2.2 * s, 11.4, z], 'corpo');

  // Corpo enxuto, cinza embaixo.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 13.0, 1.0], raios: [3.4, 3.2, 6.4], passo: 0.8, cor: CINZA, cor_topo: BRANCO, escala: 2 });
  // Pescoço erguido e gola de pelo em pontas.
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1, pts: [[0, 14.0, -3.4, 3.4], [0, 17.2, -4.4, 2.8], [0, 19.6, -4.8, 2.6]], cor: BRANCO });
  for (let i = 0; i < 7; i++) {
    const a = (-75 + i * 25) * Math.PI / 180, bx = Math.sin(a) * 2.6, bz = -4.0 - Math.cos(a) * 2.2;
    F.ponta(m, { nome: 'gola_' + i, grupo: 'corpo', a: [bx, 16.6, bz], b: [bx * 1.5, 13.4, bz - Math.cos(a) * 1.4], r0: 1.6, r1: 0.3, n: 2, esp: 0.5, cor: i % 2 ? BRANCO : '#e4e4ec' });
  }

  // Cabeça: focinho pontudo, nariz preto, olho verde, topete verde espetado.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 21.6, -5.0], raios: [2.6, 2.6, 2.8], camadas: 6, cor: CINZA, cor_topo: BRANCO, escala: 3 });
  F.ponta(m, { nome: 'focinho', grupo: 'cabeca', a: [0, 21.0, -7.2], b: [0, 20.6, -10.0], r0: 2.2, r1: 0.9, n: 3, cor: BRANCO });
  cubo(m, { nome: 'nariz', grupo: 'cabeca', de: [-0.55, 20.3, -10.6], ate: [0.55, 21.3, -9.7], cor: PRETO });
  cubo(m, { nome: 'sorriso', grupo: 'cabeca', de: [-1.0, 19.6, -9.0], ate: [1.0, 19.9, -7.0], cor: CINZA_ESC });
  for (const s of [1, -1]) {
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [2.0 * s - 0.5, 21.0, -7.4], ate: [2.0 * s + 0.5, 23.0, -5.6], cor: BRANCO, escala: 6, semBorda: true, rot: [0, 35 * s, 0], origem: [2.0 * s, 22, -6.5],
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.46, p.h * 0.48, PRETO);
        P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.36, p.h * 0.36, VERDE_OLHO);
        P.elipse(p, p.w / 2, p.h * 0.58, p.w * 0.14, p.h * 0.2, PRETO);
        P.elipse(p, p.w * (s > 0 ? 0.62 : 0.38), p.h * 0.32, p.w * 0.12, p.h * 0.1, '#ffffff');
        for (let x = 0; x < p.w; x++) p.ret(x, 0, 1, Math.max(1, Math.round(1 + (s > 0 ? x : p.w - x) * 0.25)), BRANCO); // pálpebra decidida
      } } } });
  }
  [[0, 3.6, -7.4, -10], [-1.4, 3.8, -6.2, 20], [1.4, 3.4, -5.6, -30], [0, 4.4, -4.0, 0], [-0.8, 3.2, -2.6, 30], [1.0, 3.0, -2.4, -20]].forEach(([x, h, z, inc], i) =>
    F.ponta(m, { nome: 'topete_' + i, grupo: 'cabeca', a: [x, 23.4, z], b: [x + inc * 0.05, 23.4 + h, z + 1.8], r0: 1.8, r1: 0.3, n: 2, esp: 0.55, cor: i % 2 ? VERDE : VERDE_CL }));

  // Asas da cabeça: leque de penas pontudas, brancas com sombra cinza na base.
  const PENAS = [[-12, 9.4], [8, 11.4], [28, 11.2], [48, 9.0]];
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    F.placa(m, { nome: g, grupo: g, base: [2.4 * s, 22.6, -4.4], rot: [0, -12, 0], s, esp: 0.8, h: 0.55, passo: 0.25, ext: [-0.5, 12.5, -4, 10], cor: BRANCO, escala: 3,
      dentro: (x, y) => {
        const r = Math.hypot(x, y), th = Math.atan2(y, x) * 180 / Math.PI;
        if (r < 6.0 && th > -22 && th < 58) return true;
        for (const [a, L] of PENAS) { const meia = 12 * (1 - Math.max(0, r - 5.5) / (L - 5.0)) + 1.0; if (r <= L && Math.abs(th - a) < meia) return true; }
        return false;
      },
      cores: (x, y) => { const r = Math.hypot(x, y); return r < 3.0 ? CINZA : r < 5.5 ? '#dedee6' : null; } });
  }

  // Lenço vermelho de duas pétalas no lado esquerdo do pescoço.
  for (const [k, ang, L] of [[0, 190, 6.0], [1, 150, 5.2]]) {
    const ux = Math.cos(ang * Math.PI / 180), uy = Math.sin(ang * Math.PI / 180);
    F.placa(m, { nome: 'lenco_' + k, grupo: 'corpo', base: [-2.6 - k * 0.2, 17.4, -4.2], rot: [0, 90, 0], s: 1, esp: 0.45, h: 0.45, ext: [-L - 1, L + 1, -L - 1, L + 1], cor: VERMELHO, escala: 3,
      dentro: (x, y) => { const al = x * ux + y * uy, at = -x * uy + y * ux; return al > 0 && al < L && Math.abs(at) <= 1.9 * Math.sin(Math.PI * Math.min(1, al / L * 0.9 + 0.1)) ** 0.9; },
      cores: (x, y) => { const al = x * ux + y * uy, at = -x * uy + y * ux; return Math.abs(at) < 0.2 && al > L * 0.35 && al < L * 0.6 ? VERMELHO_ESC : null; } });
  }

  // Pernas compridas: branco em cima, bota verde de borda serrilhada.
  for (const [g, s, z] of PERNAS) {
    const x = 2.2 * s;
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 1.1, 5.2, z - 1.2], ate: [x + 1.1, 12.0, z + 1.2], cor: BRANCO, faces: { down: { cor: CINZA } } });
    cubo(m, { nome: g + '_bota', grupo: g, de: [x - 1.0, 0, z - 1.1], ate: [x + 1.0, 5.4, z + 1.1], cor: VERDE, faces: { up: { cor: VERDE_ESC } } });
    for (const [dx, dz] of [[-0.6, -1.0], [0.6, -1.0], [-0.9, 0.2], [0.9, 0.2], [0, 1.0]])
      F.ponta(m, { nome: `${g}_serra_${dx}_${dz}`, grupo: g, a: [x + dx * 0.9, 4.6, z + dz * 0.9], b: [x + dx * 1.3, 7.0, z + dz * 1.3], r0: 0.9, r1: 0.2, n: 1, esp: 0.6, cor: VERDE_CL });
    cubo(m, { nome: g + '_casco', grupo: g, de: [x - 1.05, 0, z - 1.3], ate: [x + 1.05, 0.7, z + 1.0], cor: VERDE_ESC });
  }
  // Rabicho branco atrás.
  F.ponta(m, { nome: 'cauda', grupo: 'cauda', a: [0, 13.6, 6.8], b: [0, 15.4, 10.0], r0: 2.0, r1: 0.4, n: 2, esp: 0.6, cor: BRANCO });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 26,
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  return m;
}
module.exports = { montar };
