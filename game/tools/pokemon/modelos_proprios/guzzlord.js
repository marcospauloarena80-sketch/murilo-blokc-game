'use strict';
// Guzzlord (#799) — Ultra Beast colossal e glutão: corpo enorme e redondo, preto-azulado, que é quase
// todo uma bocarra — na frente, a "barriga" azul escamada fica entre duas faixas amarelas em ziguezague
// (as fileiras de dentes de cima e de baixo); cabeça pequena no alto com coroa de três pontas e olhos
// ciano brilhantes, gola amarela em ziguezague por baixo; espinhos pretos nos ombros; dois braços
// longos e grossos que sobem em arco e terminam em mãos que são bocas abertas, cheias de dentes;
// pernas curtas e grossas com faixas amarelas em ziguezague e garras pretas; cauda curta à direita
// terminando numa bola espinhosa.
// Referência: arte oficial #799 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const PRETO = '#363842';
const PRETO_ESC = '#24252c';
const AMARELO = '#f2cc2a';
const AMARELO_ESC = '#c89a18';
const AZUL = '#3f88aa';
const AZUL_CL = '#9ad8f0';
const AZUL_ESC = '#24546e'; // fundo da garganta junto às bordas da boca
const CIANO = '#8ef0ff';
const DENTE = '#cfd3db';

// dente de serra (0..1) ao longo de x
const serra = (x, passo) => Math.abs(((x / passo) % 2 + 2) % 2 - 1);

function montar() {
  const m = P.criar('guzzlord', { semente: 799 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 0], 'raiz');
  grupo(m, 'cabeca', [0, 20, -1], 'corpo');
  grupo(m, 'braco_dir', [9.6, 16, 0], 'corpo'); // ombros nos lados; braços abrem para fora e para trás
  grupo(m, 'braco_esq', [-9.6, 16, 0], 'corpo');
  grupo(m, 'perna_dir', [6.6, 7, 1], 'corpo');
  grupo(m, 'perna_esq', [-6.6, 7, 1], 'corpo');
  grupo(m, 'cauda', [7, 10, 6], 'corpo');

  // Corpo-bocarra (quase esférico): azul liso na boca aberta, gengivas amarelas contínuas em cima e embaixo
  // e duas fileiras contínuas de dentes serrilhados amarelos.
  const B = { c: [0, 11.0, 0], r: [11.4, 9.2, 10.4] };
  // Bocarra escancarada redonda: o corpo-bola é quase todo boca. Contorno em sorriso: a borda de baixo sobe
  // para os lados e a de cima desce, fechando nos cantos (~92°); interior azul escamado com brilho em raio.
  const angDe = (x, z) => Math.abs(Math.atan2(x, -z)) * 180 / Math.PI;
  const yBaixo = (u) => 5.4 + 4.2 * u * u, yCima = (u) => 16.6 - 3.0 * u * u; // u = ângulo / 92°
  const frente = (x, y, z, face) => {
    const ang = angDe(x, z);
    if (face === 'up' || ang > 92) return null;
    const u = ang / 92;
    if (y < yBaixo(u) || y > yCima(u)) return null;
    if (x > 3.8 && x < 6.4 && Math.abs(y - 11 - serra(y, 1.2) * 1.6 + 0.8) < 0.45) return AZUL_CL; // brilho em raio
    return y < yBaixo(u) + 0.9 || y > yCima(u) - 0.9 ? AZUL_ESC : AZUL;
  };
  elipsoide(m, { nome: 'barriga', grupo: 'corpo', centro: B.c, raios: B.r, passo: 1.0, chao: 2.0, cor: PRETO, mundo: frente });
  // Raio da superfície do corpo (já com as três caixas arredondadas de cada fatia) no ângulo th (0 = frente).
  const sup = (y, th) => {
    const k = Math.sqrt(Math.max(0.04, 1 - ((y - B.c[1]) / B.r[1]) ** 2)), sn = Math.abs(Math.sin(th)), cs = Math.abs(Math.cos(th));
    const t = Math.max(...[[1, 0.62], [0.62, 1], [0.86, 0.86]].map(([fx, fz]) => Math.min(sn > 1e-6 ? fx / sn : 9, cs > 1e-6 ? fz / cs : 9)));
    return [B.r[0] * k * t, B.r[2] * k * t];
  };
  // Dente amarelo em serra: triângulo chapado de frente para fora (quatro caixas empilhadas que afinam),
  // cada caixa encostada na superfície na sua própria altura, então a fileira acompanha a curva da bola.
  const dente = (nome, th, y0, y1, w) => {
    const n = 4, dir = Math.sign(y1 - y0), h = Math.abs(y1 - y0) / n;
    for (let j = 0; j < n; j++) {
      const a = y0 + dir * j * h, b = a + dir * h, ym = (a + b) / 2, r = sup(ym, th), ww = w * (1 - j * 0.24);
      const c = [(r[0] + 0.35) * Math.sin(th), -(r[1] + 0.35) * Math.cos(th)];
      cubo(m, { nome: `${nome}_${j}`, grupo: 'corpo', de: [c[0] - ww / 2, Math.min(a, b), c[1] - 0.7], ate: [c[0] + ww / 2, Math.max(a, b), c[1] + 0.7], cor: AMARELO,
        rot: [0, -th * 180 / Math.PI, 0], origem: [c[0], ym, c[1]], ruido: 0.01 });
    }
  };
  // Fileira de baixo: dentes grandes virados para cima; fileira de cima: menores, virados para baixo.
  for (let i = 0; i < 13; i++) {
    const g = -84 + i * 14, th = g * Math.PI / 180, u = Math.abs(g) / 92, enc = 1 - 0.35 * u * u;
    const y0 = yBaixo(u) - 0.8;
    dente('dente_baixo_' + i, th, y0, y0 + (i % 2 ? 3.8 : 5.4) * enc, 3.4 * enc);
    if (i < 12) {
      const g2 = g + 7, th2 = g2 * Math.PI / 180, u2 = Math.abs(g2) / 92, e2 = 1 - 0.35 * u2 * u2;
      const c0 = yCima(u2) + 0.8;
      dente('dente_cima_' + i, th2, c0, c0 - (i % 2 ? 2.6 : 3.6) * e2, 3.0 * e2);
    }
  }
  // Bracinhos curtos do alto do corpo, ao lado da cabeça, com garras de ponta amarela.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'dir' : 'esq';
    F.tubo(m, { nome: 'bracinho_' + g, grupo: 'corpo', pts: [[s * 5.0, 18.4, -3.6, 1.6], [s * 7.4, 22.0, -4.4, 1.3], [s * 7.0, 24.6, -4.8, 1.1]], cor: PRETO, esp: 1 });
    for (const dx of [-0.6, 0.6]) F.ponta(m, { nome: `bracinho_garra_${g}${dx > 0 ? 1 : 0}`, grupo: 'corpo', a: [s * 7.0 + dx, 24.4, -4.8], b: [s * 7.0 + dx * 2.2, 26.6, -5.2], r0: 0.9, r1: 0.2, n: 1, cor: AMARELO });
  }
  // Cabeça pequena: coroa de três pontas, olhos ciano, gola amarela em ziguezague.
  const C = 'cabeca';
  cubo(m, { nome: 'cabeca', grupo: C, de: [-4.0, 18.8, -6.6], ate: [4.0, 24.6, -0.4], cor: PRETO, faces: { north: { pintar: (p) => {
    for (const fx of [0.3, 0.7]) {
      for (let k = 0; k < Math.round(p.w * 0.18); k++) p.ret(Math.round(p.w * fx - p.w * 0.09) + k, Math.round(p.h * 0.42 + (fx < 0.5 ? k : Math.round(p.w * 0.18) - k) * 0.4), 1, Math.max(1, Math.round(p.h * 0.12)), CIANO);
    }
    p.ret(Math.round(p.w * 0.46), Math.round(p.h * 0.2), Math.max(1, Math.round(p.w * 0.08)), Math.round(p.h * 0.35), PRETO_ESC);
  } } } });
  F.ponta(m, { nome: 'coroa_meio', grupo: C, a: [0, 23.6, -3.0], b: [0, 28.6, -3.4], r0: 1.8, r1: 0.3, n: 2, cor: PRETO });
  for (const s of [1, -1]) {
    F.ponta(m, { nome: s > 0 ? 'coroa_dir' : 'coroa_esq', grupo: C, a: [s * 2.2, 23.4, -3.0], b: [s * 3.6, 27.2, -3.4], r0: 1.5, r1: 0.3, n: 2, cor: PRETO });
    F.ponta(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: C, a: [s * 2.8, 21.6, -3.0], b: [s * 5.4, 23.0, -3.8], r0: 1.2, r1: 0.25, n: 1, cor: AMARELO_ESC });
  }
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-7.0, 17.4, -7.6], ate: [7.0, 19.8, -2.0], cor: PRETO, faces: { north: { pintar: (p) => {
    for (let x = 0; x < p.w; x++) { const h = Math.round((1 - serra(x, 3)) * p.h * 0.8); p.ret(x, p.h - h, 1, h, AMARELO); }
  } }, up: { pintar: (p) => p.ret(0, p.h - 2, p.w, 2, AMARELO) } } });

  // Espinhos pretos nos ombros e nas costas.
  for (const s of [1, -1]) {
    F.ponta(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', a: [s * 6.0, 17.6, -2.0], b: [s * 9.4, 22.6, -3.4], r0: 2.4, r1: 0.3, n: 2, cor: PRETO_ESC });
    for (let k = 0; k < 3; k++) F.ponta(m, { nome: `costas_${s > 0 ? 'd' : 'e'}_${k}`, grupo: 'corpo', a: [s * (3 + k * 2.6), 17.0 - k * 2.2, 7.4], b: [s * (4.4 + k * 3.4), 19.8 - k * 2.4, 12.4], r0: 2.0, r1: 0.3, n: 2, cor: PRETO_ESC });
  }

  // Braços longos que terminam em mãos-boca dentadas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g, grupo: g, pts: [[s * 9.6, 16.0, 0, 4.6], [s * 15.8, 16.4, 2.6, 4.0], [s * 19.0, 21.0, 4.4, 3.6], [s * 19.4, 27.0, 6.0, 3.6]], cor: PRETO, esp: 1 });
    elipsoide(m, { nome: g + '_palma', grupo: g, centro: [s * 19.6, 29.4, 6.0], raios: [3.0, 6.0, 2.8], camadas: 4, cor: PRETO });
    F.tubo(m, { nome: g + '_maxila', grupo: g, pts: [[s * 18.0, 30.4, 6.0, 4.0], [s * 18.2, 34.4, 6.0, 3.8], [s * 21.0, 37.0, 6.0, 3.4], [s * 24.6, 36.2, 6.0, 6.0], [s * 26.2, 34.0, 6.0, 1.6]], cor: PRETO, esp: 1 });
    F.tubo(m, { nome: g + '_mandibula', grupo: g, pts: [[s * 20.2, 28.0, 6.0, 3.6], [s * 23.6, 28.6, 6.0, 3.0], [s * 26.2, 30.6, 6.0, 2.0]], cor: PRETO, esp: 1 });
    [[18.6, 35.4], [20.8, 35.6], [22.8, 34.8]].forEach(([x, y], k) => F.ponta(m, { nome: `${g}_dente_c_${k}`, grupo: g, a: [s * (x + 1.6), y, 6.0], b: [s * (x + 1.9), y - 2.4, 6.0], r0: 1.3, r1: 0.2, n: 1, esp: 1.4, cor: DENTE }));
    [[20.4, 29.6], [22.6, 30.4]].forEach(([x, y], k) => F.ponta(m, { nome: `${g}_dente_b_${k}`, grupo: g, a: [s * (x + 1.6), y, 6.0], b: [s * (x + 1.4), y + 2.2, 6.0], r0: 1.2, r1: 0.2, n: 1, esp: 1.4, cor: DENTE }));
    F.ponta(m, { nome: g + '_espinho', grupo: g, a: [s * 17.0, 18.4, 3.0], b: [s * 15.0, 21.8, 5.6], r0: 1.6, r1: 0.25, n: 1, cor: PRETO_ESC });
  }

  // Pernas curtas e grossas com faixas amarelas em ziguezague e garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    const faixa = (x, y) => {
      const z1 = 3.0 + serra(x * s, 1.0) * 1.4, z2 = 5.6 + serra(x * s + 0.5, 1.0) * 1.2;
      return (y < z1 && y > z1 - 1.2) || (y < z2 && y > z2 - 0.8) ? AMARELO : null;
    };
    elipsoide(m, { nome: g, grupo: g, centro: [s * 8.4, 4.8, 1.0], raios: [4.2, 5.0, 4.6], passo: 1.0, chao: 0, cor: PRETO, mundo: faixa });
    [[-2.0, -1.0], [0, -1.6], [2.0, -1.0]].forEach(([dx, dz], k) => F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [s * 8.4 + dx, 1.2, -3.0], b: [s * 8.4 + dx * 1.2, 0.5, -5.0 + dz * 0.3], r0: 1.1, r1: 0.2, n: 1, cor: PRETO_ESC }));
  }

  // Cauda curta com bola espinhosa.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[7, 10, 6, 3.0], [11.6, 10.6, 8.6, 2.4], [15.4, 12.0, 8.4, 1.8]], cor: PRETO, esp: 1 });
  elipsoide(m, { nome: 'cauda_bola', grupo: 'cauda', centro: [16.6, 12.4, 8.2], raios: [1.8, 1.8, 1.8], camadas: 4, cor: PRETO });
  [[1, 0, 0], [0, 1, 0], [0, -1, 0], [0.7, 0.7, 0], [0.7, -0.7, 0], [0, 0, 1], [0, 0, -1]].forEach(([dx, dy, dz], k) =>
    F.ponta(m, { nome: 'cauda_espinho_' + k, grupo: 'cauda', a: [16.6 + dx * 1.2, 12.4 + dy * 1.2, 8.2 + dz * 1.2], b: [16.6 + dx * 3.2, 12.4 + dy * 3.2, 8.2 + dz * 3.2], r0: 1.0, r1: 0.2, n: 1, cor: PRETO_ESC }));

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 14,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    // desmaio: o braço esquerdo (lado que desce) se dobra para cima e o corpo baixa até encostar no chão
    extras: { faint: [P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, -90], [1.2, 0, 0, -90]]), P.pos('corpo', [[0, 0, 0, 0], [0.8, -11, 0, 0], [1.2, -11, 0, 0]])] } });
  return m;
}
module.exports = { montar };
