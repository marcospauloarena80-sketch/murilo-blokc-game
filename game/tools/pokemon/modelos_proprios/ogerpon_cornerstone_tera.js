'use strict';
// Ogerpon (#1017) Máscara Fundamental — forma Terastal (Tera Pedra). A PokeAPI não tem arte desta forma
// (refs/ogerpon_cornerstone_tera*.png mostram a máscara comum); aparência tirada da descrição pública
// (Bulbapedia, Biology de Ogerpon): a energia Terastal forma uma RÉPLICA GIGANTE da máscara que flutua na
// frente do Ogerpon como escudo (de frente esconde quase tudo menos as pernas), com dois chifres de
// cristal irregulares na testa, mechas pretas em losango saindo pelos lados, o símbolo Terastal numa
// pupila e a boca bem mais aberta. Adaptação para o jogo (revisão D5 r3): réplica 1,5× menor que a da descrição, presa à mão direita e deslocada para o lado, para o Ogerpon continuar visível. Aqui: corpo comum (lib/ogerpon_base.js via lib/d_ogerpon_tera.js) com
// mangas cinza-chumbo, e a réplica em cristal de pedra cinza-claro facetado: bloco quadrado de queixo reto,
// sobrancelhas ciano, olhos amarelos de estrela (um com o símbolo Terastal), bocarra escura com dentes e
// presas, torre de pedra em degraus com topo bipartido; chifres de cristal branco-azulado.
const P = require('./lib/proprio');
const B = require('./lib/ogerpon_base');
const T = require('./lib/d_ogerpon_tera');
const { cubo } = P;

const PEDRA = '#a4a8b8';
const PEDRA_CL = '#d4d9e6';
const PEDRA_ESC = '#787c90';
const BRILHO = '#d8e2ee';
const CIANO = '#3cc8f4';
const PRETO = '#26262e';

function mascara(m, g, S) {
  cubo(m, { nome: 'masc_rosto', grupo: g, de: S(-3.3, -4.8, -1.4), ate: S(3.3, 1.4, 1.2), cor: PEDRA, escala: 3,
    faces: { up: { pintar: T.cristal(PEDRA_CL, BRILHO, PEDRA) }, east: { pintar: T.cristal(PEDRA, PEDRA_CL, PEDRA_ESC) }, west: { pintar: T.cristal(PEDRA, PEDRA_CL, PEDRA_ESC) }, south: { pintar: T.cristal(PEDRA, PEDRA_CL, PEDRA_ESC) },
      north: { pintar: (p) => {
        T.cristal(PEDRA, PEDRA_CL, PEDRA_ESC)(p);
        for (const cx of [0.28, 0.72]) B.olhoEstrela(p, p.w * cx, p.h * 0.26, p.w * 0.12);
        T.simboloTera(p, p.w * 0.72, p.h * 0.26, p.w * 0.05, '#f2a8c8');
        const by = Math.round(p.h * 0.48), bh = Math.round(p.h * 0.36);
        p.ret(Math.round(p.w * 0.12), by, Math.round(p.w * 0.76), bh, '#16161c');
        for (let u = Math.round(p.w * 0.18); u < p.w * 0.82; u += 4) { p.ret(u, by, 2, 3, '#f0f0ea'); p.ret(u + 1, by + bh - 3, 2, 3, '#f0f0ea'); }
        p.ret(0, p.h - 2, p.w, 2, PEDRA_ESC);
      } } } });
  for (const dx of [-1.8, 1.8]) cubo(m, { nome: 'masc_presa_' + (dx > 0 ? 'dir' : 'esq'), grupo: g, de: S(dx - 0.4, -3.4, -1.8), ate: S(dx + 0.4, -1.6, -1.35), cor: '#f4f4ee', semBorda: true });
  cubo(m, { nome: 'masc_queixo', grupo: g, de: S(-2.8, -6.0, -1.2), ate: S(2.8, -4.6, 1.0), cor: PEDRA_ESC, pintar: T.cristal(PEDRA, PEDRA_CL, PEDRA_ESC) });
  for (const s of [1, -1]) cubo(m, { nome: 'masc_sobrancelha_' + (s > 0 ? 'dir' : 'esq'), grupo: g, de: S(s * 1.9 - 1.6, -0.2, -1.9), ate: S(s * 1.9 + 1.6, 0.8, -1.25), cor: CIANO,
    rot: [0, 0, -18 * s], origem: S(s * 1.9, 0.3, -1.6) });
  cubo(m, { nome: 'masc_torre_0', grupo: g, de: S(-2.6, 1.4, -1.0), ate: S(2.2, 3.6, 1.0), cor: PEDRA_CL, pintar: T.cristal(PEDRA, PEDRA_CL, PEDRA_ESC) });
  cubo(m, { nome: 'masc_torre_1', grupo: g, de: S(-2.0, 3.6, -0.8), ate: S(1.6, 6.0, 0.8), cor: PEDRA, pintar: T.cristal(PEDRA, PEDRA_CL, PEDRA_ESC) });
  cubo(m, { nome: 'masc_torre_2', grupo: g, de: S(-2.0, 6.0, -0.7), ate: S(-0.4, 7.8, 0.7), cor: PEDRA_CL, pintar: T.cristal(PEDRA_CL, BRILHO, PEDRA) });
  cubo(m, { nome: 'masc_torre_3', grupo: g, de: S(0.1, 6.0, -0.7), ate: S(1.6, 7.2, 0.7), cor: PEDRA_CL, pintar: T.cristal(PEDRA_CL, BRILHO, PEDRA) });
  for (const s of [1, -1]) cubo(m, { nome: 'masc_lasca_' + (s > 0 ? 'dir' : 'esq'), grupo: g, de: S(s > 0 ? 3.3 : -4.1, -3.0, -0.8), ate: S(s > 0 ? 4.1 : -3.3, 0.2, 0.8), cor: PEDRA_ESC, pintar: T.cristal(PEDRA, PEDRA_CL, PEDRA_ESC) });
}

// Mechas pretas de losangos saindo dos lados da réplica, abrindo para trás e para baixo.
function lados(m, g, S) {
  for (const s of [1]  /* só o lado de fora: o de dentro cobriria o rosto do Ogerpon */) {
    [[4.6, -0.6, 0.4, 1.3], [5.8, -1.8, 0.9, 1.1], [6.8, -3.0, 1.4, 0.9], [4.5, -2.6, 0.6, 1.0], [5.4, -4.0, 1.1, 0.8]].forEach(([dx, dy, dz, r], i) => {
      const c = S(s * dx, dy, dz), h = r * 2.2 / 2;
      cubo(m, { nome: `masc_mecha_${s > 0 ? 'dir' : 'esq'}_${i}`, grupo: g, de: [c[0] - h, c[1] - h, c[2] - 0.6], ate: [c[0] + h, c[1] + h, c[2] + 0.6], cor: PRETO,
        rot: [0, 0, 45], origem: c, faces: { north: { pintar: (p) => p.ret(1, 1, Math.max(1, p.w >> 2), Math.max(1, p.h >> 2), '#4a4a58') } } });
    });
  }
}

function montar() {
  return T.montarTera('ogerpon_cornerstone_tera', { semente: 1021, k: 1.5, C: [7.6, 25.6, -6.4], manga: { cor: '#34353d', faixa: '#7c7f8a', faixa_de: 3.6, faixa_ate: 5.6, borda: '#5a5c66' },
    mascara, lados, chifreY: 3.0, chifre: ['#dceef8', '#9fe0ff'] });
}
module.exports = { montar };
