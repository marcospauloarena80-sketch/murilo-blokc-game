'use strict';
// Groudon Primal (#383, forma primal) — kaiju curvado para a frente: placas vermelho-carmim cobrindo
// costas, ombros, braços, coxas e cauda, cortadas por linhas de magma creme-amareladas brilhantes (rede
// de veios) e pintas rosadas; peito, ventre, pescoço e parte de dentro dos membros cinza-chumbo;
// espinhos pretos nos ombros, cotovelos, costas e cauda; cabeça com elmo de placas em crista e boca com
// presas; braços enormes com três garras cinza; pernas grossas com garras; cauda longa com quatro
// barbatanas-placas erguidas. Modelo completo próprio (não depende da base, que é da lista A).
// Referência: arte oficial da forma primal (só olhada).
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
const { cubo, grupo, elipsoide } = P;

const VERMELHO = '#c8303c';
const VERMELHO_ESC = '#962230';
const VERMELHO_CLARO = '#e05a62';
const MAGMA = '#f8eaa0';
const ROSA = '#f0a08a';
const CHUMBO = '#3e3c48';
const CHUMBO_CLARO = '#56545f';
const PRETO = '#26242c';
const GARRA = '#b4b0b4';
const OLHO = '#f6e04a';

// Faixas largas de magma sobre o vermelho: placas de Voronoi 2D (células de ~6 unidades) desenhadas no
// plano de cada face (YZ nas laterais, XY na frente/costas, XZ em cima/embaixo), então as bordas viram
// faixas creme contínuas e largas (≈ 1,25 unidade), como na arte, em vez de pontos soltos nas quinas das
// fatias; algumas placas levam uma pinta rosada grande no meio. Determinístico (hash das células).
const CEL = 6.2;
function hash2(i, j, s) { const h = Math.sin(i * 127.1 + j * 311.7 + s * 19.3) * 43758.5453; return h - Math.floor(h); }
function voronoi(u, v) {
  const gi = Math.floor(u / CEL), gj = Math.floor(v / CEL);
  let d1 = 1e9, d2 = 1e9, c1 = null;
  for (let a = -1; a <= 1; a++) for (let b = -1; b <= 1; b++) {
    const i = gi + a, j = gj + b, pu = (i + 0.15 + 0.7 * hash2(i, j, 1)) * CEL, pv = (j + 0.15 + 0.7 * hash2(i, j, 2)) * CEL;
    const d = Math.hypot(u - pu, v - pv);
    if (d < d1) { d2 = d1; d1 = d; c1 = [i, j]; } else if (d < d2) d2 = d;
  }
  return { d1, d2, c1 };
}
function magma(x, y, z, face) {
  const [u, v] = face === 'east' || face === 'west' ? [z + (face === 'east' ? 0 : 97), y] : face === 'up' || face === 'down' ? [x, z + 53] : [x + (face === 'north' ? 0 : 211), y];
  const { d1, d2, c1 } = voronoi(u, v);
  if (d2 - d1 < 1.25) return MAGMA;
  if (hash2(c1[0], c1[1], 4) > 0.45 && d1 < 1.3) return ROSA;
  return null;
}
// Círculo marcante (ombros e coxas): anel creme largo em volta de um disco vermelho com miolo creme e
// pinta vermelha, desenhado no plano YZ, só na metade de fora (lado s) da peça.
function circulo(s, cx, cy, cz, R) {
  return (x, y, z, face) => {
    if (s * x < s * cx) return magma(x, y, z, face);
    const r = Math.hypot(y - cy, z - cz) / R;
    if (r < 0.22) return VERMELHO;
    if (r < 0.42) return MAGMA;
    if (r < 0.74) return VERMELHO;
    if (r < 1.0) return MAGMA;
    return magma(x, y, z, face);
  };
}
const comMagma = { mundo: magma, escala: 2 };

function montar() {
  const m = P.criar('groudon_primal', { semente: 383 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 2], 'raiz');
  grupo(m, 'cabeca', [0, 25.6, -8.4], 'corpo');
  grupo(m, 'braco_dir', [8.4, 23, -2], 'corpo');
  grupo(m, 'braco_esq', [-8.4, 23, -2], 'corpo');
  grupo(m, 'perna_dir', [5.6, 12, 2], 'raiz');
  grupo(m, 'perna_esq', [-5.6, 12, 2], 'raiz');
  grupo(m, 'cauda', [0, 14, 9], 'corpo');

  // Tronco: barriga cinza-chumbo e dorso vermelho com magma (corcunda alta).
  elipsoide(m, { nome: 'barriga', grupo: 'corpo', centro: [0, 17, -0.6], raios: [6.4, 7.6, 6.2], passo: 1.1, cor: CHUMBO, cor_topo: CHUMBO_CLARO });
  elipsoide(m, { nome: 'dorso', grupo: 'corpo', centro: [0, 21.0, 2.2], raios: [8.0, 7.8, 7.2], passo: 1.1, cor: VERMELHO_ESC, cor_topo: VERMELHO, ...comMagma });
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 24.6, -5.2], raios: [4.8, 3.8, 5.4], passo: 1.0, cor: CHUMBO, cor_topo: CHUMBO_CLARO });
  // ombreiras vermelhas grandes com espinho preto
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'ombreira_' + l, grupo: 'corpo', centro: [s * 7.4, 24.4, 0.6], raios: [3.8, 3.4, 4.4], passo: 0.8, cor: VERMELHO, cor_topo: VERMELHO_CLARO, escala: 3, mundo: circulo(s, s * 7.4, 24.2, 0.4, 3.1) });
    ponta(m, { nome: 'espinho_ombro_' + l, grupo: 'corpo', a: [s * 8.6, 26.8, 1.0], b: [s * 12.4, 29.4, 2.4], r0: 2.0, r1: 0.3, cor: PRETO, n: 2 });
  }
  // espinhos das costas
  [[24.6, 5.8], [21.6, 8.6], [17.6, 9.6]].forEach(([y, z], i) => ponta(m, { nome: 'espinho_costas_' + i, grupo: 'corpo', a: [0, y, z], b: [0, y + 3.4, z + 2.6], r0: 2.2, r1: 0.3, cor: PRETO, n: 2 }));

  // Cabeça (20% maior, baixa e projetada à frente dos ombros, postura curvada da arte): crânio vermelho, elmo de placas em crista, mandíbula chumbo com presas, olho amarelo.
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 27.2, -12], raios: [5.0, 3.8, 5.6], passo: 0.8, cor: VERMELHO, cor_topo: VERMELHO_CLARO, ...comMagma });
  // Focinho vermelho longo com narinas; boca aberta: fileira de dentes brancos em cima, interior escuro,
  // dentes de baixo e mandíbula chumbo (legível de frente e de lado).
  const dentes = (p) => { p.preencher('#f2eee6'); for (let x = 1; x < p.w; x += 3) p.ret(x, 0, 1, p.h, PRETO); };
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-3.4, 25.6, -19.6], ate: [3.4, 28.8, -14.0], cor: VERMELHO, escala: 3, faces: { north: { pintar: (p) => { p.ret(Math.round(p.w * 0.25), 1, 2, 2, PRETO); p.ret(Math.round(p.w * 0.75) - 2, 1, 2, 2, PRETO); } } } });
  cubo(m, { nome: 'dentes_cima', grupo: 'cabeca', de: [-3.2, 24.7, -19.4], ate: [3.2, 25.7, -13.6], cor: '#f2eee6', escala: 3, ruido: 0, faces: { north: { pintar: dentes }, east: { pintar: dentes }, west: { pintar: dentes } } });
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-2.8, 23.4, -18.6], ate: [2.8, 24.8, -11.6], cor: '#3a1418', ruido: 0 });
  cubo(m, { nome: 'dentes_baixo', grupo: 'cabeca', de: [-3.0, 23.2, -18.8], ate: [3.0, 24.0, -14.2], cor: '#f2eee6', escala: 3, ruido: 0, faces: { north: { pintar: dentes }, east: { pintar: dentes }, west: { pintar: dentes } } });
  cubo(m, { nome: 'mandibula', grupo: 'cabeca', de: [-3.4, 21.4, -19.0], ate: [3.4, 23.3, -10.6], cor: CHUMBO, cor_topo: CHUMBO_CLARO });
  // Olhos grandes amarelos com pupila preta, saltados nas laterais do focinho, com sobrancelha de placa.
  const olho = (p) => { p.preencher(PRETO); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.46, p.h * 0.42, OLHO); P.elipse(p, p.w * 0.55, p.h / 2, p.w * 0.1, p.h * 0.3, PRETO); };
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    cubo(m, { nome: 'olho_' + l, grupo: 'cabeca', de: [s > 0 ? 2.8 : -4.2, 27.0, -16.4], ate: [s > 0 ? 4.2 : -2.8, 28.8, -13.6], cor: OLHO, escala: 6, ruido: 0, semBorda: true,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: olho }, north: { pintar: olho } } });
    cubo(m, { nome: 'sobrancelha_' + l, grupo: 'cabeca', de: [s > 0 ? 2.2 : -4.6, 28.8, -17.0], ate: [s > 0 ? 4.6 : -2.2, 29.8, -13.0], cor: VERMELHO_ESC, rot: [0, 0, s * -12], origem: [s * 3.4, 29.3, -15] });
  }
  // crista: placas em leque do alto da cabeça para trás
  for (let i = 0; i < 4; i++) ponta(m, { nome: 'crista_' + i, grupo: 'cabeca', a: [0, 29.0, -15.6 + i * 2.4], b: [0, 33.56 - i * 0.48, -13.92 + i * 3.36], r0: 3.12, r1: 0.6, cor: i % 2 ? VERMELHO_ESC : VERMELHO, n: 2, esp: 0.45 });
  for (const s of [1, -1]) ponta(m, { nome: 'chifre_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [(s * 3.4) * 1.2, 27.8, -9.84], b: [(s * 5.2) * 1.2, 29.48, -5.52], r0: 2.16, r1: 0.48, cor: VERMELHO_ESC, n: 2 });

  // Braços: braço vermelho com magma, antebraço com espinho no cotovelo, mão chumbo com 3 garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', l = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'braco_' + l, grupo: g, centro: [s * 9.6, 19.4, -2.6], raios: [2.6, 4.2, 2.8], passo: 1.0, cor: VERMELHO, cor_topo: VERMELHO_CLARO, ...comMagma });
    ponta(m, { nome: 'espinho_cotovelo_' + l, grupo: g, a: [s * 10.4, 17.0, 0.0], b: [s * 11.6, 15.6, 3.6], r0: 1.6, r1: 0.3, cor: PRETO, n: 2 });
    elipsoide(m, { nome: 'mao_' + l, grupo: g, centro: [s * 9.8, 14.0, -4.6], raios: [2.2, 2.0, 2.2], camadas: 4, cor: CHUMBO, cor_topo: VERMELHO_ESC });
    for (let k = 0; k < 3; k++) ponta(m, { nome: `garra_mao_${l}${k}`, grupo: g, a: [s * (8.6 + k * 1.2), 13.0, -5.6], b: [s * (8.6 + k * 1.2), 10.2, -7.0], r0: 1.0, r1: 0.2, cor: GARRA, n: 2 });
  }

  // Pernas grossas: coxa vermelha com magma, pé chumbo com três garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq', l = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'coxa_' + l, grupo: g, centro: [s * 6.0, 9.4, 2.0], raios: [3.6, 5.0, 4.4], passo: 0.8, cor: VERMELHO, cor_topo: VERMELHO_CLARO, escala: 3, mundo: circulo(s, s * 6.0, 9.6, 1.8, 3.8) });
    cubo(m, { nome: 'canela_' + l, grupo: g, de: [s * 6.0 - 2.4, 1.6, -0.8], ate: [s * 6.0 + 2.4, 6.0, 3.8], cor: CHUMBO });
    cubo(m, { nome: 'pe_' + l, grupo: g, de: [s * 6.0 - 3.0, 0, -3.4], ate: [s * 6.0 + 3.0, 2.2, 4.0], cor: CHUMBO });
    for (let k = 0; k < 3; k++) ponta(m, { nome: `garra_pe_${l}${k}`, grupo: g, a: [s * (4.2 + k * 1.8), 1.0, -3.2], b: [s * (4.2 + k * 1.8), 0.2, -5.4], r0: 1.2, r1: 0.2, cor: GARRA, n: 1 });
  }

  // Cauda longa com magma, quatro barbatanas-placas erguidas e espinhos pretos laterais.
  const pts = [[0, 14.0, 8.0, 8.0], [0, 11.6, 13.0, 6.6], [0, 9.4, 18.0, 5.2], [0, 8.0, 23.0, 4.0], [0, 7.4, 27.6, 2.8], [0, 7.6, 31.0, 1.4]];
  const segs = tubo(m, { nome: 'cauda', grupo: 'cauda', pts, cor: VERMELHO, esp: 0.85 });
  F.pintarCubos(m, segs, (x, y, z, face) => (y < 7 + (30 - z) * 0.12 ? CHUMBO : magma(x, y, z, face)));
  [[12.4, 14.6], [17.6, 12.4], [22.6, 10.6], [27.0, 9.4]].forEach(([z, y], i) => {
    ponta(m, { nome: 'barbatana_' + i, grupo: 'cauda', a: [0, y, z], b: [0, y + 5.0 - i * 0.6, z + 2.4], r0: 3.0, r1: 0.6, cor: i % 2 ? VERMELHO_CLARO : VERMELHO, n: 2, esp: 0.35 });
    for (const s of [1, -1]) if (i < 3) ponta(m, { nome: `espinho_cauda_${i}_${s > 0 ? 'd' : 'e'}`, grupo: 'cauda', a: [s * (3.0 - i * 0.6), y - 3.0, z - 1.0], b: [s * (6.4 - i * 0.8), y - 2.6, z + 1.0], r0: 1.4, r1: 0.25, cor: PRETO, n: 2 });
  });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 14,
  });
  return m;
}
module.exports = { montar };
