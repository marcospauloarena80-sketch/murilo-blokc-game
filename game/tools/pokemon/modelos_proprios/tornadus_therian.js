'use strict';
// Tornadus, Forma Therian (#641) — ave verde de pé: corpo em pera verde sobre coxas grossas, pés de garras
// roxas; asas enormes erguidas em "V", de penas compridas em leque com as pontas roxas e um ombro roxo;
// laço roxo no peito (dois triângulos), pinta vermelha oval no baixo-ventre e pintas roxas nos quadris;
// cabeça de ave com o bigode branco ondulado, olho amarelo, um fio roxo comprido saindo da testa e caindo
// para trás, chifrinhos brancos encaracolados e cabeleira de nuvem branca atrás; cauda roxa subindo
// atrás pela direita e terminando num caracol grande, com um tufo de nuvem cinza no quadril.
// Referência: arte oficial #641 Therian (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const VERDE = '#62a648';
const VERDE_CL = '#80bf62';
const VERDE_ESC = '#4a8636';
const ROXO = '#7f58ad';
const ROXO_CL = '#9d78c8';
const VERMELHO = '#e2452c';
const BRANCO = '#f4f4f8';
const NUVEM = '#c4c6ce';
const AMARELO = '#f2cf3a';
const PRETO = '#1c1820';
const MARROM = '#b07a46';

function montar() {
  const m = P.criar('tornadus_therian', { semente: 6412 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 9, 0], 'raiz');
  grupo(m, 'cabeca', [0, 20, -0.6], 'corpo');
  grupo(m, 'asa_dir', [4.0, 17.4, 1.0], 'corpo');
  grupo(m, 'asa_esq', [-4.0, 17.4, 1.0], 'corpo');
  grupo(m, 'perna_dir', [2.8, 8, 0.4], 'corpo');
  grupo(m, 'perna_esq', [-2.8, 8, 0.4], 'corpo');
  grupo(m, 'cauda', [1.2, 11, 3.6], 'corpo');

  // Corpo em pera com laço roxo no peito, pinta vermelha e pintas roxas nos quadris.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 13.0, 0.4], raios: [4.6, 6.4, 4.0], passo: 0.9, cor: VERDE_ESC, cor_topo: VERDE_CL, escala: 3,
    mundo: (x, y, z) => {
      if (z < -1.2) {
        // laço: dois triângulos que se tocam no meio, no alto do peito.
        const ax = Math.abs(x), dy = y - 16.4;
        if (ax < 3.8 && Math.abs(dy) < 0.3 + ax * 0.42) return ROXO;
        if (Math.hypot((x - 0.4) / 0.7, (y - 9.6) / 1.1) < 1) return VERMELHO;
      }
      if (Math.hypot(Math.abs(x) - 3.8, y - 9.4, z - 1.2) < 1.3) return ROXO;
      return null;
    } });

  // Cabeça de ave: bigode branco ondulado, olho amarelo, bico curto.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 22.2, -0.8], raios: [2.8, 3.0, 3.2], camadas: 6, cor: VERDE, cor_topo: VERDE_CL, escala: 3 });
  F.ponta(m, { nome: 'bico', grupo: 'cabeca', a: [0, 21.6, -3.4], b: [0, 20.8, -5.6], r0: 1.8, r1: 0.5, n: 2, cor: VERDE_ESC });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.6, 20.0, -4.4], ate: [2.6, 24.0, -3.0], cor: VERDE, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => {
      p.preencher(VERDE);
      const W = p.w, H = p.h;
      for (let i = 0; i < W; i++) { const y = Math.round(H * 0.62 + Math.sin(i / W * Math.PI * 3) * H * 0.07 + Math.abs(i - W / 2) * 0.12); p.ret(i, y - 2, 1, 4, BRANCO); }
      for (const s of [0.24, 0.76]) { P.elipse(p, W * s, H * 0.36, W * 0.12, H * 0.12, PRETO); P.elipse(p, W * s, H * 0.36, W * 0.09, H * 0.09, AMARELO); P.elipse(p, W * s, H * 0.38, W * 0.035, H * 0.05, PRETO); }
    } } } });
  // Fio roxo da testa caindo para trás.
  F.tubo(m, { nome: 'fio', grupo: 'cabeca', esp: 1, pts: [[0.4, 24.4, -2.6, 0.9], [1.2, 27.4, -2.8, 0.8], [2.4, 29.6, -0.6, 0.7], [3.2, 30.0, 3.0, 0.6], [3.6, 28.6, 6.0, 0.5]], cor: ROXO });
  // Chifrinhos brancos encaracolados e cabeleira de nuvem.
  for (const s of [1, -1]) F.tubo(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: 'cabeca', esp: 1, pts: [[1.8 * s, 24.4, -0.6, 1.4], [3.0 * s, 26.2, -0.4, 1.2], [4.2 * s, 26.0, 0.2, 1.0], [4.0 * s, 24.8, 0.4, 0.8]], cor: BRANCO });
  [[0, 23.6, 2.0, 2.4], [2.0, 22.4, 2.4, 1.8], [-2.0, 22.4, 2.4, 1.8], [0.6, 25.2, 1.4, 1.8], [-1.0, 21.0, 3.0, 1.6]].forEach(([x, y, z, r], i) =>
    elipsoide(m, { nome: 'cabelo_' + i, grupo: 'cabeca', centro: [x, y, z], raios: [r, r, r], camadas: 3, cor: '#d4d6de', cor_topo: BRANCO }));

  // Asas erguidas em "V": leque de penas compridas, pontas roxas, ombro roxo.
  const PENAS = [[12, 13.0], [26, 15.0], [40, 15.6], [54, 14.6], [68, 13.0], [82, 11.0]]; // [ângulo, comprimento]
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    F.placa(m, { nome: g, grupo: g, base: [4.0 * s, 17.4, 1.0], rot: [0, -18, 0], s, esp: 1.0, h: 0.7, passo: 0.3, ext: [-1, 17, -2, 17], cor: VERDE, escala: 2,
      dentro: (x, y) => {
        const r = Math.hypot(x, y), th = Math.atan2(y, x) * 180 / Math.PI;
        if (r < 8.0 && th > 4 && th < 90) return true;
        for (const [a, L] of PENAS) { const meia = 7.6 * (1 - Math.max(0, r - 7) / (L - 5)) + 1.2; if (r <= L && Math.abs(th - a) < meia * (r < L - 1.5 ? 1 : 0.6)) return true; }
        return false;
      },
      cores: (x, y) => {
        const r = Math.hypot(x, y), th = Math.atan2(y, x) * 180 / Math.PI;
        if (r < 3.2) return ROXO_CL;
        let mais = PENAS[0];
        for (const q of PENAS) if (Math.abs(th - q[0]) < Math.abs(th - mais[0])) mais = q;
        return r > mais[1] * 0.68 ? ROXO : null;
      } });
  }

  // Pernas: coxa grossa, canela, pé com garras roxas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [3.0 * s, 7.6, 0.6], raios: [2.2, 3.2, 2.6], camadas: 5, cor: VERDE_ESC, cor_topo: VERDE });
    F.tubo(m, { nome: g + '_canela', grupo: g, esp: 1, pts: [[3.2 * s, 5.4, 0.6, 1.8], [3.4 * s, 1.2, 0.0, 1.6]], cor: VERDE });
    cubo(m, { nome: g + '_pe', grupo: g, de: [3.4 * s - 1.4, 0, -1.6], ate: [3.4 * s + 1.4, 1.2, 1.0], cor: VERDE_ESC });
    for (const dx of [-1.0, 0, 1.0]) F.ponta(m, { nome: `${g}_garra_${dx}`, grupo: g, a: [3.4 * s + dx, 0.7, -1.4], b: [3.4 * s + dx * 1.5, 0.3, -3.4], r0: 0.8, r1: 0.25, n: 2, cor: ROXO });
  }

  // Cauda roxa subindo atrás pela direita, terminando num caracol grande; tufo de nuvem no quadril.
  const pts = [[1.2, 11.0, 3.6, 2.2], [3.0, 14.0, 5.0, 2.2], [4.6, 19.0, 5.6, 2.3], [5.4, 24.0, 5.6, 2.4], [5.6, 28.4, 5.2, 2.5]];
  const C = [8.6, 29.6, 5.0];
  for (let i = 0; i <= 9; i++) { const a = (180 + i * 36) * Math.PI / 180, r = 3.4 - i * 0.22; pts.push([C[0] + Math.cos(a) * r, C[1] + Math.sin(a) * r * -1, C[2], 2.5 - i * 0.12]); }
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.9, pts, cor: (i) => (i % 2 ? ROXO : ROXO_CL) });
  cubo(m, { nome: 'cauda_espiral', grupo: 'cauda', de: [C[0] - 1.0, C[1] - 1.0, C[2] - 0.8], ate: [C[0] + 1.0, C[1] + 1.0, C[2] + 0.8], cor: MARROM });
  [[3.4, 9.4, 4.2, 2.2], [5.2, 8.6, 5.4, 1.6], [2.2, 8.2, 5.6, 1.6]].forEach(([x, y, z, r], i) =>
    elipsoide(m, { nome: 'nuvem_' + i, grupo: 'corpo', centro: [x, y, z], raios: [r, r * 0.8, r], camadas: 3, cor: NUVEM, cor_topo: '#e2e4ea' }));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 22, voa: true,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  return m;
}
module.exports = { montar };
