'use strict';
// Zamazenta (#889) Escudo Coroado — LOBO robusto (pernas curtas e fortes, tronco longo arredondado), não
// cavalo: pernas cinza-lavanda com botas azuis espetadas e cascos pretos; pelagem vermelha no peito e
// flancos; dois grandes escudos dourados CURVOS nos ombros, em forma de folha/chama que sobe para trás até
// uma ponta alta, pintados com chamas vermelhas; elmo dourado em escudo sobre a TESTA (não cobre o rosto),
// com marca azul na fronte, protetores laterais nas faces e dois chifres altos; focinho de lobo cinza com
// marcas azuis, olhos amarelos de máscara preta aparecendo abaixo do elmo; juba azul grande e espetada
// descendo da nuca pelas costas; cauda azul longa.
// Feito à parte de zamazenta.js (forma base aprovada, que não é alterada). Referência: arte oficial (só olhada).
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

const VERMELHO = '#c8343e';
const VERMELHO_ESC = '#8e2030';
const AZUL = '#2f4fa8';
const AZUL_ESC = '#1f347a';
const AZUL_CL = '#4a6ccc';
const CINZA = '#c8c8da';
const CINZA_ESC = '#9294aa';
const PRETO = '#26262e';
const AMARELO = '#e8c23a';
const OURO = '#ecd27a';
const OURO_ESC = '#c8a648';
const CHAMA = '#c43040';

// Superfície curva rasterizada em faixas horizontais (plano YZ deformado): para cada faixa de altura h e
// trecho de até `max` em z, se dentro(z, y), põe um cubo fino centrado em x(z, y), com cor cor(z, y).
function casca(m, o) {
  const h = o.h || 0.8, st = o.passo || 0.25, max = o.max || 1.6, E = (o.esp || 0.8) / 2;
  const [za, zb, ya, yb] = o.ext;
  let n = 0;
  for (let y = ya; y < yb; y += h) {
    const yc = y + h / 2;
    let ini = null, corI = null;
    const fecha = (z1) => {
      const zc = (ini + z1) / 2, x = o.x(zc, yc);
      cubo(m, { nome: `${o.nome}_${n++}`, grupo: o.grupo, de: [x - E, y, ini], ate: [x + E, y + h, z1], cor: corI, semBorda: true, ruido: 0.01, escala: o.escala || 3 });
      ini = null;
    };
    for (let z = za; z <= zb + st; z += st) {
      const ok = z <= zb && o.dentro(z + st / 2, yc);
      const c = ok ? o.cor(z + st / 2, yc) : null;
      if (ini != null && (!ok || c !== corI || z - ini >= max)) fecha(z);
      if (ok && ini == null) { ini = z; corI = c; }
    }
  }
}

// Mesma ideia em faixas ao longo de x (superfície virada para a frente): z = o.z(x, y).
function cascaFrente(m, o) {
  const h = o.h || 0.7, st = o.passo || 0.25, max = o.max || 1.4, E = (o.esp || 0.8) / 2;
  const [xa, xb, ya, yb] = o.ext;
  let n = 0;
  for (let y = ya; y < yb; y += h) {
    const yc = y + h / 2;
    let ini = null, corI = null;
    const fecha = (x1) => { const z = o.z((ini + x1) / 2, yc); cubo(m, { nome: `${o.nome}_${n++}`, grupo: o.grupo, de: [ini, y, z - E], ate: [x1, y + h, z + E], cor: corI, semBorda: true, ruido: 0.01, escala: o.escala || 3 }); ini = null; };
    for (let x = xa; x <= xb + st; x += st) {
      const ok = x <= xb && o.dentro(x + st / 2, yc);
      const c = ok ? o.cor(x + st / 2, yc) : null;
      if (ini != null && (!ok || c !== corI || x - ini >= max)) fecha(x);
      if (ok && ini == null) { ini = x; corI = c; }
    }
  }
}
// Manchas vermelhas curvas (lente afinando nas pontas) ao longo de uma curva u = c(t), t em [t0, t1].
const mancha = (t, u, t0, t1, c, larg) => t > t0 && t < t1 && Math.abs(u - c(t)) < larg * Math.sin(Math.PI * (t - t0) / (t1 - t0));

function montar() {
  const m = P.criar('zamazenta_crowned', { semente: 8891 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 0], 'raiz');
  grupo(m, 'cabeca', [0, 19, -9], 'corpo');
  grupo(m, 'cauda', [0, 16, 9.5], 'corpo');
  const pernas = [['pd_dir', 3.4, -6.0], ['pd_esq', -3.4, -6.0], ['pt_dir', 3.4, 6.2], ['pt_esq', -3.4, 6.2]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 11, z], 'raiz');

  // Tronco longo e arredondado: vermelho em cima, ventre cinza.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 15.4, 0.6], raios: [5.0, 4.6, 9.6], passo: 1.0, cor: VERMELHO_ESC, cor_topo: VERMELHO, escala: 2 });
  elipsoide(m, { nome: 'ventre', grupo: 'corpo', centro: [0, 12.6, 0.6], raios: [3.8, 2.4, 8.0], passo: 1.0, cor: CINZA_ESC, cor_topo: CINZA });
  // peito vermelho saliente, com pontas de pelo pendendo à frente das patas dianteiras
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 16.6, -7.6], raios: [4.4, 4.8, 3.6], passo: 1.0, cor: VERMELHO_ESC, cor_topo: VERMELHO });
  [[-2.4, 0], [0, 1], [2.4, 0]].forEach(([x, k], i) =>
    ponta(m, { nome: 'peito_ponta_' + i, grupo: 'corpo', a: [x, 14.4, -9.4 + k * 0.4], b: [x * 1.2, 9.8 + k * 0.8, -10.6], r0: 2.4, r1: 0.4, n: 2, esp: 0.7, cor: i % 2 ? VERMELHO_ESC : VERMELHO }));
  // tufos vermelhos pendendo dos flancos
  for (const s of [1, -1]) [[0.5, 0.0], [4.0, 0.3], [7.4, 0.6]].forEach(([z, d], i) =>
    ponta(m, { nome: `tufo_${s > 0 ? 'd' : 'e'}${i}`, grupo: 'corpo', a: [s * 4.4, 15.6, z], b: [s * (5.4 + d), 10.6 + (i % 2) * 1.2, z + 1.2], r0: 2.6, r1: 0.5, n: 2, esp: 0.6, cor: i % 2 ? VERMELHO : VERMELHO_ESC }));

  // Pernas curtas e fortes, cinza-lavanda, botas azuis espetadas e cascos pretos.
  for (const [g, x, z] of pernas) {
    const tras = z > 0;
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 10.4, z + (tras ? 0.4 : 0)], raios: [2.3, 3.4, 2.7], passo: 1.0, cor: tras ? VERMELHO_ESC : CINZA, cor_topo: tras ? VERMELHO : CINZA });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.4, 3.2, z - 1.4 + (tras ? 0.8 : 0)], ate: [x + 1.4, 8.2, z + 1.4 + (tras ? 0.8 : 0)], cor: CINZA, rot: [tras ? 10 : -4, 0, 0], origem: [x, 7.8, z] });
    cubo(m, { nome: g + '_bota', grupo: g, de: [x - 1.9, 0.8, z - 2.2], ate: [x + 1.9, 4.4, z + 1.8], cor: AZUL, escala: 3,
      faces: { north: { pintar: (p) => p.ret(0, 0, p.w, 1, AZUL_CL) } } });
    ponta(m, { nome: g + '_bota_esp', grupo: g, a: [x, 3.6, z + 1.2], b: [x, 6.4, z + 3.2], r0: 2.4, r1: 0.4, n: 2, esp: 0.6, cor: AZUL });
    ponta(m, { nome: g + '_bota_esp2', grupo: g, a: [x + (x > 0 ? 1 : -1) * 1.2, 3.6, z - 0.4], b: [x + (x > 0 ? 1 : -1) * 2.8, 5.8, z - 0.2], r0: 1.6, r1: 0.3, n: 2, esp: 0.6, cor: AZUL_ESC });
    cubo(m, { nome: g + '_casco', grupo: g, de: [x - 1.7, 0, z - 2.6], ate: [x + 1.7, 1.0, z + 1.4], cor: PRETO });
  }

  // Escudos dos ombros: folha/chama curva dourada que cobre ombro e flanco dianteiro e sobe para trás até
  // uma ponta alta; chamas vermelhas pintadas ao longo; abaulada para fora no meio.
  const ZF = -9.4, ZB = 9.0;
  const folha = (z) => { const t = (z - ZF) / (ZB - ZF); return { t, yc: 13.4 + t * 16.0, hh: 6.6 * Math.pow(Math.max(0, 1 - t), 0.75) * Math.sqrt(Math.min(1, (t + 0.04) / 0.22)) }; };
  for (const s of [1, -1]) {
    casca(m, { nome: 'escudo_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', ext: [ZF, ZB, 6, 31], h: 0.7, max: 1.4, esp: 1.0,
      dentro: (z, y) => { const f = folha(z); return f.t >= 0 && f.t <= 1 && Math.abs(y - f.yc) < f.hh; },
      x: (z, y) => { const f = folha(z), u = (y - f.yc) / Math.max(0.3, f.hh); return s * (5.6 + 1.6 * (1 - u * u)); },
      cor: (z, y) => {
        const f = folha(z), u = (y - f.yc) / Math.max(0.3, f.hh);
        if (Math.abs(u) > 0.88) return OURO_ESC;
        return mancha(f.t, u, 0.12, 0.8, (t) => 0.42 - 0.9 * (t - 0.4) ** 2, 0.24) || mancha(f.t, u, 0.32, 0.97, (t) => -0.3 + 0.35 * Math.sin(t * 4), 0.22) || mancha(f.t, u, 0.02, 0.36, (t) => -0.35 - t * 0.4, 0.2) ? CHAMA : OURO;
      } });
  }

  // Escudo frontal grande e curvo sobre o peito (une os dois escudos dos ombros), manchas vermelhas curvas.
  const WF = (y) => (y < 10.4 ? 6.8 * Math.pow(Math.max(0, (y - 5.4) / 5.0), 0.8) : (y > 15.0 ? 6.8 * Math.sqrt(Math.max(0, 1 - ((y - 15.0) / 2.6) ** 2)) : 6.8));
  cascaFrente(m, { nome: 'escudo_frente', grupo: 'corpo', ext: [-7, 7, 5.4, 21.0], h: 0.6, max: 1.4, esp: 1.1,
    dentro: (x, y) => Math.abs(x) < WF(y), z: (x, y) => -13.4 + 0.13 * x * x + 0.04 * (y - 13) ** 2,
    cor: (x, y) => {
      if (Math.abs(x) > WF(y) - 0.7) return OURO_ESC;
      const ax = Math.abs(x), dentro1 = Math.hypot(ax - 2.8, y - 13.0) < 4.0 && Math.hypot(ax - 1.4, y - 14.4) > 3.4;
      const gota = Math.hypot((ax - 4.6) / 1.0, (y - 15.2) / 1.6) < 1;
      return dentro1 || gota || (ax < 0.8 && y > 8.0 && y < 12.0) ? CHAMA : OURO;
    } });

  // Juba azul grande e espetada: da nuca pelas costas, entre os escudos.
  elipsoide(m, { nome: 'juba_massa', grupo: 'corpo', centro: [0, 21.0, -1.0], raios: [3.4, 3.0, 7.4], passo: 1.0, cor: AZUL_ESC, cor_topo: AZUL });
  elipsoide(m, { nome: 'juba_crista', grupo: 'corpo', centro: [0, 24.4, -0.4], raios: [2.6, 3.2, 6.4], passo: 1.0, cor: AZUL, cor_topo: AZUL_CL });
  [[0, 21.6, -7.4, 0, 30.6, -1.0, 4.6], [2.0, 21.0, -6.4, 3.6, 29.0, 0.6, 3.8], [-2.0, 21.0, -6.4, -3.6, 29.0, 0.6, 3.8],
    [0, 19.6, -3.0, 0, 27.6, 4.6, 4.4], [2.0, 19.0, -1.0, 3.4, 25.6, 6.0, 3.6], [-2.0, 19.0, -1.0, -3.4, 25.6, 6.0, 3.6],
    [0, 18.6, 2.0, 0, 23.6, 9.4, 4.0], [1.8, 18.0, 4.0, 3.0, 21.0, 10.6, 3.0], [-1.8, 18.0, 4.0, -3.0, 21.0, 10.6, 3.0]].forEach(([ax, ay, az, bx, by, bz, r], i) =>
    ponta(m, { nome: 'juba_' + i, grupo: 'corpo', a: [ax, ay, az], b: [bx * 1.3, ay + (by - ay) * 0.7, bz + 3.0], curva: [0, 2.0, 0], r0: r * 1.4, r1: 0.5, n: 3, esp: 0.55, cor: (j) => (j < 1 ? AZUL_ESC : (i % 2 ? AZUL_CL : AZUL)) }));

  // Cabeça de lobo: crânio vermelho, focinho cinza saliente com marcas azuis, olhos amarelos.
  const cab = elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 21.0, -11.0], raios: [3.8, 3.6, 4.0], passo: 0.9, cor: VERMELHO });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.7, 18.4, -17.4], ate: [1.7, 21.0, -12.6], cor: CINZA, rot: [6, 0, 0], origem: [0, 20, -13], escala: 4,
    faces: { up: { pintar: (p) => { p.ret(Math.round(p.w * 0.25), 0, Math.round(p.w * 0.5), Math.round(p.h * 0.8), AZUL); } },
      north: { pintar: (p) => { p.ret(Math.round(p.w * 0.25), 0, Math.round(p.w * 0.5), Math.round(p.h * 0.35), PRETO); } } } });
  cubo(m, { nome: 'mandibula', grupo: 'cabeca', de: [-1.5, 17.4, -16.0], ate: [1.5, 18.6, -12.6], cor: CINZA, rot: [6, 0, 0], origem: [0, 20, -13] });
  for (const s of [1, -1]) ponta(m, { nome: 'bochecha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.2, 19.2, -12.6], b: [s * 3.6, 17.8, -11.2], r0: 1.8, r1: 0.4, n: 2, esp: 0.6, cor: CINZA });
  const zo = P.frente(cab, 2.0, 21.2);
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 2.0 - 1.1, 20.6, zo - 0.6], ate: [s * 2.0 + 1.1, 21.8, zo + 0.4], cor: PRETO, rot: [0, -28 * s, 0], origem: [s * 2.0, 21.2, zo],
    faces: { north: { pintar: (p) => { p.preencher(PRETO); P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.3, p.h * 0.4, AMARELO); p.px(Math.round(p.w / 2), Math.round(p.h * 0.55), PRETO); } } } });

  // Elmo em escudo sobre a testa (acima dos olhos), ponta descendo pela cana do nariz; marca azul na fronte.
  const zt = P.frente(cab, 0, 23.4) - 0.6;
  for (let y = 21.6; y < 27.6; y += 0.5) {
    const w = y < 22.6 ? 0.6 : Math.min(4.4, 0.9 + (y - 22.6) * 0.9), yc = y + 0.25;
    const azul = yc > 23.0 && yc < 25.0 && w > 1.0;
    cubo(m, { nome: 'elmo_f_' + Math.round(y * 2), grupo: 'cabeca', de: [-w, y, zt - 0.8 + (27.6 - y) * 0.12], ate: [w, y + 0.5, zt + 1.4], cor: OURO, semBorda: true, escala: 4,
      faces: { north: { pintar: (p) => { const b = Math.max(2, Math.round(p.w * 0.16)); p.ret(b, 0, p.w - 2 * b, p.h, VERMELHO); if (azul) p.ret(Math.round(p.w * 0.22), 0, Math.round(p.w * 0.56), p.h, AZUL); } } } });
  }
  // protetores laterais das faces (folhas douradas com chama, varrendo para trás)
  for (const s of [1, -1]) casca(m, { nome: 'elmo_lado_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', ext: [-14.6, -6.0, 18.4, 27.0], h: 0.5, max: 1.2, esp: 0.6, escala: 4,
    dentro: (z, y) => { const t = (z + 14.6) / 8.6, yc = 21.4 + t * 3.6, hh = 3.0 * Math.sqrt(Math.max(0, 1 - t)) * Math.min(1, (t + 0.1) / 0.3); return Math.abs(y - yc) < hh; },
    x: (z) => s * (3.5 + (z + 14.6) * 0.12), cor: (z, y) => { const t = (z + 14.6) / 8.6, yc = 21.4 + t * 3.6; return Math.abs(y - yc - 0.4) < 0.5 ? CHAMA : OURO; } });
  // chifres altos do elmo e a ponta central menor
  // orelhas do elmo: lâminas douradas largas e pontudas, abertas para os lados, com miolo vermelho
  for (const s of [1, -1]) {
    ponta(m, { nome: 'elmo_orelha_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', a: [s * 2.4, 26.0, -11.6], b: [s * 4.6, 32.6, -10.2], r0: 3.6, r1: 0.3, n: 3, esp: 0.4, cor: OURO });
    ponta(m, { nome: 'elmo_orelha_miolo_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', a: [s * 2.5, 26.6, -12.4], b: [s * 4.0, 30.6, -11.2], r0: 1.6, r1: 0.2, n: 2, esp: 0.4, cor: VERMELHO });
  }

  // A cabeça fica um pouco mais alta e à frente, acima do escudo frontal.
  const K = 1.35, C0 = [0, 19.0, -11.0];
  for (const c of m.cubos) if (c.grupo === 'cabeca') for (const v of [c.from, c.to, c.origem]) if (v) { for (let k = 0; k < 3; k++) v[k] = C0[k] + (v[k] - C0[k]) * K; v[1] += 2.6; v[2] -= 2.6; }
  for (const g of m.grupos) if (g.nome === 'cabeca') { g.origem[1] += 2.6; g.origem[2] -= 2.6; }

  // Cauda azul longa caindo para trás e para baixo, em mechas.
  for (const [dx, k] of [[0, 0], [1.2, 1], [-1.2, 1]]) tubo(m, { nome: 'cauda_' + (k ? (dx > 0 ? 'd' : 'e') : 'c'), grupo: 'cauda', esp: 0.6, cor: k ? AZUL_ESC : AZUL,
    pts: [[dx * 0.5, 16.6, 9.2, 2.8], [dx, 15.6, 12.6, 3.2], [dx * 1.3, 11.6, 15.0, 2.6], [dx * 1.5, 6.6 + k, 16.0, 0.6]] });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 24,
  });
  return m;
}
module.exports = { montar };
