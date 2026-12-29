'use strict';
// Zamazenta (#889), Guerreiro Heroico (forma base) — lobo robusto: pelagem vermelha desgrenhada nas costas,
// ombros e peito (tufos pontudos descendo), ventre e pernas cinza-claros com "botas" azuis de bordas
// espetadas e cascos pretos; cabeça vermelha de focinho cinza com marcas azuis no nariz e olhos amarelos
// com máscara preta; orelhas vermelhas pontudas; a grande crista azul que sai do alto da cabeça e faz um
// arco para trás; cauda azul longa e caída; cicatrizes brancas em X nos flancos.
// montar({ coroado: true, nome }) = Espada Coroada/Escudo Coroado: elmo e escudos dourados com chamas
// vermelhas (ver zamazenta_crowned.js). Referência: arte oficial #889 (só olhada).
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
const VERMELHO_CL = '#e0606a';
const AZUL = '#2f4fa8';
const AZUL_ESC = '#1f347a';
const AZUL_CL = '#4a6ccc';
const CINZA = '#c4c8d6';
const CINZA_ESC = '#8c90a4';
const PRETO = '#26262e';
const BRANCO = '#f4f2f6';
const AMARELO = '#e8c23a';
const OURO = '#ecd27a';
const OURO_ESC = '#c8a648';

// Cicatrizes brancas em X nos flancos (coordenadas de mundo).
function cicatriz(x, y, z) {
  if (Math.abs(x) < 3.5) return null;
  for (const [z0, y0] of [[2.5, 19.5], [-2.0, 17.8]]) {
    const dz = z - z0, dy = y - y0;
    if (Math.abs(dz) < 2.4 && Math.abs(dy) < 2.4 && (Math.abs(dz - dy) < 0.55 || Math.abs(dz + dy) < 0.55)) return BRANCO;
  }
  return null;
}

function montar(o = {}) {
  const coroado = !!o.coroado;
  const m = P.criar(o.nome || 'zamazenta', { semente: coroado ? 8891 : 889 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'cabeca', [0, 22, -9], 'corpo');
  grupo(m, 'cauda', [0, 18, 9.5], 'corpo');
  const pernas = [['pd_dir', 3.6, -6.0], ['pd_esq', -3.6, -6.0], ['pt_dir', 3.6, 6.4], ['pt_esq', -3.6, 6.4]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 13, z], 'raiz');

  // Tronco: vermelho desgrenhado em cima, ventre cinza.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17.6, 0.6], raios: [4.8, 4.4, 9.8], passo: 1.0, cor: VERMELHO_ESC, cor_topo: VERMELHO, escala: 2, mundo: coroado ? null : cicatriz });
  elipsoide(m, { nome: 'ventre', grupo: 'corpo', centro: [0, 14.8, 0.6], raios: [3.6, 2.4, 8.4], passo: 1.0, cor: CINZA_ESC, cor_topo: CINZA });
  // tufos vermelhos pontudos pendendo dos flancos e do peito (pelo desgrenhado)
  for (const s of [1, -1]) [[-6.5, 1.0], [-3.0, 0.4], [0.5, 0.0], [4.0, 0.3], [7.2, 0.6]].forEach(([z, d], i) =>
    ponta(m, { nome: `tufo_${s > 0 ? 'd' : 'e'}${i}`, grupo: 'corpo', a: [s * 4.2, 18.0, z], b: [s * (5.4 + d), 12.6 + (i % 2) * 1.2, z + 1.2], r0: 2.6, r1: 0.5, n: 2, esp: 0.6, cor: i % 2 ? VERMELHO : VERMELHO_ESC }));
  // peito: juba vermelha caindo em pontas na frente das patas dianteiras
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 19.0, -7.4], raios: [4.4, 4.6, 3.4], passo: 1.0, cor: VERMELHO_ESC, cor_topo: VERMELHO });
  [[-2.6, 0], [0, 1], [2.6, 0], [-1.3, 1], [1.3, 0]].forEach(([x, k], i) =>
    ponta(m, { nome: 'peito_ponta_' + i, grupo: 'corpo', a: [x, 17.0, -9.0 + k * 0.4], b: [x * 1.2, 11.4 + k * 0.8, -10.4], r0: 2.4, r1: 0.4, n: 2, esp: 0.7, cor: i % 2 ? VERMELHO_ESC : VERMELHO }));
  // listras azuis-escuras no meio da pelagem do peito (mecha azul do lado esquerdo da arte)
  ponta(m, { nome: 'mecha_azul', grupo: 'corpo', a: [-3.6, 20.0, -8.2], b: [-4.8, 12.6, -9.6], r0: 2.0, r1: 0.4, n: 2, esp: 0.6, cor: AZUL });

  // Pernas cinza com botas azuis espetadas e cascos pretos.
  for (const [g, x, z] of pernas) {
    const tras = z > 0;
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 1.9, 8.0, z - 2.2], ate: [x + 1.9, 15.4, z + 2.2], cor: tras ? VERMELHO_ESC : CINZA, escala: 2 });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.3, 3.4, z - 1.3 + (tras ? 0.8 : 0)], ate: [x + 1.3, 9.0, z + 1.3 + (tras ? 0.8 : 0)], cor: CINZA, rot: [tras ? 10 : -4, 0, 0], origem: [x, 8.5, z] });
    cubo(m, { nome: g + '_bota', grupo: g, de: [x - 1.8, 0.8, z - 2.2], ate: [x + 1.8, 4.6, z + 1.8], cor: AZUL, escala: 3,
      faces: { north: { pintar: (p) => p.ret(0, 0, p.w, 1, AZUL_CL) } } });
    // bordas espetadas da bota (para cima e para trás)
    ponta(m, { nome: g + '_bota_esp', grupo: g, a: [x, 3.8, z + 1.2], b: [x, 6.6, z + 3.2], r0: 2.4, r1: 0.4, n: 2, esp: 0.6, cor: AZUL });
    ponta(m, { nome: g + '_bota_esp2', grupo: g, a: [x + (x > 0 ? 1 : -1) * 1.2, 3.8, z - 0.4], b: [x + (x > 0 ? 1 : -1) * 2.8, 6.0, z - 0.2], r0: 1.6, r1: 0.3, n: 2, esp: 0.6, cor: AZUL_ESC });
    cubo(m, { nome: g + '_casco', grupo: g, de: [x - 1.6, 0, z - 2.6], ate: [x + 1.6, 1.0, z + 1.4], cor: PRETO });
  }

  // Cabeça de lobo vermelha: focinho cinza, marcas azuis no nariz, olhos amarelos com máscara preta.
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 24.0, -11.0], raios: [3.4, 3.2, 3.8], passo: 0.9, cor: VERMELHO });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.8, 21.4, -17.0], ate: [1.8, 24.2, -12.4], cor: VERMELHO, rot: [6, 0, 0], origem: [0, 23, -13], escala: 4,
    faces: { up: { pintar: (p) => { p.ret(Math.round(p.w * 0.2), 0, Math.round(p.w * 0.6), Math.round(p.h * 0.7), AZUL); } },
      north: { pintar: (p) => { p.preencher(AZUL); p.ret(0, Math.round(p.h * 0.5), p.w, p.h, CINZA); p.ret(Math.round(p.w * 0.3), 0, Math.round(p.w * 0.4), Math.round(p.h * 0.3), PRETO); } },
      east: { pintar: (p) => p.ret(0, Math.round(p.h * 0.5), p.w, p.h, CINZA) }, west: { pintar: (p) => p.ret(0, Math.round(p.h * 0.5), p.w, p.h, CINZA) }, down: { pintar: (p) => p.preencher(CINZA) } } });
  cubo(m, { nome: 'mandibula', grupo: 'cabeca', de: [-1.6, 20.4, -15.6], ate: [1.6, 21.6, -12.4], cor: CINZA, rot: [6, 0, 0], origem: [0, 23, -13] });
  // bochechas cinza (pelo da mandíbula para os lados)
  for (const s of [1, -1]) ponta(m, { nome: 'bochecha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.2, 22.2, -12.6], b: [s * 3.4, 21.0, -11.4], r0: 1.6, r1: 0.4, n: 2, esp: 0.6, cor: CINZA });
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 2.0 - 1.1, 24.0, -14.6], ate: [s * 2.0 + 1.1, 25.2, -13.8], cor: PRETO, rot: [0, -28 * s, 0], origem: [s * 2.0, 24.6, -14.2],
    faces: { north: { pintar: (p) => { p.preencher(PRETO); P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.3, p.h * 0.4, AMARELO); p.px(Math.round(p.w / 2), Math.round(p.h * 0.55), PRETO); } } } });
  if (!coroado) {
    // orelhas vermelhas pontudas
    for (const s of [1, -1]) ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.2, 26.4, -11.6], b: [s * 2.8, 29.6, -12.6], r0: 1.8, r1: 0.4, n: 2, esp: 0.6, cor: VERMELHO });
    // grande crista azul: sai do alto da cabeça, sobe e faz arco para trás sobre as costas
    tubo(m, { nome: 'crista', grupo: 'cabeca', esp: 1.3, escala: 2, cor: (i) => (i < 2 ? AZUL_ESC : AZUL),
      pts: [[0, 25.6, -11.0, 3.6], [0, 29.6, -10.0, 4.4], [0, 32.8, -7.0, 4.6], [0, 33.8, -3.0, 4.2], [0, 32.0, 0.6, 3.6], [0, 28.4, 2.4, 3.0], [0, 24.0, 2.6, 2.0]] });
    // franja da crista (pontas soltas na ponta de trás)
    ponta(m, { nome: 'crista_ponta', grupo: 'cabeca', a: [0, 31.0, 1.2], b: [0, 27.0, 6.4], r0: 2.6, r1: 0.4, n: 2, esp: 0.8, cor: AZUL });
  } else {
    // Elmo dourado com chamas vermelhas: placa alta e pontuda sobre a cabeça, marca azul na testa.
    const chama = (p) => { for (let x = 0; x < p.w; x++) for (const k of [0.3, 0.7]) { const yy = Math.round(p.h * k + Math.sin(x * 0.45 + k * 5) * p.h * 0.08); p.ret(x, yy, 1, Math.max(2, Math.round(p.h * 0.2)), VERMELHO); } };
    cubo(m, { nome: 'elmo', grupo: 'cabeca', de: [-3.4, 23.6, -15.4], ate: [3.4, 28.0, -8.2], cor: OURO, escala: 3, faces: { north: { pintar: (p) => { p.preencher(OURO); P.losango(p, p.w / 2, p.h * 0.55, p.w * 0.36, p.h * 0.6, VERMELHO); p.ret(Math.round(p.w * 0.25), Math.round(p.h * 0.3), Math.round(p.w * 0.5), 2, AZUL); p.ret(Math.round(p.w * 0.46), Math.round(p.h * 0.1), Math.round(p.w * 0.08), Math.round(p.h * 0.3), AZUL); } }, east: { pintar: chama }, west: { pintar: chama }, up: { pintar: chama } } });
    for (const [s, h] of [[0, 6.0], [1, 4.0], [-1, 4.0]]) ponta(m, { nome: 'elmo_ponta_' + (s + 1), grupo: 'cabeca', a: [s * 2.2, 27.4, -12.0 + Math.abs(s) * 1.2], b: [s * 2.8, 27.4 + h, -12.6], r0: 2.4, r1: 0.4, n: 2, esp: 0.6, cor: s ? OURO_ESC : OURO });
    // escudos dos ombros: grandes placas douradas viradas para a frente-cima, com chamas vermelhas
    for (const s of [1, -1]) {
      const pint = (p) => { p.preencher(OURO); for (let k = 0; k < 3; k++) { for (let x = 0; x < p.w; x++) { const yy = Math.round(p.h * (0.18 + k * 0.28) + (x / p.w) * p.h * 0.12 + Math.sin(x * 0.3 + k) * p.h * 0.04); p.ret(x, yy, 1, Math.max(2, Math.round(p.h * 0.17)), VERMELHO); } } p.moldura(OURO_ESC); };
      cubo(m, { nome: 'escudo_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', de: [s * 5.0 - 1.0, 13.0, -12.4], ate: [s * 5.0 + 1.0, 25.0, 4.0], cor: OURO, escala: 2,
        rot: [-14, s * 6, -s * 16], origem: [s * 5.0, 20, -4], faces: { east: { pintar: pint }, west: { pintar: pint }, north: { pintar: pint } } });
      ponta(m, { nome: 'escudo_ponta_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', a: [s * 6.6, 24.0, 2.0], b: [s * 8.8, 29.0, 7.6], r0: 2.4, r1: 0.4, n: 2, esp: 0.5, cor: OURO });
    }
    // peitoral: placa dourada sobre o peito (fica por cima da juba)
    cubo(m, { nome: 'peitoral', grupo: 'corpo', de: [-3.8, 12.0, -11.4], ate: [3.8, 21.0, -9.4], cor: OURO, escala: 3, rot: [-10, 0, 0], origem: [0, 16, -10],
      faces: { north: { pintar: (p) => { for (let k = 0; k < 3; k++) for (let y = 0; y < p.h; y++) p.ret(Math.round(p.w * (0.14 + k * 0.3) + Math.sin(y * 0.4) * 1.5), y, Math.max(3, Math.round(p.w * 0.14)), 1, VERMELHO); p.moldura(OURO_ESC); } } } });
    // juba azul grande espetada atrás do elmo
    [[0, 6.0, -6.0], [2.6, 5.0, -5.0], [-2.6, 5.0, -5.0], [1.4, 6.6, -3.0], [-1.4, 6.6, -3.0]].forEach(([x, h, z], i) =>
      ponta(m, { nome: 'juba_' + i, grupo: 'cabeca', a: [x, 25.0, z - 3.0], b: [x * 1.6, 25.0 + h, z + 3.0], r0: 3.0, r1: 0.5, n: 2, esp: 0.6, cor: i % 2 ? AZUL_ESC : AZUL }));
  }

  // Cauda azul longa caindo para trás e para baixo, em mechas.
  for (const [dx, k] of [[0, 0], [1.2, 1], [-1.2, 1]]) tubo(m, { nome: 'cauda_' + (k ? (dx > 0 ? 'd' : 'e') : 'c'), grupo: 'cauda', esp: 0.6, cor: k ? AZUL_ESC : AZUL,
    pts: [[dx * 0.5, 18.6, 9.2, 2.6], [dx, 17.6, 12.6, 3.0], [dx * 1.3, 13.6, 15.0, 2.4], [dx * 1.5, 8.6 + k, 16.0, 0.6]] });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 24,
  });
  return m;
}
module.exports = { montar };
