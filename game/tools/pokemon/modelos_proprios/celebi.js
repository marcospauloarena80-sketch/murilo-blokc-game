'use strict';
// Celebi (#251) — fadinha-cebola que flutua: cabeça grande verde-clara em forma de bulbo de cebola
// terminando numa ponta verde mais escura curvada para trás (com reflexos azulados); duas antenas finas
// de ponta azul; olhos enormes com aro preto grosso e íris azul; sorriso pequeno; corpinho verde-claro
// com braços abertos de mãos com três dedinhos; duas asinhas translúcidas azul-acinzentadas nas costas;
// perninhas verde-escuras. Referência: arte oficial #251 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a3_formas');
const { cubo, grupo, elipsoide, frente } = P;

const VERDE_CL = '#e2f2c4';
const VERDE = '#c4e29a';
const VERDE_MED = '#9cca6a';
const VERDE_ESC = '#6c9c40';
const AZUL = '#5aa4d8';
const AZUL_CL = '#9cd0f0';
const PRETO = '#1c1c22';
const ASA = '#e4f2f8';
const ASA_BORDA = '#a8c4d0';

function montar() {
  const m = P.criar('celebi', { semente: 251 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 0], 'raiz');
  grupo(m, 'cabeca', [0, 8.5, 0], 'corpo');
  grupo(m, 'antena_dir', [1.6, 15.4, -1.8], 'cabeca');
  grupo(m, 'antena_esq', [-1.6, 15.4, -1.8], 'cabeca');
  grupo(m, 'braco_dir', [2.0, 7.0, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.0, 7.0, 0], 'corpo');
  grupo(m, 'asa_dir', [1.0, 7.4, 2.0], 'corpo');
  grupo(m, 'asa_esq', [-1.0, 7.4, 2.0], 'corpo');
  grupo(m, 'perna_dir', [1.1, 4.0, 0.4], 'corpo');
  grupo(m, 'perna_esq', [-1.1, 4.0, 0.4], 'corpo');

  // Corpinho.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 5.8, 0.4], raios: [2.3, 2.4, 2.0], passo: 0.8, cor: VERDE, cor_topo: VERDE_CL });
  // Perninhas verde-escuras.
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'perna_dir' : 'perna_esq', grupo: s > 0 ? 'perna_dir' : 'perna_esq', centro: [s * 1.1, 2.6, 0.6], raios: [1.0, 1.7, 1.1], passo: 0.7, cor: VERDE_ESC, cor_topo: VERDE_MED });

  // Cabeça-bulbo: base larga, ombro do bulbo e ponta curvada para trás.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 11.6, 0], raios: [5.4, 4.6, 5.0], passo: 0.8, cor: VERDE_CL, cor_topo: VERDE,
  });
  elipsoide(m, { nome: 'bulbo', grupo: 'cabeca', centro: [0, 15.2, 0.6], raios: [3.9, 2.8, 3.8], passo: 0.8, cor: VERDE, cor_topo: VERDE_MED,
    mundo: (x, y, z) => (z < 1.2 && y > 14.6 && Math.abs(x) > 2.3 ? (Math.abs(x) > 3.0 ? AZUL : AZUL_CL) : null) });
  F.tubo(m, { nome: 'ponta', grupo: 'cabeca', esp: 1, pts: [[0, 16.8, 0.8, 4.6], [0, 19.0, 1.6, 3.4], [0, 21.0, 3.0, 2.2], [0, 22.4, 4.8, 1.2], [0, 23.0, 6.4, 0.5]],
    cor: (i) => [VERDE, VERDE_MED, VERDE_MED, VERDE_ESC][i] });
  // vincos verdes descendo do bulbo (traços nas laterais)
  for (const s of [1, -1]) F.tubo(m, { nome: s > 0 ? 'vinco_dir' : 'vinco_esq', grupo: 'cabeca', esp: 1, pts: [[s * 3.4, 16.0, -1.2, 0.5], [s * 4.6, 13.6, -1.6, 0.5], [s * 5.0, 11.4, -1.2, 0.4]], cor: VERDE_MED });

  // Olhos enormes: aro preto, branco e íris azul; boquinha sorrindo.
  for (const s of [1, -1]) {
    const x0 = s * 0.6, x1 = s * 4.6;
    const z = Math.min(frente(cab, x0, 10.6), frente(cab, x1, 10.6), frente(cab, (x0 + x1) / 2, 8.4), frente(cab, (x0 + x1) / 2, 12.8));
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [Math.min(x0, x1), 7.8, z - 0.3], ate: [Math.max(x0, x1), 13.4, z + 1.6], cor: VERDE_CL, semBorda: true, ruido: 0, escala: 6,
      rot: [0, s * 18, 0], origem: [(x0 + x1) / 2, 10.6, z],
      faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.5, p.h * 0.5, PRETO);
        P.elipse(p, p.w / 2, p.h * 0.52, p.w * 0.29, p.h * 0.33, '#ffffff');
        P.elipse(p, p.w / 2 + (s > 0 ? 1 : -1), p.h * 0.56, p.w * 0.22, p.h * 0.28, AZUL);
        P.elipse(p, p.w / 2 + (s > 0 ? 1 : -1), p.h * 0.62, p.w * 0.11, p.h * 0.13, '#1e4e86');
        P.elipse(p, p.w / 2 - (s > 0 ? 1 : -1) * p.w * 0.05, p.h * 0.42, p.w * 0.08, p.h * 0.08, '#ffffff');
      } } } });
  }
  const zb = frente(cab, 0, 8.0);
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-1.0, 7.4, zb - 0.1], ate: [1.0, 8.2, zb + 0.6], cor: VERDE_CL, semBorda: true, ruido: 0, escala: 8,
    faces: { north: { pintar: (p) => { for (let x = 1; x < p.w - 1; x++) { const t = (x - p.w / 2) / (p.w / 2); p.px(x, Math.round(p.h * 0.2 + (1 - t * t) * p.h * 0.45), PRETO); } } } } });

  // Antenas finas de ponta azul.
  for (const s of [1, -1]) F.tubo(m, { nome: s > 0 ? 'antena_dir' : 'antena_esq', grupo: s > 0 ? 'antena_dir' : 'antena_esq', esp: 1,
    pts: [[s * 1.6, 15.4, -1.8, 0.7], [s * 2.6, 18.4, -2.6, 0.6], [s * 3.4, 21.0, -2.0, 0.6], [s * 3.6, 22.8, -0.6, 0.6], [s * 3.4, 23.8, 1.0, 0.5]],
    cor: (i) => (i < 2 ? VERDE_MED : i < 3 ? AZUL_CL : AZUL) });

  // Braços abertos com mãozinhas de três dedos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g, grupo: g, esp: 1, pts: [[s * 1.8, 7.0, 0, 1.4], [s * 4.4, 7.6, -0.6, 1.2], [s * 6.6, 8.4, -1.2, 1.1]], cor: VERDE });
    cubo(m, { nome: g + '_mao', grupo: g, de: [s > 0 ? 6.4 : -7.8, 7.6, -1.9], ate: [s > 0 ? 7.8 : -6.4, 9.4, -0.5], cor: VERDE_CL });
    for (const [dy, dz] of [[1.9, -1.2], [1.0, -1.2], [0.2, -1.2]]) cubo(m, { nome: `${g}_dedo_${dy}`.replace('.', '_'), grupo: g, de: [s > 0 ? 7.8 : -8.8, 7.4 + dy, dz - 0.4], ate: [s > 0 ? 8.8 : -7.8, 8.0 + dy, dz + 0.4], cor: VERDE_CL });
  }

  // Asinhas translúcidas nas costas (duas lâminas por lado).
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    const pint = (p) => { p.moldura(ASA_BORDA); P.linha(p, 0, p.h - 1, p.w - 1, 1, ASA_BORDA); };
    cubo(m, { nome: g + '_a', grupo: g, de: [s > 0 ? 1.0 : -9.4, 7.0, 2.0], ate: [s > 0 ? 9.4 : -1.0, 11.0, 2.4], cor: ASA, semBorda: true, rot: [0, -s * 30, s * 22], origem: [s * 1.0, 7.4, 2.2], faces: { north: { pintar: pint }, south: { pintar: pint } } });
    cubo(m, { nome: g + '_b', grupo: g, de: [s > 0 ? 1.0 : -7.0, 4.6, 2.0], ate: [s > 0 ? 7.0 : -1.0, 7.4, 2.4], cor: ASA, semBorda: true, rot: [0, -s * 30, -s * 10], origem: [s * 1.0, 7.4, 2.2], faces: { north: { pintar: pint }, south: { pintar: pint } } });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'flutuar', voa: true,
    bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]], antenas: ['antena_dir', 'antena_esq'],
    pernas: [['perna_dir', 1], ['perna_esq', -1]],
  });
  return m;
}
module.exports = { montar };
