'use strict';
// Castform (#351, forma Neve) — cabeça esférica roxo-anil com a máscara lilás-clara atravessando o rosto
// (dois lóbulos em volta dos olhos pretos com brilho) e a boquinha aberta rosada; a cabeça fica dentro
// de uma nuvem de gelo verde-água clara: bolotas grandes nos lados e embaixo, com espirais desenhadas;
// no alto, o "halo" de vento em espiral (aro deitado que dá uma volta e meia) que nasce atrás da nuvem; e
// embaixo a ponta de gelo em cone. Não é a forma normal recolorida: a geometria é a da forma Neve.
// Referência: arte oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const ANIL = '#6c60bf';
const ANIL_CL = '#8a7ed8';
const MASCARA = '#cdc8f4';
const CONTORNO = '#4a3f94';
const GELO = '#d4f8ec';
const GELO_CL = '#ffffff';
const GELO_ESC = '#b4e4d4';
const ESPIRAL = '#6f9f92';
const OLHO = '#16141c';
const BOCA = '#c8384a';

function montar() {
  const m = P.criar('castform_snowy', { semente: 3513 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 0], 'raiz');
  grupo(m, 'cabeca', [0, 9, 0], 'corpo');
  grupo(m, 'halo', [0, 17, 4], 'corpo');
  grupo(m, 'cauda', [0.6, 5, 0], 'corpo');

  // Cabeça roxo-anil com a máscara e a boca pintadas na superfície.
  const C = [0, 13.2, -0.8], R = [5.4, 5.2, 5.0];
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: C, raios: R, passo: 0.6, cor: ANIL, cor_topo: ANIL_CL, escala: 3 });
  const D = Math.PI / 180;
  F.pintarCubos(m, cab.cubos, (x, y, z) => {
    if (z > C[2] + 1) return null;
    const az = Math.atan2(x - C[0], -(z - C[2])) / D;
    const el = Math.asin(Math.max(-1, Math.min(1, (y - C[1]) / R[1]))) / D;
    // máscara: dois lóbulos ovais em volta dos olhos ligados por uma ponte, com contorno escuro.
    const lobo = (s, d) => Math.pow((az - 32 * s) / (30 + d), 2) + Math.pow((el - 6) / (24 + d), 2) <= 1;
    const ponte = (d) => Math.abs(az) < 30 && el > -2 - d && el < 16 + d && !(Math.abs(az) < 8 + 0.4 * (el - 2) && el < 4 - d);
    const boca = Math.pow(az / 14, 2) + Math.pow((el + 26) / 10, 2) <= 1;
    if (boca) return Math.pow(az / 9, 2) + Math.pow((el + 29) / 5, 2) <= 1 ? '#f08a9a' : BOCA;
    if (lobo(1, 0) || lobo(-1, 0) || ponte(0)) return MASCARA;
    if (lobo(1, 3) || lobo(-1, 3) || ponte(2)) return CONTORNO;
    return null;
  });
  // Olhos: placas pretas encostadas na esfera, viradas para fora.
  for (const s of [1, -1]) {
    const x = 1.9 * s, y = C[1] + 0.6, z = P.frente(cab, x, y) - 0.1;
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [x - 0.8, y - 1.0, z - 0.3], ate: [x + 0.8, y + 1.0, z + 1.2], cor: MASCARA, semBorda: true, ruido: 0, escala: 8,
      rot: [0, -18 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OLHO); P.elipse(p, p.w * 0.4, p.h * 0.32, p.w * 0.18, p.h * 0.15, '#ffffff'); } } } });
  }

  // Nuvem de gelo: bolotas nos lados, embaixo e atrás (a frente do rosto fica livre).
  const bolas = [
    [-5.6, 11.0, 0.2, 3.4, 4.2, 3.6], [5.4, 10.2, -0.2, 3.2, 3.8, 3.4], [-3.0, 7.2, -2.6, 3.4, 3.0, 3.0], [3.0, 6.8, -2.4, 3.2, 2.8, 3.0],
    [0, 9.4, 3.0, 4.8, 4.6, 3.2], [-4.6, 15.4, 1.4, 2.8, 2.8, 2.8], [4.8, 14.6, 1.0, 2.6, 2.6, 2.6], [0, 6.6, 0.6, 3.6, 2.4, 3.2]];
  A.nuvem(m, { nome: 'nuvem', grupo: 'corpo', cor: GELO, cor_topo: GELO_CL, bolas, passo: 0.7 });
  // espirais desenhadas em placas finas na frente das bolotas de baixo e dos lados.
  const espiral = (p) => {
    const cx = p.w / 2, cy = p.h / 2;
    for (let k = 0; k < 220; k++) { const t = k / 220 * Math.PI * 3.2, r = (0.12 + 0.36 * t / (Math.PI * 3.2)) * p.w; p.px(Math.round(cx + Math.cos(t) * r), Math.round(cy + Math.sin(t) * r), ESPIRAL); }
  };
  [[-3.0, 7.2, 1], [3.0, 6.8, 3], [-6.4, 10.4, 0], [6.0, 9.8, 1]].forEach(([x, y, k], i) => {
    const [bx, by, bz, rx, ry, rz] = bolas[k], q = 1 - Math.pow((x - bx) / rx, 2) - Math.pow((y - by) / ry, 2);
    const z = bz - rz * Math.sqrt(Math.max(0.1, q)) - 0.25;
    cubo(m, { nome: 'espiral_' + i, grupo: 'corpo', de: [x - 1.6, y - 1.6, z - 0.2], ate: [x + 1.6, y + 1.6, z + 0.6], cor: GELO_CL, semBorda: true, ruido: 0, escala: 6,
      ocultar: ['south'], faces: { north: { pintar: espiral } } });
  });

  // Halo de vento: haste que sobe de trás da nuvem e o aro deitado em espiral (volta larga por fora,
  // volta menor por dentro, um pouco mais alta).
  A.segs(m, { nome: 'haste', grupo: 'halo', esp: 0.9, cor: GELO, pts: [[0, 15.6, 3.6, 1.6], [0, 18.4, 5.4, 1.7], [0, 20.2, 6.2, 1.8]] });
  A.anel(m, { nome: 'halo_fora', grupo: 'halo', c: [0, 20.8, -0.4], r: 6.6, e: 1.7, eixo: 'y', cor: GELO, cor2: GELO_CL, n: 30 });
  A.anel(m, { nome: 'halo_dentro', grupo: 'halo', c: [0.4, 22.0, -0.2], r: 4.0, e: 1.4, eixo: 'y', cor: GELO_CL, cor2: GELO, n: 22 });
  F.tubo(m, { nome: 'halo_ponte', grupo: 'halo', esp: 1, cor: GELO, pts: [[-6.4, 20.9, 1.4, 1.4], [-4.6, 21.6, 2.4, 1.3], [-3.0, 22.0, 2.6, 1.2]] });

  // Ponta de gelo em cone, embaixo.
  F.ponta(m, { nome: 'cone', grupo: 'cauda', a: [0.4, 5.4, 0.2], b: [1.2, 0.6, -0.4], r0: 2.8, r1: 0.3, cor: GELO, n: 4 });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', antenas: ['halo'], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
