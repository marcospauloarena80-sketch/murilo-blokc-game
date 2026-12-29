'use strict';
// Orbeetle Gigantamax (#826) — o corpo vira um disco voador enorme: cúpula vermelho-escura (vinho) no
// alto com o "olho" de anéis concêntricos verde-água no topo; aba larga vermelha em volta, com a borda
// mais clara e uma faixa escura; por baixo, o fundo escuro com cinco "escotilhas" redondas amarelo-
// alaranjadas (anéis em degrau) em volta de uma mancha central verde-água de luz, ligadas por fios
// verde-água; fiapos de energia magenta pendurados embaixo. O Orbeetle em si fica pequeno, agarrado à
// borda da frente: cabeça escura com máscara clara de olhos em espiral verde-água, chifre e crista
// vermelhos, antenas amarelas em "V", bracinhos e garras vermelho-alaranjadas.
// Silhueta própria (não é o orbeetle.js recolorido). Referência: arte oficial da forma (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const VINHO = '#7c1e28';
const VINHO_CL = '#9a2c34';
const VERMELHO = '#d4363a';
const VERMELHO_CL = '#ee5a48';
const ESCURO = '#3a1418';
const ESCURO_2 = '#24100f';
const AMARELO = '#f4b830';
const AMARELO_ESC = '#d88a20';
const CIANO = '#8ee4dc';
const CIANO_ESC = '#3fa8a8';
const MAGENTA = '#d2305c';
const MAGENTA_CL = '#ee6a8a';
const MASCARA = '#e6ecec';
const AMARELO_ANT = '#f6bc32';

const ESCOTILHAS = [0, 72, 144, 216, 288].map((g) => { const a = (g + 18) * Math.PI / 180; return [Math.sin(a) * 11.5, -Math.cos(a) * 11.5]; });

function montar() {
  const m = P.criar('orbeetle_gmax', { semente: 8261 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'fiapos', [0, 10, 0], 'corpo');
  grupo(m, 'cabeca', [2.5, 16, -18], 'corpo');
  grupo(m, 'antenas', [2.5, 18.5, -19.5], 'cabeca');

  // Cúpula vinho com o olho de anéis no topo.
  elipsoide(m, { nome: 'cupula', grupo: 'corpo', centro: [0, 15.2, 1.0], raios: [15.5, 8.0, 15.5], chao: 15.2, passo: 0.8, cor: VINHO, cor_topo: VINHO_CL, escala: 2,
    mundo: (x, y, z, face) => {
      const r = Math.hypot(x, z - 1.0);
      if (r < 5.4 && y > 21.6) { const k = Math.floor(r / 0.9); return k % 2 ? '#2e5c60' : (k === 0 ? '#d6fff8' : CIANO); }
      if (r < 6.2 && y > 21.2) return ESCURO_2;
      return null;
    } });
  // Aba larga em volta: faixa escura e borda vermelho-clara.
  elipsoide(m, { nome: 'aba', grupo: 'corpo', centro: [0, 14.6, 0], raios: [24, 1.6, 24], camadas: 3, cor: VERMELHO, cor_topo: VERMELHO_CL, escala: 2,
    mundo: (x, y, z) => { const r = Math.hypot(x, z); return r > 22.4 ? VERMELHO_CL : (r > 19.6 && r < 21.0 ? '#8a1c22' : (r < 16.2 ? VINHO : null)); } });
  // Fundo escuro com escotilhas amarelas, mancha central verde-água e fios.
  const fios = (x, z) => {
    for (const [ex, ez] of ESCOTILHAS) {
      const L = Math.hypot(ex, ez), t = (x * ex + z * ez) / (L * L);
      if (t > 0.3 && t < 1.55 && Math.abs((x * ez - z * ex) / L) < 0.35) return true;
    }
    return Math.abs(Math.hypot(x, z) - 18.4) < 0.35;
  };
  elipsoide(m, { nome: 'fundo', grupo: 'corpo', centro: [0, 14.0, 0], raios: [21, 5.0, 21], teto: 14.0, passo: 0.8, cor: ESCURO, cor_topo: VINHO, escala: 2,
    mundo: (x, y, z) => {
      for (const [ex, ez] of ESCOTILHAS) {
        const d = Math.hypot(x - ex, z - ez);
        if (d < 4.4) return d < 1.6 ? '#fbe08a' : d < 2.6 ? AMARELO : d < 3.4 ? AMARELO_ESC : d < 3.9 ? '#2a1010' : '#a83a26';
      }
      const r = Math.hypot(x, z);
      if (r < 5.6 + Math.sin(Math.atan2(x, z) * 3) * 0.8) return r < 3.4 ? '#d6fff8' : CIANO;
      if (fios(x, z)) return CIANO_ESC;
      return null;
    } });
  // escotilhas em relevo (aros amarelos saltando do fundo)
  ESCOTILHAS.forEach(([x, z], i) => {
    const r = Math.hypot(x, z) / 21, y = 14.0 - 5.0 * Math.sqrt(Math.max(0, 1 - r * r));
    cubo(m, { nome: 'escotilha_' + i, grupo: 'corpo', de: [x - 2.6, y - 0.5, z - 2.6], ate: [x + 2.6, y + 0.6, z + 2.6], cor: AMARELO_ESC, escala: 3,
      faces: { down: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, '#f9cc54'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.32, p.h * 0.32, '#fde9a8'); } } } });
  });
  elipsoide(m, { nome: 'luz', grupo: 'corpo', centro: [0, 9.2, 0], raios: [4.6, 1.6, 4.2], camadas: 3, cor: CIANO_ESC, cor_topo: CIANO });

  // Fiapos de energia magenta pendurados (ondulam).
  [[-6, 4], [5, 6], [1, -7], [-3, -3]].forEach(([x, z], i) => {
    const pts = [];
    for (let k = 0; k <= 5; k++) pts.push([x + Math.sin(k * 1.3 + i) * 1.4, 9.6 - k * 1.5, z + Math.cos(k * 1.1 + i) * 1.2, 2.0 - k * 0.25]);
    F.tubo(m, { nome: 'fiapo_' + i, grupo: 'fiapos', esp: 1, cor: (k) => (k % 2 ? MAGENTA : MAGENTA_CL), pts });
  });

  // O Orbeetle pequeno agarrado à borda da frente.
  const O = [2.5, 17.6, -18.6];
  const cab = elipsoide(m, { nome: 'orb_cab', grupo: 'cabeca', centro: O, raios: [2.8, 2.4, 2.4], passo: 0.6, cor: ESCURO, cor_topo: '#5a2a2c' });
  A.decal(m, cab, { nome: 'orb_mascara', grupo: 'cabeca', x: [O[0] - 2.4, O[0] + 2.4], y: [O[1] - 1.8, O[1] + 1.2], cor: ESCURO, escala: 8, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h * 0.5, p.w * 0.5, p.h * 0.5, MASCARA);
    for (const s of [-1, 1]) {
      const ex = p.w / 2 + s * p.w * 0.25, ey = p.h * 0.55, r = p.w * 0.17;
      P.elipse(p, ex, ey, r + 1, r + 1, '#201418'); P.elipse(p, ex, ey, r, r, CIANO); P.elipse(p, ex, ey, r * 0.65, r * 0.65, CIANO_ESC); P.elipse(p, ex, ey, r * 0.35, r * 0.35, '#ffffff');
    }
    p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.86), Math.round(p.w * 0.4), Math.max(1, Math.round(p.h * 0.12)), VERMELHO);
  } });
  F.ponta(m, { nome: 'orb_chifre', grupo: 'cabeca', a: [O[0], O[1] + 1.6, O[2] - 0.6], b: [O[0], O[1] + 4.4, O[2] - 1.4], r0: 1.4, r1: 0.3, n: 2, cor: VERMELHO });
  for (const s of [1, -1]) {
    F.ponta(m, { nome: 'orb_antena_a_' + s, grupo: 'antenas', a: [O[0] + 0.6 * s, O[1] - 0.6, O[2] - 2.0], b: [O[0] + 4.2 * s, O[1] + 3.6, O[2] - 2.6], r0: 0.6, r1: 0.2, n: 2, cor: AMARELO_ANT });
    F.ponta(m, { nome: 'orb_antena_b_' + s, grupo: 'antenas', a: [O[0] + 0.8 * s, O[1] - 0.4, O[2] - 2.0], b: [O[0] + 5.2 * s, O[1] + 0.8, O[2] - 2.4], r0: 0.6, r1: 0.2, n: 2, cor: AMARELO_ANT });
    // bracinhos escuros com garras vermelhas agarrando a aba
    F.tubo(m, { nome: 'orb_braco_' + s, grupo: 'cabeca', esp: 1, cor: [ESCURO, ESCURO, VERMELHO], pts: [[O[0] + 2.0 * s, O[1] - 1.0, O[2] + 0.4, 0.9], [O[0] + 4.0 * s, O[1] - 1.8, O[2] + 0.2, 0.8], [O[0] + 4.6 * s, 15.6, O[2] + 0.6, 0.7], [O[0] + 4.4 * s, 14.8, O[2] + 1.2, 0.5]] });
  }
  // tórax e patas com garras vermelho-alaranjadas, pendurados na frente da aba
  elipsoide(m, { nome: 'orb_torax', grupo: 'cabeca', centro: [O[0], 15.6, O[2] + 1.6], raios: [2.0, 1.6, 1.8], camadas: 3, cor: ESCURO });
  for (const s of [1, -1]) F.ponta(m, { nome: 'orb_garra_' + s, grupo: 'cabeca', a: [O[0] + 1.2 * s, 14.6, O[2] + 0.4], b: [O[0] + 1.6 * s, 11.8, O[2] - 0.6], r0: 1.1, r1: 0.25, n: 3, curva: [-0.6 * s, 0, -0.4], cor: [ESCURO, '#e4502a', AMARELO] });

  // O besouro aparece grande ao lado do disco na arte (≈ 1/4 da largura): amplia em volta da garra na aba.
  const ANC = [2.5, 14.6, -19.2], K = 1.6, vistos = new Set();
  const amplia = (v) => { if (v && !vistos.has(v)) { vistos.add(v); for (let e = 0; e < 3; e++) v[e] = ANC[e] + (v[e] - ANC[e]) * K; } };
  for (const c of m.cubos) if (c.grupo === 'cabeca' || c.grupo === 'antenas') { amplia(c.from); amplia(c.to); amplia(c.origem); }
  for (const g of m.grupos) if (g.nome === 'cabeca' || g.nome === 'antenas') amplia(g.origem);

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', antenas: ['antenas', 'fiapos'], andar: 'flutuar' });
  // Desmaio do disco: desce inclinando até a borda encostar no chão (não tomba de lado).
  m.animacoes = m.animacoes.filter(a => a.nome !== 'faint');
  P.animacao(m, 'faint', 1.2, false, [
    P.rot('raiz', [[0, 0, 0, 0], [0.3, -4, 0, 0], [0.9, 10, 0, -8], [1.2, 9, 0, -7]]),
    P.pos('raiz', [[0, 0, 0, 0], [0.9, 0, -7.0, 0], [1.2, 0, -6.8, 0]]),
    P.esc('fiapos', [[0, 1, 1, 1], [0.9, 1, 0.15, 1], [1.2, 1, 0.15, 1]]),
  ]);
  return m;
}
module.exports = { montar };
