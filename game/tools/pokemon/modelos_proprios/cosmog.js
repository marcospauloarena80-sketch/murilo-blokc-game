'use strict';
// Cosmog (#789) — nebulosinha flutuante: corpo de gás fofo (bolotas) em degradê azul-marinho no alto →
// roxo → rosa embaixo; na frente, um rosto preto recortado em flor com dois olhos ciano grandes (esquerda
// e embaixo à direita), dois olhos amarelos no alto e a boquinha rosa/amarela — pintado na bola, embutido; um aro amarelo-claro em
// crescente atravessa o corpo (ponta saindo no alto e outra embaixo à esquerda); do alto saem dois braços
// de gás escuro em Y que terminam em nuvens azuis fofas com brilhos de estrela. Flutua.
// Referência: arte oficial #789 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const MARINHO = '#262a78';
const ROXO = '#5a3696';
const ROSA = '#d0508e';
const PRETO = '#141418';
const CIANO = '#3ac8f4';
const AMARELO = '#f2e070';
const BOCA = '#f08aa8';
const AZUL = '#3a8ce4';
const AZUL_CL = '#66b4f6';
const CRESC = '#f2ee96';
const CRESC_ESC = '#d8d06a';

// Degradê do gás por altura: marinho no alto, roxo no meio, rosa na base, com pontinhos de estrela.
const gas = (x, y, z) => {
  if (((Math.floor(x * 2.3) * 7 + Math.floor(y * 2.3) * 13 + Math.floor(z * 2.3) * 5) % 41) === 0) return '#c8d0ff';
  if (y > 8.5) return P.mistura(ROXO, MARINHO, Math.min(1, (y - 8.5) / 3));
  if (y > 5) return P.mistura(ROSA, ROXO, Math.min(1, (y - 3.2) / 4));
  return P.mistura(ROSA, ROXO, Math.max(0, (y - 3.2) / 4));
};

function montar() {
  const m = P.criar('cosmog', { semente: 789, largura: 512, altura: 512 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 7, 0], 'raiz');
  grupo(m, 'cabeca', [0, 7, -3], 'corpo');
  grupo(m, 'asa_dir', [1.8, 10.5, 0], 'corpo');
  grupo(m, 'asa_esq', [-1.8, 10.5, 0], 'corpo');

  // Corpo de gás: bola central + bolotas em volta (silhueta de nuvem), 15% maior que as nuvens das pontas.
  // O rosto é PINTADO na frente da bola (embutido, sem placa saliente): flor preta de cinco lóbulos com
  // olhos ciano (um à esquerda, outro embaixo à direita), dois olhos amarelos no alto e a boca rosa/amarela.
  const K = 1.15, C0 = 7.4;
  const sc = (x, y, z) => [x * K, C0 + (y - 7) * K, z * K];
  const fx = -0.4, fy = C0 - 0.3;
  const dentroElipse = (x, y, cx, cy, rx, ry) => Math.pow((x - cx) / rx, 2) + Math.pow((y - cy) / ry, 2) <= 1;
  const rosto = (x, y, z) => {
    if (z > -2.0) return gas(x, y, z);
    const u = x - fx, v = y - fy, th = Math.atan2(v, u), r = Math.hypot(u, v);
    if (r > 3.5 + 0.45 * Math.cos(5 * th + 0.3)) return gas(x, y, z);
    if (dentroElipse(x, y, fx + 2.0, fy + 0.1, 1.05, 1.0)) return CIANO;
    if (dentroElipse(x, y, fx - 2.0, fy - 0.9, 1.05, 1.0)) return CIANO;
    if (dentroElipse(x, y, fx + 0.85, fy + 1.15, 0.65, 1.0)) return AMARELO;
    if (dentroElipse(x, y, fx - 0.75, fy + 1.15, 0.65, 1.0)) return AMARELO;
    if (dentroElipse(x, y, fx - 0.1, fy - 1.1, 0.95, 0.9)) return y < fy - 1.45 ? AMARELO : BOCA;
    return PRETO;
  };
  const corpo = elipsoide(m, { nome: 'gas', grupo: 'corpo', centro: sc(0, 7, 0), raios: [4.6 * K, 4.4 * K, 4.0 * K], passo: 0.5, escala: 5, cor: ROXO, mundo: rosto });
  void corpo;
  [[-3.4, 9.2, 0.4, 2.0], [3.4, 9.2, 0.4, 2.0], [-4.2, 6.2, 0.6, 2.0], [4.2, 6.4, 0.6, 2.0], [-2.6, 3.6, 0.6, 2.1], [2.8, 3.6, 0.6, 2.1], [0, 2.8, 0.6, 2.2], [0, 10.6, 0.6, 2.0], [0, 7, 3.0, 2.6]]
    .forEach(([x, y, z, r], i) => elipsoide(m, { nome: 'bolota_' + i, grupo: 'corpo', centro: sc(x, y, z), raios: [r * K, r * K, r * K * 0.95], passo: 0.8, cor: ROXO, mundo: gas }));

  // Aro em crescente: ponta de cima subindo atrás do rosto e ponta de baixo à esquerda.
  F.tuboC(m, { nome: 'cresc_alto', grupo: 'corpo', esp: 0.7, pts: [[0.2, 9.8, -1.6, 0.5], [0.6, 11.6, -1.4, 1.3], [0.9, 13.4, -0.8, 1.4], [0.6, 15.0, -0.2, 1.0], [-0.2, 16.0, 0.2, 0.35]], cor: (i) => (i % 2 ? CRESC : CRESC_ESC) });
  F.tuboC(m, { nome: 'cresc_baixo', grupo: 'corpo', esp: 0.7, pts: [[-1.2, 3.4, -3.2, 0.5], [-1.8, 1.8, -3.0, 1.3], [-2.8, 0.6, -2.4, 1.4], [-4.2, 0.2, -1.6, 1.0], [-5.4, 0.5, -1.0, 0.35]], cor: (i) => (i % 2 ? CRESC : CRESC_ESC) });

  // Braços de gás escuro em Y e as nuvens azuis com brilhos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    F.tuboC(m, { nome: g + '_haste', grupo: g, esp: 0.9, pts: [[s * 1.6, 9.8, 0.4, 2.6], [s * 3.0, 12.6, 0.4, 2.2], [s * 4.6, 15.0, 0.4, 2.0], [s * 6.4, 16.8, 0.4, 2.0]], cor: (i) => (i < 2 ? MARINHO : '#2e3c96') });
    const brilho = (x, y, z) => {
      const k = (Math.floor(x * 1.6) * 11 + Math.floor(y * 1.6) * 7 + Math.floor(z * 1.6) * 3) % 23;
      return k === 0 ? '#ffffff' : (k === 5 ? '#d8f0ff' : null);
    };
    [[7.4, 18.8, 0.4, 2.4], [9.4, 19.6, 0.4, 2.0], [6.0, 20.4, 0.4, 1.9], [8.2, 21.0, 0.2, 1.9], [10.0, 17.8, 0.4, 1.6], [7.6, 17.4, 0.6, 1.7]]
      .forEach(([x, y, z, r], i) => elipsoide(m, { nome: `${g}_nuvem_${i}`, grupo: g, centro: [s * (7.6 + (x - 7.6) * 0.85), 18.8 + (y - 18.8) * 0.85, z], raios: [r * 0.85, r * 0.85, r * 0.8], passo: 0.7, cor: AZUL, cor_topo: AZUL_CL, mundo: brilho }));
    // estrela de brilho (cruz branca) na frente da nuvem maior
    const zs = -2.0;
    cubo(m, { nome: g + '_estrela_v', grupo: g, de: [s * 7.8 - 0.2, 18.0, zs], ate: [s * 7.8 + 0.2, 20.2, zs + 0.6], cor: '#ffffff', semBorda: true, ruido: 0 });
    cubo(m, { nome: g + '_estrela_h', grupo: g, de: [s * 7.8 - 1.0, 18.9, zs], ate: [s * 7.8 + 1.0, 19.3, zs + 0.6], cor: '#ffffff', semBorda: true, ruido: 0 });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', asas: [['asa_dir', 1], ['asa_esq', -1]], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
