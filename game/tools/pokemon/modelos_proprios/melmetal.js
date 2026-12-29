'use strict';
// Melmetal (#809) — gigante de metal líquido prateado: tronco atarracado em arco que se abre em duas
// pernas curtas com pontas cinza-escuras; cabeça = porca sextavada dourada virada para a frente, com um olho só
// (bolha prateada de pupila preta) dentro do furo; porca escura no peito; braços enormes de metal
// líquido com porcas sextavadas cinza-escuras no ombro e no cotovelo e punhos que são porcas gigantes;
// ponta de cauda vermelha atrás. Referência: arte oficial #809 (só olhada).
const P = require('./lib/proprio');
const { cubo, grupo, elipsoide } = P;

const PRATA = '#c3c7ce';
const PRATA_CLARA = '#eceef2';
const PRATA_ESC = '#8d929b';
const PORCA = '#5b5c62';
const PORCA_CLARA = '#76777e';
const OURO = '#e6c45c';
const OURO_ESC = '#b38d2e';
const PRETO = '#1d1d22';

// Prisma sextavado (raio do canto R, comprimento len) ao longo do eixo 'x' | 'y' | 'z': três caixas giradas 0/60/120°.
function porca(m, nome, g, c, R, len, eixo, cor, faces) {
  const a = R / 2, b = R * Math.sqrt(3) / 2, h = len / 2;
  return [0, 60, 120].map((ang, k) => {
    let de, ate, rot;
    if (eixo === 'y') { de = [c[0] - a, c[1] - h, c[2] - b]; ate = [c[0] + a, c[1] + h, c[2] + b]; rot = [0, ang, 0]; }
    else if (eixo === 'x') { de = [c[0] - h, c[1] - a, c[2] - b]; ate = [c[0] + h, c[1] + a, c[2] + b]; rot = [ang, 0, 0]; }
    else { de = [c[0] - a, c[1] - b, c[2] - h]; ate = [c[0] + a, c[1] + b, c[2] + h]; rot = [0, 0, ang]; }
    return cubo(m, { nome: `${nome}_${k}`, grupo: g, de, ate, cor: k === 1 ? cor : (k === 0 ? P.mult(cor, 1.06) : P.mult(cor, 0.94)), rot, origem: c, faces });
  });
}

function montar() {
  const m = P.criar('melmetal', { semente: 809 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 21.5, 0], 'corpo');
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    grupo(m, 'braco_' + l, [s * 6.4, 21.0, 0.2], 'corpo');
    grupo(m, 'perna_' + l, [s * 3.4, 7, 0.4], 'corpo');
  }

  // Brilho de metal líquido: reflexo claro vertical na frente-esquerda e borda escura embaixo.
  const brilho = (cx, rx) => (x, y, z) => (z < -0.6 && x > cx - rx * 0.55 && x < cx - rx * 0.25) ? '#fbfcff' : null;
  // Tronco: peito largo em cima, cintura estreita, quadril que se abre no arco das pernas; porca escura na barriga.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 18.4, 0.4], raios: [6.0, 4.6, 4.8], passo: 0.9, cor: PRATA, cor_topo: PRATA_CLARA, mundo: brilho(0, 6.0) });
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 13.6, 0.4], raios: [4.4, 2.8, 3.8], passo: 0.9, cor: PRATA_ESC, cor_topo: PRATA, mundo: brilho(0, 4.4) });
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 9.8, 0.4], raios: [7.0, 3.8, 5.0], passo: 0.9, cor: PRATA_ESC, cor_topo: PRATA, mundo: brilho(0, 7.0) });
  porca(m, 'porca_peito', 'corpo', [0, 13.4, -3.6], 1.9, 1.4, 'z', PORCA, { north: { pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w * 0.28, p.h * 0.24, PRETO) } });
  // Pernas curtas abrindo o arco, com pontas escuras.
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'perna_' + l, grupo: 'perna_' + l, centro: [s * 4.6, 3.8, 0.4], raios: [3.6, 4.6, 3.9], camadas: 7, chao: 0, cor: PRATA_ESC, cor_topo: PRATA, mundo: brilho(s * 4.6, 3.6) });
    cubo(m, { nome: 'pe_' + l, grupo: 'perna_' + l, de: [s * 4.8 - 2.6, 0, -4.4], ate: [s * 4.8 + 2.6, 1.5, -2.4], cor: PORCA });
  }
  // Ponta de cauda vermelha atrás.
  cubo(m, { nome: 'cauda', grupo: 'corpo', de: [2.6, 9.0, 4.6], ate: [3.4, 11.4, 6.2], cor: '#d23a2a', rot: [-30, 0, -20], origem: [3, 9, 4.8] });

  // Cabeça: porca dourada de frente (furo virado para a frente) com o olho prateado dentro do furo.
  porca(m, 'porca_cabeca', 'cabeca', [0, 25.4, 0.2], 5.2, 4.4, 'z', OURO);
  porca(m, 'furo', 'cabeca', [0, 25.4, -2.2], 2.9, 0.3, 'z', '#3a2c12');
  elipsoide(m, { nome: 'olho', grupo: 'cabeca', centro: [0, 25.4, -1.9], raios: [2.2, 2.2, 1.0], camadas: 4, cor: PRATA, cor_topo: PRATA_CLARA });
  cubo(m, { nome: 'pupila', grupo: 'cabeca', de: [-1.2, 24.2, -3.0], ate: [1.2, 26.6, -2.7], cor: PRATA_CLARA, escala: 5, semBorda: true, ruido: 0,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.34, p.h * 0.36, PRETO); p.px(Math.round(p.w * 0.4), Math.round(p.h * 0.36), '#ffffff'); } } } });

  // Braços: ombro de metal líquido saindo do peito, porca no ombro, braço, porca no cotovelo, antebraço e
  // punho-porca gigante — peças sobrepostas para formar um braço contínuo.
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq', b = 'braco_' + l;
    elipsoide(m, { nome: 'ombro_' + l, grupo: b, centro: [s * 8.2, 20.8, 0.2], raios: [4.0, 3.0, 3.2], camadas: 5, cor: PRATA, cor_topo: PRATA_CLARA });
    porca(m, 'porca_ombro_' + l, b, [s * 11.6, 23.0, 0.2], 4.4, 5.4, 'x', PORCA);
    elipsoide(m, { nome: 'braco_sup_' + l, grupo: b, centro: [s * 13.8, 17.6, 0], raios: [3.4, 4.8, 3.4], camadas: 6, cor: PRATA_ESC, cor_topo: PRATA_CLARA, mundo: brilho(s * 13.8, 3.4) });
    porca(m, 'porca_cotovelo_' + l, b, [s * 14.8, 13.0, -0.4], 2.8, 3.8, 'x', PORCA_CLARA);
    elipsoide(m, { nome: 'antebraco_' + l, grupo: b, centro: [s * 14.8, 9.6, -1.0], raios: [3.8, 3.8, 3.6], camadas: 6, cor: PRATA_ESC, cor_topo: PRATA_CLARA, mundo: brilho(s * 14.8, 3.8) });
    porca(m, 'punho_' + l, b, [s * 14.8, 4.8, -1.6], 4.8, 6.8, 'x', PORCA);
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 16,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
  });
  return m;
}
module.exports = { montar };
