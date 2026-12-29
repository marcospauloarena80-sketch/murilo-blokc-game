'use strict';
// Celesteela (#797) — Ultra Criatura "foguete de bambu" (9,2 m): corpo central em gota/capuz alto, cinza-
// esverdeado por fora com borda verde-água viva, abertura na frente mostrando o interior verde-petróleo, a
// "espinha" branca de nós que desce do topo e o peito branco trançado (cesto de bambu); drapeado cinza-
// verde cruzando a frente pelo lado direito e saias em camadas verde-claro/amarelado embaixo; feixe de
// propulsores verde-escuros por baixo. No alto, a agulha (cabeça) branco-acinzentada com um anel de raios
// finos. Dois braços enormes de bambu (gomos cinza-esverdeados com anéis brancos) erguidos em V em volta
// do corpo: o direito termina em ponta chanfrada e tem um espinho fino; o esquerdo termina numa boca de
// canhão amarela com aro verde-água. Na base de cada braço, a "mão": babado verde-água e cinco dedos-
// propulsores verde-escuros com bocal verde-água e núcleo amarelo. Referência: arte oficial #797 e render
// HOME (só olhadas).
const P = require('./lib/proprio');
const A = require('./lib/a4_formas');
const { fuso } = require('./lib/d_formas');
const { cubo, grupo, elipsoide } = P;

const CASCA = '#8fb3a6';
const CASCA_ESC = '#6f948a';
const BORDA = '#3fc9b0';
const INTERIOR = '#135e60';
const BRANCO = '#f2f7f3';
const TRANCA = '#9fb4bc';
const DRAPE = '#a7bab2';
const DRAPE_ESC = '#7f948c';
const VERDE_CLARO = '#bfe3b0';
const AMARELADO = '#dfe9a2';
const BAMBU = '#8eaa9f';
const BAMBU_ESC = '#6e8a80';
const ANEL = '#eef4ef';
const JATO = '#1d3b30';
const JATO_CLARO = '#2b5444';
const AMARELO = '#ecdf7c';

const lerp = (tab, y) => {
  if (y <= tab[0][0]) return tab[0][1];
  for (let i = 1; i < tab.length; i++) if (y <= tab[i][0]) { const [y0, a] = tab[i - 1], [y1, b] = tab[i]; return a + (b - a) * (y - y0) / (y1 - y0); }
  return tab[tab.length - 1][1];
};
// Perfil do corpo (meia-largura em X) e meia-abertura do capuz na frente.
const PERFIL = [[2.5, 7.4], [5, 8.4], [9, 8.7], [13, 7.8], [17, 6.2], [21, 4.3], [24, 3.0], [27, 1.5], [28.6, 0.7]];
const ABERT = [[3, 5.6], [8, 4.8], [14, 3.2], [20, 1.6], [28, 0.4]];
const R = (y) => { const rx = lerp(PERFIL, y); return [rx, rx * 0.74]; };

function montar() {
  const m = P.criar('celesteela', { semente: 797, largura: 512, altura: 512 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 28, 0], 'corpo');
  grupo(m, 'braco_dir', [10, 9, 0], 'corpo');
  grupo(m, 'braco_esq', [-10, 9, 0], 'corpo');

  // ---- Corpo em gota com a abertura do capuz pintada na frente ----
  const pele = (x, y, z) => {
    const [rx, rz] = R(y);
    const ab = lerp(ABERT, y);
    if (z < -rz * 0.25) {
      const ax = Math.abs(x);
      if (ax < ab) {
        if (y > 14 && ax < 0.5) return BRANCO;
        if (y < 15.5 && x > -4.8 && x < 1.2) {
          const u = (x + y) * 1.3, v = (x - y) * 1.3;
          return (Math.abs(u - Math.round(u)) < 0.13 || Math.abs(v - Math.round(v)) < 0.13) ? TRANCA : BRANCO;
        }
        return INTERIOR;
      }
      if (ax < ab + 0.8) return BORDA;
    }
    if (z > rz * 0.6 && Math.abs(x) < 0.6) return BORDA; // costura das costas
    return y < 10 ? CASCA_ESC : null;
  };
  fuso(m, { nome: 'capuz', grupo: 'corpo', y0: 4.4, y1: 28.6, n: 28, r: R, cor: CASCA, cor_topo: '#a3c4b8', mundo: pele, escala: 2 });

  // Espinha branca de nós descendo do topo pela abertura.
  for (let y = 15; y < 28; y += 2.4) {
    const rz = R(y)[1];
    cubo(m, { nome: 'no_' + Math.round(y), grupo: 'corpo', de: [-0.55, y - 0.4, -rz - 0.35], ate: [0.55, y + 0.4, -rz + 0.6], cor: BRANCO, ruido: 0 });
  }

  // Ponto da superfície do corpo no ângulo g (graus, 0 = frente, + = lado +X) e altura y (planta de 3 caixas).
  const sup = (g, y, folga) => {
    const a = g * Math.PI / 180, sx = Math.abs(Math.sin(a)) || 1e-6, cz = Math.abs(Math.cos(a)) || 1e-6;
    let t = 0;
    for (const [fx, fz] of [[1, 0.62], [0.62, 1], [0.86, 0.86]]) t = Math.max(t, Math.min(fx / sx, fz / cz));
    const [rx, rz] = R(y);
    return [Math.sin(a) * (t * rx + folga), -Math.cos(a) * (t * rz + folga)];
  };
  // Faixa de "pano" colada ao corpo: telhas verticais de altura dy, do ângulo g0 a g1.
  const faixa = (nome, cor, y0, y1f, g0, g1, folga, pintar) => {
    for (let g = g0; g <= g1; g += 8) {
      const y1 = typeof y1f === 'function' ? y1f(g) : y1f;
      for (let y = y0; y < y1 - 0.1; y += 1.3) {
        const ya = y, yb = Math.min(y1, y + 1.3), ym = Math.max(ya, Math.min(yb, 9));
        const [cx, cz] = sup(g, ym, folga);
        const w = 8 * Math.PI / 180 * Math.hypot(cx, cz) * 0.62 + 0.15;
        cubo(m, { nome: `${nome}_${g + 100}_${Math.round(y * 10)}`, grupo: 'corpo', de: [cx - w, ya, cz - 0.22], ate: [cx + w, yb, cz + 0.22], cor, rot: [0, -g, 0], origem: [cx, ya, cz], escala: 2, semBorda: true, ruido: 0.01, pintar });
      }
    }
  };
  // Drapeado cinza-verde cruzando a frente pelo lado direito (+X); borda de cima inclinada.
  faixa('drapeado', DRAPE, 4.4, (g) => 15.6 - g * 0.06, 4, 84, 0.3, (p) => { for (let x = 1; x < p.w; x += 3) p.ret(x, 0, 1, p.h, DRAPE_ESC); });
  // Saias em camadas embaixo: verde-claro e, mais para fora, amarelado.
  faixa('saia0', VERDE_CLARO, 3.6, 9.0, -64, 96, 0.75);
  faixa('saia1', AMARELADO, 3.0, 6.2, -52, 92, 1.3);

  // Feixe de propulsores verde-escuros por baixo.
  [[-3.6, -1.4], [-1.2, -2.6], [1.2, -2.6], [3.6, -1.4], [-2.4, 1.6], [0, 0.4], [2.4, 1.6]].forEach(([x, z], i) => {
    cubo(m, { nome: 'jato_' + i, grupo: 'corpo', de: [x - 0.85, 0.7, z - 0.85], ate: [x + 0.85, 5.0, z + 0.85], cor: JATO });
    cubo(m, { nome: 'bocal_' + i, grupo: 'corpo', de: [x - 1.0, 0, z - 1.0], ate: [x + 1.0, 0.7, z + 1.0], cor: BORDA,
      faces: { down: { pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w * 0.32, p.h * 0.32, AMARELO) } } });
  });

  // ---- Cabeça: agulha com anel de raios ----
  elipsoide(m, { nome: 'botao', grupo: 'cabeca', centro: [0, 29.0, 0], raios: [1.0, 0.9, 1.0], camadas: 3, cor: BRANCO });
  A.ponta(m, { nome: 'agulha', grupo: 'cabeca', a: [0, 29.4, 0], b: [0, 38.4, 0], r0: 1.1, r1: 0.12, n: 4, cor: (i) => ['#c9d6d1', '#e3ebe7', '#f4f8f6', '#ffffff'][i], esp: 1 });
  cubo(m, { nome: 'anel_agulha', grupo: 'cabeca', de: [-0.75, 31.2, -0.75], ate: [0.75, 31.7, 0.75], cor: '#9fb3ad' });
  for (let i = 0; i < 6; i++) {
    const a = (i * 60 + 30) * Math.PI / 180, x = Math.sin(a), z = -Math.cos(a);
    A.tubo(m, { nome: 'raio_' + i, grupo: 'cabeca', pts: [[x * 0.7, 29.2, z * 0.7, 0.3], [x * 2.8, 28.7, z * 2.8, 0.22]], cor: '#e6eeea', esp: 1 });
  }

  // ---- Braços de bambu ----
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    const H = [s * 15.2, 10.0, -0.6], T = [s * 3.9, 33.0, 0.6];
    const d = [T[0] - H[0], T[1] - H[1], T[2] - H[2]], L = Math.hypot(...d), u = d.map(v => v / L);
    const pt = (t, w) => [H[0] + d[0] * t, H[1] + d[1] * t, H[2] + d[2] * t, w];
    const larg = (t) => 2.5 + 1.1 * t;
    const cortes = [0, 0.2, 0.4, 0.6, 0.8, 1];
    for (let k = 0; k < cortes.length - 1; k++) {
      const t0 = cortes[k] + (k ? 0.012 : 0), t1 = cortes[k + 1] - 0.012;
      A.tubo(m, { nome: `gomo_${g}_${k}`, grupo: g, pts: [pt(t0, larg(t0)), pt(t1, larg(t1))], cor: s > 0 ? BAMBU : BAMBU_ESC, esp: 1, sobra: 0.05,
        pintar: (p) => { p.ret(0, 0, Math.max(1, Math.round(p.w * 0.25)), p.h, s > 0 ? '#a6c0b5' : '#83a096'); } });
      if (k > 0) A.tubo(m, { nome: `anel_${g}_${k}`, grupo: g, pts: [pt(cortes[k] - 0.012, larg(cortes[k]) + 0.45), pt(cortes[k] + 0.012, larg(cortes[k]) + 0.45)], cor: ANEL, esp: 1, sobra: 0.15, ruido: 0 });
    }
    const w1 = larg(1);
    if (s > 0) {
      // Ponta chanfrada clara.
      A.ponta(m, { nome: 'ponta_' + g, grupo: g, a: T, b: [T[0] + u[0] * 4.4 + 0.8, T[1] + u[1] * 4.4, T[2] + u[2] * 4.4], r0: w1, r1: 0.4, n: 3, cor: (i) => ['#9cb8ad', '#b8d0c5', '#d3e3da'][i], esp: 0.85 });
      // Espinho fino no lado de fora.
      A.ponta(m, { nome: 'espinho_' + g, grupo: g, a: [10.6, 19.4, -0.2], b: [11.0, 25.2, -0.2], r0: 0.5, r1: 0.08, n: 2, cor: '#d6e2dc' });
    } else {
      // Boca de canhão: aro verde-água e disco amarelo na ponta.
      const v = [u[0] * 0.6, u[1] * 0.6, -0.8], nv = Math.hypot(...v);
      A.tubo(m, { nome: 'boca_' + g, grupo: g, pts: [[T[0] - u[0] * 0.4, T[1] - u[1] * 0.4, T[2], w1 + 0.4], [T[0] + v[0] / nv * 1.2, T[1] + v[1] / nv * 1.2, T[2] + v[2] / nv * 1.2, w1 + 0.4]],
        cor: BORDA, esp: 1, sobra: 0, faces: { up: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.4, p.h * 0.4, AMARELO); P.elipse(p, p.w * 0.55, p.h * 0.45, p.w * 0.16, p.h * 0.16, '#fff7c8'); } } } });
    }

    // Mão: punho escuro, babado verde-água e cinco dedos-propulsores.
    const [hx, hy, hz] = H;
    cubo(m, { nome: 'punho_' + g, grupo: g, de: [hx - 1.9, hy - 2.0, hz - 1.6], ate: [hx + 1.9, hy + 0.4, hz + 1.6], cor: JATO_CLARO });
    for (let i = 0; i < 7; i++) {
      const a = (i / 6) * Math.PI * 2;
      const ox = Math.cos(a), oz = Math.sin(a);
      A.ponta(m, { nome: `babado_${g}_${i}`, grupo: g, a: [hx + ox * 1.6, hy - 0.2, hz + oz * 1.4], b: [hx + ox * 3.4, hy + 1.6, hz + oz * 2.8], r0: 1.4, r1: 0.2, n: 2, cor: i % 2 ? BORDA : '#2fae99', esp: 0.3 });
    }
    cubo(m, { nome: 'nucleo_' + g, grupo: g, de: [hx - 0.8, hy - 2.3, hz - 0.8], ate: [hx + 0.8, hy - 1.9, hz + 0.8], cor: AMARELO, ruido: 0 });
    for (let k = 0; k < 5; k++) {
      const f = k - 2;
      const base = [hx + f * 0.8, hy - 1.8, hz + Math.abs(f) * 0.25 - 0.3];
      const dir = [f * 0.42 + s * 0.45, -1, -0.35 + Math.abs(f) * 0.1];
      const n = Math.hypot(...dir), Lf = 6.4 - Math.abs(f) * 0.6;
      const pa = [base[0] + dir[0] / n * Lf, base[1] + dir[1] / n * Lf, base[2] + dir[2] / n * Lf];
      const pb = [pa[0] + dir[0] / n * 0.9, pa[1] + dir[1] / n * 0.9, pa[2] + dir[2] / n * 0.9];
      A.tubo(m, { nome: `dedo_${g}_${k}`, grupo: g, pts: [[...base, 1.15], [...pa, 1.25]], cor: JATO, esp: 1 });
      A.tubo(m, { nome: `bocal_dedo_${g}_${k}`, grupo: g, pts: [[...pa, 1.45], [...pb, 1.45]], cor: BORDA, esp: 1, sobra: 0,
        faces: { up: { pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w * 0.36, p.h * 0.36, AMARELO) } } });
    }
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar',
    // Desmaio: o braço de baixo gira para trás (não escora o corpo no ar) e o corpo desce até o chão.
    extras: { faint: [P.pos('corpo', [[0, 0, 0, 0], [0.8, -9.6, 0, 0], [1.2, -9.6, 0, 0]]), P.pos('braco_esq', [[0, 0, 0, 0], [0.8, 3.5, 0, 0], [1.2, 3.5, 0, 0]]), P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 90, 0], [1.2, 0, 90, 0]])] } });
  return m;
}
module.exports = { montar };
