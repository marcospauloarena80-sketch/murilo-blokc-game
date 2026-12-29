'use strict';
// Tapu Lele (#786) — corpo preto pequeno de menina saindo de uma concha rosa: metade de baixo é um bulbo
// rosa grande (com losango branco contornado de vinho e a placa escura sextavada de um lado, calombo
// atrás), metade de cima é o "chapéu" cônico rosa com aba branca e losango no cone. Cabeça preta com olhos
// verde-água de pálpebra rosa; cabelo coral em mechas compridas e cacheadas caindo dos lados até a concha;
// gola de babado rosa na cintura, bracinhos pretos com mãos redondas à frente. Flutua.
// Referência: arte oficial #786 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const ROSA = '#eaa2bc';
const ROSA_ESC = '#c97a96';
const CORAL = '#e26a74';
const CORAL_ESC = '#b84a58';
const PRETO = '#26262c';
const BRANCO = '#f6f2f0';
const VINHO = '#6e3842';
const OLHO = '#58c8bc';

function montar() {
  const m = P.criar('tapu_lele', { semente: 786 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 0], 'raiz');
  grupo(m, 'cabeca', [0, 22, -1], 'corpo');
  grupo(m, 'chapeu', [0, 29, -1], 'cabeca');
  grupo(m, 'braco_dir', [2.6, 19, -1], 'corpo');
  grupo(m, 'braco_esq', [-2.6, 19, -1], 'corpo');
  grupo(m, 'mecha_dir', [3.6, 25, -1], 'cabeca');
  grupo(m, 'mecha_esq', [-3.6, 25, -1], 'cabeca');

  // Concha de baixo: bulbo rosa com losango branco (frente) e placa sextavada escura (lado direito).
  const C = [0, 8.5, 1];
  const mundo = (x, y, z) => {
    const az = P.angulo(x - C[0], z - C[2]);
    const dy = y - C[1];
    // losango branco contornado na frente-esquerda
    const u = (az - 32) / 30, v = (dy + 1) / 5.5;
    const d = Math.abs(u) + Math.abs(v);
    if (d < 0.75) return BRANCO;
    if (d < 1.0) return VINHO;
    // placa sextavada escura no lado direito
    const u2 = (az + 68) / 24, v2 = (dy + 0.5) / 5;
    const d2 = Math.max(Math.abs(u2), Math.abs(v2) * 0.6 + Math.abs(u2) * 0.5);
    if (d2 < 0.9) return (Math.abs(u2 - v2 * 0.6) < 0.08 || Math.abs(u2 + v2 * 0.6) < 0.08 || Math.abs(v2) < 0.08) ? VINHO : '#8a4652';
    if (d2 < 1.05) return VINHO;
    return null;
  };
  elipsoide(m, { nome: 'concha', grupo: 'corpo', centro: C, raios: [7.8, 7.6, 7.4], passo: 0.9, chao: 1.6, cor: ROSA_ESC, cor_topo: ROSA, mundo });
  elipsoide(m, { nome: 'calombo', grupo: 'corpo', centro: [3.5, 13, 6.5], raios: [3.2, 3.4, 3.0], passo: 1, cor: ROSA_ESC, cor_topo: ROSA });
  cubo(m, { nome: 'pe_concha', grupo: 'corpo', de: [-1.6, 0, -0.6], ate: [1.6, 2.2, 2.6], cor: PRETO });
  // borda branca da concha e babado rosa da cintura
  elipsoide(m, { nome: 'borda', grupo: 'corpo', centro: [0, 15.6, 0.6], raios: [6.0, 0.7, 5.6], camadas: 1, cor: BRANCO });
  for (let i = 0; i < 8; i++) {
    const a = i / 8 * Math.PI * 2;
    elipsoide(m, { nome: 'babado_' + i, grupo: 'corpo', centro: [Math.sin(a) * 3.2, 16.6, -1 - Math.cos(a) * 2.6], raios: [1.3, 1.1, 1.3], camadas: 2, cor: CORAL, cor_topo: ROSA });
  }

  // Tronco preto fino e cabeça.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 19.4, -1], raios: [2.4, 3.2, 2.0], passo: 1, cor: PRETO });
  cubo(m, { nome: 'pescoco', grupo: 'cabeca', de: [-0.8, 21.6, -1.8], ate: [0.8, 23.4, -0.2], cor: PRETO });
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 26, -1.2], raios: [3.6, 3.8, 3.3], passo: 0.8, cor: PRETO });
  const zf = P.frente(cab, 0, 25.6);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.8, 23.6, zf - 0.25], ate: [2.8, 27.6, zf + 1.2], cor: PRETO, escala: 6, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    for (const fx of [0.25, 0.75]) {
      P.elipse(p, p.w * fx, p.h * 0.45, p.w * 0.15, p.h * 0.2, '#e888a8');
      P.elipse(p, p.w * fx, p.h * 0.42, p.w * 0.12, p.h * 0.16, OLHO);
      P.elipse(p, p.w * fx, p.h * 0.44, p.w * 0.05, p.h * 0.08, '#1a3a40');
      p.px(Math.round(p.w * fx - 1), Math.round(p.h * 0.33), '#ffffff');
    }
    p.ret(Math.round(p.w * 0.45), Math.round(p.h * 0.8), Math.round(p.w * 0.1), 1, '#5a5a66');
  } } } });

  // Chapéu: aba branca + cone rosa inclinado para trás com losango e linha vinho.
  elipsoide(m, { nome: 'aba', grupo: 'chapeu', centro: [0, 29.4, -0.8], raios: [5.4, 1.0, 5.0], camadas: 2, cor: BRANCO });
  const n = 13;
  for (let i = 0; i < n; i++) {
    const t = i / n, r = 5.0 * (1 - t) + 0.6, y = 30.0 + i * 1.0, z = -0.8 + t * t * 3.6;
    cubo(m, { nome: 'cone_' + i, grupo: 'chapeu', de: [-r, y, z - r], ate: [r, y + 1.1, z + r], cor: i > 9 ? ROSA_ESC : ROSA, escala: 3,
      faces: { north: { pintar: (p) => { if (i >= 1 && i <= 9) { const w = Math.max(1, Math.round(p.w * (0.4 - Math.abs(i - 5) * 0.08))); p.ret(Math.round(p.w / 2 - w / 2) - 1, 0, 1, p.h, VINHO); p.ret(Math.round(p.w / 2 + w / 2), 0, 1, p.h, VINHO); p.ret(Math.round(p.w / 2 - w / 2), 0, w, p.h, BRANCO); } } } } });
  }

  // Bracinhos pretos com mãos redondas juntas à frente.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g, grupo: g, pts: [[s * 2.4, 20, -1, 1.0], [s * 3.0, 17.0, -2.8, 0.9], [s * 1.6, 15.8, -5.0, 0.9]], cor: PRETO });
    elipsoide(m, { nome: g + '_mao', grupo: g, centro: [s * 1.3, 15.6, -5.4], raios: [1.2, 1.1, 1.1], camadas: 2, cor: PRETO });
  }

  // Cabelo: cachos no alto dos lados e mechas compridas descendo até a concha com ponta enrolada.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'mecha_dir' : 'mecha_esq';
    elipsoide(m, { nome: g + '_cacho_a', grupo: g, centro: [s * 4.0, 28.6, -1], raios: [2.2, 2.0, 2.2], camadas: 3, cor: CORAL });
    elipsoide(m, { nome: g + '_cacho_b', grupo: g, centro: [s * 4.8, 26.4, -0.4], raios: [2.0, 1.9, 2.0], camadas: 3, cor: CORAL });
    F.tubo(m, { nome: g + '_frente', grupo: g, pts: [[s * 3.8, 25.5, -2.2, 2.8], [s * 5.8, 22, -3.2, 2.9], [s * 6.8, 17, -3.6, 2.8], [s * 6.4, 12.5, -3.2, 2.5], [s * 5.0, 10.4, -3.4, 2.0], [s * 4.0, 11.8, -3.6, 1.6]], cor: (i) => (i % 2 ? CORAL : CORAL_ESC) });
    F.tubo(m, { nome: g + '_tras', grupo: g, pts: [[s * 4.0, 26, 0.8, 2.8], [s * 6.6, 22, 1.8, 2.9], [s * 8.2, 16.5, 2.4, 2.7], [s * 8.0, 12.6, 2.4, 2.2], [s * 6.8, 11.2, 2.2, 1.6]], cor: (i) => (i % 2 ? CORAL_ESC : CORAL) });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], antenas: ['mecha_dir', 'mecha_esq'], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
