'use strict';
// Ogerpon (#1017), Máscara Turquesa (forma base) — corpo comum em lib/ogerpon_base.js (vestidinho verde,
// capuz preto com chifres e broto, rosto laranja de olhos de estrela, perna esticada, mangas em pétala).
// Aqui: mangas verdes com faixa verde-clara e a Máscara Turquesa erguida ao lado da cabeça — rosto de
// madeira castanho com a boca em zigue-zague escura, faixa turquesa com olhos de estrela brancos, coroa
// de pontas turquesa com uma estrela branca no meio e um leque de folhas verdes (nervura clara) em volta
// do lado de fora e de baixo. Referência: arte oficial #1017 (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const B = require('./lib/ogerpon_base');
const { cubo } = P;

const MADEIRA = '#8a5a32';
const MADEIRA_ESC = '#5a3518';
const TURQUESA = '#1f8c86';
const TURQUESA_CL = '#3cb5aa';
const VERDE = '#4fae3a';
const VERDE_CL = '#9ad86a';

function mascara(m, g, C) {
  const [x, y, z] = C;
  // rosto de madeira com a boca em zigue-zague
  cubo(m, { nome: 'masc_rosto', grupo: g, de: [x - 3.0, y - 4.4, z - 1.2], ate: [x + 3.0, y + 0.6, z + 1.0], cor: MADEIRA, escala: 5,
    faces: { north: { pintar: (p) => {
      for (let u = 0; u < p.w; u++) { const v = Math.round(p.h * 0.5 + ((u % 6) < 3 ? (u % 3) : 3 - (u % 3)) - 1); p.ret(u, v, 1, 4, '#1c140c'); }
      for (let u = 2; u < p.w - 2; u += 6) p.ret(u, Math.round(p.h * 0.5), 1, 2, '#e8e0c8');
      p.ret(Math.round(p.w * 0.4), Math.round(p.h * 0.85), Math.round(p.w * 0.2), 3, MADEIRA_ESC);
    } } } });
  // queixo afinando
  cubo(m, { nome: 'masc_queixo', grupo: g, de: [x - 1.6, y - 6.0, z - 0.8], ate: [x + 1.6, y - 4.2, z + 0.8], cor: MADEIRA_ESC });
  // faixa turquesa com olhos de estrela
  cubo(m, { nome: 'masc_faixa', grupo: g, de: [x - 3.4, y + 0.4, z - 1.4], ate: [x + 3.4, y + 2.8, z + 1.0], cor: TURQUESA, escala: 5,
    faces: { north: { pintar: (p) => { for (const cx of [0.3, 0.7]) { P.losango(p, p.w * cx, p.h * 0.5, p.w * 0.12, p.h * 0.42, '#ffffff'); P.losango(p, p.w * cx, p.h * 0.5, p.w * 0.2, p.h * 0.16, '#ffffff'); } } } } });
  // coroa de pontas turquesa e a estrela branca
  [[-2.8, 2.2, 3.6, -30], [-1.2, 2.8, 5.0, -12], [0.6, 3.0, 5.2, 8], [2.2, 2.6, 4.4, 26], [3.2, 1.6, 3.0, 48]].forEach(([dx, dy, h, r], i) =>
    A.ponta(m, { nome: 'masc_coroa_' + i, grupo: g, a: [x + dx, y + dy, z], b: [x + dx + Math.sin(r * Math.PI / 180) * h, y + dy + Math.cos(r * Math.PI / 180) * h, z + 0.4], r0: 2.2, r1: 0.4, n: 2, esp: 0.8, cor: i % 2 ? TURQUESA_CL : TURQUESA }));
  cubo(m, { nome: 'masc_estrela', grupo: g, de: [x - 1.3, y + 3.2, z - 1.4], ate: [x + 1.3, y + 5.8, z - 0.9], cor: TURQUESA, semBorda: true, ruido: 0, escala: 5,
    faces: { north: { pintar: (p) => { P.losango(p, p.w / 2, p.h / 2, p.w * 0.5, p.h * 0.2, '#ffffff'); P.losango(p, p.w / 2, p.h / 2, p.w * 0.2, p.h * 0.5, '#ffffff'); } } } });
  // leque de folhas em volta (lado de fora e embaixo)
  [[150, 5.4], [118, 6.0], [88, 5.6], [-155, 4.8], [180, 5.0]].forEach(([ang, L], i) => {
    const a = ang * Math.PI / 180, ax = x + Math.sin(a) * 2.6, ay = y - 1.6 + Math.cos(a) * 3.0;
    A.tubo(m, { nome: 'masc_folha_' + i, grupo: g, esp: 0.25, escala: 3, cor: VERDE,
      faces: { north: { pintar: (p) => p.ret(Math.floor(p.w / 2), 0, 1, p.h, VERDE_CL) }, south: { pintar: (p) => p.ret(Math.floor(p.w / 2), 0, 1, p.h, VERDE_CL) } },
      pts: [[ax, ay, z + 0.7, 2.0], [ax + Math.sin(a) * L * 0.5, ay + Math.cos(a) * L * 0.5, z + 0.8, 3.4], [ax + Math.sin(a) * L, ay + Math.cos(a) * L, z + 0.9, 0.8]] });
  });
}

function montar() {
  return B.montar('ogerpon', { semente: 1017, manga: { cor: '#3f8f30', faixa: '#7cc85a', faixa_de: 5.4, faixa_ate: 12 }, mascara });
}
module.exports = { montar };
