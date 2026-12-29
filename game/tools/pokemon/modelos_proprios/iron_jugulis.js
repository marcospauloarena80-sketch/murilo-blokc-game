'use strict';
// Iron Jugulis (#993) — paradoxo futuro do Hydreigon, robô voador: tronco preto em gota com faixas rosa
// e peito escuro; três cabeças robóticas azul-aço de bico curvo — a central com olho vermelho, no alto de
// um pescoço preto, e uma em cada braço — todas emolduradas por golas de espinhos rosa-choque salpicadas
// de branco; seis hastes pretas articuladas (asas) abertas para trás; sem pernas (flutua): dois apêndices azuis em ponta pendem para trás.
// Referência: arte oficial #993 (só olhada).
const P = require('./lib/proprio');
const { cubo, grupo, elipsoide } = P;

// Tubo de segmentos: cada segmento é um cubo alongado em Y girado com X = asin(uz) e Z = atan2(−ux, uy)
// (ordem do Blockbench: X, depois Z), o que aponta certo em qualquer direção.
const GRAU = 180 / Math.PI;
const tubo = (m, o) => o.pts.slice(1).map((b, i) => {
  const a = o.pts[i];
  const d = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], L = Math.hypot(...d);
  const u = d.map(v => v / L), c = [0, 1, 2].map(e => (a[e] + b[e]) / 2), w = (a[3] + b[3]) / 2, e = (o.esp != null ? o.esp : 1) * w, sb = Math.min(0.3, w * 0.25);
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : o.cor;
  return cubo(m, { nome: `${o.nome}_${i}`, grupo: o.grupo, de: [c[0] - w / 2, c[1] - L / 2 - sb, c[2] - e / 2], ate: [c[0] + w / 2, c[1] + L / 2 + sb, c[2] + e / 2],
    cor, rot: [Math.asin(u[2]) * GRAU, 0, Math.atan2(-u[0], u[1]) * GRAU], origem: c, escala: o.escala || 2, faces: o.faces });
});

const PRETO = '#26222c';
const PRETO_2 = '#3a3442';
const ROSA = '#e8409a';
const ROSA_CLARO = '#f27ab8';
const AZUL = '#4a6c9a';
const AZUL_CLARO = '#7a9cc8';
const AZUL_ESC = '#2e4468';
const VERMELHO = '#e02a3a';

const estrelas = (p) => { for (let i = 0; i < p.w * p.h / 14; i++) { const x = (i * 7) % p.w, y = (i * 11 + Math.floor(i / 3)) % p.h; if ((x + y) % 5 === 0) p.px(x, y, '#ffffff'); } };

// Gola de espinhos rosa em leque atrás de uma cabeça: n espinhos chatos de comprimento L, ângulos de..ate
// (0 = para cima, + = para +X), num plano inclinado "incl" graus para trás (+Z), sem fechar por baixo.
function gola(m, g, nome, c, n, L, de = -130, ate = 130, incl = 35) {
  const ci = Math.cos(incl / GRAU), si = Math.sin(incl / GRAU);
  for (let i = 0; i < n; i++) {
    const t = (de + (ate - de) * i / (n - 1)) / GRAU;
    const d = [Math.sin(t), Math.cos(t) * ci, Math.cos(t) * si + 0.25];
    const Li = L * (0.8 + 0.2 * Math.cos(t)); // os de cima um pouco mais longos
    const pt = (f, w) => [c[0] + d[0] * Li * f, c[1] + d[1] * Li * f, c[2] + d[2] * Li * f, w];
    tubo(m, { nome: `${nome}_${i}`, grupo: g, pts: [pt(0.15, L * 0.42), pt(0.55, L * 0.3), pt(0.85, L * 0.14), pt(1, L * 0.05)], cor: (k) => (k ? ROSA : ROSA_CLARO), esp: 0.3,
      faces: { north: { pintar: estrelas }, south: { pintar: estrelas } } });
  }
}
// Cabeça robótica de bico curvo virada para a frente (−Z), com olho opcional.
function cabeca(m, g, nome, c, t, olho) {
  const [x, y, z] = c;
  cubo(m, { nome: nome + '_cranio', grupo: g, de: [x - 2.2 * t, y - 1.6 * t, z - 2.0 * t], ate: [x + 2.2 * t, y + 2.2 * t, z + 2.0 * t], cor: AZUL, escala: 3,
    faces: { up: { pintar: (p) => p.ret(0, 0, p.w, Math.round(p.h * 0.4), AZUL_CLARO) }, north: { pintar: (p) => {
      if (olho) { P.elipse(p, p.w * 0.5, p.h * 0.32, p.w * 0.2, p.h * 0.18, PRETO); P.elipse(p, p.w * 0.5, p.h * 0.32, p.w * 0.12, p.h * 0.11, VERMELHO); }
    } } } });
  // bico superior curvo descendo e mandíbula
  cubo(m, { nome: nome + '_bico', grupo: g, de: [x - 1.4 * t, y - 2.6 * t, z - 4.0 * t], ate: [x + 1.4 * t, y + 1.0 * t, z - 1.8 * t], cor: AZUL_CLARO, rot: [-18, 0, 0], origem: [x, y, z - 2 * t] });
  cubo(m, { nome: nome + '_bico_ponta', grupo: g, de: [x - 0.8 * t, y - 3.6 * t, z - 4.2 * t], ate: [x + 0.8 * t, y - 1.8 * t, z - 3.2 * t], cor: AZUL_CLARO });
  cubo(m, { nome: nome + '_mandibula', grupo: g, de: [x - 1.2 * t, y - 2.6 * t, z - 2.6 * t], ate: [x + 1.2 * t, y - 1.6 * t, z + 0.6 * t], cor: AZUL_ESC });
}

function montar() {
  const m = P.criar('iron_jugulis', { semente: 993 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'cabeca', [0, 20, -1], 'corpo');
  grupo(m, 'braco_dir', [4, 18, 0], 'corpo');
  grupo(m, 'braco_esq', [-4, 18, 0], 'corpo');
  grupo(m, 'asa_dir', [3, 19, 2.5], 'corpo');
  grupo(m, 'asa_esq', [-3, 19, 2.5], 'corpo');
  grupo(m, 'perna_dir', [2, 9, 0], 'corpo');
  grupo(m, 'perna_esq', [-2, 9, 0], 'corpo');

  // Tronco em gota: preto, faixas rosa diagonais nos flancos e peito escuro.
  const faixas = (x, y, z) => (y < 10.4 ? (Math.floor(y / 1.1) % 2 ? AZUL : AZUL_ESC) : Math.abs(x) > 2.4 && Math.abs(((y + Math.abs(x) * 0.8) % 3.2) - 1.6) < 0.5 ? ROSA : (z < -2.6 && y > 13 ? PRETO_2 : null));
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 13.6, 0], raios: [4.6, 6.6, 4.2], passo: 0.7, cor: PRETO, cor_topo: PRETO_2, escala: 3, mundo: faixas });
  // placa do peito em ponta para baixo
  [[6.4, 18.6, 17.4], [4.4, 17.4, 16.0], [2.4, 16.0, 14.4]].forEach(([w, a, b], k) => cubo(m, { nome: 'peito_' + k, grupo: 'corpo', de: [-w / 2, b, -4.6], ate: [w / 2, a, -3.4], cor: PRETO_2 }));

  // Pescoço preto e cabeça central com olho vermelho e gola grande.
  tubo(m, { nome: 'pescoco', grupo: 'cabeca', pts: [[0, 18.0, -0.8, 2.8], [-0.4, 21.4, -2.4, 2.4], [-0.9, 24.6, -4.2, 2.1], [-1.2, 27.4, -6.2, 2.0], [-1.2, 28.6, -7.0, 1.8]], cor: (k) => (k === 1 ? PRETO_2 : PRETO), esp: 1 });
  gola(m, 'cabeca', 'gola', [-1.2, 29.0, -5.0], 13, 11.0, -128, 128, 38);
  cabeca(m, 'cabeca', 'cab', [-1.2, 29.0, -7.2], 1.15, true);

  // Braços pretos terminando em cabeças com gola menor.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', n = s > 0 ? 'dir' : 'esq';
    tubo(m, { nome: 'braco_' + n, grupo: g, pts: [[s * 4.0, 18.0, -0.4, 2.0], [s * 7.6, 16.4, -1.2, 1.8], [s * 10.4, 14.0, -2.0, 1.8]], cor: PRETO, esp: 1 });
    gola(m, g, 'gola_' + n, [s * 11.4, 13.6, -1.6], 8, 5.6, s * 10 - 120, s * 10 + 120, 30);
    cabeca(m, g, 'mao_' + n, [s * 11.4, 13.6, -3.0], 0.8, false);
  }

  // Asas: três braços pretos longos e articulados de cada lado (tipo pernas de aranha): sobem para fora,
  // dobram no cotovelo e caem para fora na ponta.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    [[62, 6.4, 7.4, 4.2], [36, 7.2, 7.8, 4.2], [10, 6.4, 7.0, 3.8]].forEach(([el, L1, L2, L3], i) => {
      const e = el / GRAU, a = [s * 3.0, 19.0, 2.4, 1.6];
      const b = [a[0] + s * L1 * Math.cos(e), a[1] + L1 * Math.sin(e), a[2] + 2.2 + i * 0.6, 1.4];
      const e2 = (el - 40) / GRAU, c = [b[0] + s * L2 * Math.cos(e2), b[1] + L2 * Math.sin(e2), b[2] + 1.6, 1.0];
      const e3 = (el - 85) / GRAU, d = [c[0] + s * L3 * Math.cos(e3), c[1] + L3 * Math.sin(e3), c[2] + 0.6, 0.4];
      tubo(m, { nome: `${g}_haste_${i}`, grupo: g, pts: [a, b, c, d], cor: (k) => (k === 1 ? PRETO_2 : PRETO), esp: 1 });
      for (const [q, k] of [[b, 'j1'], [c, 'j2']]) cubo(m, { nome: `${g}_${k}_${i}`, grupo: g, de: [q[0] - 0.9, q[1] - 0.9, q[2] - 0.9], ate: [q[0] + 0.9, q[1] + 0.9, q[2] + 0.9], cor: PRETO });
    });
  }

  // Sem pernas: flutua. Embaixo, dois apêndices azuis segmentados pendendo para trás, em ponta (não pisam).
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    tubo(m, { nome: g + '_apend', grupo: g, pts: [[s * 2.0, 9.4, 0.6, 2.2], [s * 2.6, 6.8, 2.0, 1.8], [s * 2.8, 4.6, 3.8, 1.3], [s * 2.6, 3.0, 5.6, 0.4]],
      cor: (k) => (k === 0 ? ROSA : k === 1 ? AZUL : AZUL_ESC), esp: 1 });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'flutuar', voa: true });
  return m;
}
module.exports = { montar };
