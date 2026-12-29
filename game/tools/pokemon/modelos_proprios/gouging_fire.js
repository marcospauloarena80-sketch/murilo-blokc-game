'use strict';
// Gouging Fire (#1020) — fera paradoxo (Entei antigo), quadrúpede agachada: corpo de pelo marrom com peito
// e patas desgrenhados; cabeça baixa com máscara vermelha em V e presas brancas compridas pendendo; crista
// gigante em leque de lâminas douradas curvas (bege nas pontas) com faixas verdes e vermelhas na base;
// espinhos cinza nas costas; cauda em nuvem de fumaça cinza; braçadeiras pretas nas pernas; patas cinza com
// garras listradas de vermelho e branco. Referência: arte oficial #1020 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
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

const MARROM = '#8a5a2c';
const MARROM_ESC = '#6a4220';
const MARROM_CLARO = '#b88a52';
const BEGE = '#d8c08a';
const DOURADO = '#ecc23a';
const DOURADO_ESC = '#c49a2a';
const VERDE = '#4a9a3a';
const VERMELHO = '#c8302a';
const VERMELHO_ESC = '#962018';
const BRANCO = '#f2f2ee';
const CINZA = '#a8acb8';
const CINZA_ESC = '#7c808e';
const FUMACA = '#c8c8c0';
const PRETO = '#26242a';
const AZUL = '#5a7ad8';

function montar() {
  const m = P.criar('gouging_fire', { semente: 1020 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 2], 'raiz');
  grupo(m, 'cabeca', [0, 12, -8], 'corpo');
  grupo(m, 'cauda', [0, 13, 12], 'corpo');
  for (const [n, x, z] of [['pata_de_dir', 5, -6], ['pata_de_esq', -5, -6], ['pata_tr_dir', 5, 9], ['pata_tr_esq', -5, 9]]) grupo(m, n, [x, 9, z], 'corpo');

  // Corpo marrom de pelo; peito desgrenhado bege.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 11, 2], raios: [6.4, 5, 10.4], passo: 1.0, cor: MARROM_ESC, cor_topo: MARROM });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 9.4, -6], raios: [5.6, 4.6, 4], passo: 1.0, cor: MARROM_CLARO, cor_topo: BEGE });
  for (let k = 0; k < 6; k++) cubo(m, { nome: 'franja_peito_' + k, grupo: 'corpo', de: [-4.5 + k * 1.8, 4, -9.4], ate: [-3.3 + k * 1.8, 7, -7.6], cor: k % 2 ? BEGE : MARROM_CLARO, rot: [-20, 0, (k - 2.5) * 6], origem: [-3.9 + k * 1.8, 7, -8.5] });
  // faixa vermelha em zigue-zague no lombo (como na arte)
  cubo(m, { nome: 'faixa_lombo', grupo: 'corpo', de: [-3, 15.7, -2], ate: [3, 16.3, 8], cor: MARROM, escala: 3, faces: { up: { pintar: (p) => {
    for (let y = 0; y < p.h; y++) { const x = Math.round(p.w / 2 + Math.sin(y * 0.9) * p.w * 0.25); p.ret(x - 1, y, 2, 1, VERDE); }
  } } } });
  // espinhos cinza das costas
  [[0, 4, 9], [-2.4, 6, 7.5], [2.4, 6, 7.5], [0, 8.4, 7], [-1.6, 10.4, 5], [1.6, 10.4, 5]].forEach(([x, z, h], i) =>
    ponta(m, { nome: 'espinho_' + i, grupo: 'corpo', a: [x, 14.6, z], b: [x * 1.4, 14.6 + h, z + 2.4], r0: 2.4, r1: 0.3, n: 3, cor: [CINZA_ESC, CINZA, CINZA], esp: 0.6 }));

  // Cabeça baixa: máscara vermelha em V, olhos azuis, presas brancas, crista em leque dourada.
  // cabeça grande projetada à frente do peito, com visor vermelho em V cobrindo o rosto
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-4.6, 8.4, -16.4], ate: [4.6, 15.4, -8.0], cor: MARROM, escala: 4 });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-3.0, 6.6, -18.6], ate: [3.0, 9.6, -14.0], cor: MARROM_CLARO, escala: 4 });
  cubo(m, { nome: 'mascara', grupo: 'cabeca', de: [-5.4, 9.0, -17.8], ate: [5.4, 15.0, -16.2], cor: VERMELHO, escala: 5, faces: { north: { pintar: (p) => {
    p.ret(0, 0, p.w, p.h, VERMELHO);
    for (let y = 0; y < p.h; y++) { const w = Math.max(0, 0.5 - y / p.h * 0.62); p.ret(0, y, Math.round(p.w * (0.5 - w) * 0.35), 1, VERMELHO_ESC); p.ret(Math.round(p.w - p.w * (0.5 - w) * 0.35), y, p.w, 1, VERMELHO_ESC); }
    for (const fx of [0.3, 0.7]) { p.retf(fx - 0.12, 0.42, 0.24, 0.2, BRANCO); p.retf(fx - 0.06, 0.44, 0.12, 0.16, AZUL); p.retf(fx - 0.03, 0.46, 0.05, 0.06, '#1a2050'); }
  } } } });
  // bico do visor apontando para a frente e para baixo
  ponta(m, { nome: 'visor_bico', grupo: 'cabeca', a: [0, 10.4, -17.2], b: [0, 6.0, -21.0], r0: 3.6, r1: 0.6, n: 3, cor: [VERMELHO, VERMELHO, VERMELHO_ESC], esp: 0.7 });
  for (const s of [1, -1]) {
    ponta(m, { nome: 'presa_' + s, grupo: 'cabeca', a: [s * 2.0, 7.6, -18.2], b: [s * 2.6, 2.2, -19.0], curva: [0, 0, 1.4], r0: 1.6, r1: 0.4, n: 3, cor: BRANCO, esp: 0.8 });
    ponta(m, { nome: 'chifre_mask_' + s, grupo: 'cabeca', a: [s * 4.8, 13.4, -17.0], b: [s * 9.6, 10.8, -18.0], r0: 2.4, r1: 0.4, n: 2, cor: VERMELHO, esp: 0.6 });
  }
  // base da crista: faixas vermelha e verde
  cubo(m, { nome: 'crista_base', grupo: 'cabeca', de: [-2.6, 15, -14.0], ate: [2.6, 18.2, -8.0], cor: DOURADO, escala: 3,
    faces: { north: { pintar: (p) => { p.retf(0, 0.3, 1, 0.2, VERMELHO); p.retf(0, 0.6, 1, 0.18, VERDE); } }, east: { pintar: (p) => { p.retf(0, 0.3, 1, 0.2, VERMELHO); p.retf(0, 0.6, 1, 0.18, VERDE); } }, west: { pintar: (p) => { p.retf(0, 0.3, 1, 0.2, VERMELHO); p.retf(0, 0.6, 1, 0.18, VERDE); } } } });
  // leque de lâminas douradas curvas, sobem e varrem para trás
  [[-76, 10], [-50, 13], [-24, 15.5], [0, 17], [24, 15.5], [50, 13], [76, 10]].forEach(([ang, L], i) => {
    const r = ang * Math.PI / 180, c = [Math.sin(r) * L, 16.6 + Math.cos(r) * L, -9.0 + L * 0.35];
    ponta(m, { nome: 'lamina_' + i, grupo: 'cabeca', a: [Math.sin(r) * 1.6, 17, -9.6], b: c, curva: [0, -2.4, 5], r0: 4.8, r1: 1.4, n: 4,
      cor: [DOURADO_ESC, DOURADO, DOURADO, BEGE], esp: 0.32 });
  });

  // Pernas: pelo marrom, braçadeira preta, pata cinza com garras vermelho/branco.
  const pata = (g, x, z, tras) => {
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 3, 4, z - 3], ate: [x + 3, 11.4, z + 3], cor: tras ? MARROM : MARROM_CLARO, rot: [tras ? 12 : -10, 0, 0], origem: [x, 9, z] });
    cubo(m, { nome: g + '_bracadeira', grupo: g, de: [x - 2.8, 3.4, z - 2.6], ate: [x + 2.8, 5, z + 2.6], cor: PRETO });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 2.4, 1.2, z - 2.2], ate: [x + 2.4, 3.6, z + 2.2], cor: CINZA });
    cubo(m, { nome: g + '_pe', grupo: g, de: [x - 3, 0, z - 3.8], ate: [x + 3, 1.6, z + 2], cor: CINZA });
    for (let k = -1; k <= 1; k++) {
      cubo(m, { nome: `${g}_garra${k + 1}`, grupo: g, de: [x + k * 1.6 - 0.45, 0, z - 5.4], ate: [x + k * 1.6 + 0.45, 1.3, z - 3.4], cor: BRANCO,
        faces: { up: { pintar: (p) => p.retf(0, 0.3, 1, 0.3, VERMELHO) }, east: { pintar: (p) => p.retf(0.3, 0, 0.3, 1, VERMELHO) }, west: { pintar: (p) => p.retf(0.3, 0, 0.3, 1, VERMELHO) } } });
    }
  };
  pata('pata_de_dir', 5, -6, false); pata('pata_de_esq', -5, -6, false); pata('pata_tr_dir', 5, 9, true); pata('pata_tr_esq', -5, 9, true);

  // Cauda: nuvem de fumaça cinza em bolotas, com voluta na ponta.
  [[0, 14, 13, 3.2], [1.4, 15.6, 16.4, 3.4], [-1, 14.4, 19.6, 3.0], [0.6, 16, 22.4, 2.6], [0, 18, 24.4, 2.0], [-0.6, 19.6, 23, 1.4]].forEach(([x, y, z, r], i) =>
    elipsoide(m, { nome: 'fumaca_' + i, grupo: 'cauda', centro: [x, y, z], raios: [r * 1.1, r, r], camadas: Math.max(3, Math.round(r * 1.4)), cor: CINZA, cor_topo: FUMACA }));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 22,
    pernas: [['pata_de_dir', 1], ['pata_de_esq', -1], ['pata_tr_dir', -1], ['pata_tr_esq', 1]],
  });
  return m;
}
module.exports = { montar };
