'use strict';
// Kubfu (#891) — ursinho lutador cinza, bípede e chibi (cabeça ≈ 45% da altura), em guarda: cabeça grande e
// redonda com tufos largos de pelo cinza espetado só no alto e nos lados (a nuca é lisa e redonda), faixa/
// topete branco puro enrolado cobrindo a testa e subindo para o lado; sobrancelhas pretas grossas
// franzidas, olhos pretos com brilho, focinho creme-amarelado com nariz preto e boca emburrada; gola branca
// em V no peito; tronco curto, punhos pretos fechados (o direito erguido à frente), pernas curtas e pés
// pretos com garras; cauda branca esfiapada presa atrás da cintura, saindo para trás e para o lado esquerdo.
// Coerente com urshifu.js (evolução): mesma família de cinzas, pluma clara no alto da cabeça.
// Referência: arte oficial #891 (só olhada); cores reconstruídas à mão.
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const CINZA = '#a59f99';
const CINZA_CL = '#bfb9b3';
const BRANCO = '#ffffff';
const BRANCO_SOM = '#e6eaea';
const PRETO = '#25252a';
const CREME = '#e2dc94';
const CREME_ESC = '#bdb46a';

function montar() {
  const m = P.criar('kubfu', { semente: 891 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 5.6, 0.4], 'raiz');
  grupo(m, 'cabeca', [0, 10, 0], 'corpo');
  grupo(m, 'braco_dir', [2.6, 8.6, 0.4], 'corpo');
  grupo(m, 'braco_esq', [-2.6, 8.6, 0.4], 'corpo');
  grupo(m, 'perna_dir', [1.4, 5.6, 0.4], 'raiz');
  grupo(m, 'perna_esq', [-1.4, 5.6, 0.4], 'raiz');
  grupo(m, 'cauda', [0, 6.4, 2.4], 'corpo');

  // Tronco curto em pera.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 7.6, 0.4], raios: [2.7, 2.6, 2.3], passo: 0.7, cor: CINZA, cor_topo: CINZA_CL });
  // gola branca em V no alto do peito
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-1.5, 8.6, -2.1], ate: [1.5, 10.0, -1.3], cor: BRANCO, escala: 6, semBorda: true, ruido: 0,
    faces: { north: { pintar: (p) => { p.preencher(CINZA); for (let y = 0; y < p.h; y++) { const w = Math.round((1 - y / p.h) * p.w / 2); p.ret(Math.round(p.w / 2) - w, y, w * 2, 1, BRANCO); } p.linhaV(Math.round(p.w / 2), 0, Math.round(p.h * 0.6), BRANCO_SOM); } } } });

  // Pernas curtas, levemente abertas em guarda; pés pretos com garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    F.tubo(m, { nome: g + '_perna', grupo: g, esp: 1.0, cor: CINZA, pts: [[s * 1.3, 6.2, 0.4, 2.4], [s * 1.9, 3.4, 0.2, 2.0], [s * 2.4, 1.2, 0.0, 1.8]] });
    cubo(m, { nome: g + '_pe', grupo: g, de: [s * 2.4 - 1.3, 0, -1.8], ate: [s * 2.4 + 1.3, 1.4, 1.2], cor: PRETO });
    for (let k = -1; k <= 1; k++) F.ponta(m, { nome: `${g}_garra${k + 1}`, grupo: g, a: [s * 2.4 + k * 0.8, 0.5, -1.6], b: [s * 2.4 + k * 1.1, 0.3, -3.0], r0: 0.8, r1: 0.2, n: 1, esp: 0.6, cor: PRETO });
  }

  // Braços: o direito erguido com o punho à frente do peito, o esquerdo mais baixo e para o lado.
  F.tubo(m, { nome: 'braco_dir_b', grupo: 'braco_dir', esp: 1.0, cor: CINZA, pts: [[2.4, 9.0, 0.4, 1.7], [3.6, 7.8, -1.0, 1.4], [3.2, 8.8, -2.8, 1.3]] });
  elipsoide(m, { nome: 'punho_dir', grupo: 'braco_dir', centro: [3.0, 9.4, -3.4], raios: [1.2, 1.3, 1.2], camadas: 3, cor: PRETO });
  F.tubo(m, { nome: 'braco_esq_b', grupo: 'braco_esq', esp: 1.0, cor: CINZA, pts: [[-2.4, 9.0, 0.4, 1.7], [-4.0, 7.8, -0.2, 1.4], [-5.0, 7.4, -1.4, 1.3]] });
  elipsoide(m, { nome: 'punho_esq', grupo: 'braco_esq', centro: [-5.4, 7.8, -1.8], raios: [1.2, 1.3, 1.2], camadas: 3, cor: PRETO });

  // Cauda branca esfiapada atrás da cintura, para o lado esquerdo dele.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.6, cor: BRANCO, pts: [[-0.4, 6.6, 2.2, 1.8], [-1.6, 6.8, 4.2, 2.2], [-3.0, 7.4, 5.8, 1.6]] });
  [[-2.8, 7.6, 5.6, -5.2, 9.0, 7.6], [-3.0, 7.0, 5.8, -5.6, 6.4, 8.0], [-2.4, 7.2, 5.2, -5.8, 8.0, 5.4]].forEach(([ax, ay, az, bx, by, bz], i) =>
    F.ponta(m, { nome: 'cauda_fio_' + i, grupo: 'cauda', a: [ax, ay, az], b: [bx, by, bz], r0: 1.4, r1: 0.25, n: 2, esp: 0.5, cor: i === 1 ? BRANCO_SOM : BRANCO }));

  // Cabeça grande e redonda (chibi).
  const cab = elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 14.4, 0.2], raios: [4.6, 4.4, 4.2], passo: 0.7, cor: CINZA, cor_topo: CINZA_CL });
  // Tufos largos de pelo só no alto e nos lados (de trás a cabeça fica redonda).
  [[-92, 6.6], [-66, 7.2], [-40, 7.4], [40, 7.6], [66, 7.4], [92, 6.6], [-16, 6.6], [16, 6.8]].forEach(([ang, r], i) => {
    const a = ang * Math.PI / 180, sx = Math.sin(a), cy = Math.cos(a);
    F.ponta(m, { nome: 'tufo_' + i, grupo: 'cabeca', a: [sx * 3.4, 14.4 + cy * 3.2, -0.8], b: [sx * r * 0.95, 14.4 + cy * r * 0.88, -0.4], r0: 4.2, r1: 0.8, n: 2, esp: 0.6, cor: i % 2 ? CINZA_CL : CINZA });
  });
  // tufos curtos para trás no alto da nuca (volume, sem formar disco)
  for (const x of [-1.6, 1.6]) F.ponta(m, { nome: 'tufo_nuca_' + x, grupo: 'cabeca', a: [x, 17.4, 2.0], b: [x * 1.2, 18.6, 4.6], r0: 2.2, r1: 0.5, n: 2, esp: 0.6, cor: CINZA });

  // Focinho creme com nariz preto e boca emburrada.
  const zf = P.frente(cab, 0, 12.8);
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.8, 11.2, zf - 0.9], ate: [1.8, 13.8, zf + 1.4], cor: CREME, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => { p.preencher(CREME); p.ret(Math.round(p.w / 2) - 3, 1, 6, 3, PRETO); p.linhaV(Math.round(p.w / 2), 4, Math.round(p.h * 0.6), PRETO);
      for (let x = 0; x < 8; x++) p.px(Math.round(p.w / 2) - 4 + x, Math.round(p.h * 0.62) + (x === 0 || x === 7 ? 1 : 0), PRETO); p.ret(0, p.h - 1, p.w, 1, CREME_ESC); } } } });
  // Olhos pretos com brilho e sobrancelhas franzidas.
  for (const s of [1, -1]) {
    const x = s * 1.8, z = P.frente(cab, x, 15.0);
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [x - 0.8, 14.2, z - 0.3], ate: [x + 0.8, 15.8, z + 0.8], cor: PRETO, escala: 6, semBorda: true, ruido: 0, rot: [0, -18 * s, 0], origem: [x, 15.0, z],
      faces: { north: { pintar: (p) => { p.preencher(PRETO); p.ret(Math.round(p.w * 0.25), Math.round(p.h * 0.2), 2, 2, BRANCO); } } } });
    cubo(m, { nome: 'sobrancelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [x - 1.4, 16.0, z - 0.5], ate: [x + 1.4, 16.8, z + 0.6], cor: PRETO, ruido: 0, rot: [0, -18 * s, s * 18], origem: [x, 16.4, z] });
  }
  // Faixa/topete branco puro: massa sobre a testa e cacho subindo e virando para o lado direito dele.
  elipsoide(m, { nome: 'topete', grupo: 'cabeca', centro: [0, 17.6, -1.6], raios: [4.6, 1.6, 2.8], camadas: 4, cor: BRANCO, ruido: 0 });
  F.tubo(m, { nome: 'topete_cacho', grupo: 'cabeca', esp: 0.7, cor: BRANCO, ruido: 0, pts: [[-2.6, 18.4, -2.6, 2.4], [0.4, 19.6, -2.4, 2.8], [3.0, 20.2, -1.4, 2.4], [5.2, 19.2, -0.4, 1.2]] });
  F.ponta(m, { nome: 'topete_ponta', grupo: 'cabeca', a: [1.2, 19.0, -1.4], b: [3.4, 21.6, -0.6], r0: 1.8, r1: 0.3, n: 2, esp: 0.6, cor: BRANCO, ruido: 0 });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 24,
  });
  return m;
}
module.exports = { montar };
