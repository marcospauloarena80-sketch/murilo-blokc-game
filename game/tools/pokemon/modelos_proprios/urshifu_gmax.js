'use strict';
// Urshifu Gigantamax, Estilo Golpe Decisivo (#892) — silhueta própria, não é o urshifu.js recolorido:
// colosso curvado para a frente em guarda larga; a perna direita dele avança aberta e a esquerda fica
// dobrada para trás; pernas e peito brancos-rosados com riscos vermelhos de garra nas pernas e uma crista
// vermelha em espinha de peixe descendo pelo meio do peito; o pelo escuro (preto-arroxeado, com orla
// vermelha brilhando) virou uma nuvem que cobre ombros, costas e o lado esquerdo e desce em mechas
// espetadas até perto do chão; saia enorme de pelo vermelho espetado em volta do quadril, maior do lado
// direito dele; punho direito erguido alto (vermelho-escuro com garras amarelo-esverdeadas), o esquerdo
// baixo à frente do quadril; cabeça escura pequena com focinho âmbar e olhos vermelhos, coroa de espinhos,
// duas nuvenzinhas vermelhas ao lado e a pluma escura comprida que chicoteia para cima e para o lado
// esquerdo dele com pontas vermelhas; garras amarelo-esverdeadas nos pés.
// Referência: arte oficial da forma Gigantamax (só olhada); cores reconstruídas à mão.
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { nuvem } = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const PELE = '#f6f0f4';
const PELE_SOM = '#e4dae8';
const ESCURO = '#2e2434';
const ESCURO_CL = '#4c3c54';
const VERMELHO = '#c42838';
const VERMELHO_CL = '#e65058';
const VERMELHO_ESC = '#7a1626';
const GARRA = '#c8d24a';
const AMBAR = '#d07a3a';
const OLHO = '#ff3a3a';

// Riscos vermelhos verticais de garra (pernas, antebraço).
const riscos = (p) => { for (let k = 1; k <= 3; k++) { const x = Math.round(p.w * k / 4); p.ret(x - 1, Math.round(p.h * 0.15), 2, Math.round(p.h * 0.75), VERMELHO); p.px(x, Math.round(p.h * 0.15) - 1, VERMELHO_ESC); } };

function montar() {
  const m = P.criar('urshifu_gmax', { semente: 8922 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 15, 0], 'raiz');
  grupo(m, 'cabeca', [0, 30, -3], 'corpo');
  grupo(m, 'braco_dir', [7.2, 26, -0.5], 'corpo');
  grupo(m, 'braco_esq', [-7.2, 25, 0], 'corpo');
  grupo(m, 'perna_dir', [4.6, 14, 0], 'raiz');
  grupo(m, 'perna_esq', [-4.6, 14, 1], 'raiz');

  // Pernas: a direita avança aberta, a esquerda dobrada para trás. Brancas com riscos vermelhos.
  // Agachado de guarda larga: coxas saem quase na horizontal para os lados, joelhos bem abertos.
  const pernas = [
    ['perna_dir', [[4.6, 14.0, 0, 6.2], [11.0, 10.0, -2.4, 5.4], [12.6, 2.0, -2.0, 4.4]], [12.6, -2.0]],
    ['perna_esq', [[-4.6, 14.0, 1.0, 6.2], [-10.6, 10.0, 2.0, 5.4], [-12.0, 2.0, 2.2, 4.4]], [-12.0, 2.2]],
  ];
  for (const [g, pts, [px, pz]] of pernas) {
    F.tubo(m, { nome: g + '_perna', grupo: g, esp: 0.95, cor: (i) => (i < 1 ? PELE : PELE_SOM), pts, escala: 2,
      faces: { north: { pintar: riscos }, east: { pintar: riscos }, west: { pintar: riscos } } });
    cubo(m, { nome: g + '_pe', grupo: g, de: [px - 2.6, 0, pz - 3.4], ate: [px + 2.6, 2.4, pz + 2.0], cor: PELE_SOM,
      faces: { north: { pintar: (p) => p.ret(0, 0, p.w, Math.round(p.h * 0.4), VERMELHO) } } });
    for (let k = 0; k < 4; k++) F.ponta(m, { nome: `${g}_garra${k}`, grupo: g, a: [px - 1.9 + k * 1.27, 1.0, pz - 3.2], b: [px - 2.1 + k * 1.4, 0.2, pz - 5.2], r0: 1.1, r1: 0.25, n: 1, esp: 0.8, cor: GARRA });
  }

  // Saia de pelo vermelho espetado em volta do quadril (maior e mais aberta do lado direito dele).
  for (let i = 0; i < 18; i++) {
    const a = (i / 18) * Math.PI * 2, sx = Math.sin(a), sz = -Math.cos(a);
    const r = 11.6 + (sx > 0.1 ? 4.4 * sx : 0) + (i % 2) * 1.8;
    F.ponta(m, { nome: 'saia_' + i, grupo: 'corpo', a: [sx * 5.8, 15.4, sz * 4.6 + 0.6], b: [sx * r, 11.0 - (i % 2) * 2.6 + (sz > 0 ? 1.4 : 0), sz * r * 0.7 + 0.6], r0: 7.6, r1: 0.8, n: 3, esp: 0.3, escala: 2,
      cor: (j) => (j < 1 ? VERMELHO_ESC : (i % 3 ? VERMELHO : VERMELHO_CL)) });
  }

  // Aura vermelha: labareda de pelo espetado que explode do quadril para o lado direito dele e sobe até o peito.
  [[-40, 11], [-15, 13], [10, 14], [32, 13], [52, 12], [70, 10], [-60, 9]].forEach(([ang, L], i) => {
    const a = ang * Math.PI / 180, o0 = [7.0, 15.0 + (i % 2), -0.6 + (i % 3) * 1.2];
    F.ponta(m, { nome: 'labareda_' + i, grupo: 'corpo', a: o0, b: [o0[0] + Math.cos(a) * L, o0[1] + Math.sin(a) * L, o0[2] + (i % 2 ? 1.4 : -1.0)], curva: [0, 1.6, 0], r0: 5.6, r1: 0.4, n: 3, esp: 0.8, escala: 2,
      cor: (j) => (j < 1 ? VERMELHO_ESC : (j < 2 ? VERMELHO : VERMELHO_CL)) });
  });
  // Tronco largo, peito branco-rosado.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 21.6, 0.2], raios: [7.4, 8.2, 5.8], passo: 1.0, cor: PELE_SOM, cor_topo: PELE, escala: 2 });
  // Crista vermelha em espinha de peixe descendo pelo meio do peito.
  F.tubo(m, { nome: 'crista', grupo: 'corpo', esp: 0.5, cor: VERMELHO_ESC, pts: [[0, 28.4, -4.6, 1.4], [0.2, 23.0, -6.2, 1.8], [0, 16.4, -5.2, 1.2]] });
  for (let k = 0; k < 4; k++) for (const s of [1, -1]) {
    const y = 27.0 - k * 2.8;
    F.ponta(m, { nome: `crista_${k}_${s > 0 ? 'd' : 'e'}`, grupo: 'corpo', a: [0, y, -5.8], b: [s * (3.6 - k * 0.4), y - 2.6, -5.2], r0: 1.2, r1: 0.2, n: 1, esp: 0.5, cor: VERMELHO });
  }

  // Nuvem de pelo escuro: ombros, costas e o lado esquerdo dele.
  nuvem(m, { nome: 'pelo', grupo: 'corpo', cor: ESCURO, cor_topo: ESCURO_CL, passo: 1.1, bolas: [
    [0, 27.6, 3.0, 8.4, 5.0, 4.6], [6.4, 27.4, 0.6, 4.0, 4.0, 4.4], [-6.6, 27.0, 0.6, 4.4, 4.4, 4.6],
    [0, 21.0, 4.8, 7.2, 7.0, 3.0], [-7.4, 20.0, 2.0, 3.6, 6.0, 4.4], [-6.4, 13.0, 4.4, 3.8, 4.4, 3.6], [-9.6, 18.0, 3.2, 3.6, 5.0, 4.0],
  ] });
  // mechas espetadas descendo pelas costas e pelo lado esquerdo (com a ponta vermelha da orla)
  [[-8.2, 16.0, 2.0, -11.4, 5.0, 3.6], [-7.0, 10.4, 5.4, -8.6, 3.0, 8.4], [-3.0, 14.0, 7.0, -4.0, 4.0, 10.6], [2.6, 16.0, 7.0, 3.4, 8.0, 10.0], [-9.4, 22.4, 1.6, -13.4, 16.0, 2.4], [-10.6, 16.0, 4.4, -16.4, 5.0, 6.0], [-8.0, 13.0, 6.6, -11.0, 3.0, 9.6], [-11.0, 20.0, 3.6, -17.6, 12.0, 4.4]].forEach(([ax, ay, az, bx, by, bz], i) =>
    F.ponta(m, { nome: 'mecha_' + i, grupo: 'corpo', a: [ax, ay, az], b: [bx, by, bz], r0: 3.4, r1: 0.4, n: 3, esp: 0.45, cor: (j) => (j < 2 ? ESCURO : VERMELHO_ESC) }));
  // orla vermelha nos ombros
  for (const s of [1, -1]) F.ponta(m, { nome: 'orla_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', a: [s * 8.2, 28.0, 0], b: [s * 11.2, 26.0, 1.6], r0: 2.6, r1: 0.3, n: 2, esp: 0.5, cor: VERMELHO });

  // Braço direito erguido: braço branco, antebraço com riscos, punho vermelho-escuro com garras.
  F.tubo(m, { nome: 'braco_dir_b', grupo: 'braco_dir', esp: 1, cor: PELE, pts: [[7.4, 26.4, -0.4, 4.6], [10.0, 29.6, -3.0, 4.0], [9.2, 34.2, -5.6, 3.8]],
    faces: { north: { pintar: riscos } } });
  elipsoide(m, { nome: 'punho_dir', grupo: 'braco_dir', centro: [8.8, 36.4, -6.4], raios: [2.6, 2.4, 2.4], camadas: 4, cor: VERMELHO_ESC, cor_topo: VERMELHO });
  for (let k = 0; k < 4; k++) F.ponta(m, { nome: 'garra_mao_dir' + k, grupo: 'braco_dir', a: [7.4 + k * 0.95, 37.6, -8.0], b: [7.2 + k * 1.05, 38.4, -9.6], r0: 0.9, r1: 0.2, n: 1, cor: GARRA });
  F.ponta(m, { nome: 'braco_dir_pelo', grupo: 'braco_dir', a: [10.6, 31.0, -2.4], b: [13.4, 27.4, 0.2], r0: 2.4, r1: 0.3, n: 2, esp: 0.5, cor: VERMELHO });
  // Braço esquerdo baixo à frente do quadril.
  F.tubo(m, { nome: 'braco_esq_b', grupo: 'braco_esq', esp: 1, cor: PELE, pts: [[-7.4, 25.6, 0, 4.4], [-10.0, 20.6, -2.4, 3.8], [-8.4, 17.0, -5.6, 3.6]] });
  elipsoide(m, { nome: 'punho_esq', grupo: 'braco_esq', centro: [-7.8, 15.6, -6.8], raios: [2.4, 2.2, 2.2], camadas: 4, cor: PELE_SOM, cor_topo: PELE });
  for (let k = 0; k < 4; k++) F.ponta(m, { nome: 'garra_mao_esq' + k, grupo: 'braco_esq', a: [-9.2 + k * 0.95, 14.6, -8.4], b: [-9.4 + k * 1.05, 12.6, -9.2], r0: 0.9, r1: 0.2, n: 1, cor: GARRA });

  // Cabeça escura pequena, focinho âmbar, olhos vermelhos, coroa de espinhos.
  const cab = elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 32.0, -3.4], raios: [3.6, 3.4, 3.4], passo: 0.8, cor: ESCURO, cor_topo: ESCURO_CL });
  const zf = P.frente(cab, 0, 31.0);
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.8, 29.4, zf - 1.8], ate: [1.8, 31.8, zf + 1.0], cor: AMBAR, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(0, Math.round(p.h * 0.62), p.w, 1, '#8a4a20'); p.ret(Math.round(p.w * 0.35), 0, Math.round(p.w * 0.3), 2, ESCURO); } } } });
  for (const s of [1, -1]) {
    const x = s * 1.6, z = P.frente(cab, x, 32.6);
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [x - 1.0, 32.2, z - 0.3], ate: [x + 1.0, 33.2, z + 0.7], cor: OLHO, ruido: 0, semBorda: true, escala: 6, rot: [0, -22 * s, s * 12], origem: [x, 32.6, z],
      faces: { north: { pintar: (p) => { p.preencher(OLHO); p.ret(0, 0, p.w, 1, VERMELHO_ESC); } } } });
  }
  [[2.4, 0], [-2.4, 0], [0, 1.4], [3.4, -1.6], [-3.4, -1.6]].forEach(([x, k], i) =>
    F.ponta(m, { nome: 'coroa_' + i, grupo: 'cabeca', a: [x * 0.8, 34.4, -3.0], b: [x * 1.3, 38.4 + k, -2.0], r0: 1.8, r1: 0.3, n: 2, esp: 0.6, cor: (j) => (j < 1 ? ESCURO : ESCURO_CL) }));
  // capuz escuro que cobre topo, nuca e lados da cabeça e cai para trás num topete comprido
  elipsoide(m, { nome: 'capuz', grupo: 'cabeca', centro: [0, 33.4, -2.6], raios: [4.4, 3.2, 4.2], passo: 0.8, cor: ESCURO, cor_topo: ESCURO_CL, chao: 31.6 });
  for (const s of [1, -1]) cubo(m, { nome: 'capuz_lado_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', de: [s * 3.6 - 0.9, 29.0, -5.4], ate: [s * 3.6 + 0.9, 33.6, -1.0], cor: ESCURO });
  F.tubo(m, { nome: 'capuz_nuca', grupo: 'cabeca', esp: 0.6, cor: ESCURO, pts: [[0, 33.0, 0.4, 5.6], [-0.4, 30.4, 2.6, 5.2], [-0.6, 28.0, 3.6, 3.6]] });
  // nuvenzinhas vermelhas dos lados da cabeça
  for (const s of [1, -1]) nuvem(m, { nome: 'nuvem_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', cor: VERMELHO, cor_topo: VERMELHO_CL, passo: 0.6, bolas: [
    [s * 6.0, 35.0, -2.6, 2.0, 1.7, 1.6], [s * 7.4, 36.4, -2.2, 1.6, 1.4, 1.4], [s * 6.6, 33.2, -2.4, 1.4, 1.2, 1.2], [s * 8.2, 34.4, -2.0, 1.2, 1.0, 1.0]] });
  // pluma escura comprida chicoteando para cima e para o lado esquerdo dele, pontas vermelhas
  F.tubo(m, { nome: 'pluma', grupo: 'cabeca', esp: 0.4, escala: 2, cor: (i) => (i < 3 ? ESCURO : VERMELHO),
    pts: [[0, 34.6, -1.4, 3.6], [-1.6, 38.6, -0.4, 4.0], [-4.4, 41.8, 0.8, 4.0], [-8.4, 43.4, 1.6, 3.4], [-12.6, 42.4, 2.0, 2.0], [-15.0, 40.4, 2.0, 0.6]] });
  [[-3.0, 40.2, -0.6, -1.2, 43.6], [-6.4, 42.8, 0.8, -5.2, 46.2], [-10.0, 43.2, 1.6, -11.0, 46.0]].forEach(([ax, ay, az, bx, by], i) =>
    F.ponta(m, { nome: 'pluma_esp_' + i, grupo: 'cabeca', a: [ax, ay, az], b: [bx, by, az + 0.4], r0: 1.4, r1: 0.25, n: 2, esp: 0.4, cor: (j) => (j < 1 ? ESCURO : VERMELHO) }));

  // Postura agachada: tronco, braços e cabeça descem e o alto do corpo se inclina para a frente.
  const sup = new Set(['corpo', 'cabeca', 'braco_dir', 'braco_esq']);
  const desl = (y) => [0, -2.0, -0.2 * Math.max(0, y - 14)];
  const add = (v, d) => { if (v) for (let k = 0; k < 3; k++) v[k] += d[k]; };
  for (const c of m.cubos) if (sup.has(c.grupo) && !/^saia_|^labareda_/.test(c.nome)) { const d = desl((c.from[1] + c.to[1]) / 2); add(c.from, d); add(c.to, d); add(c.origem, d); }
  for (const g of m.grupos) if (sup.has(g.nome)) add(g.origem, desl(g.origem[1]));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'pernas', passo: 16,
  });
  return m;
}
module.exports = { montar };
