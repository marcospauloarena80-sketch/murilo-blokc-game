'use strict';
// Pecharunt (#1025) — fantasminha roxo que flutua com a sua casca de pêssego-mochi aberta. Corpinho
// arredondado roxo-escuro (cabeça e corpo grandes e redondos, quase do tamanho da face das cascas) que se desfaz embaixo numa cauda de fumaça magenta-rosada, manchas escuras na
// barriga; cabeça com capuz roxo de duas pontinhas, rosto magenta com olhos brancos enviesados de
// malandro, boca com presinhas e bochechas em coração rosa; dos lados, as duas metades da casca: discos
// grandes e bojudos cinza-chumbo encostados no corpo, afinando numa única ponta no alto (gota), bojo magenta embaixo, face rosa em
// "balão de fala" brilhante e veios magenta na frente e nas costas; cauda de fumaça rosa visível de frente. Referência: arte oficial #1025 (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const { cubo, grupo, elipsoide } = P;

const ROXO = '#4a3478';
const ROXO_CL = '#6a4ea0';
const MAGENTA = '#c23a8e';
const MAGENTA_CL = '#e468b0';
const ROSA = '#ffa6e2';
const ROSA_FORTE = '#ff3fb8';
const ROSA_CORACAO = '#ff86cc';
const RACHA = '#ff4cc4';
const CHUMBO = '#3e3842';
const CHUMBO_CL = '#5a525e';
const BRANCO = '#fafafa';
const ESCURO = '#241a36';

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
  const m = P.criar('pecharunt', { semente: 1025 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 11.5, 0], 'corpo');
  grupo(m, 'cauda', [0, 5, 0], 'corpo');
  grupo(m, 'casca_dir', [4.4, 12, 1], 'corpo');
  grupo(m, 'casca_esq', [-4.4, 12, 1], 'corpo');
  grupo(m, 'asa_dir', [4.4, 12, 1], 'casca_dir');
  grupo(m, 'asa_esq', [-4.4, 12, 1], 'casca_esq');

  // Corpinho roxo com manchas escuras, cauda de fumaça.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 8.4, 0.4], raios: [4.4, 4.0, 3.9], passo: 0.45, escala: 2, cor: MAGENTA, cor_topo: ROXO,
    mundo: (x, y, z) => ((Math.hypot(x - 1.6, y - 6.6) < 0.8 || Math.hypot(x + 0.8, y - 5.8) < 0.7 || Math.hypot(x - 2.8, y - 8.0) < 0.6) && z < -1.4 ? ESCURO : null) });
  A.tubo(m, { nome: 'fumaca', grupo: 'cauda', esp: 0.8, cor: (i) => [MAGENTA, MAGENTA_CL, ROSA_CORACAO, ROSA, ROSA][i],
    pts: [[0, 5.4, -0.2, 4.4], [0.8, 3.2, -0.6, 3.4], [-0.6, 2.0, -0.6, 2.6], [0.6, 1.2, -0.2, 1.8], [2.4, 0.4, 0.2, 1.2], [3.6, 0.6, 0.4, 0.7]] });

  // Cabeça: capuz roxo de duas pontinhas, rosto magenta com olhos de malandro e corações.
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 13.8, -0.2], raios: [4.8, 3.8, 4.2], passo: 0.4, escala: 2, cor: ROXO, cor_topo: ROXO_CL });
  for (const s of [1, -1]) A.ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [2.4 * s, 16.8, 0.4], b: [5.4 * s, 16.4, 1.4], r0: 2.2, r1: 0.4, n: 3, curva: [0, 2.6, 0], cor: ROXO });
  for (const s of [1, -1]) A.ponta(m, { nome: 'cacho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [4.2 * s, 13.0, 0.0], b: [6.8 * s, 9.2, 0.6], r0: 2.0, r1: 0.5, n: 4, curva: [1.4 * s, 0, 0], cor: ROXO });
  A.decal(m, cab, { nome: 'rosto', grupo: 'cabeca', x: [-3.8, 3.8], y: [10.6, 16.0], cor: ROXO, saliencia: 0.3, escala: 6, pintar: (p) => {
    p.ret(0, 0, p.w, p.h, ROXO); // cantos do capuz: rosto arredondado, não quadrado
    P.elipse(p, p.w / 2, p.h * 0.56, p.w / 2, p.h * 0.46, MAGENTA);
    // franja do capuz descendo em ponta no meio da testa
    for (let y = 0; y < p.h * 0.2; y++) { const w = Math.round(p.w * 0.36 * (1 - y / (p.h * 0.2))); p.ret(Math.round(p.w / 2 - w), y, w * 2, 1, ROXO); }
    for (const s of [-1, 1]) {
      const cx = p.w / 2 + s * p.w * 0.2;
      for (let u = -3; u <= 3; u++) p.ret(Math.round(cx + u), Math.round(p.h * 0.28 + u * s * 0.5), 1, 3, BRANCO);
      p.px(Math.round(cx - s), Math.round(p.h * 0.36), ESCURO);
      // coração rosa
      const hx = p.w / 2 + s * p.w * 0.27, hy = p.h * 0.72;
      P.elipse(p, hx - 1.2, hy - 0.6, 1.4, 1.2, ROSA_CORACAO); P.elipse(p, hx + 1.2, hy - 0.6, 1.4, 1.2, ROSA_CORACAO); P.losango(p, hx, hy + 0.6, 2.4, 2.0, ROSA_CORACAO);
    }
    p.ret(Math.round(p.w * 0.38), Math.round(p.h * 0.6), Math.round(p.w * 0.24), 2, ESCURO);
    p.ret(Math.round(p.w * 0.4), Math.round(p.h * 0.6), 1, 2, BRANCO); p.ret(Math.round(p.w * 0.58), Math.round(p.h * 0.6), 1, 2, BRANCO);
  } });

  // Metades da casca: disco liso cinza-chumbo (montado deitado — fatias empilhadas na espessura, contorno
  // redondo sem degraus — e depois girado de pé, com a face para a frente e o alto inclinado para fora,
  // como na arte), afinando numa ponta em gota no alto-fora; veios magenta; face rosa em "balão de fala";
  // bojo magenta embaixo.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    const cx = 10.8 * s, cy = 13.4, cz = 1.6, ESP = 5.2, inc = -20 * s;
    const n0 = m.cubos.length;
    // (quadro deitado: x = para fora, y = espessura (y+ vira frente), z = para cima)
    // Disco de 16 lados: em cada fatia da espessura, 4 retângulos girados de 22,5° em torno do eixo do
    // disco (contorno redondo); perfil de lente gorda (borda arredondada, não placa fina).
    const R = 7.2, NF = 9, FR = 0.55; // frente achatada (corta a lente em t = FR) para a face rosa assentar
    for (let k = 0; k < NF; k++) {
      const a = cy - ESP + (ESP * (1 + FR)) * k / NF, b = a + ESP * (1 + FR) / NF, t = ((a + b) / 2 - cy) / ESP;
      const f = 0.5 + 0.5 * Math.sqrt(Math.max(0, 1 - t * t)), r = R * f;
      const cor = P.mistura(CHUMBO, CHUMBO_CL, (t + 1) / 2);
      // 8 réguas finas giradas de 22,5° = polígono de 16 lados (contorno redondo, sem pontas)
      for (let q = 0; q < 8; q++) cubo(m, { nome: `casca_${g}_${k}_${q}`, grupo: g, de: [cx - r, a + q * 0.003, cz - r * 0.2], ate: [cx + r, b - q * 0.003, cz + r * 0.2], cor, semBorda: true, ruido: 0.012,
        rot: [0, q * 22.5, 0], origem: [cx, (a + b) / 2, cz], escala: 1, ocultar: k > 0 ? ['down'] : [] });
    }
    // ponta em gota: quadrados girados 45° (um canto apontando para o alto-fora), meio enterrados no disco —
    // o contorno vira uma gota lisa; o segundo, menor e mais fino, afina a ponta.
    // (no quadro deitado a ponta sai a 5° da vertical; com a inclinação de 20° do disco fica a ~25°, como na arte;
    // o giro em Y deitado vira giro em −Z de pé: −40° deixa o canto do quadrado apontando nessa direção)
    const th = 5 * Math.PI / 180, d = [s * Math.sin(th), 0, Math.cos(th)];
    for (const [k, a, dist, h] of [[0, 4.4, 6.2, 2.2], [1, 2.6, 8.4, 1.2]]) {
      const c = [cx + d[0] * dist, cy, cz + d[2] * dist];
      cubo(m, { nome: `ponta_${g}_${k}`, grupo: g, de: [c[0] - a / 2, c[1] - h, c[2] - a / 2], ate: [c[0] + a / 2, c[1] + h, c[2] + a / 2], cor: k ? CHUMBO_CL : CHUMBO,
        rot: [0, -40 * s, 0], origem: c, semBorda: true, escala: 2 });
    }
    // gira tudo para ficar de pé (y → −z) e inclina o alto para fora
    girar(m.cubos.slice(n0), [cx, cy, cz], mul(rz(inc), rx(-90)));
    // face rosa em balão (no mundo, já de pé), na frente do disco, com a mesma inclinação
    cubo(m, { nome: 'face_' + g, grupo: g, de: [cx - 4.6, cy - 4.4, cz - ESP * FR - 0.3], ate: [cx + 4.6, cy + 4.6, cz - ESP * FR + 1.2], cor: CHUMBO, semBorda: true, ruido: 0, escala: 6,
      rot: [0, 0, inc], origem: [cx, cy, cz], faces: { north: { pintar: (p) => {
      p.ret(0, 0, p.w, p.h, CHUMBO);
      // balão de fala rosa com aro brilhante e bico apontando para a ponta (alto-fora; na face north u cresce para −X)
      const bx = s > 0 ? p.w * 0.2 : p.w * 0.8, ex = p.w / 2, ey = p.h * 0.56;
      for (let k = 0; k <= 12; k++) {
        const t = k / 12, y = Math.round(p.h * (0.02 + t * 0.3)), meio = bx + (ex - bx) * t * 0.45, larg = 2 + t * p.w * 0.36;
        p.ret(Math.round(meio - larg / 2) - 1, y, Math.round(larg) + 2, 1, ROSA_FORTE);
      }
      P.elipse(p, ex, ey, p.w * 0.47, p.h * 0.43, ROSA_FORTE);
      for (let k = 1; k <= 12; k++) {
        const t = k / 12, y = Math.round(p.h * (0.02 + t * 0.3)) + 1, meio = bx + (ex - bx) * t * 0.45, larg = t * p.w * 0.36;
        if (larg > 0) p.ret(Math.round(meio - larg / 2), y, Math.round(larg), 1, ROSA);
      }
      P.elipse(p, ex, ey, p.w * 0.41, p.h * 0.37, ROSA);
      P.elipse(p, ex - p.w * 0.1, ey - p.h * 0.12, p.w * 0.12, p.h * 0.08, '#ffd2f0');
      for (const [u, v, du, dv] of [[0.04, 0.6, 0.1, -0.02], [0.96, 0.6, -0.1, -0.02], [0.5, 0.99, 0, -0.08], [0.18, 0.92, 0.07, -0.08], [0.82, 0.92, -0.07, -0.08]]) {
        const x0 = Math.round(p.w * u), y0 = Math.round(p.h * v), x1 = Math.round(p.w * (u + du)), y1 = Math.round(p.h * (v + dv));
        P.linha(p, x0, y0, x1, y1, RACHA); P.linha(p, x0 + 1, y0, x1 + 1, y1, RACHA);
      }
    } } } });
    // costas da casca: placa escura com veios magenta irradiando
    cubo(m, { nome: 'costas_' + g, grupo: g, de: [cx - 4.8, cy - 4.8, cz + ESP - 1.4], ate: [cx + 4.8, cy + 4.8, cz + ESP + 0.3], cor: CHUMBO, semBorda: true, ruido: 0, escala: 6,
      rot: [0, 0, inc], origem: [cx, cy, cz], faces: { south: { pintar: (p) => {
        p.ret(0, 0, p.w, p.h, CHUMBO);
        for (const ang of [20, 80, 140, 200, 260, 320]) { const c = Math.cos(ang * Math.PI / 180), sn = Math.sin(ang * Math.PI / 180);
          const x0 = p.w / 2 + c * p.w * 0.12, y0 = p.h / 2 + sn * p.h * 0.12, x1 = p.w / 2 + c * p.w * 0.5, y1 = p.h / 2 + sn * p.h * 0.5;
          P.linha(p, Math.round(x0), Math.round(y0), Math.round(x1), Math.round(y1), RACHA); P.linha(p, Math.round(x0) + 1, Math.round(y0), Math.round(x1) + 1, Math.round(y1), RACHA); }
      } } } });
    // bojo magenta embaixo de cada metade (a polpa do pêssego-mochi aparecendo)
    elipsoide(m, { nome: 'polpa_' + g, grupo: g, centro: [cx + 0.4 * s, cy - 6.6, 1.8], raios: [3.4, 2.6, 2.8], passo: 0.5, cor: MAGENTA, cor_topo: MAGENTA_CL, escala: 2 });
  }

  // Desmaio: as cascas dobram para trás (deitadas) e o corpo desce até encostar no chão.
  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 4.4);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]]),
    P.rot('casca_dir', [[0, 0, 0, 0], [0.8, 0, -80, 0], [1.2, 0, -80, 0]]), P.rot('casca_esq', [[0, 0, 0, 0], [0.8, 0, 80, 0], [1.2, 0, 80, 0]])];
  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: [['asa_dir', 1], ['asa_esq', -1]], andar: 'flutuar', extras: { faint: desmaio } });
  return m;
}
module.exports = { montar };
