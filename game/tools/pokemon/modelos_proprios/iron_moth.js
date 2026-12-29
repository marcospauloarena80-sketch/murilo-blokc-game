'use strict';
// Iron Moth (#994) — Paradoxo futuro da Volcarona: mariposa-robô que flutua. Cabeça em máscara branca com
// os buracos escuros do rosto da Volcarona (dois olhos grandes inclinados e dois pequenos embaixo), gorro
// preto com um "X" laranja na testa e dois chifres vermelhos curvos de miolo escuro; espinhos vermelhos
// nas laterais da máscara e gola de pontas brancas; abdome em cápsula cinza-chumbo segmentada com placas
// azul-gelo nos flancos e ponta escura, pendendo para baixo e para trás; seis asas soltas em pipa laranja
// (borda mais escura, pontinhos brilhantes, triângulo escuro no meio e capa vermelha na raiz) irradiando
// em volta do corpo como um sol. Referência: arte oficial #994 (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#f4f5f7';
const BRANCO_ESC = '#c9cdd4';
const PRETO = '#26262c';
const CHUMBO = '#3c3f47';
const CHUMBO_CL = '#565a64';
const GELO = '#b7d6dc';
const GELO_ESC = '#86aab3';
const VERMELHO = '#d43a2c';
const VERMELHO_ESC = '#8e2219';
const LARANJA = '#ffb04e';
const LARANJA_ESC = '#e5822a';
const LARANJA_CL = '#ffe0a8';

const C = [0, 19, 1.4]; // centro das asas

// Asa em pipa: construída reta ao longo de +Y a partir do centro C (fileiras de cubos que alargam até ~55%
// do comprimento e afinam até a ponta) e girada inteira em Z em volta de C; pintura pelas coordenadas
// locais (sem rotação): capa vermelha na raiz, borda laranja-escura, pontinhos e triângulo escuro.
function asa(m, g, s, ang, k) {
  const t0 = 4, t1 = 19.5, tm = 11.2, HW = 4.4;
  const hw = (t) => (t < tm ? 1.2 + (HW - 1.2) * (t - t0) / (tm - t0) : HW * (1 - (t - tm) / (t1 - tm)) + 0.25);
  const cubos = [];
  for (let t = t0; t < t1; t += 1) {
    const w = hw(t + 0.5);
    cubos.push(cubo(m, { nome: `asa_${g}_${k}_${t}`, grupo: g, de: [C[0] - w, C[1] + t, C[2] + 0.1], ate: [C[0] + w, C[1] + t + 1, C[2] + 0.9], cor: LARANJA, escala: 3, semBorda: true, ruido: 0.02,
      rot: [0, 0, -ang * s], origem: C }));
  }
  F.pintarCubos(m, cubos, (x, y, z, face) => {
    const t = y - C[1], dx = x - C[0];
    if (t < 6) return t < 5.2 ? VERMELHO : VERMELHO_ESC;
    if (Math.abs(dx) > hw(t) - 0.45) return LARANJA_ESC;
    const tri = t > 10.4 && t < 14.6 && Math.abs(dx) < 1.7 * (14.6 - t) / 4.2;
    if (tri && (face === 'north' || face === 'south')) return PRETO;
    const h = Math.sin(x * 12.9898 + y * 78.233 + k * 3.1) * 43758.5453;
    return h - Math.floor(h) > 0.95 ? LARANJA_CL : null;
  });
}

function montar() {
  const m = P.criar('iron_moth', { semente: 994 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 1], 'raiz');
  grupo(m, 'cabeca', [0, 18.5, 0], 'corpo');
  grupo(m, 'cauda', [0, 15, 1.5], 'corpo');
  grupo(m, 'asas_dir', C, 'corpo');
  grupo(m, 'asas_esq', C, 'corpo');
  grupo(m, 'asa_dir', C, 'asas_dir');
  grupo(m, 'asa_esq', C, 'asas_esq');

  // Cabeça: máscara branca com os buracos escuros; gorro preto com X laranja; chifres vermelhos.
  elipsoide(m, { nome: 'mascara', grupo: 'cabeca', centro: [0, 21.4, -0.6], raios: [4.4, 4.2, 3.8], passo: 0.8, cor: BRANCO_ESC, cor_topo: BRANCO,
    mundo: (x, y, z) => {
      if (z > -1.2) return null;
      const ax = Math.abs(x);
      const olhoG = ((ax - 2.3) / 1.15) ** 2 + ((y - 21.4 - (ax - 2.3) * 0.5) / 1.6) ** 2 <= 1;
      const olhoP = ((ax - 1.0) / 0.7) ** 2 + ((y - 18.9) / 0.8) ** 2 <= 1;
      return olhoG || olhoP ? PRETO : null;
    } });
  elipsoide(m, { nome: 'gorro', grupo: 'cabeca', centro: [0, 24.0, 0.2], raios: [3.9, 2.6, 3.7], passo: 0.8, cor: PRETO, chao: 22.6,
    mundo: (x, y, z) => (z < -1.5 && (Math.abs(Math.abs(x) - (y - 22.6) * 0.55) < 0.32) && y < 25.2 ? LARANJA : null) });
  for (const s of [1, -1]) {
    const n = s > 0 ? 'chifre_dir' : 'chifre_esq';
    A.tubo(m, { nome: n, grupo: 'cabeca', esp: 0.9, cor: (i) => (i === 1 ? VERMELHO_ESC : VERMELHO),
      pts: [[1.9 * s, 25.4, 0.2, 1.5], [3.4 * s, 27.6, 0.6, 1.3], [4.6 * s, 30.0, 1.2, 1.1], [4.3 * s, 32.0, 1.6, 0.8], [3.2 * s, 32.8, 1.6, 0.5]] });
    // espinhos vermelhos nas laterais da máscara
    A.ponta(m, { nome: 'espinho_' + n, grupo: 'cabeca', a: [3.9 * s, 20.4, -0.6], b: [6.0 * s, 18.6, -0.4], r0: 1.5, r1: 0.4, n: 2, cor: VERMELHO });
  }
  // Gola de pontas brancas sob a máscara.
  for (let i = 0; i < 7; i++) {
    const a = (-75 + i * 25) * Math.PI / 180;
    A.ponta(m, { nome: 'gola_' + i, grupo: 'corpo', a: [Math.sin(a) * 2.4, 17.6, -Math.cos(a) * 2.2 + 0.6], b: [Math.sin(a) * 4.4, 15.8, -Math.cos(a) * 3.6 + 0.6], r0: 1.1, r1: 0.3, n: 2, cor: BRANCO });
  }
  elipsoide(m, { nome: 'torax', grupo: 'corpo', centro: [0, 17.2, 0.8], raios: [2.8, 1.8, 2.8], camadas: 3, cor: CHUMBO });

  // Abdome: cápsula segmentada, flancos azul-gelo, ponta escura; pende para baixo e para trás.
  const seg = [[0, 16.4, 1.4, 6.8], [0, 13.0, 2.8, 8.4], [0, 9.4, 4.0, 8.2], [0, 6.4, 5.0, 6.6], [0, 4.2, 5.8, 3.8], [0, 2.8, 6.2, 1.4]];
  A.tubo(m, { nome: 'abdome', grupo: 'cauda', esp: 1, escala: 3, sobra: 0.2, cor: (i) => (i >= 4 ? PRETO : (i % 2 ? CHUMBO_CL : CHUMBO)), pts: seg,
    faces: { east: { pintar: (p) => { p.ret(Math.round(p.w * 0.15), 1, Math.round(p.w * 0.7), p.h - 2, GELO); p.ret(Math.round(p.w * 0.15), p.h - 2, Math.round(p.w * 0.7), 1, GELO_ESC); } },
      west: { pintar: (p) => { p.ret(Math.round(p.w * 0.15), 1, Math.round(p.w * 0.7), p.h - 2, GELO); p.ret(Math.round(p.w * 0.15), p.h - 2, Math.round(p.w * 0.7), 1, GELO_ESC); } } } });

  // Seis asas em pipa irradiando do corpo (ângulo a partir do alto).
  [38, 92, 142].forEach((ang, k) => { asa(m, 'asa_dir', 1, ang, k); asa(m, 'asa_esq', -1, ang, k); });

  // Desmaio: as asas dobram para trás (deitadas) e o corpo desce até encostar no chão.
  const cx = P.caixa(m);
  const desce = Math.max(0, -cx.min[0] * 0.9 - 4.0);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]]),
    P.rot('asas_dir', [[0, 0, 0, 0], [0.8, 0, -75, 0], [1.2, 0, -75, 0]]), P.rot('asas_esq', [[0, 0, 0, 0], [0.8, 0, 75, 0], [1.2, 0, 75, 0]])];
  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: [['asa_dir', 1], ['asa_esq', -1]], andar: 'flutuar', voa: true, extras: { faint: desmaio } });
  return m;
}
module.exports = { montar };
