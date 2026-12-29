'use strict';
// Kyogre Primitivo (#382, forma Primal) — orca lendária em forma primitiva, pairando: corpo fusiforme
// azul-índigo escuro, ventre e queixo azul-claros; em vez das linhas vermelhas, linhas azul-claras
// brilhantes contornando os flancos e a cabeça; ovais amarelo-alaranjados luminosos acima dos olhos e nos
// flancos; olhos claros; nadadeiras peitorais MAIORES que as do Kyogre comum, com o grande círculo amarelo
// brilhante cercado de anel azul-claro, traços rosa (circuito) e cinco unhas brancas na borda; barbatana
// dorsal; cauda abrindo em seis fitas compridas (leque) com listras amarelas brilhantes.
// Referência: arte oficial de Kyogre Primitivo (só olhada). A forma comum (kyogre) é de outra frente.
const P = require('./lib/proprio');
const F = require('./lib/a3_formas');
const { cubo, grupo, elipsoide } = P;

const INDIGO = '#3c3ca6';
const INDIGO_CL = '#5050c4';
const INDIGO_ESC = '#2a2a7e';
const VENTRE = '#b8d8f6';
const BRILHO = '#9ef0ff';
const AMARELO = '#ffe066';
const AMARELO_CL = '#fff4b0';
const LARANJA = '#ffb44a';
const ROSA = '#e46a9a';
const BRANCO = '#f6f8fc';

// Linhas brilhantes pelos flancos e pela cabeça (coordenada de mundo).
function linhas(x, y, z) {
  const ax = Math.abs(x);
  if (y < 9.6) return VENTRE;
  if (Math.abs(y - (11.2 + 0.18 * z)) < 0.32 && ax > 3.0) return BRILHO;                       // linha lateral
  if (Math.abs(y - 15.6 + Math.max(0, z + 6) * 0.04) < 0.3 && ax > 1.2 && z < 6) return BRILHO;  // linha do dorso
  if (z < -8.6 && Math.abs(ax - 2.4) < 0.3 && y > 10 && y < 15) return BRILHO;                  // contorno do rosto
  // ovais amarelos nos flancos
  const dz = (z - 2.0) / 3.0, dy = (y - 13.0) / 1.5;
  if (ax > 3.2 && dz * dz + dy * dy < 1) return dz * dz + dy * dy < 0.4 ? AMARELO_CL : AMARELO;
  return null;
}

function nadadeira(m, s) {
  const g = s > 0 ? 'asa_dir' : 'asa_esq';
  // Pá larga, chata e arredondada (elipsoide achatado) apontando para fora e para a frente, com o
  // círculo amarelo luminoso cercado de anéis, traços rosa e borda azul-clara.
  const C = [s * 13.2, 9.4, -6.0];
  const disco = (x, y, z, face) => {
    if (face === 'down') return INDIGO_ESC;
    if (face !== 'up') return null;
    const dx = x - C[0], dz = z - C[2], r = Math.hypot(dx / 1.05, dz);
    if (r < 2.0) return r < 1.0 ? AMARELO_CL : AMARELO;
    if (r < 2.7) return LARANJA;
    if (r < 3.4) return BRILHO;
    if (Math.abs(dz) < 0.35 && s * dx > 3.4) return ROSA;
    if (Math.abs(dz - s * dx * 0.5) < 0.35 && Math.hypot(dx, dz) > 3.6 && s * dx > 0) return ROSA;
    return null;
  };
  elipsoide(m, { nome: g + '_pa', grupo: g, centro: C, raios: [8.0, 1.7, 5.2], camadas: 3, cor: INDIGO, cor_topo: INDIGO_CL, mundo: disco });
  F.tubo(m, { nome: g + '_raiz', grupo: g, esp: 0.6, pts: [[s * 4.2, 10.4, -2.6, 4.0], [s * 7.0, 9.8, -4.4, 3.6]], cor: INDIGO });
  // cinco unhas brancas na borda de fora/frente
  for (let k = 0; k < 5; k++) {
    const ang = (-28 + k * 14) * Math.PI / 180;            // 0 = para fora (±X), positivo = para a frente
    const bx = C[0] + s * Math.cos(ang) * 7.4, bz = C[2] - Math.sin(ang) * 4.6 * 1.6;
    F.ponta(m, { nome: `${g}_unha_${k}`, grupo: g, a: [bx, 9.4, bz], b: [bx + s * Math.cos(ang) * 2.8, 9.4, bz - Math.sin(ang) * 2.8], r0: 2.0, r1: 1.6, n: 1, esp: 0.8, cor: BRANCO });
  }
}

function montar() {
  const m = P.criar('kyogre_primal', { semente: 3820 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 12, -6], 'corpo');
  grupo(m, 'asa_dir', [5.0, 9.6, -3.0], 'corpo');
  grupo(m, 'asa_esq', [-5.0, 9.6, -3.0], 'corpo');
  grupo(m, 'cauda', [0, 12.6, 10], 'corpo');

  // Corpo fusiforme (a cabeça é a frente arredondada do próprio corpo).
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 12.6, 0.6], raios: [6.2, 5.4, 11.4], passo: 1.0, cor: INDIGO_ESC, cor_topo: INDIGO_CL, mundo: linhas });
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 12.2, -7.8], raios: [5.6, 5.0, 4.8], passo: 0.9, cor: INDIGO, cor_topo: INDIGO_CL, mundo: linhas });
  // boca: linha clara no focinho e queixo azul-claro
  cubo(m, { nome: 'queixo', grupo: 'cabeca', de: [-3.4, 8.2, -12.0], ate: [3.4, 10.2, -7.0], cor: VENTRE, faces: { up: { cor: INDIGO } } });
  // olhos claros e ovais amarelos brilhantes acima deles
  const xo = Math.min(P.lado(cab, 11.2, -10.2), P.lado(cab, 11.2, -8.4)), xv = Math.min(P.lado(cab, 13.4, -10.4), P.lado(cab, 13.6, -6.6), P.lado(cab, 14.4, -8.4));
  for (const s of [1, -1]) {
    const olho = (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.46, p.h * 0.4, BRANCO); P.elipse(p, p.w * 0.4, p.h * 0.55, p.w * 0.16, p.h * 0.2, '#e8c040'); P.elipse(p, p.w * 0.4, p.h * 0.56, p.w * 0.07, p.h * 0.1, '#202040'); };
    const oval = (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, AMARELO); P.elipse(p, p.w * 0.45, p.h * 0.45, p.w * 0.3, p.h * 0.28, AMARELO_CL); };
    const fx = s > 0 ? { east: { pintar: olho } } : { west: { pintar: olho } };
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [s > 0 ? xo - 0.3 : -xo - 0.3, 10.4, -10.4], ate: [s > 0 ? xo + 0.3 : -xo + 0.3, 12.0, -8.2], cor: INDIGO, semBorda: true, ruido: 0, escala: 6, faces: fx });
    const fo = s > 0 ? { east: { pintar: oval } } : { west: { pintar: oval } };
    cubo(m, { nome: s > 0 ? 'oval_dir' : 'oval_esq', grupo: 'cabeca', de: [s > 0 ? xv - 0.3 : -xv - 0.3, 12.4, -10.6], ate: [s > 0 ? xv + 0.3 : -xv + 0.3, 14.6, -6.4], cor: INDIGO, semBorda: true, ruido: 0, escala: 6, faces: fo });
  }
  // barbatana dorsal
  F.tubo(m, { nome: 'dorsal', grupo: 'corpo', esp: 0.35, pts: [[0, 16.2, 0.0, 4.6], [0, 18.6, 2.6, 3.0], [0, 20.4, 5.4, 0.6]], cor: INDIGO, faces: { east: { pintar: (p) => p.ret(Math.round(p.w * 0.6), 0, 1, p.h, BRILHO) }, west: { pintar: (p) => p.ret(Math.round(p.w * 0.6), 0, 1, p.h, BRILHO) } } });
  // nadadeirinhas de baixo
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'pelvica_dir' : 'pelvica_esq', grupo: 'corpo', a: [s * 3.0, 8.6, 5.0], b: [s * 4.6, 6.2, 8.4], r0: 2.0, r1: 0.4, n: 2, esp: 0.4, cor: INDIGO });

  nadadeira(m, 1);
  nadadeira(m, -1);

  // Cauda: talo e leque de seis fitas compridas com listra amarela.
  F.tubo(m, { nome: 'cauda_talo', grupo: 'cauda', esp: 1, pts: [[0, 12.6, 10.0, 5.0], [0, 13.0, 14.0, 3.6], [0, 13.6, 17.0, 2.6]], cor: INDIGO, faces: { down: { cor: VENTRE } } });
  const fitas = [[-5.6, 17.0, 27.0], [-3.2, 22.0, 27.4], [-1.0, 25.4, 26.0], [1.0, 25.4, 26.0], [3.2, 22.0, 27.4], [5.6, 17.0, 27.0]];
  fitas.forEach(([x, y, z], i) => F.tubo(m, { nome: 'fita_' + i, grupo: 'cauda', esp: 0.35, pts: [[x * 0.15, 13.8, 16.4, 2.4], [x * 0.55, (13.8 + y) / 2, (16.4 + z) / 2 - 0.6, 2.4], [x, y, z, 1.8]],
    cor: i % 2 ? INDIGO : INDIGO_CL, pintar: (p) => p.ret(Math.round(p.w * 0.4), 0, Math.max(1, Math.round(p.w * 0.2)), p.h, AMARELO) }));

  // Desmaio: nadadeira esquerda (lado que vai ao chão) gira para cima; corpo baixa até o flanco tocar.
  const ergue = Math.max(0, -P.caixa(m).min[0]) * 0.9;
  let minCorpo = 0;
  for (const c of m.cubos) if (c.grupo !== 'asa_esq') minCorpo = Math.min(minCorpo, c.from[0], c.to[0]);
  const desce = Math.max(0, ergue + minCorpo * 0.98);
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'flutuar',
    extras: {
      ground_idle: [P.rot('asa_dir', [[0, 0, 0, 0], [1.2, 0, 0, 8], [2.4, 0, 0, 0]]), P.rot('asa_esq', [[0, 0, 0, 0], [1.2, 0, 0, -8], [2.4, 0, 0, 0]])],
      ground_walk: [P.rot('asa_dir', [[0, 0, 0, 0], [0.5, 0, 0, 14], [1, 0, 0, 0]]), P.rot('asa_esq', [[0, 0, 0, 0], [0.5, 0, 0, -14], [1, 0, 0, 0]])],
      cry: [P.rot('asa_dir', [[0, 0, 0, 0], [0.3, 0, 0, 25], [0.8, 0, 0, 25], [1, 0, 0, 0]]), P.rot('asa_esq', [[0, 0, 0, 0], [0.3, 0, 0, -25], [0.8, 0, 0, -25], [1, 0, 0, 0]])],
      faint: [P.rot('asa_esq', [[0, 0, 0, 0], [0.8, 0, 0, -95], [1.2, 0, 0, -95]]), P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])],
    },
  });
  return m;
}
module.exports = { montar };
