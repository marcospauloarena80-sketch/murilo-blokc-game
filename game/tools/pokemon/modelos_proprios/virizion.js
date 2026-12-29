'use strict';
// Virizion (#640) — cervídeo esguio verde-folha: dorso verde, ventre e coxas creme, mancha branca no
// peito; pescoço fino erguido; cabeça com rosto creme, olho vermelho e faixa cinza-escura no alto, de
// onde sai o grande "chifre" verde que varre para trás e termina em duas volutas (frente e trás) e,
// atrás, a folha rosa pontuda; pernas finas cinza-escuras com "botas" verdes de borda rosa e casco
// cinza; folhas verdes em leque no flanco e na cauda. Referência: arte oficial #640 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const VERDE = '#7cc35a';
const VERDE_ESC = '#4f9440';
const VERDE_CLARO = '#a3dc7c';
const CREME = '#e6ead2';
const CREME_ESC = '#c6cbb2';
const CINZA = '#5d5f66';
const CINZA_ESC = '#3f4046';
const ROSA = '#ec7a86';
const BRANCO = '#f6f6ee';

function montar() {
  const m = P.criar('virizion', { semente: 640 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 15, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, -6.2], 'corpo');
  grupo(m, 'cauda', [0, 19, 6.5], 'corpo');

  // Pernas: canela fina cinza, bota verde com borda rosa e casco cinza.
  for (const [nome, x, z] of [['perna_df', 2.2, -4.6], ['perna_ef', -2.2, -4.6], ['perna_dt', 2.4, 5.0], ['perna_et', -2.4, 5.0]]) {
    grupo(m, nome, [x, 15, z], 'corpo');
    const tras = z > 0;
    const interno = x > 0 ? 'west' : 'east';
    cubo(m, { nome: nome + '_coxa', grupo: nome, de: [x - (tras ? 1.4 : 1.1), 11.5, z - 1.2], ate: [x + (tras ? 1.4 : 1.1), 16, z + 1.2], cor: tras ? VERDE : VERDE_ESC, faces: { [interno]: { cor: CREME }, south: { cor: tras ? CREME : VERDE_ESC } } });
    cubo(m, { nome: nome + '_perna', grupo: nome, de: [x - 0.8, 9.6, z - 0.8], ate: [x + 0.8, 11.8, z + 0.8], cor: tras ? CREME_ESC : CINZA });
    cubo(m, { nome: nome + '_canela', grupo: nome, de: [x - 0.8, 6.5, z - 0.8], ate: [x + 0.8, 10, z + 0.8], cor: CINZA });
    cubo(m, { nome: nome + '_borda', grupo: nome, de: [x - 1.4, 6.0, z - 1.4], ate: [x + 1.4, 7.0, z + 1.4], cor: ROSA });
    cubo(m, { nome: nome + '_bota', grupo: nome, de: [x - 1.2, 1.6, z - 1.2], ate: [x + 1.2, 6.2, z + 1.2], cor: VERDE,
      faces: { north: { pintar: (p) => p.retf(0.4, 0.5, 0.2, 0.5, VERDE_ESC) } } });
    cubo(m, { nome: nome + '_casco', grupo: nome, de: [x - 1.0, 0, z - 1.5], ate: [x + 1.0, 1.8, z + 1.0], cor: CINZA_ESC });
  }

  // Tronco: dorso verde, ventre creme (pintura por altura), peito com mancha branca.
  const ventre = (x, y, z, face) => (face === 'down' || y < 16.4 ? CREME : null);
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 18.2, 0.4], raios: [3.4, 3.2, 7.0], passo: 0.9, cor: VERDE_ESC, cor_topo: VERDE, mundo: ventre });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 19.4, -4.2], raios: [3.4, 3.8, 3.2], passo: 0.9, cor: VERDE_ESC, cor_topo: VERDE,
    mundo: (x, y, z, face) => (face === 'north' && y < 19.6 && y > 16.4 && Math.abs(x) < 1.8 ? BRANCO : ventre(x, y, z, face)) });
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', pts: [[0, 20, -4.8, 3.2], [0, 23.5, -5.8, 2.5], [0, 27, -6.2, 2.1]], cor: VERDE, esp: 1 });

  // Folhas em leque no flanco (de cada lado), apontando para trás e para cima.
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    [[22.8, 4.0], [21.0, 7.0], [19.6, 8.6]].forEach(([y, z], i) => F.ponta(m, { nome: `folha_flanco_${l}_${i}`, grupo: 'corpo', a: [s * 3.0, 19.0, -2.6 + i * 1.2], b: [s * 4.4, y, z],
      r0: 0.5, r1: 0.2, n: 2, cor: i === 1 ? VERDE_CLARO : VERDE, esp: 5.0 }));
  }
  // Cauda: duas folhas compridas para trás.
  F.ponta(m, { nome: 'cauda_a', grupo: 'cauda', a: [0, 19.2, 6.4], b: [0, 22.0, 14.6], r0: 0.5, r1: 0.2, n: 3, cor: VERDE, esp: 5.0, curva: [0, -1.5, 0] });
  F.ponta(m, { nome: 'cauda_b', grupo: 'cauda', a: [0, 18.6, 6.4], b: [0, 18.6, 12.4], r0: 0.45, r1: 0.2, n: 2, cor: VERDE_ESC, esp: 4.0 });

  // Cabeça: crânio verde, rosto creme com olho vermelho, faixa cinza no alto.
  const cab = 'cabeca';
  const olho = (fx) => (p) => {
    p.retf(0, 0.45, 1, 0.55, CREME);
    P.elipse(p, p.w * fx, p.h * 0.55, p.w * 0.13, p.h * 0.12, '#ffffff');
    P.elipse(p, p.w * fx, p.h * 0.56, p.w * 0.07, p.h * 0.09, '#c02434');
    p.linhaH(Math.round(p.w * (fx - 0.17)), Math.round(p.w * (fx + 0.17)), Math.round(p.h * 0.42), '#2a2a2a');
  };
  cubo(m, { nome: 'cranio', grupo: cab, de: [-2.0, 26.4, -8.8], ate: [2.0, 30.0, -4.6], cor: VERDE,
    faces: { east: { pintar: olho(0.3) }, west: { pintar: olho(0.7) }, north: { pintar: (p) => p.retf(0, 0.5, 1, 0.5, CREME) },
      up: { pintar: (p) => p.retf(0.3, 0, 0.4, 1, CINZA) } } });
  cubo(m, { nome: 'focinho', grupo: cab, de: [-1.3, 26.2, -11.0], ate: [1.3, 28.2, -8.6], cor: CREME, faces: { up: { cor: VERDE } } });
  // Faixa cinza-escura do topo, descendo para trás.
  F.tubo(m, { nome: 'faixa', grupo: cab, pts: [[0, 30.0, -7.8, 1.2], [0, 30.6, -5.6, 1.1], [0, 30.6, -3.6, 0.8]], cor: CINZA_ESC, esp: 1 });
  // Chifre-folha verde: lâmina que sobe da testa e varre para trás, volutas nas pontas.
  F.tubo(m, { nome: 'chifre', grupo: cab, pts: [[0, 29.6, -8.4, 1.4], [0, 32.0, -7.4, 1.4], [0, 33.6, -4.8, 1.3], [0, 34.4, -1.2, 1.2], [0, 34.6, 2.0, 1.0]], cor: VERDE_CLARO, esp: 2.2 });
  // voluta da frente (cachinho para baixo e para frente)
  F.tubo(m, { nome: 'voluta_f', grupo: cab, pts: [[0, 32.0, -7.4, 1.1], [0, 33.0, -10.2, 1.0], [0, 31.8, -11.8, 0.9], [0, 30.6, -11.0, 0.8]], cor: VERDE, esp: 2.0 });
  // voluta de trás
  F.tubo(m, { nome: 'voluta_t', grupo: cab, pts: [[0, 34.6, 2.0, 1.0], [0, 35.0, 4.0, 1.0], [0, 33.8, 5.0, 0.9], [0, 33.0, 4.0, 0.8]], cor: VERDE, esp: 2.0 });
  // Folha rosa atrás da cabeça, apontando para trás-cima.
  F.ponta(m, { nome: 'folha_rosa', grupo: cab, a: [0, 28.4, -4.6], b: [0, 31.6, 0.6], r0: 0.6, r1: 0.25, n: 2, cor: ROSA, esp: 7.0, curva: [0, 1, 0] });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 24,
    pernas: [['perna_df', 1], ['perna_et', 1], ['perna_ef', -1], ['perna_dt', -1]],
  });
  return m;
}
module.exports = { montar };
