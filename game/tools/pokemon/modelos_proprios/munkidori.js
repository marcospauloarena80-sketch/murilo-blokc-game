'use strict';
// Munkidori (#1015) — macaco de pé envolto num manto de pelo preto comprido (barra recortada em pontas
// abaixo da cintura); pele azul no rosto, no "V" do peito, nas mãos e nas canelas, com faixas roxas nos
// tornozelos e pés azuis; cabeça preta com coque redondo e uma par de pontinhas no alto; tiara de contas rosa
// (a corrente tóxica) em volta da cabeça com uma argola pendurada do lado esquerdo; olhos amarelos de
// pálpebra caída, focinho azul sorridente; braço direito cruzado na frente do corpo, o esquerdo dobrado
// com o dedo na têmpora. Referência: arte oficial #1015 (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const { cubo, grupo, elipsoide } = P;

const PRETO = '#26262e';
const PRETO_CL = '#3c3c48';
const AZUL = '#7f97da';
const AZUL_CL = '#b6c6f4';
const AZUL_ESC = '#5b6fb4';
const ROSA = '#d84aa8';
const ROSA_CL = '#f07cc8';
const ROXO = '#8a2f7e';
const AMARELO = '#f2e23a';

function montar() {
  const m = P.criar('munkidori', { semente: 1015 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 0], 'raiz');
  grupo(m, 'cabeca', [0, 21, 0.2], 'corpo');
  grupo(m, 'braco_dir', [4.6, 19, 0.4], 'corpo');
  grupo(m, 'braco_esq', [-4.6, 19, 0.4], 'corpo');
  grupo(m, 'perna_dir', [2.4, 6, 0], 'corpo');
  grupo(m, 'perna_esq', [-2.4, 6, 0], 'corpo');

  // Pernas: canela azul, faixa roxa no tornozelo, pé azul com dedos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    A.tubo(m, { nome: 'canela_' + g, grupo: g, esp: 1, cor: AZUL, pts: [[2.6 * s, 6.4, 0.2, 1.8], [3.0 * s, 2.6, 0, 1.6]] });
    cubo(m, { nome: 'faixa_' + g, grupo: g, de: [3.0 * s - 1.2, 1.4, -1.2], ate: [3.0 * s + 1.2, 2.8, 1.2], cor: ROXO });
    cubo(m, { nome: 'pe_' + g, grupo: g, de: [3.2 * s - 1.6, 0, -3.0], ate: [3.2 * s + 1.6, 1.4, 1.0], cor: AZUL,
      faces: { north: { pintar: (p) => { for (let x = 2; x < p.w; x += 3) p.ret(x, 0, 1, p.h, AZUL_ESC); } } } });
  }

  // Manto de pelo preto e barra recortada em pontas.
  elipsoide(m, { nome: 'manto', grupo: 'corpo', centro: [0, 13.4, 0.6], raios: [5.0, 8.2, 4.2], chao: 5.0, passo: 0.9, cor: PRETO, cor_topo: PRETO_CL,
    mundo: (x, y, z) => (z < -2.2 && y > 12.8 && y < 20.2 && Math.abs(x) < (y - 12.8) * 0.42 ? AZUL : null) });
  for (let i = 0; i < 12; i++) {
    const a = i * 30 * Math.PI / 180, r = 4.4;
    A.ponta(m, { nome: 'barra_' + i, grupo: 'corpo', a: [Math.sin(a) * r, 6.6, -Math.cos(a) * r * 0.85 + 0.6], b: [Math.sin(a) * (r + 0.3), 3.6 + (i % 2) * 0.8, -Math.cos(a) * (r + 0.3) * 0.85 + 0.6], r0: 2.0, r1: 0.4, n: 2, cor: i % 2 ? PRETO_CL : PRETO });
  }

  // Cabeça preta, coque com barbatana, rosto azul, tiara de contas rosa com argola.
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 24.6, 0.6], raios: [4.2, 4.4, 4.0], passo: 0.8, cor: PRETO, cor_topo: PRETO_CL });
  // mechas pretas caindo dos lados do rosto até os ombros
  for (const k of [1, -1]) elipsoide(m, { nome: 'mecha_' + (k > 0 ? 'dir' : 'esq'), grupo: 'cabeca', centro: [3.7 * k, 21.6, 0.6], raios: [1.7, 3.4, 2.8], camadas: 5, cor: PRETO });
  elipsoide(m, { nome: 'coque', grupo: 'cabeca', centro: [0, 29.2, 1.4], raios: [2.8, 2.2, 2.8], camadas: 5, cor: PRETO, cor_topo: PRETO_CL });
  for (const k of [1, -1]) A.ponta(m, { nome: 'barbatana_' + (k > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [0.7 * k, 30.8, 1.6], b: [1.0 * k, 32.6, 2.4], r0: 1.0, r1: 0.3, n: 2, esp: 0.6, cor: PRETO_CL });
  A.decal(m, cab, { nome: 'rosto', grupo: 'cabeca', x: [-3.0, 3.0], y: [21.4, 27.0], cor: PRETO, saliencia: 0.45, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.5, p.h * 0.48, AZUL);
    for (const cx of [0.3, 0.7]) {
      P.elipse(p, p.w * cx, p.h * 0.3, p.w * 0.18, p.h * 0.15, AMARELO);
      P.elipse(p, p.w * cx + (cx < 0.5 ? 1 : -1), p.h * 0.33, p.w * 0.05, p.h * 0.08, PRETO);
      p.ret(Math.round(p.w * (cx - 0.19)), Math.round(p.h * 0.16), Math.round(p.w * 0.38), 2, PRETO);
    }
  } });
  elipsoide(m, { nome: 'focinho', grupo: 'cabeca', centro: [0, 21.8, -3.8], raios: [2.9, 1.9, 2.1], camadas: 5, cor: AZUL_CL,
    mundo: (x, y, z) => (z < -4.0 && Math.abs(y - (21.6 + x * x * 0.12)) < 0.22 && Math.abs(x) < 1.6 ? AZUL_ESC : (z < -4.2 && y > 22.8 && Math.abs(Math.abs(x) - 0.6) < 0.25 ? AZUL_ESC : null)) });
  for (let i = 0; i < 14; i++) {
    const a = i * (360 / 14) * Math.PI / 180;
    elipsoide(m, { nome: 'conta_' + i, grupo: 'cabeca', centro: [Math.sin(a) * 4.1, 27.0 - Math.cos(a) * 0.6, -Math.cos(a) * 3.9 + 0.6], raios: [1.25, 1.2, 1.25], camadas: 3, cor: i % 2 ? ROSA : ROSA_CL });
  }
  // Argola pendurada do lado esquerdo (anel de 8 gomos num plano vertical).
  const AC = [-5.2, 24.4, -0.6], AR = 1.9;
  const anel = [];
  for (let i = 0; i <= 8; i++) { const a = i * 45 * Math.PI / 180; anel.push([AC[0], AC[1] + Math.cos(a) * AR, AC[2] + Math.sin(a) * AR, 0.9]); }
  A.tubo(m, { nome: 'argola', grupo: 'cabeca', esp: 1, cor: ROSA, pts: anel });
  A.tubo(m, { nome: 'argola_haste', grupo: 'cabeca', esp: 1, cor: ROSA_CL, pts: [[-4.4, 27.0, -0.6, 0.9], [-5.2, 26.4, -0.6, 0.9]] });

  // Braço direito cruzado na frente (manga de pelo, mão azul); esquerdo com o dedo na têmpora.
  A.tubo(m, { nome: 'braco_d', grupo: 'braco_dir', esp: 1, cor: PRETO, pts: [[4.6, 19.2, 0.4, 3.0], [5.6, 14.6, -0.4, 3.0], [4.6, 12.2, -3.0, 2.4]] });
  A.tubo(m, { nome: 'antebraco_d', grupo: 'braco_dir', esp: 1, cor: PRETO_CL, pts: [[4.4, 12.4, -3.2, 2.2], [1.6, 13.8, -4.6, 1.9]] });
  cubo(m, { nome: 'mao_d', grupo: 'braco_dir', de: [-0.8, 13.0, -5.6], ate: [1.6, 15.2, -4.0], cor: AZUL });
  A.tubo(m, { nome: 'braco_e', grupo: 'braco_esq', esp: 1, cor: PRETO, pts: [[-4.6, 19.2, 0.4, 3.0], [-6.6, 15.0, 0.2, 3.0], [-7.2, 12.6, -0.2, 2.6]] });
  A.tubo(m, { nome: 'antebraco_e', grupo: 'braco_esq', esp: 1, cor: PRETO_CL, pts: [[-7.2, 12.8, -0.4, 2.6], [-6.8, 18.0, -1.4, 2.2], [-5.8, 21.8, -2.2, 1.8]] });
  cubo(m, { nome: 'mao_e', grupo: 'braco_esq', de: [-5.8, 22.4, -3.4], ate: [-4.2, 24.6, -1.8], cor: AZUL });
  A.ponta(m, { nome: 'dedo_e', grupo: 'braco_esq', a: [-4.8, 24.4, -2.4], b: [-4.0, 26.0, -2.6], r0: 0.6, r1: 0.4, n: 1, cor: AZUL });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1]],
    andar: 'pernas', passo: 20,
  });
  return m;
}
module.exports = { montar };
