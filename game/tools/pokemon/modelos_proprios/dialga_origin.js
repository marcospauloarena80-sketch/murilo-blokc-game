'use strict';
// Dialga (#483, Forma Origem) — quadrúpede esguio de armadura azul-marinho facetada em postura ereta:
// quadris baixos atrás, tronco erguido com o peito alto e pescoço longo; o diamante azul atravessado no
// peito, como uma gema embutida de pontas laterais; pescoço longo e cabeça pequena de elmo pontudo, com
// chifre longo para a frente e para cima, abas laterais e olhos vermelhos; leque de grandes cristais nas
// costas; linhas ciano (lança fina saindo do ombro para a frente e para baixo, nervura que desce pelo flanco
// até um anel no quadril); pernas longas e visíveis com placas-lâmina presas por fora, pontudas embaixo;
// cauda de cristais.
// Referência: arte oficial (Origem), só olhada.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const NAVY = '#2c4874';
const NAVY_ESC = '#1c2f52';
const NAVY_CLARO = '#4a6ea6';
const AZUL_PLACA = '#3d6198';
const CRISTAL = '#5f8cc8';
const CRISTAL_CL = '#8cb2e6';
const CIANO = '#82d8ee';
const GEMA = '#3a6ae6';
const GEMA_CLARA = '#8ab4ff';
const GEMA_BRILHO = '#c8dcff';
const OLHO = '#e0302a';

// Facetas: escurece/clareia em faixas diagonais por coordenada de mundo.
const facetas = (x, y, z, face) => {
  if (face === 'down') return NAVY_ESC;
  const k = Math.floor((y * 0.7 + z * 0.5 + Math.abs(x) * 0.6) / 3) % 3;
  if (y < 13) return k === 0 ? CRISTAL : NAVY_CLARO; // degradê: mais claro embaixo, como na arte
  return k === 0 ? NAVY_CLARO : (k === 1 ? NAVY : null);
};
// Placa de saia: clara em cima, escurecendo para a ponta, com um fio ciano/claro na aresta.
const corPlaca = (i, n) => (i === 0 ? NAVY : (i === 1 ? AZUL_PLACA : (i < n - 1 ? CRISTAL : CRISTAL_CL)));
// Lâmina de saia: larga quase até embaixo e só então afina em ponta (não um triângulo fino).
function lamina(m, o) {
  const perfil = [[0, 1], [0.4, 1.05], [0.72, 0.9], [0.9, 0.5], [1, 0.08]];
  const pts = perfil.map(([t, k]) => [o.a[0] + (o.b[0] - o.a[0]) * t, o.a[1] + (o.b[1] - o.a[1]) * t, o.a[2] + (o.b[2] - o.a[2]) * t, Math.max(0.3, o.larg * k)]);
  return F.tubo(m, { nome: o.nome, grupo: o.grupo, pts, esp: o.esp, cor: corPlaca });
}

function montar() {
  const m = P.criar('dialga_origin', { semente: 4830 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 2], 'raiz');
  grupo(m, 'tronco', [0, 20, -1], 'corpo');
  grupo(m, 'cabeca', [0, 31.0, -3.6], 'tronco');
  grupo(m, 'cauda', [0, 15, 10], 'corpo');
  const pernas = [['perna_fd', 1, 3.6, -3.4], ['perna_fe', -1, -3.6, -3.4], ['perna_td', -1, 3.8, 7.6], ['perna_te', 1, -3.8, 7.6]];
  for (const [g, , x, z] of pernas) grupo(m, g, [x, 16, z], 'corpo');

  // Quadris (atrás, mais baixos) e tronco erguido com peito alto.
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 16, 5], raios: [5.6, 4.8, 5.8], passo: 1.0, cor: NAVY, mundo: facetas });
  elipsoide(m, { nome: 'ventre', grupo: 'tronco', centro: [0, 21, -1.0], raios: [5.0, 4.8, 4.4], passo: 1.0, cor: NAVY, mundo: facetas });
  elipsoide(m, { nome: 'peito', grupo: 'tronco', centro: [0, 28, -2.6], raios: [6.8, 5.6, 5.0], passo: 1.0, cor: NAVY, mundo: facetas });
  // Ombros facetados altos.
  for (const s of [1, -1]) elipsoide(m, { nome: 'ombro_' + (s > 0 ? 'd' : 'e'), grupo: 'tronco', centro: [s * 5.0, 30.0, -1.6], raios: [2.4, 2.6, 3.0], camadas: 5, cor: NAVY_CLARO, mundo: facetas });

  // Diamante azul atravessado no peito: gema embutida (lente achatada) com reflexo claro e pontas laterais.
  elipsoide(m, { nome: 'diamante', grupo: 'tronco', centro: [0, 28.6, -7.0], raios: [5.0, 2.3, 1.6], passo: 0.5, cor: GEMA,
    mundo: (x, y, z) => (y > 29.3 && x < 0.5 && x > -3.6 ? GEMA_BRILHO : (y > 28.4 ? GEMA_CLARA : null)) });
  for (const s of [1, -1]) F.ponta(m, { nome: 'diamante_ponta_' + (s > 0 ? 'd' : 'e'), grupo: 'tronco', a: [s * 4.2, 28.6, -6.6], b: [s * 7.6, 28.2, -5.2], r0: 2.6, r1: 0.3, n: 2, esp: 0.8, cor: GEMA });
  // moldura escura em volta da gema (borda da armadura)
  for (const s of [1, -1]) F.ponta(m, { nome: 'moldura_' + (s > 0 ? 'd' : 'e'), grupo: 'tronco', a: [0, 31.0, -6.6], b: [s * 6.4, 29.6, -5.4], r0: 1.0, r1: 0.4, n: 2, esp: 0.8, cor: NAVY_ESC });

  // Pescoço longo e cabeça de elmo no alto.
  F.tubo(m, { nome: 'pescoco', grupo: 'cabeca', pts: [[0, 30.0, -3.4, 6.0], [0, 34.0, -5.0, 5.0], [0, 38.0, -6.6, 4.4], [0, 40.6, -7.4, 4.0]], esp: 1, cor: NAVY,
    faces: { north: { pintar: (p) => p.ret(Math.round(p.w / 2) - 1, 0, 2, p.h, CIANO) } } });
  const lat = (s) => (p) => {
    const fx = s > 0 ? 0.3 : 0.7;
    P.losango(p, p.w * fx, p.h * 0.42, p.w * 0.16, p.h * 0.16, '#111522');
    P.elipse(p, p.w * fx, p.h * 0.42, p.w * 0.08, p.h * 0.09, OLHO);
    p.ret(0, Math.round(p.h * 0.72), p.w, 1, CIANO);
  };
  const frenteCab = (p) => { p.ret(0, Math.round(p.h * 0.3), p.w, Math.max(1, Math.round(p.h * 0.18)), '#111522'); P.elipse(p, p.w * 0.3, p.h * 0.38, p.w * 0.07, p.h * 0.07, OLHO); P.elipse(p, p.w * 0.7, p.h * 0.38, p.w * 0.07, p.h * 0.07, OLHO); };
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-3.6, 38.8, -12.6], ate: [3.6, 44.6, -5.4], cor: NAVY, escala: 4, faces: { east: { pintar: lat(1) }, west: { pintar: lat(-1) }, north: { pintar: frenteCab } } });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-2.4, 39.0, -15.4], ate: [2.4, 42.4, -12.2], cor: NAVY_CLARO });
  // Elmo: crista pontuda alta, chifre longo para a frente/cima, abas laterais.
  F.ponta(m, { nome: 'elmo', grupo: 'cabeca', a: [0, 43.4, -8.4], b: [0, 49.6, -6.0], r0: 3.6, r1: 0.3, n: 3, esp: 0.7, cor: (i) => (i ? NAVY_CLARO : NAVY) });
  F.ponta(m, { nome: 'chifre', grupo: 'cabeca', a: [0, 42.6, -11.0], b: [0, 48.8, -17.4], r0: 2.0, r1: 0.3, n: 3, esp: 0.8, cor: (i) => (i ? CRISTAL : NAVY_CLARO) });
  F.ponta(m, { nome: 'chifre_fino', grupo: 'cabeca', a: [0, 44.0, -9.6], b: [0, 51.0, -12.6], r0: 0.9, r1: 0.2, n: 2, cor: CIANO });
  for (const s of [1, -1]) {
    F.ponta(m, { nome: 'aba_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', a: [s * 2.2, 42.4, -8.0], b: [s * 4.4, 46.6, -13.0], r0: 1.4, r1: 0.25, n: 2, cor: NAVY_CLARO });
    F.ponta(m, { nome: 'nuca_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', a: [s * 1.6, 42.0, -6.0], b: [s * 3.0, 44.6, -1.6], r0: 1.6, r1: 0.3, n: 2, cor: NAVY });
  }

  // Leque de grandes cristais nas costas, abrindo para trás e para cima.
  [[0.4, 15, [5.0, 12, 8]], [2.6, 14, [8.0, 4, 12]]].forEach(([z, , d], i) => {
    for (const s of [1, -1]) F.ponta(m, { nome: `cristal_${i}_${s > 0 ? 'd' : 'e'}`, grupo: 'tronco', a: [s * 2.4, 29 - i * 3.0, z], b: [s * (2.4 + d[0]), 29 - i * 3.0 + d[1], z + d[2]], r0: 5.0, r1: 0.4, n: 3, esp: 0.45, cor: (k) => (k === 0 ? NAVY_CLARO : (k === 1 ? CRISTAL : CRISTAL_CL)) });
  });
  F.ponta(m, { nome: 'cristal_dorso', grupo: 'tronco', a: [0, 30, 1.6], b: [0, 41, 6.0], r0: 2.4, r1: 0.3, n: 3, esp: 0.8, cor: (k) => (k ? CRISTAL : NAVY_CLARO) });

  // Linhas ciano: lança do ombro para a frente/baixo; nervura do ombro ao quadril com anel.
  for (const s of [1, -1]) {
    const l = s > 0 ? 'd' : 'e';
    F.ponta(m, { nome: 'lanca_' + l, grupo: 'tronco', a: [s * 6.6, 29, -3.6], b: [s * 9.6, 16, -14], r0: 1.0, r1: 0.2, n: 3, cor: CIANO });
    F.tubo(m, { nome: 'nervura_' + l, grupo: 'corpo', pts: [[s * 4.6, 26, 0, 0.9], [s * 4.2, 21, 2, 0.8], [s * 4.4, 17, 4, 0.8], [s * 4.4, 15, 7, 0.7], [s * 4.0, 13, 10, 0.5]], esp: 1, cor: CIANO });
    elipsoide(m, { nome: 'anel_' + l, grupo: 'corpo', centro: [s * 4.2, 17, 4], raios: [0.6, 1.6, 1.6], camadas: 3, cor: CIANO });
  }

  // Pernas longas e esguias, VISÍVEIS, com placas-lâmina presas por fora (não uma saia maciça).
  for (const [g, , x, z] of pernas) {
    const s = Math.sign(x), tras = z > 0;
    const yTopo = tras ? 17 : 22;
    F.tubo(m, { nome: g + '_perna', grupo: g, pts: tras
      ? [[x, yTopo, z, 4.8], [x, 10, z + 2.2, 3.8], [x, 5, z + 0.6, 3.2], [x, 1.4, z + 0.4, 3.0]]
      : [[x, yTopo, z, 4.6], [x, 11, z - 1.0, 3.8], [x, 5, z - 0.2, 3.2], [x, 1.4, z - 0.4, 3.0]], esp: 1, cor: (i) => (i === 0 ? NAVY : NAVY_CLARO) });
    cubo(m, { nome: g + '_pe', grupo: g, de: [x - 2.2, 0, z - 2.8], ate: [x + 2.2, 1.8, z + 1.6], cor: NAVY_ESC });
    const placas = tras
      ? [[s * 1.8, 0.4, s * 3.4, 3.4, 0.8, 3.4, 3.0], [0, 2.0, s * 0.4, 5.6, 2.4, 0.3, 4.0]]
      : [[s * 1.8, -1.2, s * 3.6, -3.6, 2.4, 0.35, 2.4], [s * 1.6, 1.0, s * 3.0, 2.0, 0.8, 3.2, 4.2]];
    placas.forEach(([dx0, dz0, dx1, dz1, larg, esp, yFim], k) => lamina(m, { nome: `${g}_saia_${k}`, grupo: g, a: [x + dx0, yTopo - 1, z + dz0], b: [x + dx1, yFim, z + dz1], larg, esp }));
  }
  // Placa estreita do peito caindo à frente, entre as patas.
  lamina(m, { nome: 'saia_peito', grupo: 'tronco', a: [0, 24.4, -6.0], b: [0, 10.0, -8.6], larg: 2.4, esp: 0.35 });

  // Cauda de cristais.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 15, 10, 3.4], [0, 13.4, 14, 2.6], [0, 11, 17.6, 1.8]], esp: 0.9, cor: NAVY });
  for (let k = 0; k < 3; k++) F.ponta(m, { nome: 'cauda_cristal_' + k, grupo: 'cauda', a: [(k - 1) * 1.2, 11.6, 17], b: [(k - 1) * 3.0, 4 + k * 2, 23], r0: 1.6, r1: 0.25, n: 2, cor: CRISTAL });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', pernas: pernas.map(([g, f]) => [g, f]), andar: 'pernas', passo: 12,
  });
  return m;
}
module.exports = { montar };
