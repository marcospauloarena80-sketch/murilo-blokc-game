'use strict';
// Xurkitree (#796) — Ultracriatura de cabos elétricos: corpo, braços e pernas feitos de feixes de fios
// pretos, presos por abraçadeiras brancas com pequenas "folhas" isolantes brancas; cabeça em estrela de
// cristais brancos-gelo espetados em todas as direções; mãos com um disco de cobre de onde saem fios de
// cobre retorcidos (como raízes); pés pretos com pinos laranja de tomada. Referência: arte oficial #796.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const CABO = '#2c2d2a';
const CABO_CLARO = '#46484a';
const BRANCO = '#eef3f2';
const GELO = '#e2eef2';
const GELO_ESC = '#c4d6dc';
const COBRE = '#c9823a';
const COBRE_ESC = '#9a5a24';
const LARANJA = '#e98a34';

// Curva suave (Catmull-Rom) pelos pontos de controle [x, y, z, largura?]: k amostras por trecho.
function curva(ctrl, k = 3) {
  const out = [];
  const P_ = (i) => ctrl[Math.max(0, Math.min(ctrl.length - 1, i))];
  for (let i = 0; i < ctrl.length - 1; i++) {
    for (let j = 0; j < k; j++) {
      const t = j / k, t2 = t * t, t3 = t2 * t;
      const p0 = P_(i - 1), p1 = P_(i), p2 = P_(i + 1), p3 = P_(i + 2);
      out.push([0, 1, 2, 3].map(e => {
        const a = p0[e] != null ? p0[e] : p1[e], b = p1[e], c = p2[e], d = p3[e] != null ? p3[e] : c;
        return 0.5 * (2 * b + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3);
      }));
    }
  }
  out.push(ctrl[ctrl.length - 1].slice());
  return out;
}
// Cabo sinuoso: curva suave em muitos cubos girados (sem quinas de segmento reto).
const cabo = (m, nome, grupoN, ctrl, w, cor) => F.tuboC(m, { nome, grupo: grupoN, pts: curva(ctrl.map(p => [p[0], p[1], p[2], p[3] != null ? p[3] : w])), esp: 1,
  cor: cor || ((i) => ((i >> 1) % 2 ? CABO : CABO_CLARO)) });
// Ponto e direção da curva na fração t (para prender isoladores).
function noCabo(ctrl, t) {
  const c = curva(ctrl, 6), f = t * (c.length - 1), i = Math.min(c.length - 2, Math.floor(f)), u = f - i;
  const p = [0, 1, 2].map(e => c[i][e] + (c[i + 1][e] - c[i][e]) * u);
  const d = [0, 1, 2].map(e => c[i + 1][e] - c[i][e]), n = Math.hypot(...d) || 1;
  return { p, d: d.map(v => v / n) };
}
// Isolador: anel branco em volta do feixe e três pétalas brancas em folha abertas para fora.
function isolador(m, nome, g, ctrl, t, r, giro = 0) {
  const { p, d } = noCabo(ctrl, t);
  F.tuboC(m, { nome: nome + '_anel', grupo: g, pts: [[p[0] - d[0] * 0.5, p[1] - d[1] * 0.5, p[2] - d[2] * 0.5, r * 2], [p[0] + d[0] * 0.5, p[1] + d[1] * 0.5, p[2] + d[2] * 0.5, r * 2]], esp: 1, cor: BRANCO, sobra: 0 });
  // base ortonormal em volta do cabo
  const up = Math.abs(d[2]) < 0.9 ? [0, 0, 1] : [1, 0, 0];
  const u = [d[1] * up[2] - d[2] * up[1], d[2] * up[0] - d[0] * up[2], d[0] * up[1] - d[1] * up[0]], nu = Math.hypot(...u);
  const e1 = u.map(v => v / nu), e2 = [d[1] * e1[2] - d[2] * e1[1], d[2] * e1[0] - d[0] * e1[2], d[0] * e1[1] - d[1] * e1[0]];
  for (let k = 0; k < 3; k++) {
    const a = giro + k * 2 * Math.PI / 3, o = [0, 1, 2].map(e => e1[e] * Math.cos(a) + e2[e] * Math.sin(a));
    // pétala sai inclinada para cima ao longo do cabo
    const dir = [0, 1, 2].map(e => o[e] * 0.85 + d[e] * 0.5);
    const at = (L, w) => [p[0] + o[0] * r * 0.8 + dir[0] * L, p[1] + o[1] * r * 0.8 + dir[1] * L, p[2] + o[2] * r * 0.8 + dir[2] * L, w];
    F.tuboC(m, { nome: `${nome}_petala_${k}`, grupo: g, pts: [at(0, 0.5), at(1.0, 1.4), at(2.2, 1.5), at(3.2, 0.9), at(3.8, 0.3)], esp: 0.3, cor: k % 2 ? GELO : BRANCO,
      pintar: (pp) => pp.linhaV(Math.floor(pp.w / 2), 0, pp.h - 1, GELO_ESC) });
  }
}

// Desmaio assentado: avalia a pose final do 'faint' (rotações dos grupos; X e Y de animação invertidos como
// no Blockbench) e põe a raiz na altura em que o ponto mais baixo do modelo encosta no chão (nem enterra,
// nem fica apoiado no ar).
function assentarDesmaio(m) {
  const an = m.animacoes.find(a => a.nome === 'faint');
  const fim = (c) => c.chaves[c.chaves.length - 1].slice(1);
  const R = {}, T = {};
  for (const c of an.canais) {
    if (c.canal === 'rotation') R[c.grupo] = fim(c);
    else if (c.canal === 'position' && c.grupo !== 'raiz') T[c.grupo] = fim(c);
  }
  const G = {};
  for (const g of m.grupos) G[g.nome] = g;
  const gira = (p, r) => {
    const [rx, ry, rz] = r.map(g => g * Math.PI / 180);
    p = [p[0], p[1] * Math.cos(rx) - p[2] * Math.sin(rx), p[1] * Math.sin(rx) + p[2] * Math.cos(rx)];
    p = [p[0] * Math.cos(ry) + p[2] * Math.sin(ry), p[1], -p[0] * Math.sin(ry) + p[2] * Math.cos(ry)];
    return [p[0] * Math.cos(rz) - p[1] * Math.sin(rz), p[0] * Math.sin(rz) + p[1] * Math.cos(rz), p[2]];
  };
  let minY = Infinity;
  for (const c of m.cubos) {
    const o = c.origem || c.from;
    for (let i = 0; i < 8; i++) {
      let q = gira([(i & 1 ? c.to[0] : c.from[0]) - o[0], (i & 2 ? c.to[1] : c.from[1]) - o[1], (i & 4 ? c.to[2] : c.from[2]) - o[2]], c.rotacao || [0, 0, 0]).map((v, e) => v + o[e]);
      for (let g = G[c.grupo]; g; g = g.pai ? G[g.pai] : null) {
        const r = R[g.nome], t = T[g.nome], go = g.origem;
        if (r) q = gira(q.map((v, e) => v - go[e]), [-r[0], -r[1], r[2]]).map((v, e) => v + go[e]);
        if (t) q = [q[0] - t[0], q[1] + t[1], q[2] + t[2]];
      }
      minY = Math.min(minY, q[1]);
    }
  }
  const raiz = an.canais.find(c => c.canal === 'position' && c.grupo === 'raiz');
  const y0 = raiz ? raiz.chaves[0][2] : 0;
  an.canais = an.canais.filter(c => c !== raiz);
  an.canais.push(P.pos('raiz', [[0, 0, y0, 0], [0.8, 0, -minY, 0], [1.2, 0, -minY, 0]]));
  return -minY;
}

function montar() {
  const m = P.criar('xurkitree', { semente: 796 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 18, 0], 'raiz');
  grupo(m, 'cabeca', [0, 36, 0], 'corpo');
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    grupo(m, 'braco_' + l, [s * 2.4, 33.5, 0], 'corpo');
    grupo(m, 'perna_' + l, [s * 1.8, 18, 0], 'corpo');
  }

  // Tronco: feixe de três cabos em S suave.
  const tronco = (dx, dz) => [[dx, 17.4, dz], [dx - 0.9, 21.5, dz + 0.6], [dx - 0.6, 26, dz + 0.2], [dx + 0.2, 31, dz - 0.3], [dx * 0.6, 36.6, dz * 0.6]];
  [[-1.1, 0.4, 2.3], [1.1, 0.4, 2.2], [0, -1.0, 2.0]].forEach(([dx, dz, w], k) => cabo(m, 'tronco_' + k, 'corpo', tronco(dx, dz), w));
  isolador(m, 'iso_tronco_1', 'corpo', tronco(0, 0), 0.3, 2.9, 0.4);
  isolador(m, 'iso_tronco_2', 'corpo', tronco(0, 0), 0.78, 2.7, 1.3);

  // Cabeça em estrela: núcleo branco + cristais espetados (esfera de Fibonacci, sem os que apontam para baixo).
  elipsoide(m, { nome: 'nucleo', grupo: 'cabeca', centro: [0, 40.5, 0], raios: [3.8, 3.8, 3.2], camadas: 6, cor: '#f6fbfc', cor_topo: '#ffffff' });
  // estrela larga quase plana (de frente) + pontas menores para a frente e para trás
  const raios = [];
  for (let k = 0; k < 11; k++) { const a = (90 + k * 360 / 11) * Math.PI / 180; raios.push([Math.cos(a), Math.sin(a), (k % 2 ? 0.25 : -0.25), 8.4 + (k % 3) * 1.4, 3.2]); }
  for (let k = 0; k < 6; k++) { const a = (k * 60 + 30) * Math.PI / 180; raios.push([Math.cos(a) * 0.55, Math.sin(a) * 0.55, (k % 2 ? 0.8 : -0.8), 6.0, 2.8]); }
  raios.forEach(([dx, dy, dz, L, r0], i) => {
    const n = Math.hypot(dx, dy, dz), d = [dx / n, dy / n, dz / n];
    if (d[1] < -0.75) return;
    // cristal maciço: largo na base, afinando em ponta (facetas branco / gelo)
    F.pontaC(m, { nome: 'cristal_' + i, grupo: 'cabeca', a: [d[0] * 2, 40.5 + d[1] * 2, d[2] * 2], b: [d[0] * (2.4 + L), 40.5 + d[1] * (2.4 + L), d[2] * (2.4 + L)], r0, r1: 0.15, n: 5, esp: 0.75,
      cor: (k) => (k < 2 ? '#ffffff' : (k % 2 ? GELO : '#f6fbfc')) });
  });

  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq', b = 'braco_' + l, pr = 'perna_' + l;
    // Braço: feixe de dois cabos sinuosos que sai do ombro, desce em arco e sobe de novo até a mão.
    const braco = (dz, dy) => [[s * 1.4, 33.6 + dy, dz], [s * 5.0, 34.6 + dy, dz], [s * 8.2, 32.4 + dy, dz - 0.3], [s * 9.4, 28.8 + dy, dz - 0.6], [s * 11.6, 26.8 + dy, dz - 0.9], [s * 13.4, 28.6 + dy, dz - 1.4], [s * 14.0, 30.0, dz * 0.4 - 1.6]];
    cabo(m, 'braco_' + l, b, braco(0, 0), 1.7);
    cabo(m, 'braco2_' + l, b, braco(0.9, -0.9), 1.2);
    isolador(m, 'iso_ombro_' + l, b, braco(0.4, -0.4), 0.2, 1.6, s > 0 ? 0 : 1);
    isolador(m, 'iso_cotovelo_' + l, b, braco(0.4, -0.4), 0.55, 1.6, s > 0 ? 0.8 : 2);
    isolador(m, 'iso_punho_' + l, b, braco(0.4, -0.4), 0.88, 1.5, 0.3);
    // Mão: disco de cobre virado para a frente e fios de cobre retorcidos irradiando.
    const mh = [s * 14.6, 30.4, -1.8];
    elipsoide(m, { nome: 'mao_' + l, grupo: b, centro: mh, raios: [1.8, 1.8, 1.1], camadas: 3, cor: COBRE_ESC, cor_topo: COBRE });
    for (let k = 0; k < 7; k++) {
      const a = (-120 + k * 38) * Math.PI / 180, dx = Math.cos(a) * s, dy = Math.sin(a);
      F.tuboC(m, { nome: `fio_${l}_${k}`, grupo: b, pts: curva([[mh[0] + dx * 1.2, mh[1] + dy * 1.2, -2.0, 0.8], [mh[0] + dx * 3.0 - dy * 0.8 * s, mh[1] + dy * 3.0 + dx * 0.8 * s, -2.3, 0.65], [mh[0] + dx * 4.6 + dy * 0.6 * s, mh[1] + dy * 4.6 - dx * 0.6 * s, -2.5, 0.55], [mh[0] + dx * 6.2 - dy * 0.5 * s, mh[1] + dy * 6.2 + dx * 0.5 * s, -2.7, 0.4]], 2),
        esp: 1, cor: (i) => (i % 2 ? COBRE_ESC : COBRE) });
    }

    // Perna: feixe de dois cabos compridos e sinuosos (a esquerda dobra em S); pé preto com pinos laranja.
    const xp = s > 0 ? 4.2 : -6.2;
    const perna = (dx, dz) => (s > 0
      ? [[1.4 + dx, 18.4, dz], [2.4 + dx, 14.0, dz - 0.6], [2.8 + dx, 9.4, dz - 0.2], [3.4 + dx, 5.0, dz + 0.3], [xp + dx * 0.5, 1.6, dz * 0.5 - 0.2]]
      : [[-1.4 + dx, 18.4, dz], [-3.4 + dx, 14.6, dz - 0.8], [-6.2 + dx, 11.0, dz - 0.6], [-6.4 + dx, 7.0, dz + 0.2], [-5.2 + dx, 4.0, dz + 0.4], [xp + dx * 0.5, 1.6, dz * 0.5 - 0.2]]);
    cabo(m, 'perna_' + l, pr, perna(0, 0), 2.2);
    cabo(m, 'perna2_' + l, pr, perna(s * 0.6, 1.0), 1.6);
    isolador(m, 'iso_coxa_' + l, pr, perna(s * 0.3, 0.5), 0.3, 2.0, 0.5);
    isolador(m, 'iso_tornozelo_' + l, pr, perna(s * 0.3, 0.5), 0.82, 2.0, 1.6);
    cubo(m, { nome: 'pe_' + l, grupo: pr, de: [xp - 1.9, 0, -3.0], ate: [xp + 1.9, 1.9, 1.4], cor: CABO });
    elipsoide(m, { nome: 'pe_topo_' + l, grupo: pr, centro: [xp, 2.0, -0.6], raios: [1.8, 0.9, 2.0], camadas: 2, cor: CABO_CLARO });
    for (const dx of [-1.1, 0, 1.1]) F.pontaC(m, { nome: `pino_${l}_${dx}`, grupo: pr, a: [xp + dx, 0.9, -2.8], b: [xp + dx * 1.3, 0.2, -5.0], r0: 0.55, r1: 0.25, n: 1, cor: LARANJA });
  }

  // Desmaio: tomba de lado com o braço de baixo dobrado junto ao corpo; a raiz fica na altura exata em que
  // o corpo encosta no chão.
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 20, extras: { faint: [P.rot('braco_esq', [[0, 0, 0, 0], [0.8, 0, 0, 70], [1.2, 0, 0, 70]])] },
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
  });
  assentarDesmaio(m);
  return m;
}
module.exports = { montar };
