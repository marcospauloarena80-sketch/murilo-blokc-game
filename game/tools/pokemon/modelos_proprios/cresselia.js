'use strict';
// Cresselia (#488) — cisne lunar que flutua: corpo em gota azul-claro deitado, com a barriga e a frente
// do pescoço creme-amarelas e uma cauda azul em ponta para trás; pescoço fino e comprido subindo até a
// cabeça pequena de focinho creme em bico; uma lua crescente amarela grande emoldurando a cabeça por
// trás (ponta de baixo à frente do rosto, ponta de cima para trás); bochechas em bulbo magenta com o
// olhinho rosa; duas "asas" de fita rosa em laço grande subindo atrás e duas laçadas menores embaixo;
// botões magenta de pétalas creme nos flancos. Referência: arte oficial #488 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const AZUL = '#a3bfe6';
const AZUL_CL = '#c2d6f2';
const AZUL_ESC = '#7f9ccb';
const CREME = '#f4d68e';
const CREME_CL = '#fbe6ad';
const MAGENTA = '#b0567f';
const MAGENTA_CL = '#cc79a0';
const ROSA = '#ec9fc4';
const ROSA_CL = '#f6c6dc';
const ROSA_ESC = '#d47aa6';
const OLHO = '#c4417e';

// Asa de fita: laço em crescente desenhado no plano local XY (fino em Z), em faixas horizontais de cubos,
// todos girados juntos em volta da base. dir = direção do laço no plano; L = meio comprimento; W = meia
// largura; s = lado (+1 = +X). O vazado é uma elipse interna deslocada, deixando a fita mais larga por fora.
function fita(m, nome, g, base, rot, dir, L, W, s) {
  const [dx, dy] = dir, n = Math.hypot(dx, dy), ux = dx / n, uy = dy / n;
  const dentro = (x, y) => {
    const al = x * ux + y * uy, at = -x * uy + y * ux;
    const fora = ((al - L) / L) ** 2 + (at / W) ** 2 <= 1;
    const vaz = ((al - L - 0.6) / (L - 2.2)) ** 2 + ((at + W * 0.28) / (W * 0.55)) ** 2 <= 1;
    return fora && !vaz;
  };
  const cubos = [];
  const xs = [], ys = [];
  for (const t of [0, 0.5, 1]) { xs.push(ux * 2 * L * t); ys.push(uy * 2 * L * t); }
  const ext = L * 2 + W;
  const H = 0.7;
  for (let y = -ext; y < ext; y += H) {
    let ini = null;
    for (let x = -ext; x <= ext + 0.25; x += 0.25) {
      const ok = x <= ext && dentro(x + 0.125, y + H / 2);
      if (ok && ini == null) ini = x;
      if (!ok && ini != null) {
        const x0 = ini, x1 = x;
        const de = [base[0] + s * (s > 0 ? x0 : x1), base[1] + y, base[2] - 0.4], ate = [base[0] + s * (s > 0 ? x1 : x0), base[1] + y + H, base[2] + 0.4];
        cubos.push(P.cubo(m, { nome: `${nome}_${cubos.length}`, grupo: g, de, ate, cor: ROSA, rot: [rot[0], rot[1] * s, rot[2] * s], origem: base, escala: 3, semBorda: true, ruido: 0.01 }));
        ini = null;
      }
    }
  }
  // degradê: rosa-claro por dentro, rosa forte na borda de fora.
  F.pintarCubos(m, cubos, (x, y) => {
    const lx = (x - base[0]) * s, ly = y - base[1];
    const al = lx * ux + ly * uy, at = -lx * uy + ly * ux;
    const r = ((al - L) / L) ** 2 + (at / W) ** 2;
    return r > 0.72 ? ROSA_ESC : r > 0.45 ? ROSA : ROSA_CL;
  });
  return cubos;
}

function montar() {
  const m = P.criar('cresselia', { semente: 488 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 1], 'raiz');
  grupo(m, 'cabeca', [0, 24, -4.5], 'corpo');
  grupo(m, 'asa_dir', [3.2, 12.5, 3.5], 'corpo');
  grupo(m, 'asa_esq', [-3.2, 12.5, 3.5], 'corpo');
  grupo(m, 'laco_dir', [2.6, 7, 2], 'corpo');
  grupo(m, 'laco_esq', [-2.6, 7, 2], 'corpo');
  grupo(m, 'cauda', [0, 10, 7], 'corpo');

  // Corpo em gota deitada: azul em cima, creme na barriga.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 10, 2], raios: [4.6, 4.2, 6.6], passo: 0.9, cor: AZUL_ESC, cor_topo: AZUL_CL, escala: 2,
    mundo: (x, y, z) => (y < 8.2 + Math.max(0, -z - 1) * 0.6 && z < 6 ? CREME : null) });
  // Cauda em ponta para trás, creme por baixo.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.8, pts: [[0, 10.4, 6.5, 4.4], [0, 11.0, 10.5, 2.8], [0, 11.8, 14.0, 1.4], [0, 12.4, 16.2, 0.5]], cor: AZUL,
    faces: { down: { cor: CREME } } });
  // Pescoço fino e comprido, frente creme.
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1, pts: [[0, 12.0, -2.0, 4.4], [0, 16.5, -4.4, 2.8], [0, 21.0, -5.0, 1.9], [0, 24.5, -4.4, 1.8]], cor: AZUL,
    faces: { north: { cor: CREME }, down: { cor: CREME } } });

  // Cabeça pequena com focinho em bico.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 25.6, -4.6], raios: [1.9, 2.0, 2.4], camadas: 4, cor: CREME, cor_topo: CREME_CL });
  F.ponta(m, { nome: 'bico', grupo: 'cabeca', a: [0, 25.4, -6.4], b: [0, 23.8, -10.0], r0: 1.8, r1: 0.4, n: 3, cor: CREME });
  // Bochechas em bulbo magenta com o olho rosa.
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'bulbo_' + n, grupo: 'cabeca', centro: [1.5 * s, 26.0, -4.0], raios: [1.3, 2.1, 2.2], camadas: 4, cor: MAGENTA, cor_topo: MAGENTA_CL });
    cubo(m, { nome: 'olho_' + n, grupo: 'cabeca', de: s > 0 ? [2.0, 25.0, -6.6] : [-2.5, 25.0, -6.6], ate: s > 0 ? [2.5, 26.6, -4.6] : [-2.0, 26.6, -4.6], cor: CREME_CL, semBorda: true, escala: 6,
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.42, p.h * 0.36, OLHO); P.elipse(p, p.w * 0.45, p.h * 0.42, p.w * 0.12, p.h * 0.1, '#ffffff'); } } } });
  }
  // Lua crescente: "C" no plano YZ aberto para a frente, convexo atrás da cabeça; grosso no meio.
  const LC = [0, 27.0, -6.5], R = 5.6;
  const arco = [];
  for (let i = 0; i <= 10; i++) {
    const ang = (-25 + i * 22.5) * Math.PI / 180; // 0 = em cima, 90 = atrás, 180 = embaixo
    const t = i / 10, w = 0.45 + 1.25 * Math.sin(Math.PI * t);
    arco.push([0, LC[1] + Math.cos(ang) * R, LC[2] + Math.sin(ang) * R, w]);
  }
  F.tubo(m, { nome: 'lua', grupo: 'cabeca', pts: arco, esp: 1.9, cor: (i) => (i % 2 ? '#f2cc6e' : '#f7d77f'), sobra: 0.4 });

  // Asas de fita rosa: dois laços grandes atrás, subindo para fora; dois menores embaixo.
  fita(m, 'asa_dir', 'asa_dir', [3.2, 12.5, 3.5], [0, -45, 0], [0.55, 0.83], 9.5, 4.4, 1);
  fita(m, 'asa_esq', 'asa_esq', [-3.2, 12.5, 3.5], [0, -45, 0], [0.55, 0.83], 9.5, 4.4, -1);
  fita(m, 'laco_dir', 'laco_dir', [2.6, 7.4, 1.0], [0, 30, 0], [0.62, -0.78], 4.7, 2.6, 1);
  fita(m, 'laco_esq', 'laco_esq', [-2.6, 7.4, 3.0], [0, -40, 0], [0.62, -0.78], 4.7, 2.6, -1);

  // Botões magenta com pétalas creme nos flancos.
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'botao_' + n, grupo: 'corpo', centro: [4.2 * s, 8.4, -0.4], raios: [1.4, 1.9, 1.9], camadas: 3, cor: MAGENTA, cor_topo: MAGENTA_CL });
    for (const [dz, rz] of [[-1.6, 30], [1.6, -30]])
      cubo(m, { nome: `petala_${n}_${dz > 0 ? 't' : 'f'}`, grupo: 'corpo', de: [4.4 * s - 0.6, 6.4, -0.4 + dz - 0.6], ate: [4.4 * s + 0.6, 10.2, -0.4 + dz + 0.6], cor: CREME,
        rot: [rz, 0, 0], origem: [4.4 * s, 7, -0.4 + dz] });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'flutuar', voa: true,
    asas: [['asa_dir', 1], ['asa_esq', -1], ['laco_dir', -0.5], ['laco_esq', 0.5]],
  });
  return m;
}
module.exports = { montar };
