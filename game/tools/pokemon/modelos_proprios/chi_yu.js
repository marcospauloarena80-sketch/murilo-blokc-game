'use strict';
// Chi-Yu (#1004) — peixinho-dourado flutuante: corpo redondo laranja-pêssego com chamas vermelho-
// alaranjadas pintadas, dois olhões pretos salientes na frente, cada um envolvido por um aro de jade
// verde (bracelete com a ponta em gancho), boquinha; barbatanas de fogo vermelhas em véu: dorsal
// alta, duas caudas compridas que sobem para trás em labareda, peitorais e anal menores.
// Flutua acima do chão. Referência: arte oficial #1004 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { tuboR } = require('./lib/lote_a1');
const { cubo, grupo, elipsoide } = P;

const PESSEGO = '#f6b06a';
const PESSEGO_CL = '#fbd2a0';
const LARANJA = '#ee7a2c';
const VERMELHO = '#c8301e';
const VERMELHO_ESC = '#8e1e16';
const JADE = '#4a8a6c';
const JADE_CL = '#9ad0b0';
const JADE_ESC = '#2c5e48';
const PRETO = '#18181e';

// Chamas pintadas no corpo (faixas onduladas laranja/vermelhas que sobem das costas).
function chamas(x, y, z, face) {
  const a = Math.sin(z * 0.9 + y * 0.6) + Math.sin(x * 1.3 - y * 0.4);
  if (y < 7.4) return null;
  if (a > 1.25) return VERMELHO;
  if (a > 0.7) return LARANJA;
  return null;
}

function montar() {
  const m = P.criar('chi_yu', { semente: 1004 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 8, -4], 'corpo');
  grupo(m, 'asa_dir', [3.6, 7, -1], 'corpo');
  grupo(m, 'asa_esq', [-3.6, 7, -1], 'corpo');
  grupo(m, 'cauda', [0, 9, 4], 'corpo');
  grupo(m, 'dorsal', [0, 12, 0], 'corpo');

  // Corpo redondo, mais claro na barriga.
  const corpo = elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 8.6, 0.4], raios: [4.4, 4.6, 5.4], passo: 0.8, cor: PESSEGO_CL, cor_topo: PESSEGO });
  F.pintarCubos(m, corpo.cubos, chamas);

  // Olhos pretos salientes com brilho e aro de jade em volta (aberto embaixo, ponta em gancho).
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq', cx = s * 2.8, cy = 7.0, cz = -4.8;
    elipsoide(m, { nome: 'olho_' + n, grupo: 'cabeca', centro: [cx, cy, cz], raios: [2.0, 2.0, 1.6], camadas: 5, cor: PRETO, cor_topo: '#3a3a44',
      faces: { north: { pintar: (p) => p.ret(Math.round(p.w * 0.6), 1, Math.max(1, Math.round(p.w * 0.25)), Math.max(1, Math.round(p.h * 0.3)), '#ffffff') } } });
    const pts = [];
    for (let k = 0; k <= 12; k++) {
      const ang = (-60 + k * 25) * Math.PI / 180; // abre embaixo
      pts.push([cx + Math.cos(ang) * 2.7 * s, cy + Math.sin(ang) * 2.7 + 0.1, cz - 0.6, 0.8]);
    }
    tuboR(m, { nome: 'aro_' + n, grupo: 'cabeca', sobra: 0.15, pts, cor: (i) => (i % 3 ? JADE : JADE_CL) });
    tuboR(m, { nome: 'aro_gancho_' + n, grupo: 'cabeca', pts: [[...pts[12].slice(0, 3), 0.8], [cx - s * 0.6, cy - 3.8, cz - 1.0, 0.6]], cor: JADE_ESC });
  }
  // Boquinha.
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-0.9, 3.8, -4.7], ate: [0.9, 4.6, -3.4], cor: VERMELHO_ESC });

  // Barbatanas de fogo: véus finos em X montados por colunas (perfil [z, y de baixo, y de cima]),
  // laranja junto ao corpo, vermelho e vermelho-escuro nas pontas.
  const veu = (nome, grupo, perfil, x0, x1) => {
    const z0 = perfil[0][0], zN = perfil[perfil.length - 1][0];
    let k = 0;
    for (let z = z0; z < zN; z += 0.7) {
      const t = (z - z0) / (zN - z0);
      const j = Math.max(0, perfil.findIndex(q => q[0] > z) - 1), a = perfil[j], b = perfil[j + 1] || a;
      const u = b[0] > a[0] ? (z - a[0]) / (b[0] - a[0]) : 0;
      const y0 = a[1] + (b[1] - a[1]) * u, y1 = a[2] + (b[2] - a[2]) * u, x = x0 + (x1 - x0) * t;
      cubo(m, { nome: `${nome}_${k++}`, grupo, de: [x - 0.28, y0, z], ate: [x + 0.28, y1, z + 0.75], cor: t < 0.22 ? LARANJA : t < 0.72 ? VERMELHO : VERMELHO_ESC, ruido: 0.02,
        faces: { east: { pintar: (p) => p.ret(0, 0, p.w, 1, VERMELHO_ESC) }, west: { pintar: (p) => p.ret(0, 0, p.w, 1, VERMELHO_ESC) } } });
    }
  };
  veu('dorsal', 'dorsal', [[-1.4, 12.4, 13.4], [0, 12.6, 16.8], [1.2, 12.6, 18.8], [2.4, 12.2, 19.8], [3.4, 11.8, 18.2], [4.6, 11.4, 15.6], [5.6, 10.8, 13.2]], 0, 0);
  veu('anal', 'corpo', [[1.6, 2.8, 4.6], [3.0, 2.0, 4.8], [4.2, 2.4, 5.2], [5.2, 3.4, 5.6]], 0, 0);
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    veu('cauda_' + n, 'cauda', [[4.6, 7.8, 10.4], [7.0, 8.4, 12.4], [9.0, 9.6, 14.6], [11.0, 11.0, 16.6], [13.0, 12.6, 18.2], [15.0, 14.2, 19.2], [17.0, 15.8, 19.4], [19.0, 17.0, 19.0], [20.6, 17.8, 18.4]], s * 0.6, s * 4.0);
    veu('cauda_baixa_' + n, 'cauda', [[4.6, 6.0, 8.6], [7.0, 5.4, 8.8], [9.0, 5.6, 9.2], [11.0, 6.4, 9.4], [12.8, 7.6, 9.2]], s * 0.6, s * 2.2);
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    F.tubo(m, { nome: 'peitoral_' + n, grupo: g, esp: 0.3, sobra: 0.5, pts: [[s * 3.8, 7.0, -0.6, 2.6], [s * 5.0, 6.6, 0, 2.4], [s * 6.0, 5.8, 0.6, 2.0], [s * 6.8, 4.8, 1.2, 1.5], [s * 7.4, 3.6, 2.0, 0.8]],
      cor: (i, k) => (i < 1 ? LARANJA : i < k - 1 ? VERMELHO : VERMELHO_ESC) });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['dorsal'],
    asas: [['asa_dir', 1], ['asa_esq', -1]], andar: 'flutuar',
  });
  return m;
}
module.exports = { montar };
