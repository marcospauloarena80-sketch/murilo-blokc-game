'use strict';
// Raikou (#243) — fera do trovão, quadrúpede robusto: corpo amarelo com listras pretas em raio (zigue-
// zague) nos flancos e patas; peito, rosto e ventre brancos; elmo preto com bossas na cabeça; "bigode"
// azul-claro em forma de estrela/nuvem em volta do focinho; presas brancas longas; nuvem de tempestade
// roxa (capa) nas costas, terminando em espirais; cauda azul-clara fina em raio com estrela na ponta;
// patas grossas com garras creme. Referência: arte oficial #243 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
// F.tubo gira para o lado errado os segmentos que DESCEM (dy < 0) com deslocamento em x (o giro X de 180°
// inverte o sinal do giro Z). Um segmento invertido (b→a) é a mesma peça, então cada segmento é montado
// sempre de baixo para cima.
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
const { cubo, grupo, espelhar, elipsoide } = P;

const AMARELO = '#ffd94a';
const AMARELO_ESC = '#e0b030';
const PRETO = '#33333c';
const BRANCO = '#f2f0f6';
const CINZA_BR = '#c9c6d6';
const ROXO = '#a9739e';
const ROXO_ESC = '#86557e';
const ROXO_CLARO = '#c89cbe';
const AZUL = '#a8e4f4';
const AZUL_ESC = '#6cc0de';
const CREME = '#ece2c6';
const OLHO = '#c0302c';

// Listras de raio no corpo (mundo): faixas pretas inclinadas em zigue-zague ao longo de z, só nos flancos.
function listras(x, y, z) {
  if (y < 13) return null;
  const u = z + (y - 17) * 0.45;
  for (const z0 of [-5.5, 0.5, 6.5]) {
    const zig = (Math.floor((y - 12) / 2.2) % 2) ? 0.9 : -0.9;
    if (Math.abs(u - z0 - zig) < 0.9 && y < 21.5 && Math.abs(x) > 2.5) return PRETO;
  }
  return null;
}

function montar() {
  const m = P.criar('raikou', { semente: 243 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 0], 'raiz');
  grupo(m, 'cabeca', [0, 22, -9], 'corpo');
  grupo(m, 'cauda', [0, 19, 10.5], 'corpo');
  grupo(m, 'capa', [0, 22, 0], 'corpo');
  const pernas = [['pd_dir', 4.2, -5.5], ['pd_esq', -4.2, -5.5], ['pt_dir', 4.2, 7.0], ['pt_esq', -4.2, 7.0]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 13, z], 'raiz');

  // Tronco amarelo com listras; ventre branco.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17, 0.8], raios: [5.6, 5.0, 10.6], passo: 1.0, cor: AMARELO, escala: 2, mundo: listras });
  elipsoide(m, { nome: 'ventre', grupo: 'corpo', centro: [0, 14.6, -0.5], raios: [4.2, 2.8, 8.0], passo: 1.0, cor: CINZA_BR, cor_topo: BRANCO });
  // Peito branco volumoso (juba do peito)
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 18.0, -7.6], raios: [4.4, 4.4, 3.4], passo: 1.0, cor: CINZA_BR, cor_topo: BRANCO });

  // Pernas: coxa amarela com listra, canela, pata grossa amarela com garras creme.
  for (const [g, x, z] of pernas) {
    const s = x > 0 ? 1 : -1, tras = z > 0;
    const listra = (p) => { for (let y = Math.round(p.h * 0.15); y < p.h * 0.75; y++) { const t = (y - p.h * 0.15) / (p.h * 0.6); const xx = Math.round(p.w * (t < 0.5 ? 0.2 + t * 1.1 : 0.75 - (t - 0.5) * 1.1)); p.ret(xx, y, Math.max(2, Math.round(p.w * 0.22)), 1, PRETO); } };
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 2.2, 8.0, z - 2.4], ate: [x + 2.2, 16.0, z + 2.4], cor: AMARELO, escala: 3,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: listra }, north: { pintar: tras ? null : listra } } });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.7, 2.0, z - 1.6 + (tras ? 0.8 : 0)], ate: [x + 1.7, 8.6, z + 1.6 + (tras ? 0.8 : 0)], cor: AMARELO, rot: [tras ? 10 : -4, 0, 0], origem: [x, 8, z] });
    cubo(m, { nome: g + '_pata', grupo: g, de: [x - 2.2, 0, z - 3.0], ate: [x + 2.2, 2.6, z + 1.6], cor: AMARELO_ESC });
    for (let k = 0; k < 3; k++) cubo(m, { nome: `${g}_garra${k}`, grupo: g, de: [x - 1.8 + k * 1.3, 0, z - 4.0], ate: [x - 0.9 + k * 1.3, 1.2, z - 2.8], cor: CREME, ruido: 0 });
  }

  // Cabeça: crânio branco, focinho largo, elmo preto com bossas, bigode azul em estrela, presas.
  const cab = elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 23.6, -11.4], raios: [3.8, 3.6, 4.0], passo: 0.9, cor: BRANCO });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-2.6, 20.6, -16.8], ate: [2.6, 23.6, -12.6], cor: BRANCO, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(Math.round(p.w * 0.35), 0, Math.round(p.w * 0.3), Math.round(p.h * 0.3), PRETO); p.ret(Math.round(p.w * 0.15), Math.round(p.h * 0.75), Math.round(p.w * 0.7), 1, '#8a8496'); } } } });
  // olhos vermelhos (decalques nas laterais da frente do crânio)
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 2.4 - 0.9, 23.6, -15.0], ate: [s * 2.4 + 0.9, 24.8, -14.2], cor: OLHO, rot: [0, s * -25, 0], origem: [s * 2.4, 24.2, -14.6],
    faces: { north: { pintar: (p) => { p.preencher('#f8f8f8'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.3, p.h * 0.45, OLHO); } } } });
  // elmo preto: placa sobre testa/topo com três bossas e aba sobre os olhos
  cubo(m, { nome: 'elmo', grupo: 'cabeca', de: [-3.4, 25.0, -16.0], ate: [3.4, 27.4, -8.6], cor: PRETO, rot: [-8, 0, 0], origem: [0, 26, -12] });
  cubo(m, { nome: 'elmo_aba', grupo: 'cabeca', de: [-3.8, 24.2, -16.6], ate: [3.8, 25.4, -13.8], cor: PRETO });
  [[0, 27.2, -12.6, 1.6], [-2.0, 26.8, -11.0, 1.3], [2.0, 26.8, -11.0, 1.3], [0, 27.0, -9.6, 1.5]].forEach(([x, y, z, r], i) =>
    elipsoide(m, { nome: 'bossa_' + i, grupo: 'cabeca', centro: [x, y, z], raios: [r, r * 0.8, r], camadas: 3, cor: PRETO }));
  // bigode azul em estrela: quatro pontas largas saindo do focinho
  for (const [ax, ay, nome] of [[1, 0.5, 'a'], [-1, 0.5, 'b'], [1, -0.6, 'c'], [-1, -0.6, 'd']]) {
    ponta(m, { nome: 'bigode_' + nome, grupo: 'cabeca', a: [ax * 1.6, 22.0, -15.6], b: [ax * 6.2, 22.0 + ay * 4.2, -15.0], r0: 3.4, r1: 0.5, cor: AZUL, n: 2, esp: 0.8 });
  }
  cubo(m, { nome: 'bigode_centro', grupo: 'cabeca', de: [-2.0, 20.6, -17.4], ate: [2.0, 23.2, -16.4], cor: AZUL });
  // presas brancas longas pendendo dos cantos da boca
  for (const s of [1, -1]) ponta(m, { nome: 'presa_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 1.8, 20.8, -15.4], b: [s * 2.0, 16.4, -16.4], r0: 1.1, r1: 0.3, cor: '#fbfaf2', n: 2 });
  // orelhas brancas curtas atrás do elmo
  for (const s of [1, -1]) ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 3.0, 25.0, -9.6], b: [s * 4.6, 27.0, -8.2], r0: 1.8, r1: 0.6, cor: BRANCO, n: 2 });

  // Capa: nuvem roxa sobre as costas, mais grossa atrás, com espirais.
  elipsoide(m, { nome: 'capa', grupo: 'capa', centro: [0, 22.2, 1.6], raios: [5.0, 1.6, 8.8], passo: 0.8, cor: ROXO_ESC, cor_topo: ROXO });
  [[0, 23.6, 6.8, 2.8], [2.4, 23.2, 4.0, 2.2], [-2.4, 23.2, 4.0, 2.2], [0, 24.0, 9.2, 2.2], [0, 22.6, -4.6, 2.0]].forEach(([x, y, z, r], i) => {
    elipsoide(m, { nome: 'nuvem_' + i, grupo: 'capa', centro: [x, y, z], raios: [r, r * 0.9, r], camadas: 4, cor: ROXO, cor_topo: ROXO_CLARO });
  });
  // espiral (anel claro) nas bolas de trás
  for (const s of [1, -1]) cubo(m, { nome: 'espiral_' + (s > 0 ? 'dir' : 'esq'), grupo: 'capa', de: [s * 2.85 - 0.2, 21.4, 6.0], ate: [s * 2.85 + 0.2, 25.6, 9.6], cor: ROXO,
    faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.45, p.h * 0.45, ROXO_CLARO); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.28, p.h * 0.28, ROXO_ESC); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.12, p.h * 0.12, ROXO_CLARO); } } } });

  // Cauda: raio azul fino (zigue-zague) subindo, estrela na ponta.
  tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 19, 10.4, 1.0], [0, 21.0, 13.6, 0.8], [0, 27.0, 14.8, 0.7], [0, 24.4, 17.4, 0.6], [0, 30.6, 19.0, 0.6]], cor: (i) => (i < 1 ? AZUL_ESC : AZUL), esp: 1 });
  for (const [ax, ay] of [[1, 0], [-1, 0], [0, 1], [0, -1], [0.7, 0.7], [-0.7, -0.7]]) ponta(m, { nome: `estrela_${ax}_${ay}`.replace(/[.-]/g, 'm'), grupo: 'cauda', a: [0, 30.6, 19.0], b: [ax * 2.2, 30.6 + ay * 2.2, 19.0 + 0.2], r0: 1.2, r1: 0.3, cor: AZUL, n: 1, esp: 0.6 });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 24,
  });
  return m;
}
module.exports = { montar };
