'use strict';
// Calyrex (#898) — rei das colheitas: corpo pequeno e esguio branco-acinzentado, flutuando de leve sobre
// pernas compridas e finíssimas de pontas finas; cabeça enorme em botão de flor verde-escuro em forma de
// coração (dois lobos, vinco no lobo da esquerda da arte, reflexo claro no alto), coroa lilás no topo com a
// ponta em "V" caindo na frente; duas pétalas brancas compridas que sobem rente aos lados do bulbo; o
// rostinho branco de olhos azuis escondido sob o bulbo; tronco branco à mostra entre o colar e a saia; colar de contas grandes verde-escuras com losangos
// azuis; saia/capa de folhas pontudas lilás-azuladas e verde-escuras na cintura; bracinhos brancos.
// A cabeça é a mesma usada no Calyrex Cavaleiro Sombrio (lib/c_c3.js → cabecaCalyrex); calyrex_ice.js tem
// sua própria versão e não foi alterado. Referência: arte oficial #898 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cabecaCalyrex } = require('./lib/c_c3');
const { cubo, grupo, elipsoide } = P;

const CORES = {
  bulbo: '#2f6e64', bulbo_cl: '#7ab6a6', bulbo_esc: '#1e4a42', coroa: '#8e96cc',
  branco: '#f6f5f8', branco_som: '#dcdae2', olho: '#5a8ad0', conta: '#1f4a3a', conta_cl: '#6a86c8',
};
const LILAS = '#7c84c4';
const LILAS_ESC = '#4a5294';
const VERDE_FOLHA = '#24503e';

function montar() {
  const m = P.criar('calyrex', { semente: 898 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 17, 0], 'corpo');
  grupo(m, 'braco_dir', [2.8, 14.4, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.8, 14.4, 0], 'corpo');

  // Tronco pequeno.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 12.6, 0.2], raios: [3.4, 4.0, 2.9], passo: 0.7, cor: CORES.branco_som, cor_topo: CORES.branco });
  // Saia de folhas pontudas na cintura (para fora e para baixo), alternando lilás e verde-escuro.
  const nF = 10;
  for (let i = 0; i < nF; i++) {
    const a = (i + 0.5) / nF * Math.PI * 2, sx = Math.sin(a), sz = -Math.cos(a);
    const lil = i % 2 === 0;
    F.ponta(m, { nome: 'folha_' + i, grupo: 'corpo', a: [sx * 3.0, 10.4, sz * 2.4 + 0.2], b: [sx * 7.8, 6.6 + (lil ? 0 : 1.0), sz * 5.8 + 0.2], curva: [sx * 0.4, -0.8, sz * 0.4], r0: 5.0, r1: 0.4, n: 3, esp: 0.3, escala: 3,
      cor: (j) => (lil ? (j < 1 ? LILAS_ESC : LILAS) : VERDE_FOLHA), faces: lil ? { up: { pintar: (p) => p.linhaV(Math.floor(p.w / 2), 0, p.h - 1, LILAS_ESC) } } : undefined });
  }
  // Bracinhos brancos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g + '_b', grupo: g, esp: 1, cor: CORES.branco, pts: [[s * 2.8, 14.4, 0, 1.1], [s * 4.2, 12.2, -0.6, 1.0], [s * 4.4, 11.0, -1.2, 1.0]] });
  }
  // Pernas compridas e finíssimas, pontas finas (flutua).
  for (const s of [1, -1]) {
    F.tubo(m, { nome: 'perna_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', esp: 1, cor: CORES.branco, pts: [[s * 1.1, 10.0, 0.2, 1.3], [s * 0.95, 6.0, 0.2, 0.9], [s * 0.8, 1.4, 0.1, 0.65]] });
    F.ponta(m, { nome: 'pe_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', a: [s * 0.8, 1.6, 0.1], b: [s * 0.8, 0, -0.1], r0: 0.65, r1: 0.15, n: 1, cor: CORES.branco });
  }

  // Cabeça: bulbo, coroa, pétalas, rosto e colar.
  cabecaCalyrex(m, { grupo: 'cabeca', c: [0, 17, 0], k: 1, cores: CORES });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
