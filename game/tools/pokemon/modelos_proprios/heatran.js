'use strict';
// Heatran (#485) — aranha-caldeirão de lava: corpo em cúpula larga e baixa marrom-ferrugem com manchas
// laranja de lava e calombos cinza nas costas; capacete cinza-claro na frente com um anel em relevo no
// alto e dois chifres curtos para os lados; olhos laranja zangados sob o capacete; mandíbula em tigela
// cinza-escura com uma fileira de "dentes" cinza em volta da borda; quatro pernas grossas abertas, que
// sobem do corpo e descem em cones largos (sinos) com anel de calombos cinza, manchas laranja e garras
// cinza na base. Referência: arte oficial #485 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const FERRUGEM = '#8e3c22';
const FERRUGEM_ESC = '#6c2a17';
const FERRUGEM_CL = '#a6492a';
const LAVA = '#f2862a';
const LAVA_CL = '#ffb048';
const CINZA = '#c4c4c8';
const CINZA_CL = '#e2e2e6';
const CINZA_ESC = '#8e8e96';
const BOJO = '#4c4c55';
const BOJO_CL = '#6c6c76';
const OLHO = '#f07a1e';
const PRETO = '#1c1416';

// Manchas de lava por direção a partir do centro do corpo: [azimute (0 = frente, 90 = +X), elevação, raio] em graus.
const MANCHAS = [[25, 48, 13], [-40, 42, 12], [80, 20, 11], [-85, 26, 12], [130, 38, 14], [-135, 34, 13], [175, 50, 12], [10, 75, 9],
  [60, 62, 9], [-70, 66, 9], [105, 5, 8], [-110, 8, 9], [155, 12, 10], [-165, 18, 9]];
function lava(x, y, z, c, r) {
  const u = (x - c[0]) / r[0], v = (y - c[1]) / r[1], w = (z - c[2]) / r[2], n = Math.hypot(u, v, w) || 1;
  const d = [u / n, v / n, w / n];
  for (const [az, el, raio] of MANCHAS) {
    const a = az * Math.PI / 180, e = el * Math.PI / 180;
    const q = [Math.sin(a) * Math.cos(e), Math.sin(e), -Math.cos(a) * Math.cos(e)];
    const ang = Math.acos(Math.min(1, d[0] * q[0] + d[1] * q[1] + d[2] * q[2])) * 180 / Math.PI;
    if (ang < raio * 0.5) return LAVA_CL;
    if (ang < raio) return LAVA;
  }
  return null;
}

function montar() {
  const m = P.criar('heatran', { semente: 485 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 9, 0], 'raiz');
  grupo(m, 'cabeca', [0, 11, -6], 'corpo');
  const PERNAS = [['perna_fd', 1, -1], ['perna_fe', -1, -1], ['perna_td', 1, 1], ['perna_te', -1, 1]];
  for (const [g, s, f] of PERNAS) grupo(m, g, [7 * s, 11, 3.5 * f + 2], 'corpo');

  // Corpo: cúpula larga, mais alta atrás; barriga cinza-escura com sulcos.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 11.5, 3], raios: [9.6, 7.2, 9.2], chao: 4.6, passo: 1.0, cor: FERRUGEM, cor_topo: FERRUGEM_CL, escala: 2,
    mundo: (x, y, z) => {
      if (y < 7.6 && z < 9) return Math.abs((x + 20) % 2.4 - 1.2) < 0.3 ? BOJO_CL : BOJO;
      return lava(x, y, z, [0, 11.5, 3], [9.6, 7.2, 9.2]);
    } });
  // Calombos cinza nas costas.
  [[2.5, 18.4, 3, 1.6], [-2, 18.2, 6.5, 1.4], [5.5, 16.6, 8.5, 1.3], [-6, 16.4, 4, 1.4], [0.5, 17.4, 10.2, 1.2], [8.5, 14.2, 1.5, 1.2]].forEach(([x, y, z, r], i) =>
    elipsoide(m, { nome: 'calombo_' + i, grupo: 'corpo', centro: [x, y, z], raios: [r, r * 0.6, r], camadas: 2, cor: CINZA, cor_topo: CINZA_CL }));

  // Mandíbula em tigela, cinza-escura com sulcos verticais.
  elipsoide(m, { nome: 'mandibula', grupo: 'cabeca', centro: [0, 8.6, -4.6], raios: [6.8, 4.4, 5.6], passo: 1.0, cor: BOJO, cor_topo: BOJO_CL, escala: 2,
    mundo: (x, y, z) => (Math.abs((x + 20) % 2.0 - 1.0) < 0.28 ? '#3a3a42' : null) });
  // Rosto marrom entre capacete e mandíbula, com os olhos laranja zangados.
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-5.2, 10.6, -10.4], ate: [5.2, 13.4, -4], cor: FERRUGEM_ESC, semBorda: true, escala: 4,
    faces: { north: { pintar: (p) => {
      for (const s of [0.25, 0.75]) {
        P.elipse(p, p.w * s, p.h * 0.55, p.w * 0.14, p.h * 0.36, PRETO);
        P.elipse(p, p.w * s, p.h * 0.58, p.w * 0.11, p.h * 0.28, OLHO);
        P.elipse(p, p.w * s + (s < 0.5 ? 2 : -2), p.h * 0.6, p.w * 0.035, p.h * 0.22, PRETO);
        // pálpebra zangada: faixa escura inclinada em cima.
        for (let x = 0; x < p.w * 0.3; x++) { const xx = Math.round(p.w * s - p.w * 0.15 + x); const k = s < 0.5 ? x : p.w * 0.3 - x; p.ret(xx, 0, 1, Math.max(1, Math.round(1 + k * 0.18)), FERRUGEM_ESC); }
      }
    } } } });
  // Dentes: fileira de calombos cinza na borda da tigela.
  for (let i = 0; i < 9; i++) {
    const a = (-80 + i * 20) * Math.PI / 180;
    const x = Math.sin(a) * 6.4, z = -4.6 - Math.cos(a) * 5.6;
    cubo(m, { nome: 'dente_' + i, grupo: 'cabeca', de: [x - 0.75, 8.0, z - 0.75], ate: [x + 0.75, 10.8, z + 0.75], cor: CINZA, faces: { up: { cor: CINZA_CL }, north: { cor: CINZA_CL } },
      rot: [0, -(-80 + i * 20), 0], origem: [x, 9.4, z] });
    cubo(m, { nome: 'dente_ponta_' + i, grupo: 'cabeca', de: [x - 0.45, 7.2, z - 0.45], ate: [x + 0.45, 8.1, z + 0.45], cor: CINZA_ESC, rot: [0, -(-80 + i * 20), 0], origem: [x, 9.4, z] });
  }
  // Capacete cinza com anel em relevo e chifres laterais.
  elipsoide(m, { nome: 'capacete', grupo: 'cabeca', centro: [0, 15.0, -6.0], raios: [6.6, 4.8, 6.0], chao: 12.4, passo: 0.9, cor: CINZA, cor_topo: CINZA_CL, escala: 2 });
  cubo(m, { nome: 'aba', grupo: 'cabeca', de: [-5.6, 12.2, -11.6], ate: [5.6, 13.6, -6], cor: CINZA, faces: { north: { cor: CINZA_CL } } });
  cubo(m, { nome: 'anel', grupo: 'cabeca', de: [-2.8, 16.0, -11.8], ate: [2.8, 19.6, -10.4], cor: CINZA, rot: [-38, 0, 0], origem: [0, 17.8, -11.1], escala: 4, semBorda: true,
    faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, CINZA_ESC); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.36, p.h * 0.36, CINZA_CL); } } } });
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: 'cabeca', a: [5.6 * s, 14.4, -7.0], b: [10.6 * s, 15.8, -6.4], r0: 2.8, r1: 0.9, n: 3, cor: CINZA, esp: 0.9 });

  // Pernas: coxa grossa subindo do corpo até o joelho alto e sino largo descendo até o chão.
  for (const [g, s, f] of PERNAS) {
    const hz = 3.5 * f + 2, kx = 13.5 * s, kz = 6.5 * f + 2, px = 15.5 * s, pz = 8 * f + 2;
    F.tubo(m, { nome: g + '_coxa', grupo: g, esp: 1, pts: [[6.5 * s, 11, hz, 4.4], [kx, 13.6, kz, 4.0]], cor: FERRUGEM });
    elipsoide(m, { nome: g + '_joelho', grupo: g, centro: [kx, 13.2, kz], raios: [2.4, 2.2, 2.4], camadas: 3, cor: FERRUGEM, cor_topo: FERRUGEM_CL });
    // sino: fatias que alargam para baixo.
    const fat = [[10.6, 12.6, 2.0], [8.6, 10.6, 2.5], [6.4, 8.6, 3.0], [4.0, 6.4, 3.6], [1.6, 4.0, 4.2], [0, 1.6, 4.6]];
    const sino = fat.map(([a, b, r], i) => cubo(m, { nome: `${g}_sino_${i}`, grupo: g, de: [px - r, a, pz - r], ate: [px + r, b, pz + r], cor: i === 5 ? FERRUGEM_ESC : FERRUGEM,
      ocultar: i > 0 ? ['up'] : [] }));
    F.tubo(m, { nome: g + '_canela', grupo: g, esp: 1, pts: [[kx, 13.0, kz, 3.6], [px, 10.8, pz, 4.2]], cor: FERRUGEM });
    // manchas de lava no sino.
    F.pintarCubos(m, sino, (x, y, z) => {
      const a = Math.atan2(x - px, z - pz), k = Math.sin(a * 3 + s * 2 + f);
      if (y > 2.2 && y < 5.0 && k > 0.35) return LAVA;
      if (y > 7.4 && y < 9.6 && k < -0.5) return LAVA;
      return null;
    });
    // anel de calombos cinza no meio do sino e garras cinza na base.
    for (let k = 0; k < 6; k++) {
      const a = k * Math.PI / 3 + (s > 0 ? 0.3 : 0), x = px + Math.sin(a) * 3.1, z = pz + Math.cos(a) * 3.1;
      elipsoide(m, { nome: `${g}_calombo_${k}`, grupo: g, centro: [x, 7.2, z], raios: [1.25, 1.1, 1.25], camadas: 2, cor: CINZA, cor_topo: CINZA_CL });
    }
    for (let k = 0; k < 5; k++) {
      const a = (k * 72 + 20) * Math.PI / 180, x = px + Math.sin(a) * 4.5, z = pz + Math.cos(a) * 4.5;
      F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [x, 1.1, z], b: [x + Math.sin(a) * 3.0, 0.5, z + Math.cos(a) * 3.0], r0: 1.8, r1: 0.6, n: 2, cor: CINZA, esp: 0.8 });
    }
    // calombo cinza no joelho.
    elipsoide(m, { nome: g + '_calombo_joelho', grupo: g, centro: [kx + 0.6 * s, 15.0, kz], raios: [1.3, 0.9, 1.3], camadas: 2, cor: CINZA, cor_topo: CINZA_CL });
  }

  // Desmaio: deita sobre o lado, pernas recolhidas (o gerador ergue a raiz pela perna de −X).
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 16,
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]],
  });
  return m;
}
module.exports = { montar };
