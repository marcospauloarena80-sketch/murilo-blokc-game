'use strict';
// Ogerpon (#1017) Máscara Nascente — forma Terastal (Tera Água). A PokeAPI não tem arte desta forma
// (refs/ogerpon_wellspring_tera*.png mostram a máscara comum); aparência tirada da descrição pública
// (Bulbapedia, Biology de Ogerpon): a energia Terastal forma uma RÉPLICA GIGANTE da máscara que flutua na
// frente do Ogerpon como escudo (de frente esconde quase tudo menos as pernas), com dois chifres de
// cristal irregulares na testa, ondas de água saindo por trás dos lados da máscara, o símbolo Terastal
// numa lágrima e a boca mais aberta. Adaptação para o jogo (revisão D5 r3): réplica menor que a da descrição, presa à mão direita e deslocada para o lado, para o Ogerpon continuar visível. Aqui: corpo comum (lib/ogerpon_base.js via lib/d_ogerpon_tera.js) com
// mangas azuis, e a réplica em cristal azul facetado: gota/capuz azul com lóbulos claros e ponta curvada,
// placa branca do rosto com olhos fechados em arco, lágrimas de cristal (uma com o símbolo Terastal),
// bochechas rosadas e boca aberta; chifres de cristal azul-gelo; ondas azul/branco curvando para trás.
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const T = require('./lib/d_ogerpon_tera');
const { elipsoide } = P;

const AZUL = '#3a8ae0';
const AZUL_ESC = '#2560b0';
const AZUL_CL = '#8cd2f6';
const BRANCO = '#f8faff';
const ESPUMA = '#e6f6ff';

function mascara(m, g, S, C, k) {
  const c = S(0, 0, 0.2);
  const rx = 3.6 * k, ry = 4.4 * k, rostoC = [c[0], c[1] - 1.4 * k];
  const noRosto = (px, py) => Math.hypot((px - rostoC[0]) / (3.0 * k), (py - rostoC[1]) / (3.2 * k)) < 1;
  const gota = elipsoide(m, { nome: 'masc_gota', grupo: g, centro: c, raios: [rx, ry, 2.4 * k], passo: 0.5, cor: AZUL_ESC, cor_topo: AZUL, escala: 3,
    mundo: (px, py, pz) => {
      // rosto branco grande na frente (metade de baixo da gota), com facetas de cristal sutis
      if (pz < c[2] - 0.6 && noRosto(px, py)) return (((px + py + 60) % 3.0) < 0.25) ? '#dcecfa' : BRANCO;
      if (Math.abs(px - c[0]) < 0.4 && py > c[1] && pz < c[2]) return AZUL_ESC;
      const a = Math.floor((px + py + 60) / 2.2), b = Math.floor((px - py + 60) / 2.2);
      if (((px + py + 60) % 2.2) < 0.22 || ((px - py + 60) % 2.2) < 0.22) return '#e4f4ff';
      return (a + b) % 3 === 0 ? AZUL_CL : ((a + b) % 3 === 1 ? AZUL : null);
    } });
  A.ponta(m, { nome: 'masc_ponta', grupo: g, a: S(0, 3.6, 0.2), b: S(-1.2, 6.6, 0.6), r0: 2.0 * k, r1: 0.4 * k, n: 3, curva: [-0.8 * k, 0, 0], cor: AZUL });
  for (const s of [1, -1]) elipsoide(m, { nome: 'masc_lobulo_' + (s > 0 ? 'dir' : 'esq'), grupo: g, centro: S(s * 3.3, -2.0, 0.6), raios: [1.4 * k, 2.6 * k, 1.6 * k], passo: 0.6, cor: AZUL_CL, cor_topo: '#c4ecff' });
  // traços do rosto em cubos finos encostados na superfície: olhos fechados em arco, lágrimas de cristal,
  // bochechas, boca aberta e o símbolo Terastal na lágrima esquerda.
  const zEm = (x, y) => P.frente(gota, x, y);
  for (const sx of [1, -1]) {
    const ex = c[0] + sx * 1.3 * k, ey = c[1] - 0.6 * k;
    for (let u = -2; u <= 2; u++) {
      const x = ex + u * 0.35 * k, y = ey - Math.abs(u) * 0.18 * k * 0 + (u * u) * 0.06 * k, z = zEm(x, y);
      P.cubo(m, { nome: `masc_olho_${sx > 0 ? 'dir' : 'esq'}_${u + 2}`, grupo: g, de: [x - 0.2 * k, y - 0.1 * k, z - 0.25], ate: [x + 0.2 * k, y + 0.1 * k, z + 0.6], cor: '#22223a', semBorda: true, ruido: 0 });
    }
    const tx = ex, ty = ey - 1.0 * k, tz = zEm(tx, ty);
    P.cubo(m, { nome: 'masc_lagrima_' + (sx > 0 ? 'dir' : 'esq'), grupo: g, de: [tx - 0.35 * k, ty - 0.35 * k, tz - 0.4], ate: [tx + 0.35 * k, ty + 0.35 * k, tz + 0.6], cor: '#8fd6ff', rot: [0, 0, 45], origem: [tx, ty, tz], escala: 6,
      faces: { north: { pintar: (p) => { p.ret(0, 0, p.w, p.h, '#8fd6ff'); if (sx < 0) T.simboloTera(p, p.w / 2, p.h / 2, p.w * 0.3, '#3a8ae0'); else p.ret(1, 1, 2, 2, '#ffffff'); } } } });
    const bx = c[0] + sx * 2.1 * k, by = c[1] - 1.9 * k, bz = zEm(bx, by);
    P.cubo(m, { nome: 'masc_bochecha_' + (sx > 0 ? 'dir' : 'esq'), grupo: g, de: [bx - 0.4 * k, by - 0.25 * k, bz - 0.2], ate: [bx + 0.4 * k, by + 0.25 * k, bz + 0.4], cor: '#f4b4cc', semBorda: true, ruido: 0 });
  }
  const mx = c[0], my = c[1] - 2.7 * k, mz = zEm(mx, my);
  P.cubo(m, { nome: 'masc_boca', grupo: g, de: [mx - 0.5 * k, my - 0.4 * k, mz - 0.3], ate: [mx + 0.5 * k, my + 0.3 * k, mz + 0.5], cor: '#2a2034', escala: 6,
    faces: { north: { pintar: (p) => { p.ret(0, 0, p.w, p.h, '#2a2034'); p.ret(1, Math.round(p.h * 0.55), p.w - 2, Math.max(1, Math.round(p.h * 0.35)), '#e06a8a'); } } } });
}

// Ondas de água saindo por trás dos lados da réplica, curvando para fora/trás e enrolando na ponta.
function lados(m, g, S) {
  for (const s of [1]  /* só o lado de fora: o de dentro cobriria o rosto do Ogerpon */) {
    const lado = s > 0 ? 'dir' : 'esq';
    A.tubo(m, { nome: 'onda_a_' + lado, grupo: g, esp: 0.7, cor: (i) => (i < 2 ? AZUL : AZUL_CL), pts: [S(s * 3.4, 0.6, 1.0).concat(2.4), S(s * 5.2, 1.6, 1.6).concat(2.0), S(s * 6.6, 1.0, 2.2).concat(1.6), S(s * 7.0, -0.4, 2.4).concat(1.2), S(s * 6.4, -1.0, 2.4).concat(0.8)] });
    A.tubo(m, { nome: 'onda_b_' + lado, grupo: g, esp: 0.7, cor: (i) => (i < 1 ? AZUL_CL : ESPUMA), pts: [S(s * 3.6, -2.6, 1.0).concat(2.0), S(s * 5.4, -2.2, 1.6).concat(1.6), S(s * 6.4, -3.0, 2.0).concat(1.2), S(s * 6.0, -3.8, 2.0).concat(0.8)] });
  }
}

function montar() {
  return T.montarTera('ogerpon_wellspring_tera', { semente: 1023, k: 1.8, C: [9.4, 25.6, -7.2], manga: { cor: '#2a70c4', faixa: '#7cc8f0', faixa_de: 4.6, faixa_ate: 7.4 },
    mascara, lados, chifreY: 2.4, chifreR: 2.0, chifre: ['#8fe0ff', '#d4f6ff'] });
}
module.exports = { montar };
