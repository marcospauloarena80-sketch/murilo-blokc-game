'use strict';
// Castform (#351, forma Sol) — cabeça esférica vermelha com a máscara amarelo-clara atravessando o rosto
// (dois lóbulos em volta dos olhos pretos com brilho, ponte no meio e o "bico" vermelho descendo entre
// eles) e a boca aberta rosada; atrás da cabeça, um disco laranja (a "coroa" do sol) cercado por um
// anel de oito bolotas laranja-claras grandes — os raios do sol — no alto e nos lados; embaixo, a nuvenzinha
// branca de bolotas com a cauda comprida em fiapo puxada para o lado (direita da criatura, +X).
// Não é a forma normal recolorida: a geometria é a da forma Sol. Referência: arte oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const VERM = '#e2392b';
const VERM_CL = '#f2604a';
const VERM_ESC = '#a8241c';
const MASCARA = '#f4eb8a';
const CONTORNO = '#7a1c16';
// tons mais saturados que a arte (#F8A860): a luz da cena puxa o laranja claro para o caramelo.
const LARANJA = '#ff9838';
const LARANJA_CL = '#ffb85a';
const LARANJA_ESC = '#f88a2c';
const NUVEM = '#eceef4';
const NUVEM_CL = '#ffffff';
const OLHO = '#16141c';
const BOCA = '#b8325a';
const BOCA_CL = '#f08aa6';

function montar() {
  const m = P.criar('castform_sunny', { semente: 3511 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 0], 'raiz');
  grupo(m, 'cabeca', [0, 9, 0], 'corpo');
  grupo(m, 'raios', [0, 14, 2], 'cabeca');
  grupo(m, 'cauda', [2, 4, 1], 'corpo');

  // Cabeça vermelha com a máscara, o bico e a boca pintados na superfície.
  const C = [0, 14.2, -1.4], R = [6.2, 6.0, 5.6];
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: C, raios: R, passo: 0.6, cor: VERM, cor_topo: VERM_CL, escala: 3 });
  const D = Math.PI / 180;
  F.pintarCubos(m, cab.cubos, (x, y, z) => {
    if (z > C[2] + 1.5) return null;
    const az = Math.atan2(x - C[0], -(z - C[2])) / D;
    const el = Math.asin(Math.max(-1, Math.min(1, (y - C[1]) / R[1]))) / D;
    // boca aberta embaixo do bico
    const boca = Math.pow(az / 15, 2) + Math.pow((el + 30) / 11, 2) <= 1 && el < -22;
    if (boca) return Math.pow(az / 9, 2) + Math.pow((el + 34) / 5, 2) <= 1 ? BOCA_CL : BOCA;
    // bico vermelho arredondado entre os olhos, descendo da ponte
    const bico = Math.pow(az / 11, 2) + Math.pow((el + 6) / 13, 2) <= 1 && el < 2;
    if (bico) return Math.abs(az) > 8 || el < -16 ? CONTORNO : VERM_ESC;
    // máscara: dois lóbulos largos com a ponte, topo em "V" no meio (o vermelho da testa desce)
    const lobo = (s, d) => Math.pow((az - 34 * s) / (32 + d), 2) + Math.pow((el - 6) / (22 + d), 2) <= 1;
    const ponte = (d) => Math.abs(az) < 34 && el > -6 - d && el < 14 + d - Math.max(0, 10 - Math.abs(az)) * 0.8;
    if (lobo(1, 0) || lobo(-1, 0) || ponte(0)) return MASCARA;
    if (lobo(1, 3) || lobo(-1, 3) || ponte(2.5)) return CONTORNO;
    return null;
  });
  // Olhos: placas pretas ovais encostadas na esfera, viradas para fora.
  for (const s of [1, -1]) {
    const x = 2.3 * s, y = C[1] + 0.9, z = P.frente(cab, x, y) - 0.1;
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [x - 0.9, y - 1.15, z - 0.3], ate: [x + 0.9, y + 1.15, z + 1.2], cor: MASCARA, semBorda: true, ruido: 0, escala: 8,
      rot: [0, -20 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OLHO); P.elipse(p, p.w * 0.4, p.h * 0.32, p.w * 0.18, p.h * 0.15, '#ffffff'); } } } });
  }

  // Disco laranja atrás da cabeça (aparece como aro em volta do rosto).
  elipsoide(m, { nome: 'disco', grupo: 'raios', centro: [0, 14.4, 1.4], raios: [7.0, 7.0, 2.6], passo: 0.7, cor: LARANJA_ESC, cor_topo: LARANJA, escala: 2 });
  // Anel de bolotas grandes (raios do sol) em volta do rosto: dos lados e por cima; embaixo fica a nuvem.
  [-132, -94, -56, -18, 20, 58, 96, 134].forEach((g, i) => {
    const a = g * D, rr = 8.6, r = 3.5 - (Math.abs(g) > 120 ? 0.4 : 0);
    elipsoide(m, { nome: 'raio_' + i, grupo: 'raios', centro: [Math.sin(a) * rr, 14.4 + Math.cos(a) * rr, 0.2], raios: [r, r, r * 0.95], passo: 0.7,
      cor: LARANJA, cor_topo: LARANJA_CL, escala: 2, ruido: 0.004 });
  });

  // Nuvem branca embaixo: bolotas e a ponta afilada saindo para a direita (+X) e para trás.
  A.nuvem(m, { nome: 'nuvem', grupo: 'corpo', cor: NUVEM, cor_topo: NUVEM_CL, passo: 0.7, bolas: [
    [-2.4, 5.4, -0.4, 3.0, 2.6, 3.0], [1.8, 5.0, -0.2, 3.2, 2.6, 3.0], [-0.2, 4.0, 1.6, 3.4, 2.4, 3.0], [0, 6.6, 0.4, 3.4, 2.0, 2.8]] });
  F.ponta(m, { nome: 'nuvem_ponta', grupo: 'cauda', a: [3.6, 4.4, 0.6], b: [14.0, 2.4, 1.6], r0: 3.0, r1: 0.3, n: 7, curva: [0, 2.6, 0], cor: (i) => (i % 2 ? NUVEM : NUVEM_CL) });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['raios'], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
