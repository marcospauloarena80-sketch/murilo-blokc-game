'use strict';
// Okidogi (#1014) — cão-ogro bípede e corpulento: massa de pelo preto nos ombros/costas (manto espetado),
// peito com mancha verde em ponta de flecha, faixa verde na cintura com tufos pretos de pelo pendendo;
// cabeça preta de orelhas pontudas, focinho/maxilar verde, sorriso de dentes brancos, nariz rosa, olhos
// amarelos com marca roxa; corrente rosa-arroxeada de elos grossos saindo da nuca e subindo para trás e
// para a esquerda; antebraços e mãos verdes enormes (direita aberta à frente, esquerda caída); coxas
// verdes, canelas pretas e pés verdes. Referência: arte oficial #1014 (só olhada).
const P = require('./lib/proprio');
const { cubo, grupo, elipsoide } = P;

const PRETO = '#2c2a30';
const PRETO_CLARO = '#3e3b44';
const VERDE = '#5aa03a';
const VERDE_ESC = '#3f7a2a';
const VERDE_CLARO = '#78bc4c';
const ROSA = '#c0368c';
const ROSA_ESC = '#8e2468';
const AMARELO = '#f2d23a';
const BRANCO = '#f4f4f0';

function montar() {
  const m = P.criar('okidogi', { semente: 1014 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 0], 'raiz');
  grupo(m, 'cabeca', [0, 24, -2], 'corpo');
  grupo(m, 'braco_dir', [8.5, 21, -1], 'corpo');
  grupo(m, 'braco_esq', [-8.5, 21, -1], 'corpo');
  grupo(m, 'perna_dir', [3.6, 9, 0], 'raiz');
  grupo(m, 'perna_esq', [-3.6, 9, 0], 'raiz');
  grupo(m, 'corrente', [-1.5, 25, 3], 'cabeca');

  // Tronco preto volumoso; mancha verde em ponta de flecha no peito.
  const tr = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 16.5, 1], raios: [7.6, 7.6, 6], passo: 1.0, cor: PRETO, cor_topo: PRETO_CLARO });
  const zf = P.frente(tr, 0, 15);
  cubo(m, { nome: 'peito', grupo: 'corpo', de: [-3.6, 12, zf - 0.3], ate: [3.6, 18.5, zf + 2], cor: PRETO, escala: 4, semBorda: true, faces: { north: { pintar: (p) => {
    for (let y = 0; y < p.h; y++) { const t = y / p.h, w = t < 0.25 ? 0.5 * (t / 0.25) * 0.4 + 0.1 : 0.5 * (1 - (t - 0.25) / 0.75 * 0.85); p.ret(Math.round(p.w * (0.5 - w)), y, Math.max(1, Math.round(p.w * 2 * w)), 1, VERDE); }
    P.losango(p, p.w * 0.5, p.h * 0.15, p.w * 0.12, p.h * 0.14, PRETO);
  } } } });
  // cintura verde e tufos pretos de pelo pendendo
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 10, 1], raios: [6.6, 2, 5.2], camadas: 3, cor: VERDE_ESC, cor_topo: VERDE });
  for (let k = 0; k < 10; k++) {
    const a = (k / 10) * Math.PI * 2 + 0.3, x = Math.sin(a) * 6.2, z = 1 - Math.cos(a) * 5;
    cubo(m, { nome: 'tufo_cint_' + k, grupo: 'corpo', de: [x - 1.6, 7.6, z - 1.2], ate: [x + 1.6, 10.6, z + 1.2], cor: PRETO, rot: [0, -a * 180 / Math.PI, Math.sin(a) * 25], origem: [x, 10, z] });
  }
  // manto de pelo nos ombros: massa larga + pontas para baixo
  elipsoide(m, { nome: 'manto', grupo: 'corpo', centro: [0, 21.5, 1.5], raios: [10.4, 3.6, 7.4], passo: 1.0, cor: PRETO, cor_topo: PRETO_CLARO });
  for (let k = 0; k < 14; k++) {
    const a = (k / 14) * Math.PI * 2, x = Math.sin(a) * 9.6, z = 1.5 - Math.cos(a) * 6.6;
    cubo(m, { nome: 'mecha_' + k, grupo: 'corpo', de: [x - 1.4, 16.2, z - 1.4], ate: [x + 1.4, 20, z + 1.4], cor: PRETO, rot: [Math.cos(a) * 18, 0, -Math.sin(a) * 18], origem: [x, 20, z] });
  }

  // Cabeça preta, focinho verde, sorriso, nariz rosa, olhos amarelos com marca roxa, orelhas pontudas.
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-3.6, 23.6, -6], ate: [3.6, 30, 0.6], cor: PRETO, escala: 4, faces: { north: { pintar: (p) => {
    for (const fx of [0.25, 0.75]) {
      P.elipse(p, p.w * fx, p.h * 0.52, p.w * 0.15, p.h * 0.11, AMARELO);
      p.ret(Math.round(p.w * fx) - 1, Math.round(p.h * 0.48), 2, 2, PRETO);
      p.ret(Math.round(p.w * (fx - 0.16)), Math.round(p.h * 0.34), Math.round(p.w * 0.32), 2, ROSA);
    }
  } } } });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-3.2, 22.2, -8.4], ate: [3.2, 26.2, -4.6], cor: VERDE, escala: 4, faces: { north: { pintar: (p) => {
    p.retf(0.12, 0.45, 0.76, 0.3, '#3a1424');
    for (let k = 0; k < 6; k++) { p.retf(0.14 + k * 0.125, 0.45, 0.08, 0.12, BRANCO); p.retf(0.14 + k * 0.125, 0.63, 0.08, 0.12, BRANCO); }
  } } } });
  cubo(m, { nome: 'nariz', grupo: 'cabeca', de: [-1.1, 25.4, -9.2], ate: [1.1, 27.2, -7.6], cor: ROSA });
  for (const s of [1, -1]) {
    cubo(m, { nome: 'orelha_' + s, grupo: 'cabeca', de: [s * 2.4 - 1.6, 29.6, -3.6], ate: [s * 2.4 + 1.6, 31.6, -1.0], cor: PRETO, rot: [0, 0, -s * 10], origem: [s * 2.4, 30, -2.3] });
    cubo(m, { nome: 'orelha_p_' + s, grupo: 'cabeca', de: [s * 2.6 - 0.8, 31.4, -3.0], ate: [s * 2.6 + 0.8, 33.0, -1.6], cor: PRETO_CLARO, rot: [0, 0, -s * 10], origem: [s * 2.4, 30, -2.3] });
  }

  // Corrente: elos quadrados alternando plano, saindo da nuca e subindo para trás/esquerda (−X).
  for (let k = 0; k < 4; k++) {
    const cx = -2.6 - k * 3.4, cy = 26.5 + k * 1.8, cz = 2.6 + k * 0.8, r = 2.2, e = 1.2, plano = k % 2;
    const cor = k % 2 ? ROSA : ROSA_ESC;
    const lados = plano
      ? [[[-r, -r, -e / 2], [r, -r + e, e / 2]], [[-r, r - e, -e / 2], [r, r, e / 2]], [[-r, -r, -e / 2], [-r + e, r, e / 2]], [[r - e, -r, -e / 2], [r, r, e / 2]]]
      : [[[-r, -r, -e / 2], [r, -r + e, e / 2]], [[-r, r - e, -e / 2], [r, r, e / 2]], [[-r, -r, -e / 2], [-r + e, r, e / 2]], [[r - e, -r, -e / 2], [r, r, e / 2]]].map(([a, b]) => [[a[0], a[1], a[2] * 0 - e / 2], [b[0], b[1], b[2]]]);
    lados.forEach(([a, b], j) => cubo(m, { nome: `elo_${k}_${j}`, grupo: 'corrente', de: [cx + a[0], cy + a[1], cz + a[2]], ate: [cx + b[0], cy + b[1], cz + b[2]], cor,
      rot: plano ? [0, 90, 0] : [0, 0, 0], origem: [cx, cy, cz] }));
  }

  // coleira rosa em volta do pescoço (onde a corrente prende)
  elipsoide(m, { nome: 'coleira', grupo: 'cabeca', centro: [0, 24.2, -1.8], raios: [4.4, 0.9, 4.0], camadas: 2, cor: ROSA_ESC, cor_topo: ROSA });

  // Braços: ombro preto, antebraço e mão verdes enormes; direita aberta à frente, esquerda caída.
  const bd = 'braco_dir';
  cubo(m, { nome: 'braco_dir_sup', grupo: bd, de: [8, 14.5, -3], ate: [12, 21.5, 1.5], cor: PRETO, rot: [-20, 0, 18], origem: [8.5, 21, -1] });
  cubo(m, { nome: 'ante_dir', grupo: bd, de: [10.4, 13.2, -10], ate: [14.4, 17.4, -3], cor: VERDE, escala: 3 });
  cubo(m, { nome: 'mao_dir', grupo: bd, de: [10, 13, -14.4], ate: [15.2, 19, -10], cor: VERDE_CLARO, escala: 3, faces: { north: { pintar: (p) => P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.3, p.h * 0.3, ROSA_ESC) } } });
  for (let k = 0; k < 3; k++) cubo(m, { nome: 'dedo_dir_' + k, grupo: bd, de: [10.2 + k * 1.7, 19, -14.2], ate: [11.6 + k * 1.7, 22, -12.6], cor: VERDE, rot: [-15, 0, 0], origem: [11 + k * 1.7, 19, -13.4] });
  cubo(m, { nome: 'polegar_dir', grupo: bd, de: [9, 14.2, -13.6], ate: [10.4, 17.4, -11.8], cor: VERDE });
  const be = 'braco_esq';
  cubo(m, { nome: 'braco_esq_sup', grupo: be, de: [-12, 13.6, -2.4], ate: [-8, 21.5, 2], cor: PRETO, rot: [0, 0, -12], origem: [-8.5, 21, -1] });
  cubo(m, { nome: 'ante_esq', grupo: be, de: [-14.4, 7.6, -2.6], ate: [-10.4, 14.2, 2], cor: VERDE, escala: 3 });
  cubo(m, { nome: 'mao_esq', grupo: be, de: [-15.4, 3.2, -3.4], ate: [-9.8, 8, 2.4], cor: VERDE_CLARO, escala: 3,
    faces: { north: { pintar: (p) => { for (let k = 1; k < 4; k++) p.ret(Math.round(p.w * k / 4), Math.round(p.h * 0.4), 1, p.h, VERDE_ESC); } } } });

  // Pernas curtas: coxa verde, canela preta, pé verde.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    cubo(m, { nome: g + '_coxa', grupo: g, de: [s * 4 - 2.4, 4.6, -2.4], ate: [s * 4 + 2.4, 9.6, 2.4], cor: VERDE });
    cubo(m, { nome: g + '_canela', grupo: g, de: [s * 4.4 - 1.8, 1.4, -1.8], ate: [s * 4.4 + 1.8, 5, 1.8], cor: PRETO });
    cubo(m, { nome: g + '_pe', grupo: g, de: [s * 4.4 - 2.4, 0, -4.4], ate: [s * 4.4 + 2.4, 1.8, 2], cor: VERDE, escala: 3,
      faces: { north: { pintar: (p) => { p.ret(Math.round(p.w / 3), 0, 1, p.h, VERDE_ESC); p.ret(Math.round(p.w * 2 / 3), 0, 1, p.h, VERDE_ESC); } } } });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 20,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], cauda: 'corrente',
  });
  return m;
}
module.exports = { montar };
