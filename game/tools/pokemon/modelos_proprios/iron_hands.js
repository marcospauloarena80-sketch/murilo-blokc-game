'use strict';
// Iron Hands (#992) — Paradoxo futuro do Hariyama: robô de sumô atarracado. Ancas enormes azul-marinho
// como duas bolas, pezinhos pretos com friso amarelo; barriga cinza-escura redonda com costuras;
// carapaça prateada larga nos ombros com um cordão cinza em U caindo na frente (mawashi); mangas amarelas
// brilhantes (pontinhos) pendendo dos ombros; cabeça mínima afundada entre os ombros — aro cinza, visor
// escuro com dois olhinhos amarelos e um capuz azul-marinho pontudo; braços curtos terminando em mãos
// gigantes em "V" (chevron) cinza com a palma amarela pontilhada, erguidas dos lados.
// Referência: arte oficial #992 (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const { cubo, grupo, elipsoide } = P;

const MARINHO = '#2f3a68';
const MARINHO_CL = '#45528a';
const PRETO = '#1c1d24';
const ESCURO = '#3a3c44';
const ESCURO_CL = '#55585f';
const PRATA = '#c9cbcf';
const PRATA_CL = '#e6e7ea';
const PRATA_ESC = '#9a9ca3';
const AMARELO = '#f2d22a';
const AMARELO_ESC = '#c9a91a';
const BRILHO = '#fff7c0';

function montar() {
  const m = P.criar('iron_hands', { semente: 992 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 25, 0], 'corpo');
  grupo(m, 'braco_dir', [11, 20, 0], 'corpo');
  grupo(m, 'braco_esq', [-11, 20, 0], 'corpo');
  grupo(m, 'perna_dir', [5, 8, 0], 'corpo');
  grupo(m, 'perna_esq', [-5, 8, 0], 'corpo');

  // Ancas: duas bolas azul-marinho e pés pretos com friso amarelo.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: 'anca_' + g, grupo: g, centro: [5.4 * s, 7.4, 0.6], raios: [5.6, 6.2, 5.6], chao: 1.6, passo: 1.0, cor: MARINHO, cor_topo: MARINHO_CL });
    cubo(m, { nome: 'pe_' + g, grupo: g, de: [5.6 * s - 2.8, 0, -3.6], ate: [5.6 * s + 2.8, 1.8, 1.8], cor: PRETO,
      faces: { north: { pintar: (p) => p.ret(0, Math.round(p.h * 0.45), p.w, 1, AMARELO) }, up: { pintar: (p) => p.ret(0, 1, p.w, 1, AMARELO) } } });
  }

  // Barriga escura com costuras circulares (aparece entre a carapaça e as ancas).
  const bar = elipsoide(m, { nome: 'barriga', grupo: 'corpo', centro: [0, 13, -0.2], raios: [7.8, 6.2, 6.4], passo: 1.0, cor: ESCURO,
    mundo: (x, y, z) => { if (z > -2) return null; const r = Math.hypot(x, y - 13.5); return (Math.abs(r - 3.2) < 0.3 || Math.abs(x) < 0.25 && y < 13.5) ? PRETO : (r < 3.2 ? ESCURO_CL : null); } });

  // Carapaça prateada dos ombros; a parte de baixo da frente fica escura (a barriga aparece por baixo).
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 20.2, 0.6], raios: [11.2, 5.8, 7.4], passo: 1.0, cor: PRATA_ESC, cor_topo: PRATA_CL,
    mundo: (x, y, z) => (z < -3 && y < 19.2 && Math.abs(x) < 5.2 + (y - 15) * 0.6 ? ESCURO : (z < -3 && y < 19.6 && Math.abs(x) < 6 + (y - 15) * 0.6 ? PRATA_ESC : null)) });

  // Cordão cinza em U caindo dos ombros até o meio da barriga.
  A.tubo(m, { nome: 'cordao', grupo: 'corpo', esp: 1, cor: PRATA, pts: [[-8.6, 19.6, -5.4, 1.3], [-6.2, 15.2, -7.0, 1.3], [-2.6, 12.6, -7.0, 1.3], [0, 12.2, -7.0, 1.3], [2.6, 12.6, -7.0, 1.3], [6.2, 15.2, -7.0, 1.3], [8.6, 19.6, -5.4, 1.3]] });

  // Mangas amarelas pendentes (com pontinhos brilhantes e friso escuro).
  A.par(m, { nome: 'manga_dir', grupo: 'corpo', grupoEsq: 'corpo', de: [8.4, 11.8, -4.6], ate: [14.0, 18.2, 4.2], cor: AMARELO, rot: [0, 0, 10], origem: [11, 18, 0], escala: 3,
    pintar: A.junta(A.pontos(BRILHO, 14, 3), (p) => p.ret(0, p.h - 1, p.w, 1, AMARELO_ESC)) });

  // Cabeça: aro cinza, visor escuro com olhos amarelos, capuz azul pontudo.
  cubo(m, { nome: 'aro', grupo: 'cabeca', de: [-3.8, 24.4, -3.6], ate: [3.8, 27.6, 1.6], cor: PRATA });
  cubo(m, { nome: 'visor', grupo: 'cabeca', de: [-2.9, 24.8, -3.9], ate: [2.9, 27.2, -3.4], cor: PRETO, semBorda: true, ruido: 0, escala: 4,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w * 0.32, p.h * 0.5, 1.5, 1.6, AMARELO); P.elipse(p, p.w * 0.68, p.h * 0.5, 1.5, 1.6, AMARELO); } } } });
  [[27.4, 29.0, 3.4, 2.8], [29.0, 30.6, 2.6, 2.2], [30.6, 31.8, 1.7, 1.5], [31.8, 32.8, 0.9, 0.9]].forEach(([a, b, w, d], i) =>
    cubo(m, { nome: 'capuz_' + i, grupo: 'cabeca', de: [-w, a, -1.2 - d - i * 0.5], ate: [w, b, -1.2 + d - i * 0.5], cor: i % 2 ? MARINHO_CL : MARINHO, rot: [-14, 0, 0], origem: [0, 27.4, -1] }));

  // Braços curtos + mãos gigantes em V (cinza, palma amarela pontilhada na frente).
  const palma = A.junta((p) => { p.ret(0, 0, p.w, p.h, PRATA); p.ret(1, 1, p.w - 2, p.h - 2, AMARELO); }, A.pontos(BRILHO, 18, 7));
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    A.tubo(m, { nome: 'braco_' + g, grupo: g, esp: 1, cor: PRATA_ESC, pts: [[11 * s, 20, 0, 3.6], [15.6 * s, 22.4, -1.2, 3.4]] });
    elipsoide(m, { nome: 'junta_' + g, grupo: g, centro: [16.2 * s, 23, -1.4], raios: [2.4, 2.4, 2.4], camadas: 3, cor: AMARELO });
    A.tubo(m, { nome: 'dedoA_' + g, grupo: g, esp: 0.85, escala: 3, cor: PRATA, faces: { north: { pintar: palma }, up: { cor: PRATA_CL } }, pts: [[17.2 * s, 22.6, -1.6, 7.0], [23.0 * s, 31.0, -1.6, 6.6]] });
    A.tubo(m, { nome: 'dedoB_' + g, grupo: g, esp: 0.85, escala: 3, cor: PRATA, faces: { north: { pintar: palma }, up: { cor: PRATA_CL } }, pts: [[16.0 * s, 22.4, -1.6, 7.0], [13.4 * s, 31.4, -1.6, 6.2]] });
  }

  // Desmaio: a mão de fora ergue muito a raiz; baixa o corpo e dobra os braços para cima do tronco.
  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 11.5);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]]),
    P.rot('braco_dir', [[0, 0, 0, 0], [0.8, -40, 0, 0], [1.2, -40, 0, 0]]), P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, -70], [1.2, 0, 0, -70]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    andar: 'pernas', passo: 18, extras: { faint: desmaio },
  });
  return m;
}
module.exports = { montar };
