'use strict';
// Calyrex Cavaleiro Glacial (#898, forma Ice Rider) — Calyrex montado no Glastrier, os dois juntos:
//  Glastrier: cavalo grande branco-azulado e pesado; máscara de gelo na cabeça com chifre alto e pontas
//  laterais; armadura de cristais de gelo nas pernas (blocos facetados, maiores nas dianteiras) e cascos
//  de gelo; rédea azul-marinho saindo da boca até as mãos do Calyrex; cauda/leque azul-lilás de penas atrás.
//  Calyrex: sentado no dorso — corpo branco com capa de folhas brancas nos ombros, pernas nos flancos, mãos
//  na rédea e a cabeça completa de lib/c_c3.js (bulbo verde-água com reflexo claro, pétalas brancas laterais,
//  rosto branco de olhos azuis, colar de contas verde-escuras). Referência: arte oficial da forma (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
// F.tubo gira errado segmentos que descem (dy < 0): monta cada segmento sempre de baixo para cima.
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const ponta = (m, o) => {
  const n = o.n || 3, cv = o.curva || [0, 0, 0], pts = [];
  for (let i = 0; i <= n; i++) { const t = i / n; pts.push([0, 1, 2].map(e => o.a[e] + (o.b[e] - o.a[e]) * t + cv[e] * t * t).concat([o.r0 + (o.r1 - o.r0) * t])); }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
};
const { cubo, grupo, elipsoide } = P;
const { cabecaCalyrex } = require('./lib/c_c3');

const BRANCO = '#e8ecf4';
const BRANCO_SOMBRA = '#c4cadc';
const GELO = '#c8dcf0';
const GELO_CL = '#eef6ff';
const GELO_ESC = '#98b4d4';
const MARINHO = '#2a3470';
const LILAS = '#7a80c4';
const LILAS_CL = '#a8b0e4';
const VERDE = '#5aa890';
const VERDE_CL = '#9ad8c0';
const VERDE_ESC = '#2e5a4c';
const CONTA = '#1e3a34';

const facetas = (p) => { for (let k = 0; k < p.w + p.h; k += 4) P.linha(p, k, 0, k - p.h, p.h, GELO_CL); p.moldura(GELO_ESC); };

function montar() {
  const m = P.criar('calyrex_ice', { semente: 8981 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 18, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, -10], 'corpo');
  grupo(m, 'cauda', [0, 23, 10], 'corpo');
  grupo(m, 'calyrex', [0, 25, 2], 'corpo');
  const pernas = [['pd_dir', 3.4, -6.8], ['pd_esq', -3.4, -6.8], ['pt_dir', 3.4, 6.6], ['pt_esq', -3.4, 6.6]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 17, z], 'raiz');

  // Glastrier: corpo grande branco.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 20.6, 0], raios: [5.4, 5.2, 10.6], passo: 1.0, cor: BRANCO_SOMBRA, cor_topo: BRANCO, escala: 2 });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 21.4, -8.0], raios: [4.8, 5.0, 4.0], passo: 1.0, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  // pescoço grosso subindo
  tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1.0, cor: BRANCO, pts: [[0, 22.0, -8.4, 6.0], [0, 26.0, -10.6, 5.0], [0, 29.0, -11.6, 4.2]] });

  // Pernas: coxa branca, canela branca, armadura de gelo facetada e casco de gelo.
  for (const [g, x, z] of pernas) {
    const fr = z < 0;
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 2.2, 10.0, z - 2.4], ate: [x + 2.2, 18.4, z + 2.4], cor: BRANCO });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.5, 3.0, z - 1.5], ate: [x + 1.5, 10.6, z + 1.5], cor: BRANCO_SOMBRA });
    // armadura de cristal: blocos inclinados em volta da canela (maiores nas dianteiras)
    const r = fr ? 1.0 : 0.75;
    [[0, -1, 12], [1, 0, -14], [-1, 0, 16], [0, 1, -10]].forEach(([dx, dz, ang], k) =>
      cubo(m, { nome: `${g}_cristal${k}`, grupo: g, de: [x + dx * 1.4 - 1.6 * r, 4.0, z + dz * 1.4 - 1.6 * r], ate: [x + dx * 1.4 + 1.6 * r, 4.0 + 8.0 * r, z + dz * 1.4 + 1.6 * r], cor: GELO, escala: 2,
        rot: [dz * ang * 0.8, 0, -dx * ang * 0.8], origem: [x, 4, z], faces: { north: { pintar: facetas }, east: { pintar: facetas }, west: { pintar: facetas }, south: { pintar: facetas } } }));
    if (fr) ponta(m, { nome: g + '_espinho', grupo: g, a: [x, 9.0, z - 2.4], b: [x, 14.0, z - 4.6], r0: 2.0, r1: 0.3, n: 2, cor: GELO_CL });
    cubo(m, { nome: g + '_casco', grupo: g, de: [x - 2.0, 0, z - 2.2], ate: [x + 2.0, 3.0, z + 2.0], cor: GELO, faces: { north: { pintar: facetas } } });
    for (const s of [1, -1]) ponta(m, { nome: `${g}_casco_esp${s > 0 ? 'a' : 'b'}`, grupo: g, a: [x + s * 1.4, 1.6, z], b: [x + s * 3.0, 3.6, z + 0.4], r0: 1.4, r1: 0.3, n: 1, cor: GELO_CL });
  }

  // Cabeça: crânio branco, focinho, máscara de gelo com chifre alto, olhos fendas.
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-2.4, 27.6, -15.0], ate: [2.4, 32.0, -9.6], cor: BRANCO, rot: [-20, 0, 0], origem: [0, 29.8, -12.3] });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.9, 25.0, -18.6], ate: [1.9, 28.6, -14.0], cor: BRANCO_SOMBRA, rot: [-20, 0, 0], origem: [0, 26.8, -16.3], escala: 3,
    faces: { north: { pintar: (p) => { p.ret(0, Math.round(p.h * 0.7), p.w, 1, '#7a6a8a'); p.ret(1, 1, 1, 1, '#555'); p.ret(p.w - 2, 1, 1, 1, '#555'); } } } });
  // máscara de gelo cobrindo testa e alto do focinho
  cubo(m, { nome: 'mascara', grupo: 'cabeca', de: [-2.8, 29.4, -17.0], ate: [2.8, 33.2, -9.0], cor: GELO, escala: 3, rot: [-20, 0, 0], origem: [0, 31, -13],
    faces: { north: { pintar: (p) => { facetas(p); for (const fx of [0.25, 0.75]) p.ret(Math.round(p.w * fx) - 2, Math.round(p.h * 0.55), 4, 1, '#3a3a5a'); } }, east: { pintar: facetas }, west: { pintar: facetas }, up: { pintar: facetas } } });
  ponta(m, { nome: 'chifre', grupo: 'cabeca', a: [0, 32.6, -12.4], b: [0, 42.0, -11.0], r0: 2.6, r1: 0.4, n: 3, cor: GELO_CL });
  for (const s of [1, -1]) {
    ponta(m, { nome: 'mascara_lado_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.6, 31.6, -11.0], b: [s * 5.4, 34.0, -9.4], r0: 2.0, r1: 0.3, n: 2, cor: GELO });
    ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 1.8, 32.6, -9.8], b: [s * 2.4, 35.6, -8.6], r0: 1.4, r1: 0.3, n: 2, cor: GELO_ESC });
  }

  // Rédeas azul-marinho: da boca, pelos lados do pescoço, até as mãos do Calyrex.
  for (const s of [1, -1]) tubo(m, { nome: 'redea_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', esp: 1, cor: MARINHO,
    pts: [[s * 2.1, 26.4, -16.0, 0.5], [s * 3.4, 26.4, -10.0, 0.5], [s * 3.2, 27.6, -3.6, 0.5], [s * 1.8, 28.6, -3.0, 0.5]] });

  // Cauda: leque de penas azul-lilás saindo para trás e para cima.
  [[-30, 0], [-10, 1], [10, 0], [30, 1]].forEach(([ang, k], i) => {
    const a = ang * Math.PI / 180;
    tubo(m, { nome: 'cauda_' + i, grupo: 'cauda', esp: 0.3, escala: 3, cor: k ? LILAS : LILAS_CL,
      faces: { up: { pintar: (p) => p.ret(Math.floor(p.w / 2), 0, 1, p.h, MARINHO) } },
      pts: [[0, 22.6, 10.0, 2.0], [Math.sin(a) * 3.4, 24.0, 14.0, 3.0], [Math.sin(a) * 7.4, 25.6, 17.6, 1.4], [Math.sin(a) * 9.4, 26.6, 19.8, 0.4]] });
  });

  // Calyrex sentado no dorso: corpinho branco, pernas abraçando os flancos, braços segurando a rédea, capa
  // de folhas brancas nos ombros e a cabeça completa (lib/c_c3.js → cabecaCalyrex, a mesma do calyrex.js:
  // bulbo em coração, coroa, pétalas brancas laterais, rosto branco de olhos azuis e colar de contas).
  const C = 'calyrex';
  elipsoide(m, { nome: 'cal_corpo', grupo: C, centro: [0, 28.8, 1.2], raios: [2.7, 3.4, 2.4], passo: 0.7, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    tubo(m, { nome: 'cal_perna_' + n, grupo: C, esp: 1, cor: BRANCO, pts: [[s * 1.8, 27.0, 1.4, 1.5], [s * 5.0, 25.6, 0.8, 1.4], [s * 5.8, 22.0, 0.0, 1.2], [s * 5.6, 19.8, -1.0, 0.7]] });
    tubo(m, { nome: 'cal_braco_' + n, grupo: C, esp: 1, cor: BRANCO, pts: [[s * 2.0, 29.2, 0.6, 0.9], [s * 2.4, 28.4, -1.4, 0.8], [s * 1.8, 28.6, -3.0, 0.8]] });
    // capa de folhas brancas nos ombros, para trás e para o lado
    ponta(m, { nome: 'cal_folha_' + n, grupo: C, a: [s * 1.8, 30.6, 1.8], b: [s * 5.6, 28.4, 4.4], curva: [0, -0.6, 0], r0: 2.8, r1: 0.4, n: 3, esp: 0.4, cor: (i) => (i < 1 ? BRANCO_SOMBRA : BRANCO) });
  }
  cabecaCalyrex(m, { grupo: C, c: [0, 32.2, 1.2], k: 0.7, cores: {
    bulbo: VERDE, bulbo_cl: VERDE_CL, bulbo_esc: VERDE_ESC, coroa: '#b4dcd4',
    branco: '#f6f5f8', branco_som: '#dcdae2', olho: '#4a7ac8', conta: CONTA, conta_cl: '#6a86c8' } });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 22,
  });
  return m;
}
module.exports = { montar };
