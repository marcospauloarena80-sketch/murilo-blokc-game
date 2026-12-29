'use strict';
// Ogerpon (#1017) Máscara Fundamental (Cornerstone) — corpo comum em lib/ogerpon_base.js. Aqui: mangas
// cinza-chumbo com faixa cinza-clara e a máscara de pedra: bloco cinza-escuro quadrado de queixo reto,
// sobrancelhas angulosas azul-ciano sobre olhos amarelos de estrela, boca larga escura com dentes e duas
// presas brancas, e no alto uma torre de pedra em degraus com o topo bipartido.
// Referência: arte oficial da forma (só olhada).
const P = require('./lib/proprio');
const B = require('./lib/ogerpon_base');
const { cubo } = P;

const PEDRA = '#6c6d75';
const PEDRA_CL = '#8e9099';
const PEDRA_ESC = '#45464d';
const CIANO = '#33b6e6';

function mascara(m, g, C) {
  const [x, y, z] = C;
  cubo(m, { nome: 'masc_rosto', grupo: g, de: [x - 3.3, y - 4.8, z - 1.4], ate: [x + 3.3, y + 1.4, z + 1.2], cor: PEDRA, escala: 5,
    faces: { up: { cor: PEDRA_CL }, north: { pintar: (p) => {
      for (const cx of [0.28, 0.72]) B.olhoEstrela(p, p.w * cx, p.h * 0.3, p.w * 0.12);
      const by = Math.round(p.h * 0.56), bh = Math.round(p.h * 0.22);
      p.ret(Math.round(p.w * 0.14), by, Math.round(p.w * 0.72), bh, '#1c1c22');
      for (let u = Math.round(p.w * 0.2); u < p.w * 0.8; u += 3) p.ret(u, by, 2, 2, '#e8e8e0');
      p.ret(0, p.h - 2, p.w, 2, PEDRA_ESC);
    } } } });
  // presas brancas e queixo reto
  for (const dx of [-1.6, 1.6]) cubo(m, { nome: 'masc_presa_' + (dx > 0 ? 'dir' : 'esq'), grupo: g, de: [x + dx - 0.4, y - 3.6, z - 1.9], ate: [x + dx + 0.4, y - 1.2, z - 1.3], cor: '#f2f2ec', semBorda: true });
  cubo(m, { nome: 'masc_queixo', grupo: g, de: [x - 2.8, y - 6.0, z - 1.2], ate: [x + 2.8, y - 4.6, z + 1.0], cor: PEDRA_ESC });
  // sobrancelhas ciano angulosas
  for (const s of [1, -1]) cubo(m, { nome: 'masc_sobrancelha_' + (s > 0 ? 'dir' : 'esq'), grupo: g, de: [x + s * 1.9 - 1.6, y - 0.2, z - 2.0], ate: [x + s * 1.9 + 1.6, y + 0.8, z - 1.2], cor: CIANO,
    rot: [0, 0, -18 * s], origem: [x + s * 1.9, y + 0.3, z - 1.6] });
  // torre de pedra em degraus, topo bipartido
  cubo(m, { nome: 'masc_torre_0', grupo: g, de: [x - 2.6, y + 1.4, z - 1.0], ate: [x + 2.2, y + 3.6, z + 1.0], cor: PEDRA_CL });
  cubo(m, { nome: 'masc_torre_1', grupo: g, de: [x - 2.0, y + 3.6, z - 0.8], ate: [x + 1.6, y + 6.0, z + 0.8], cor: PEDRA });
  cubo(m, { nome: 'masc_torre_2', grupo: g, de: [x - 2.0, y + 6.0, z - 0.7], ate: [x - 0.4, y + 7.8, z + 0.7], cor: PEDRA_CL });
  cubo(m, { nome: 'masc_torre_3', grupo: g, de: [x + 0.1, y + 6.0, z - 0.7], ate: [x + 1.6, y + 7.2, z + 0.7], cor: PEDRA_CL });
  // lascas laterais
  for (const s of [1, -1]) cubo(m, { nome: 'masc_lasca_' + (s > 0 ? 'dir' : 'esq'), grupo: g, de: [x + s * 3.3 - (s > 0 ? 0 : 1.0), y - 3.0, z - 0.8], ate: [x + s * 3.3 + (s > 0 ? 1.0 : 0), y + 0.2, z + 0.8], cor: PEDRA_ESC });
}

function montar() {
  return B.montar('ogerpon_cornerstone', { semente: 1020, manga: { cor: '#34353d', faixa: '#7c7f8a', faixa_de: 3.6, faixa_ate: 5.6, borda: '#5a5c66' }, mascara });
}
module.exports = { montar };
