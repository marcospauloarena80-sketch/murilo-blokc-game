'use strict';
// Oricorio (#741, estilo Pa'u) — passarinho rosa de hula: em pé, ereto; cabecinha redonda rosa com olhos
// pretos sonolentos e bico curto rosa-escuro; na cabeça, a "flor" — um pompom largo de pétalas creme
// recortadas no alto, com uma coroa de bolotas rosa-claras em volta da testa; uma asa estendida para o
// lado (direita da criatura, +X) terminando num leque de penas rosa de ponta clara, a outra dobrada sobre
// o peito com um tufo de penas rosa saindo atrás do ombro; na cintura, um babado rosa e embaixo a saia de
// grama larga (penas creme compridas abertas em sino, com risco no meio); pernas finas rosadas.
// A silhueta é toda diferente do estilo Baile (oricorio.js), então a geometria é própria.
// Referência: arte oficial da forma (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const C = require('./lib/c_c4');
const { cubo, grupo, espelhar, elipsoide } = P;

const ROSA = '#e8607a';
const ROSA_ESC = '#c94462';
const ROSA_CL = '#f290a2';
const ROSA_PALIDO = '#f6c2c8';
const CREME = '#fbf7ef';
const CREME_ESC = '#f0e8da';
const RISCO = '#ddd0bc';
const BICO = '#b8455e';
const OLHO = '#1d1418';
const PERNA = '#d97a8c';

function montar() {
  const m = P.criar('oricorio_pa_u', { semente: 7412 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'saia', [0, 13.8, 0], 'corpo');
  grupo(m, 'cabeca', [0, 20.4, -0.4], 'corpo');
  grupo(m, 'asa_dir', [3.4, 18.2, -0.6], 'corpo');
  grupo(m, 'asa_esq', [-3.4, 18.2, -0.2], 'corpo');
  grupo(m, 'perna_dir', [1.3, 8.4, 0.4], 'corpo');
  grupo(m, 'perna_esq', [-1.3, 8.4, 0.4], 'corpo');

  // Tronco rosa (peito largo, cintura fina descendo para dentro da saia).
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17.0, 0], raios: [3.8, 4.0, 3.4], passo: 0.8, cor: ROSA_ESC, cor_topo: ROSA });
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 13.6, 0.2], raios: [3.0, 2.2, 2.8], camadas: 3, cor: ROSA_ESC });

  // Cabeça redonda.
  const H = [0, 23.6, -1.0];
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: H, raios: [4.2, 4.0, 3.9], passo: 0.6, cor: ROSA, cor_topo: ROSA_CL, escala: 3 });
  // olhos sonolentos: pálpebra rosa cobrindo a metade de cima, risco escuro na borda.
  for (const s of [1, -1]) {
    const x = 1.7 * s, y = H[1] - 0.1, z = P.frente(cab, x, y) - 0.1;
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [x - 1.0, y - 1.05, z - 0.3], ate: [x + 1.0, y + 1.05, z + 1.0], cor: ROSA, semBorda: true, ruido: 0, escala: 8,
      rot: [0, -24 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.42, p.h * 0.42, OLHO);
        p.ret(0, 0, p.w, Math.round(p.h * 0.45), ROSA);
        p.ret(0, Math.round(p.h * 0.45), p.w, 1, '#5a1e2c');
        p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.62), 1, 1, '#ffffff');
      } } } });
  }
  // bico curto rosa-escuro, ponta para baixo
  const zf = P.frente(cab, 0, H[1] - 0.6);
  cubo(m, { nome: 'bico', grupo: 'cabeca', de: [-0.9, H[1] - 1.9, zf - 1.5], ate: [0.9, H[1] - 0.1, zf + 0.6], cor: BICO });
  cubo(m, { nome: 'bico_ponta', grupo: 'cabeca', de: [-0.55, H[1] - 2.7, zf - 1.4], ate: [0.55, H[1] - 1.5, zf - 0.4], cor: P.mult(BICO, 0.8) });

  // Flor: coroa de bolotas rosa-claras na testa e pompom creme largo e recortado no alto.
  for (let k = 0; k < 12; k++) {
    const a = k * 30 * Math.PI / 180;
    elipsoide(m, { nome: 'coroa_' + k, grupo: 'cabeca', centro: [Math.sin(a) * 3.9, H[1] + 2.6 + (k % 2) * 0.3, H[2] - Math.cos(a) * 3.7], raios: [1.8, 1.4, 1.8], camadas: 3, cor: ROSA, cor_topo: ROSA_CL });
  }
  elipsoide(m, { nome: 'pompom', grupo: 'cabeca', centro: [0, H[1] + 4.8, H[2] + 0.4], raios: [5.0, 2.4, 4.4], passo: 0.6, cor: CREME, cor_topo: '#ffffff', escala: 2 });
  // bordas recortadas do pompom: bolotas creme em volta e por cima (o "algodão" da flor)
  for (let k = 0; k < 12; k++) {
    const a = (k * 30 + 15) * Math.PI / 180;
    elipsoide(m, { nome: 'petala_' + k, grupo: 'cabeca', centro: [Math.sin(a) * 5.0, H[1] + 4.4 + (k % 2) * 0.6, H[2] + 0.4 - Math.cos(a) * 4.4], raios: [2.0, 1.8, 2.0], camadas: 3, cor: CREME, cor_topo: '#ffffff' });
  }
  for (let k = 0; k < 6; k++) {
    const a = k * 60 * Math.PI / 180;
    elipsoide(m, { nome: 'pompom_bola_' + k, grupo: 'cabeca', centro: [Math.sin(a) * 2.8, H[1] + 6.4, H[2] + 0.4 - Math.cos(a) * 2.4], raios: [2.0, 1.6, 2.0], camadas: 3, cor: CREME, cor_topo: '#ffffff' });
  }
  // Saia de grama em sino arredondado: cada pena tem um trecho de cima bem aberto e um de baixo quase
  // em pé (o ombro do sino), ponta arredondada e comprimentos alternados (barra ondulada); duas voltas
  // desencontradas fecham o sino sem frestas.
  const risco = { north: { pintar: (p) => p.ret(Math.floor(p.w / 2), 0, 1, p.h, RISCO) }, south: { pintar: (p) => p.ret(Math.floor(p.w / 2), 0, 1, p.h, RISCO) } };
  for (const [volta, n, r0, y0, t1, L1, t2, L2] of [[0, 18, 3.0, 13.8, 58, 5.0, 16, 7.4], [1, 18, 3.5, 13.2, 64, 4.6, 20, 6.4]]) {
    for (let k = 0; k < n; k++) {
      const g = k * 360 / n + volta * 180 / n, a = g * Math.PI / 180, ox = Math.sin(a), oz = -Math.cos(a);
      const L2k = L2 + (k % 2 ? -0.7 : 0.5), cor = volta ? CREME_ESC : CREME;
      C.lamina(m, { nome: `saia_${volta}_${k}_a`, grupo: 'saia', origem: [ox * r0, y0, oz * r0], rot: C.rotSaia(g, t1),
        perfil: [[0, -L1 - 0.4, 2.6 + volta * 0.3]], esp: 0.6, cor, faces: risco });
      const r1 = r0 + L1 * Math.sin(t1 * Math.PI / 180), y1 = y0 - L1 * Math.cos(t1 * Math.PI / 180);
      C.lamina(m, { nome: `saia_${volta}_${k}_b`, grupo: 'saia', origem: [ox * r1, y1, oz * r1], rot: C.rotSaia(g, t2),
        perfil: [[0.4, -L2k * 0.7, 3.6 + volta * 0.3], [-L2k * 0.7, -L2k * 0.9, 3.0], [-L2k * 0.9, -L2k, 1.8]], esp: 0.6, cor, faces: risco });
    }
  }
  // Babado rosa na cintura (pétalas curtas bem abertas por cima da saia).
  for (let k = 0; k < 12; k++) {
    const g = k * 30 + 15, a = g * Math.PI / 180;
    C.lamina(m, { nome: 'babado_' + k, grupo: 'corpo', origem: [Math.sin(a) * 3.2, 14.8, -Math.cos(a) * 3.0], rot: C.rotSaia(g, 66),
      perfil: [[0, -1.6, 2.6], [-1.6, -2.8, 2.0]], esp: 0.6, cor: (i) => (i ? ROSA_CL : ROSA) });
  }

  // Asa direita (+X) estendida para o lado, terminando num leque de penas rosa de ponta clara.
  F.tubo(m, { nome: 'asa_d', grupo: 'asa_dir', esp: 0.6, cor: [ROSA, ROSA, ROSA_CL], pts: [[3.0, 18.0, -0.6, 2.8], [6.8, 18.4, -1.6, 2.4], [10.6, 18.8, -2.0, 2.0], [12.6, 19.0, -2.0, 1.6]] });
  [[-25, 5.6], [5, 6.4], [35, 6.0], [62, 5.0]].forEach(([ang, L], i) =>
    C.lamina(m, { nome: 'leque_' + i, grupo: 'asa_dir', origem: [12.2, 19.0, -2.0 + i * 0.15], rot: C.rotDir(90 - 8, 90 - ang),
      perfil: [[0, L * 0.55, 1.6], [L * 0.55, L * 0.85, 1.8], [L * 0.85, L, 1.1]], esp: 0.5, cor: (k) => (k === 2 ? ROSA_PALIDO : (i % 2 ? ROSA : ROSA_CL)) }));
  // Asa esquerda (−X) dobrada sobre o peito (braço cruzado) e tufo de penas atrás do ombro.
  F.tubo(m, { nome: 'asa_e', grupo: 'asa_esq', esp: 0.8, cor: [ROSA, ROSA_ESC, ROSA], pts: [[-3.6, 18.0, -0.4, 2.8], [-3.0, 17.0, -4.0, 2.6], [0.6, 16.4, -4.9, 2.4], [3.6, 16.8, -4.3, 2.0]] });
  [[-35, 3.4], [-60, 3.8]].forEach(([ang, L], i) =>
    C.lamina(m, { nome: 'tufo_' + i, grupo: 'asa_esq', origem: [-3.6, 19.0, 0.6 + i * 0.2], rot: C.rotDir(-90 + 20, -ang),
      perfil: [[0, L * 0.7, 1.4], [L * 0.7, L, 0.9]], esp: 0.5, cor: (k) => (k ? ROSA_PALIDO : ROSA_CL) }));

  // Pernas finas rosadas com três dedos para a frente e um atrás.
  const perna = [
    { nome: 'perna_dir', grupo: 'perna_dir', de: [0.95, 0.6, 0.0], ate: [1.65, 9.0, 0.7], cor: PERNA },
    { nome: 'dedo_dir_1', grupo: 'perna_dir', de: [0.95, 0, -2.2], ate: [1.65, 0.6, 0.7], cor: PERNA },
    { nome: 'dedo_dir_2', grupo: 'perna_dir', de: [1.5, 0, -1.8], ate: [2.1, 0.6, 0.5], cor: PERNA, rot: [0, -25, 0], origem: [1.3, 0, 0.4] },
    { nome: 'dedo_dir_3', grupo: 'perna_dir', de: [0.5, 0, -1.8], ate: [1.1, 0.6, 0.5], cor: PERNA, rot: [0, 25, 0], origem: [1.3, 0, 0.4] },
    { nome: 'dedo_dir_4', grupo: 'perna_dir', de: [1.0, 0, 0.6], ate: [1.6, 0.6, 1.8], cor: PERNA },
  ];
  for (const c of perna) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'saia', asas: [['asa_dir', 1], ['asa_esq', -1]],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pernas', passo: 14, voa: true,
  });
  return m;
}
module.exports = { montar };
