'use strict';
// Iron Crown (#1023) — Paradoxo futuro do Cobalion: quadrúpede-robô verde-azulado de pernas longas.
// Ancas curtas e, na frente, o tronco erguido como uma torre vertical (placa cinza-clara na frente, marcas
// ciano) que termina na cabeça: rosto cinza com visor escuro e topo verde-azulado; a "coroa" são dois
// chifres longos que sobem abrindo em V, de segmentos dourados na base e verde-azulados com pontinhos
// ciano; asas douradas em lâmina nos lados do tronco; penachos cinzentos na traseira; patas com coxa
// verde-azulada, joelho cinza e botas cinza-claras com o aro ciano brilhante e casco escuro.
// Referência: arte oficial #1023 (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const { cubo, grupo, elipsoide } = P;

const TEAL = '#2a9aa6';
const TEAL_CL = '#4fbcc6';
const TEAL_ESC = '#1d6f78';
const CINZA = '#c9ced4';
const CINZA_ESC = '#8d949c';
const CIANO = '#7ff2f4';
const OURO = '#d9ac3a';
const OURO_CL = '#f0cf6a';
const ESCURO = '#2a2f36';

function montar() {
  const m = P.criar('iron_crown', { semente: 1023 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 2], 'raiz');
  grupo(m, 'cabeca', [0, 30, -3.4], 'corpo');
  grupo(m, 'pata_fd', [3.4, 16, -2.6], 'corpo');
  grupo(m, 'pata_fe', [-3.4, 16, -2.6], 'corpo');
  grupo(m, 'pata_td', [3.4, 16, 6.8], 'corpo');
  grupo(m, 'pata_te', [-3.4, 16, 6.8], 'corpo');
  grupo(m, 'cauda', [0, 18, 8.6], 'corpo');
  grupo(m, 'asa_dir', [3.4, 24, -1.6], 'corpo');
  grupo(m, 'asa_esq', [-3.4, 24, -1.6], 'corpo');

  // Ancas e torre do tronco.
  elipsoide(m, { nome: 'ancas', grupo: 'corpo', centro: [0, 17.4, 3.4], raios: [4.0, 3.2, 6.0], passo: 0.9, cor: TEAL_ESC, cor_topo: TEAL });
  elipsoide(m, { nome: 'torre', grupo: 'corpo', centro: [0, 23.6, -2.6], raios: [3.6, 7.6, 3.4], passo: 0.9, cor: TEAL, cor_topo: TEAL_CL,
    mundo: (x, y, z) => {
      if (z < -2.2 && Math.abs(x) < 2.0 && y > 17.8 && y < 27.6) return Math.abs(x) < 0.25 ? CINZA_ESC : CINZA;
      if (z < -1 && Math.abs(Math.abs(x) - 2.6) < 0.35 && Math.abs(y - 26.4) < 0.9) return CIANO;
      return null;
    } });

  // Cabeça: topo verde-azulado, rosto cinza com visor escuro.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 31.4, -3.4], raios: [2.9, 2.6, 2.9], passo: 0.7, cor: TEAL, cor_topo: TEAL_CL });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.4, 29.0, -6.6], ate: [2.4, 32.4, -5.0], cor: CINZA, escala: 5,
    faces: { north: { pintar: (p) => {
      p.ret(1, Math.round(p.h * 0.3), p.w - 2, Math.round(p.h * 0.22), ESCURO);
      P.elipse(p, p.w * 0.3, p.h * 0.4, 1.5, 1.2, '#e8f4f4'); P.elipse(p, p.w * 0.7, p.h * 0.4, 1.5, 1.2, '#e8f4f4');
      p.ret(Math.round(p.w * 0.35), Math.round(p.h * 0.78), Math.round(p.w * 0.3), 1, CINZA_ESC);
    } } } });
  // Coroa: dois chifres em V, base dourada, resto verde-azulado com pontinhos ciano.
  A.parTubo(m, { nome: 'chifre_dir', grupo: 'cabeca', grupoEsq: 'cabeca', esp: 1, cor: (i) => (i < 2 ? OURO : TEAL_CL),
    faces: (i) => (i < 2 ? { up: { cor: OURO_CL } } : { north: { pintar: A.pontos(CIANO, 6, i) }, up: { pintar: A.pontos(CIANO, 4, i + 3) } }),
    pts: [[1.4, 33.0, -3.2, 1.5], [2.0, 35.0, -2.8, 1.4], [2.8, 37.0, -2.6, 1.3], [4.2, 39.4, -2.4, 1.1], [6.0, 41.4, -2.2, 1.0], [7.6, 42.6, -2.0, 0.8], [8.8, 42.4, -2.0, 0.6]] });
  A.parTubo(m, { nome: 'galho_dir', grupo: 'cabeca', grupoEsq: 'cabeca', esp: 1, cor: TEAL_CL, pts: [[4.2, 39.4, -2.4, 0.8], [3.8, 41.6, -2.4, 0.7], [3.2, 42.6, -2.4, 0.5]] });

  // Asas douradas em lâmina nos lados do tronco.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    [[0, 0], [1, -1.4], [2, -2.8]].forEach(([k, dy]) =>
      A.tubo(m, { nome: `asa_${g}_${k}`, grupo: g, esp: 0.3, cor: k % 2 ? OURO_CL : OURO,
        pts: [[3.2 * s, 24.4 + dy, -1.6 + k * 0.6, 2.0], [5.4 * s, 25.6 + dy, 1.0 + k * 0.8, 1.8], [6.8 * s, 27.6 + dy * 0.6, 3.6 + k * 0.8, 0.8]] }));
  }

  // Penachos cinzentos na traseira.
  [[-1.4, 0.0], [0, 0.6], [1.4, 0.0]].forEach(([x, dy], i) =>
    A.tubo(m, { nome: 'penacho_' + i, grupo: 'cauda', esp: 0.5, cor: i === 1 ? CINZA : CINZA_ESC, pts: [[x, 18.6 + dy, 8.6, 1.4], [x * 1.4, 21.0 + dy, 10.4, 1.2], [x * 1.8, 23.4 + dy, 10.8, 0.6]] }));

  // Patas: coxa verde-azulada, joelho cinza, canela, bota cinza-clara com aro ciano e casco escuro.
  for (const [g, x, z] of [['pata_fd', 3.4, -2.6], ['pata_fe', -3.4, -2.6], ['pata_td', 3.4, 6.8], ['pata_te', -3.4, 6.8]]) {
    const s = Math.sign(x);
    elipsoide(m, { nome: 'quadril_' + g, grupo: g, centro: [x + 0.2 * s, 16.6, z], raios: [1.9, 2.2, 2.2], camadas: 3, cor: CINZA_ESC });
    A.tubo(m, { nome: 'coxa_' + g, grupo: g, esp: 1, cor: TEAL, pts: [[x + 0.4 * s, 16.4, z, 2.8], [x + 0.6 * s, 11.0, z - 0.4, 2.4]] });
    elipsoide(m, { nome: 'joelho_' + g, grupo: g, centro: [x + 0.6 * s, 10.8, z - 0.4], raios: [1.4, 1.4, 1.4], camadas: 3, cor: CINZA });
    A.tubo(m, { nome: 'canela_' + g, grupo: g, esp: 1, cor: TEAL_ESC, pts: [[x + 0.6 * s, 10.6, z - 0.4, 2.2], [x + 0.6 * s, 6.4, z, 2.2]] });
    cubo(m, { nome: 'aro_' + g, grupo: g, de: [x + 0.6 * s - 2.0, 5.4, z - 2.0], ate: [x + 0.6 * s + 2.0, 6.6, z + 2.0], cor: CIANO, semBorda: true,
      faces: { north: { pintar: (p) => { for (let u = 0; u < p.w; u++) p.px(u, Math.abs(u - p.w / 2) < 2 ? p.h - 1 : 0, TEAL_CL); } } } });
    cubo(m, { nome: 'bota_' + g, grupo: g, de: [x + 0.6 * s - 1.8, 1.0, z - 1.9], ate: [x + 0.6 * s + 1.8, 5.4, z + 1.8], cor: CINZA });
    cubo(m, { nome: 'casco_' + g, grupo: g, de: [x + 0.6 * s - 1.3, 0, z - 1.6], ate: [x + 0.6 * s + 1.3, 1.0, z + 1.2], cor: ESCURO });
  }

  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 5.0);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: [['asa_dir', 1], ['asa_esq', -1]],
    pernas: [['pata_fd', 1], ['pata_te', 1], ['pata_fe', -1], ['pata_td', -1]], andar: 'pernas', passo: 20, extras: { faint: desmaio },
  });
  return m;
}
module.exports = { montar };
