'use strict';
// Keldeo (#647, forma Comum) — potrinho esguio creme de pernas finas e cascos azul-marinho com anel azul;
// cabeça pequena com o chifre creme apontando para a frente, olho grande cinza-escuro com brilho e
// boquinha vermelha; juba grande vermelho-alaranjada em labareda no alto da cabeça, por cima de uma aba
// azul-marinho em penas varrida para trás (como um chapéu), e uma mecha vermelha caindo na nuca; tufo
// azul-claro no peito/ombro; cauda azul-clara volumosa e ondulada, erguida para trás. Referência: arte
// oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const CREME = '#fffad8';
const CREME_ESC = '#f0e2a8';
const VERMELHO = '#e4502c';
const VERMELHO_CL = '#f27e4e';
const VERMELHO_ESC = '#b83a22';
const MARINHO = '#2c3c8e';
const MARINHO_CL = '#4a5eb4';
const AZUL = '#86c6f0';
const AZUL_CL = '#b8e0fa';
const AZUL_ESC = '#5ea2dc';
const OLHO = '#2e2c34';
const BOCA = '#c2343a';

function montar() {
  const m = P.criar('keldeo', { semente: 647 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 11, 0], 'raiz');
  grupo(m, 'cabeca', [0, 17, -6.5], 'corpo');
  grupo(m, 'perna_fd', [1.8, 10, -4], 'corpo');
  grupo(m, 'perna_fe', [-1.8, 10, -4], 'corpo');
  grupo(m, 'perna_td', [2.0, 11, 5], 'corpo');
  grupo(m, 'perna_te', [-2.0, 11, 5], 'corpo');
  grupo(m, 'cauda', [0, 13, 7.4], 'corpo');

  // Corpo esguio de cavalinho (garupa um pouco mais alta e redonda).
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 12, 0.6], raios: [3.4, 3.2, 6.6], passo: 0.7, cor: CREME_ESC, cor_topo: CREME });
  elipsoide(m, { nome: 'garupa', grupo: 'corpo', centro: [0, 12.8, 4.6], raios: [3.6, 3.4, 3.4], passo: 0.7, cor: CREME_ESC, cor_topo: CREME });
  // Pescoço inclinado para a frente e tufo azul-claro no peito.
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1.0, cor: CREME, pts: [[0, 12.6, -4.6, 3.6], [0, 15.4, -6.2, 2.8], [0, 18.0, -7.2, 2.4]] });
  for (const s of [1, -1]) {
    F.ponta(m, { nome: s > 0 ? 'tufo_dir' : 'tufo_esq', grupo: 'corpo', a: [1.3 * s, 13.6, -5.6], b: [2.6 * s, 10.4, -6.6], r0: 2.0, r1: 0.4, cor: AZUL, n: 2 });
  }
  F.ponta(m, { nome: 'tufo_peito', grupo: 'corpo', a: [0, 13.4, -6.4], b: [0, 10.6, -7.4], r0: 2.0, r1: 0.4, cor: AZUL_CL, n: 2 });

  // Cabeça pequena e focinho.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 19.4, -8.4], raios: [2.2, 2.3, 2.6], passo: 0.6, cor: CREME, cor_topo: CREME });
  elipsoide(m, { nome: 'focinho', grupo: 'cabeca', centro: [0, 18.5, -10.6], raios: [1.5, 1.4, 1.7], passo: 0.6, cor: CREME_ESC, cor_topo: CREME });
  A.decal(m, cab, { nome: 'boca', grupo: 'cabeca', x: [-0.5, 0.5], y: [17.6, 18.4], z: -12.25, cor: CREME, escala: 8, pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w * 0.35, p.h * 0.4, BOCA) });
  // Olhos grandes nas laterais, virados um pouco para a frente.
  for (const s of [1, -1]) {
    const x = 1.75 * s;
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [x - 0.3, 18.6, -10.6], ate: [x + 0.3, 21.0, -7.8], cor: CREME, semBorda: true, ruido: 0, escala: 8,
      rot: [0, 28 * s, 0], origem: [x, 19.8, -9.2], faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.46, p.h * 0.48, OLHO); P.elipse(p, p.w / 2, p.h * 0.58, p.w * 0.3, p.h * 0.3, '#5a5866');
        P.elipse(p, p.w * 0.4, p.h * 0.3, p.w * 0.14, p.h * 0.13, '#ffffff');
      } } } });
  }
  // Chifre creme apontando para a frente, um pouco para cima.
  F.ponta(m, { nome: 'chifre', grupo: 'cabeca', a: [0, 21.0, -9.4], b: [0, 22.8, -14.6], r0: 1.2, r1: 0.25, cor: '#f6ecb0', n: 3, curva: [0, 0.6, 0] });

  // Aba azul-marinho em penas, varrida para trás, por baixo da juba.
  elipsoide(m, { nome: 'aba', grupo: 'cabeca', centro: [0, 21.4, -6.8], raios: [3.6, 1.1, 4.4], camadas: 2, cor: MARINHO, cor_topo: MARINHO_CL });
  [[-3.2, -40], [-1.6, -15], [0, 0], [1.6, 15], [3.2, 40]].forEach(([x, r], i) => {
    F.ponta(m, { nome: 'pena_' + i, grupo: 'cabeca', a: [x, 21.4, -5], b: [x * 1.6 + Math.sin(r * Math.PI / 180) * 2, 21.0 - Math.abs(x) * 0.3, 0.6], r0: 1.8, r1: 0.3, cor: i % 2 ? MARINHO : MARINHO_CL, n: 2, esp: 0.5 });
  });
  F.ponta(m, { nome: 'pena_frente', grupo: 'cabeca', a: [0, 21.6, -9.0], b: [0, 20.8, -11.4], r0: 2.4, r1: 0.6, cor: MARINHO, n: 2, esp: 0.5 });

  // Juba vermelha em labareda: massa redonda e mechas pontudas para cima e para trás.
  elipsoide(m, { nome: 'juba', grupo: 'cabeca', centro: [0, 24.2, -6.4], raios: [4.0, 3.0, 4.4], passo: 0.8, cor: VERMELHO, cor_topo: VERMELHO_CL });
  [[0, 26.4, -8.6, 0, 29.6, -10.8], [-1.8, 26.2, -6.0, -3.0, 30.2, -5.4], [1.8, 26.4, -6.4, 2.6, 30.4, -7.4], [0, 26.8, -4.0, 0.6, 30.6, -1.6], [-3.0, 25.0, -4.0, -5.4, 27.6, -2.6], [3.0, 25.0, -4.4, 5.6, 27.0, -3.6]]
    .forEach(([ax, ay, az, bx, by, bz], i) => F.ponta(m, { nome: 'labareda_' + i, grupo: 'cabeca', a: [ax, ay, az], b: [bx, by, bz], r0: 2.4, r1: 0.4, cor: i % 2 ? VERMELHO : VERMELHO_CL, n: 3, curva: [0, 0, 0.8] }));
  // Mecha vermelha caindo na nuca.
  F.ponta(m, { nome: 'mecha_nuca', grupo: 'cabeca', a: [0, 20.6, -4.2], b: [0, 15.4, -3.0], r0: 2.0, r1: 0.5, cor: VERMELHO_ESC, n: 3, curva: [0, 0, 0.8] });

  // Pernas finas com casco marinho e anel azul.
  const perna = (g, x, z, coxa) => {
    if (coxa) elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 11.2, z], raios: [1.3, 2.0, 1.8], camadas: 4, cor: CREME_ESC, cor_topo: CREME });
    cubo(m, { nome: g + '_osso', grupo: g, de: [x - 0.6, 1.3, z - 0.6], ate: [x + 0.6, 11.0, z + 0.6], cor: CREME, faces: { down: { cor: CREME_ESC } } });
    cubo(m, { nome: g + '_casco', grupo: g, de: [x - 1.0, 0, z - 1.1], ate: [x + 1.0, 1.5, z + 0.9], cor: MARINHO, escala: 4,
      faces: { north: { pintar: (p) => p.ret(0, 1, p.w, 1, AZUL_ESC) }, east: { pintar: (p) => p.ret(0, 1, p.w, 1, AZUL_ESC) }, west: { pintar: (p) => p.ret(0, 1, p.w, 1, AZUL_ESC) } } });
  };
  perna('perna_fd', 1.6, -4, false); perna('perna_fe', -1.6, -4, false);
  perna('perna_td', 1.9, 5, true); perna('perna_te', -1.9, 5, true);

  // Cauda azul-clara volumosa, ondulada e erguida para trás: massa larga e mechas em chama na borda de cima.
  A.segs(m, { nome: 'cauda', grupo: 'cauda', esp: 1.0, cor: (i) => [AZUL_ESC, AZUL, AZUL_CL, AZUL][i] || AZUL,
    pts: [[0, 13.6, 7.2, 1.8], [0, 15.4, 9.6, 3.6], [0, 17.0, 12.8, 5.2], [0, 17.0, 16.4, 4.6], [0, 15.6, 19.2, 2.6]] });
  elipsoide(m, { nome: 'cauda_massa', grupo: 'cauda', centro: [0, 17.0, 14.0], raios: [2.6, 3.2, 4.2], passo: 0.8, cor: AZUL, cor_topo: AZUL_CL });
  [[0, 18.6, 11.4, 0, 21.4, 11.0], [0, 19.4, 14.0, 0, 22.4, 15.0], [0, 18.8, 16.8, 0, 21.0, 19.4], [0, 16.6, 19.0, 0, 17.4, 22.0]].forEach(([ax, ay, az, bx, by, bz], i) =>
    F.ponta(m, { nome: 'cauda_onda_' + i, grupo: 'cauda', a: [ax, ay, az], b: [bx, by, bz], r0: 3.0, r1: 0.5, cor: i % 2 ? AZUL : AZUL_CL, n: 3, esp: 0.8, curva: [0, 0, 1.2] }));
  // brilhos claros na cauda
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'brilho_dir' : 'brilho_esq', grupo: 'cauda', de: [s > 0 ? 2.5 : -2.8, 16.6, 12.6], ate: [s > 0 ? 2.8 : -2.5, 18.2, 14.8], cor: '#e4f4ff', ruido: 0 });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 26,
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]] });
  return m;
}
module.exports = { montar };
