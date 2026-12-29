'use strict';
// Ting-Lu (#1003) — alce-caracol de terra, quadrúpede baixo e maciço: corpo marrom feito de blocos de rocha
// arredondados, com faixas horizontais bege e vermelho-ferrugem atravessando o tronco e as pernas; pernas
// curtas e grossas em blocos; pescoço comprido e reto para a frente terminando numa cabeça pequena e
// baixa, de olhos vermelhos e boca com presinhas, pingentes de rocha pendendo do queixo. Sobre a cabeça,
// o grande vaso ritual de bronze verde-jade (o "chifre"): tigela larga de bordas retas, painéis gravados em
// relevo, manchas de ferrugem vermelha, um espinho central apontando para baixo na frente e galhadas que
// sobem das bordas (a esquerda dele alta e bifurcada, a direita mais curta) com esporões laterais.
// Mesmo quarteto de chien_pao.js / chi_yu.js. Referência: arte oficial #1003 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const MARROM = '#6e5440';
const MARROM_ESC = '#4a382a';
const BEGE = '#b49a82';
const FERRUGEM = '#8a3a2a';
const JADE = '#3e7a6c';
const JADE_CL = '#5e9a8a';
const JADE_ESC = '#264c44';
const MANCHA = '#9a3a30';
const OLHO = '#e0402c';

// Faixas do corpo de rocha: bege larga, vermelho-ferrugem fina, por altura (com leve inclinação ao longo de z).
const faixas = (x, y, z) => {
  const v = y + z * 0.08;
  if (v > 16.6 && v < 18.4) return BEGE;
  if (v > 13.8 && v < 14.8) return FERRUGEM;
  if (v > 11.6 && v < 13.0) return BEGE;
  if (v > 9.2 && v < 10.2) return FERRUGEM;
  if (v > 5.4 && v < 6.4) return BEGE;
  return null;
};
function montar() {
  const m = P.criar('ting_lu', { semente: 1003 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 2], 'raiz');
  grupo(m, 'cabeca', [0, 16, -9], 'corpo');
  const pernas = [['pd_dir', 4.4, -3.6], ['pd_esq', -4.4, -3.6], ['pt_dir', 4.6, 9.0], ['pt_esq', -4.6, 9.0]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 10, z], 'raiz');

  // Tronco de rocha: blocos arredondados (ombros, meio, garupa), faixas atravessando.
  [
    elipsoide(m, { nome: 'ombros', grupo: 'corpo', centro: [0, 14.2, -2.4], raios: [6.4, 5.4, 5.2], passo: 1.0, cor: MARROM, escala: 2, mundo: faixas }),
    elipsoide(m, { nome: 'meio', grupo: 'corpo', centro: [0, 15.0, 3.6], raios: [6.8, 5.6, 5.0], passo: 1.0, cor: MARROM, escala: 2, mundo: faixas }),
    elipsoide(m, { nome: 'garupa', grupo: 'corpo', centro: [0, 13.8, 9.2], raios: [6.4, 5.4, 4.6], passo: 1.0, cor: MARROM, escala: 2, mundo: faixas }),
  ];
  // placas de rocha salientes no dorso (a "carapaça" em blocos)
  for (const [z, y] of [[-1.6, 19.6], [4.0, 20.6], [9.4, 19.0]]) cubo(m, { nome: 'placa_' + z, grupo: 'corpo', de: [-4.6, y - 1.6, z - 2.6], ate: [4.6, y, z + 2.6], cor: BEGE,
    rot: [8, 0, 0], origem: [0, y, z], faces: { north: { pintar: (p) => p.ret(0, p.h - 1, p.w, 1, FERRUGEM) } } });

  // Pernas curtas e grossas em blocos com faixas; pés escuros.
  for (const [g, x, z] of pernas) {
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 9.4, z], raios: [2.8, 3.4, 3.0], passo: 1.0, cor: MARROM, mundo: faixas });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 2.2, 1.6, z - 2.2], ate: [x + 2.2, 7.6, z + 2.2], cor: MARROM, escala: 2,
      faces: { north: { pintar: (p) => p.ret(0, Math.round(p.h * 0.25), p.w, Math.max(1, Math.round(p.h * 0.15)), BEGE) },
        east: { pintar: (p) => p.ret(0, Math.round(p.h * 0.25), p.w, Math.max(1, Math.round(p.h * 0.15)), BEGE) },
        west: { pintar: (p) => p.ret(0, Math.round(p.h * 0.25), p.w, Math.max(1, Math.round(p.h * 0.15)), BEGE) } } });
    cubo(m, { nome: g + '_pe', grupo: g, de: [x - 2.5, 0, z - 2.6], ate: [x + 2.5, 1.8, z + 2.3], cor: MARROM_ESC });
  }
  // Cauda curta de rocha.
  F.ponta(m, { nome: 'cauda', grupo: 'corpo', a: [0, 13.0, 13.0], b: [0, 9.6, 15.0], r0: 2.4, r1: 0.6, n: 2, cor: MARROM_ESC });

  // Pescoço comprido e reto para a frente.
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1.0, cor: [MARROM, MARROM_ESC], pts: [[0, 16.4, -5.0, 5.2], [0, 16.4, -9.6, 4.2], [0, 15.6, -12.8, 3.6]],
    faces: { up: { pintar: (p) => p.ret(0, 0, p.w, p.h, BEGE) } } });

  // Cabeça pequena e baixa: olhos vermelhos, boca com presinhas, pingentes no queixo.
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-2.6, 12.6, -17.6], ate: [2.6, 17.2, -12.0], cor: MARROM_ESC, escala: 4,
    faces: { north: { pintar: (p) => { const y = Math.round(p.h * 0.62); p.ret(1, y, p.w - 2, 1, '#2a1e16'); for (let k = 0; k < 4; k++) { const x = 2 + Math.round(k * (p.w - 5) / 3); p.px(x, y + 1, '#f0e0d0'); p.px(x, y - 1, '#f0e0d0'); } } },
      east: { pintar: (p) => P.elipse(p, p.w * 0.25, p.h * 0.32, 1.6, 1.0, OLHO) }, west: { pintar: (p) => P.elipse(p, p.w * 0.75, p.h * 0.32, 1.6, 1.0, OLHO) } } });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-2.0, 12.8, -18.8], ate: [2.0, 15.4, -17.4], cor: MARROM });
  for (const [x, z, l] of [[-1.4, -15.4, 3.0], [0.6, -14.0, 3.8], [1.8, -16.4, 2.4], [-0.4, -16.8, 2.2]]) F.ponta(m, { nome: 'pingente_' + x, grupo: 'cabeca', a: [x, 13.0, z], b: [x, 13.0 - l, z - 0.2], r0: 1.3, r1: 0.4, n: 1, cor: MARROM_ESC });

  // Vaso de bronze verde-jade sobre a cabeça: tigela larga em camadas (mais estreita embaixo).
  const yb = 19.0, zc = -12.6, yt = yb + 7.0;
  // tigela: meia-elipsoide (corte no alto) com sulcos gravados horizontais, painéis em relevo na frente e
  // nos lados e duas manchas de ferrugem.
  const tigela = (x, y, z) => {
    const v = yt - y;
    if (Math.abs(v - 1.3) < 0.3 || Math.abs(v - 5.0) < 0.3) return JADE_ESC;
    const painel = (u) => v > 2.0 && v < 4.6 && Math.abs(u) > 0.9 && Math.abs(u) < 4.6;
    if (z < zc - 2.5 && painel(x)) return (Math.abs(v - 2.2) < 0.25 || Math.abs(v - 4.4) < 0.25 || Math.abs(Math.abs(x) - 1.1) < 0.25 || Math.abs(Math.abs(x) - 4.4) < 0.25) ? JADE_ESC : (x > 2.2 && x < 3.4 && v > 2.8 && v < 3.8 ? JADE_ESC : null);
    if (Math.abs(x) > 4.9 && painel(z - zc)) return Math.abs(v - 2.2) < 0.25 || Math.abs(v - 4.4) < 0.25 ? JADE_ESC : null;
    if (Math.hypot(x + 3.0, y - (yt - 3.3)) < 0.9 && z < zc) return MANCHA;
    if (Math.hypot(x - 4.1, y - (yt - 0.8)) < 0.8) return MANCHA;
    if (v > 5.2) return JADE_ESC;
    return null;
  };
  elipsoide(m, { nome: 'vaso', grupo: 'cabeca', centro: [0, yt, zc], raios: [7.0, 7.0, 4.4], teto: yt, passo: 0.8, cor: JADE, cor_topo: JADE_CL, escala: 3, mundo: tigela });
  // borda reta, um pouco saliente
  cubo(m, { nome: 'vaso_borda', grupo: 'cabeca', de: [-7.3, yt, zc - 4.6], ate: [7.3, yt + 0.9, zc + 4.6], cor: JADE_CL,
    faces: { north: { pintar: (p) => { p.ret(0, p.h - 1, p.w, 1, JADE_ESC); P.elipse(p, p.w * 0.7, p.h * 0.5, 2, 1, MANCHA); } } } });
  // haste de apoio sobre a cabeça e espinho central apontando para baixo na frente
  cubo(m, { nome: 'vaso_haste', grupo: 'cabeca', de: [-1.4, 16.6, zc - 1.4], ate: [1.4, yb + 1.4, zc + 1.4], cor: JADE_ESC });
  F.ponta(m, { nome: 'vaso_espinho', grupo: 'cabeca', a: [0, yb + 2.4, zc - 3.6], b: [0, yb - 1.4, zc - 5.4], r0: 2.0, r1: 0.3, n: 2, cor: JADE_CL });
  // Galhadas subindo das bordas: a esquerda dele alta e bifurcada, a direita mais curta, esporões laterais.
  const galho = (nome, a, b, r0, r1) => F.ponta(m, { nome, grupo: 'cabeca', a, b, r0, r1, n: 3, cor: (i) => (i === 1 ? JADE : JADE_CL) });
  galho('galhada_esq', [-5.41, yb + 7.2, zc], [-6.56, yb + 14.43, zc + 0.6], 2.13, 0.74);
  galho('galhada_esq_ramo', [-6.07, yb + 10.66, zc + 0.2], [-3.61, yb + 13.61, zc - 0.4], 1.31, 0.41);
  galho('galhada_dir', [5.41, yb + 7.38, zc], [6.4, yb + 12.79, zc + 0.4], 1.97, 0.41);
  galho('esporao_esq', [-6.89, yb + 4.92, zc], [-9.35, yb + 6.72, zc - 0.2], 1.48, 0.33);
  galho('esporao_dir', [6.89, yb + 4.92, zc], [9.51, yb + 7.87, zc - 0.2], 1.48, 0.33);
  galho('esporao_dir2', [6.56, yb + 1.97, zc - 1.0], [8.53, yb + 0.82, zc - 2.0], 1.15, 0.33);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 16,
  });
  return m;
}
module.exports = { montar };
