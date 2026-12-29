'use strict';
// Ogerpon (#1017) Máscara Fornalha (Hearthflame) — corpo comum em lib/ogerpon_base.js. Aqui: mangas
// vermelhas com faixa amarela junto ao ombro e a máscara de oni vermelha: rosto redondo com redemoinhos
// vermelho-escuros na testa, olhos claros de estrela, bigode-boca azul-ciano ondulado, coroa de pétalas
// vermelhas pontudas no alto e um leque de pétalas de chama amarelo-alaranjadas em volta.
// Referência: arte oficial da forma (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const B = require('./lib/ogerpon_base');
const { elipsoide } = P;

const VERMELHO = '#c42a2a';
const VERMELHO_ESC = '#7e1616';
const AMARELO = '#f2b83a';
const LARANJA = '#e48a26';
const CIANO = '#3ec4dc';

function mascara(m, g, C) {
  const [x, y, z] = C;
  // pétalas de chama em volta (atrás do rosto)
  [-70, -35, 0, 35, 70, 110, -110, 150, -150].forEach((ang, i) => {
    const a = ang * Math.PI / 180, r = 2.4, L = 4.8;
    A.tubo(m, { nome: 'masc_petala_' + i, grupo: g, esp: 0.3, escala: 3, cor: i % 2 ? AMARELO : LARANJA,
      faces: { north: { pintar: (p) => p.ret(0, 0, p.w, Math.max(1, Math.round(p.h * 0.25)), '#ffd76a') } },
      pts: [[x + Math.sin(a) * r, y - 0.8 + Math.cos(a) * r, z + 0.9, 2.6], [x + Math.sin(a) * (r + L * 0.55), y - 0.8 + Math.cos(a) * (r + L * 0.55), z + 1.0, 3.4], [x + Math.sin(a) * (r + L), y - 0.8 + Math.cos(a) * (r + L), z + 1.1, 1.0]] });
  });
  const ros = elipsoide(m, { nome: 'masc_rosto', grupo: g, centro: [x, y - 1.0, z], raios: [3.3, 3.6, 1.7], passo: 0.6, cor: VERMELHO });
  A.decal(m, ros, { nome: 'masc_tracos', grupo: g, x: [x - 2.8, x + 2.8], y: [y - 4.0, y + 1.8], cor: VERMELHO, saliencia: 0.2, escala: 6, pintar: (p) => {
    p.ret(0, 0, p.w, p.h, VERMELHO);
    for (const cx of [0.3, 0.7]) {
      P.elipse(p, p.w * cx, p.h * 0.2, p.w * 0.14, p.h * 0.1, VERMELHO_ESC); P.elipse(p, p.w * cx, p.h * 0.2, p.w * 0.08, p.h * 0.05, VERMELHO);
      P.elipse(p, p.w * cx, p.h * 0.44, p.w * 0.13, p.h * 0.1, '#f4ecec'); P.losango(p, p.w * cx, p.h * 0.44, p.w * 0.1, p.h * 0.04, '#9ad0e0');
    }
    for (let u = 0; u < p.w * 0.7; u++) { const v = Math.round(p.h * 0.68 + Math.sin(u * 0.7) * 1.2); p.ret(Math.round(p.w * 0.15) + u, v, 1, 3, CIANO); }
  } });
  // coroa de pétalas vermelhas pontudas
  [[-1.8, -14], [0, 0], [1.8, 14]].forEach(([dx, r], i) =>
    A.ponta(m, { nome: 'masc_coroa_' + i, grupo: g, a: [x + dx, y + 2.0, z + 0.2], b: [x + dx + Math.sin(r * Math.PI / 180) * 3.6, y + 2.0 + Math.cos(r * Math.PI / 180) * 3.6, z + 0.4], r0: 2.0, r1: 0.4, n: 2, esp: 0.6, cor: i === 1 ? VERMELHO_ESC : VERMELHO }));
}

function montar() {
  return B.montar('ogerpon_hearthflame', { semente: 1021, manga: { cor: '#b5262a', faixa: '#ecb43a', faixa_de: 1.6, faixa_ate: 3.8 }, mascara });
}
module.exports = { montar };
