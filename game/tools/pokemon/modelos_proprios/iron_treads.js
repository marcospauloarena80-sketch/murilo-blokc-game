'use strict';
// Iron Treads (#990) — paradoxo futuro de Donphan, robô: corpo em bola de metal cinza polido com placas
// curvas escuras; a esteira (tromba) é uma faixa larga que nasce no meio do rosto e faz um arco de frente
// para trás por cima da bola (como Donphan enrolado), com gomos pretos e painéis vermelhos pontilhados,
// gancho preto na ponta da frente e espeto atrás. Olhos vermelhos angulosos dos dois lados da faixa; presas
// cinza-claras saindo de baixo do rosto e curvando para cima; quatro patas em placas
// metálicas curvas com pés escuros.
// Referência: arte oficial #990 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A4 = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const METAL = '#a8aab4';
const METAL_CL = '#d2d4dc';
const METAL_ESC = '#5e6068';
const PRETO = '#26262c';
const PRETO_CL = '#3a3a42';
const VERMELHO = '#e8403e';
const VERMELHO_CL = '#ff8a7e';
const OLHO = '#e01c2a';

const painel = (p) => {
  p.preencher(PRETO);
  p.ret(1, 1, p.w - 2, p.h - 2, VERMELHO);
  for (let k = 0; k < 4; k++) p.px(1 + ((k * 7 + 3) % Math.max(1, p.w - 2)), 1 + ((k * 5 + 1) % Math.max(1, p.h - 2)), VERMELHO_CL);
};

// Rotação composta de cubos já criados (ordem do Blockbench: R = Rz·Ry·Rx): gira posição e orientação de
// cada cubo em torno de "piv" pela matriz T e regrava a rotação em ângulos de Euler.
const RAD = Math.PI / 180;
const rx = (g) => { const c = Math.cos(g * RAD), s = Math.sin(g * RAD); return [[1, 0, 0], [0, c, -s], [0, s, c]]; };
const ry = (g) => { const c = Math.cos(g * RAD), s = Math.sin(g * RAD); return [[c, 0, s], [0, 1, 0], [-s, 0, c]]; };
const rz = (g) => { const c = Math.cos(g * RAD), s = Math.sin(g * RAD); return [[c, -s, 0], [s, c, 0], [0, 0, 1]]; };
const mul = (A, B) => A.map((l) => [0, 1, 2].map((j) => l[0] * B[0][j] + l[1] * B[1][j] + l[2] * B[2][j]));
const aplica = (A, v) => A.map((l) => l[0] * v[0] + l[1] * v[1] + l[2] * v[2]);
function girar(cubos, piv, T) {
  for (const c of cubos) {
    const r = c.rotacao || [0, 0, 0];
    const o = c.origem || [0, 1, 2].map((e) => (c.from[e] + c.to[e]) / 2);
    const R = mul(T, mul(rz(r[2]), mul(ry(r[1]), rx(r[0]))));
    const o2 = aplica(T, o.map((v, e) => v - piv[e])).map((v, e) => v + piv[e]);
    const dl = o2.map((v, e) => v - o[e]);
    c.from = c.from.map((v, e) => v + dl[e]); c.to = c.to.map((v, e) => v + dl[e]); c.origem = o2;
    const b = Math.asin(Math.max(-1, Math.min(1, -R[2][0])));
    c.rotacao = [Math.atan2(R[2][1], R[2][2]) / RAD, b / RAD, Math.atan2(R[1][0], R[0][0]) / RAD];
  }
}

function montar() {
  const m = P.criar('iron_treads', { semente: 990 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 4, 0], 'raiz');
  grupo(m, 'cabeca', [0, 9, -6], 'corpo');
  grupo(m, 'esteira', [0, 10.4, 1], 'corpo');
  for (const n of ['fd', 'fe', 'td', 'te']) grupo(m, 'perna_' + n, [n[1] === 'd' ? 3.8 : -3.8, 5, n[0] === 'f' ? -3 : 5], 'corpo');

  // Corpo: bola de metal, mais clara em cima, com faixas escuras curvas.
  const bola = elipsoide(m, { nome: 'bola', grupo: 'corpo', centro: [0, 10.4, 1.0], raios: [7.4, 7.2, 8.2], chao: 3.4, passo: 0.9, cor: METAL_ESC, cor_topo: METAL_CL });
  F.pintarCubos(m, bola.cubos, (x, y, z, f) => (f !== 'up' && f !== 'down' && Math.abs(Math.hypot(x * 1.1, y - 9, z + 8) - 6.2) < 0.4 ? PRETO_CL : null));

  // Rosto na frente da bola, emoldurado pelo arco da esteira: dois olhos vermelhos angulosos (zangados)
  // em órbitas escuras e as placas escuras curvas da "tromba" no meio.
  const zf = P.frente(bola, 0, 10.0) - 0.2;
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-5.2, 5.0, zf - 0.3], ate: [5.2, 13.6, zf + 1.6], cor: METAL, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => {
      P.degrade(p, METAL_CL, METAL);
    } } } });

  // Olhos: placas próprias na superfície da bola, fora da faixa, viradas para a frente-fora, com órbita
  // preta e olho vermelho anguloso (cenho franzido) — legíveis de frente.
  for (const s of [1, -1]) {
    const x = 3.9 * s, y = 8.4, z = P.frente(bola, x, y) - 0.6;
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [x - 2.4, y - 1.9, z - 0.8], ate: [x + 2.4, y + 1.9, z + 0.8], cor: PRETO, escala: 8, semBorda: true, ruido: 0,
      rot: [0, -24 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => {
        p.preencher(PRETO);
        // losango vermelho achatado, mais baixo do lado de dentro (u cresce para −X na face north)
        for (let u = 2; u < p.w - 2; u++) { const t = (u - p.w / 2) / (p.w / 2 - 2), h = Math.round((p.h * 0.55) * (1 - Math.abs(t))) + 2;
          const dy = Math.round(-t * s * p.h * 0.12); p.ret(u, Math.round(p.h / 2 - h / 2 + dy), 1, h, OLHO); }
        p.ret(Math.round(p.w / 2 - 1), Math.round(p.h / 2 - 1), 3, 2, '#ff9a8a');
      } } } });
  }

  // Esteira (a "tromba" que corre por cima do corpo, como Donphan): faixa larga em arco no plano YZ que
  // nasce na frente, logo acima do rosto, passa por cima da bola e desce até atrás-embaixo. Três tiras: a
  // do meio e duas giradas em torno do eixo frente-trás, para a esteira cobrir o dorso e os lados.
  const CY = 10.4, CZ = 1.0, RY = 9.0, RZ = 10.2, ESP = 2.2;
  const ang = []; for (let a = -8; a <= 236; a += 14.8) ang.push(a);
  const ptA = (a) => [CY + Math.sin(a * Math.PI / 180) * RY, CZ - Math.cos(a * Math.PI / 180) * RZ];
  // (as tiras dos lados não descem até as pontas: senão cruzam com a do meio na frente e atrás)
  const faixa = (pref, W, frisos = true, a0 = -90, a1 = 300) => {
    const n0 = m.cubos.length;
    for (let i = 0; i < ang.length - 1; i++) {
      if (ang[i] < a0 || ang[i + 1] > a1) continue;
      const [y0, z0] = ptA(ang[i]), [y1, z1] = ptA(ang[i + 1]);
      const dy = y1 - y0, dz = z1 - z0, L = Math.hypot(dy, dz);
      const ny = (y0 + y1) / 2 - CY, nz = (z0 + z1) / 2 - CZ, nL = Math.hypot(ny, nz);
      const cy = (y0 + y1) / 2 - ny / nL * ESP / 2, cz = (z0 + z1) / 2 - nz / nL * ESP / 2;
      cubo(m, { nome: pref + '_' + i, grupo: 'esteira', de: [-W, cy - L / 2 - 0.25, cz - ESP / 2], ate: [W, cy + L / 2 + 0.25, cz + ESP / 2], cor: PRETO,
        rot: [Math.atan2(dz, dy) * 180 / Math.PI, 0, 0], origem: [0, cy, cz], escala: 2,
        faces: { north: { pintar: painel }, south: { pintar: painel }, east: { cor: PRETO_CL }, west: { cor: PRETO_CL } } });
    }
    for (let i = 1; frisos && i < ang.length - 1; i += 2) {
      const [y, z] = ptA(ang[i]);
      cubo(m, { nome: pref + '_friso_' + i, grupo: 'esteira', de: [-W - 0.2, y - 0.45, z - 0.5], ate: [W + 0.2, y + 0.45, z + 0.3], cor: PRETO,
        rot: [ang[i] - 90, 0, 0], origem: [0, y, z] });
    }
    return m.cubos.slice(n0);
  };
  faixa('esteira', 4.4);
  girar(faixa('esteira_d', 3.4, false, 20, 215), [0, CY, CZ], rz(-58));
  girar(faixa('esteira_e', 3.4, false, 20, 215), [0, CY, CZ], rz(58));
  // pontas das duas extremidades: gancho preto curto na frente e chifre preto longo atrás, para cima-trás
  { const [yf, zf2] = ptA(-8), [yt, zt] = ptA(214);
    A4.ponta(m, { nome: 'gancho_frente', grupo: 'esteira', a: [0, yf + 0.4, zf2 - 0.2], b: [0, yf - 2.4, zf2 - 1.6], r0: 2.0, r1: 0.4, n: 3, cor: PRETO, curva: [0, 0, 1.0] });
    A4.ponta(m, { nome: 'espeto_tras', grupo: 'esteira', a: [0, yt + 3.2, zt - 1.0], b: [0, yt + 5.4, zt + 8.4], r0: 2.0, r1: 0.3, n: 4, cor: PRETO, curva: [0, -1.2, 0] }); }

  // Presas longas escuras saindo de baixo do rosto, curvando para a frente e para cima.
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    A4.ponta(m, { nome: 'presa_frente_' + n, grupo: 'cabeca', a: [s * 3.2, 5.6, zf + 0.4], b: [s * 5.6, 9.6, zf - 9.4], r0: 3.0, r1: 0.8, n: 5, cor: (i) => (i < 2 ? METAL_ESC : PRETO_CL), curva: [0, -4.2, 0] });
  }

  // Quatro patas: placas metálicas curvas (arco para fora) com pé escuro de dedos.
  for (const n of ['fd', 'fe', 'td', 'te']) {
    const s = n[1] === 'd' ? 1 : -1, z = n[0] === 'f' ? -3.4 : 5.0, g = 'perna_' + n;
    A4.tubo(m, { nome: 'pata_' + n, grupo: g, esp: 1.1, cor: (i) => (i ? METAL : METAL_CL), pts: [[s * 4.0, 6.8, z, 2.8], [s * 5.6, 4.6, z - 0.4, 2.6], [s * 5.4, 2.2, z - 0.8, 2.4]] });
    cubo(m, { nome: 'pe_' + n, grupo: g, de: [s * 5.2 - 1.8, 0, z - 2.8], ate: [s * 5.2 + 1.8, 2.0, z + 1.2], cor: METAL_ESC,
      faces: { north: { pintar: (p) => { p.linhaV(Math.round(p.w / 3), 0, p.h - 1, PRETO); p.linhaV(Math.round(p.w * 2 / 3), 0, p.h - 1, PRETO); } } } });
  }

  // rebaixa o corpo: pernas curtas, bola quase no chão como na arte
  for (const c of m.cubos) {
    if (/^(pata|pe)_/.test(c.nome)) continue;
    c.from = [c.from[0], c.from[1] - 2.4, c.from[2]]; c.to = [c.to[0], c.to[1] - 2.4, c.to[2]];
    if (c.origem) c.origem = [c.origem[0], c.origem[1] - 2.4, c.origem[2]];
  }
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca',
    pernas: [['perna_fd', 1], ['perna_fe', -1], ['perna_td', -1], ['perna_te', 1]], andar: 'pernas', passo: 20,
  });
  return m;
}
module.exports = { montar };
