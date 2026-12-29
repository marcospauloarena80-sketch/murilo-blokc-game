'use strict';
// Forma Terastal do Ogerpon (#1017) — lote D5 (frente MODELOS-D). Reusa o corpo comum de lib/ogerpon_base.js
// (pernas, vestidinho, capuz, rosto, mangas) e troca a máscara na mão pela RÉPLICA GIGANTE de cristal:
// segundo a Bulbapedia (Biology), ao terastalizar a energia Terastal forma uma réplica enorme da máscara em
// volta da original, que flutua na frente do Ogerpon como escudo (de frente esconde quase tudo menos as
// pernas), ganha dois chifres de cristal irregulares na testa, mechas que saem pelos lados (losangos pretos
// na Fundamental, ondas de água na Nascente), o símbolo Terastal num dos olhos/lágrima e a boca mais aberta.
//   montarTera(slug, cfg): cfg = { semente, manga, k (escala da máscara), C (centro), mascara(m, g, S, C, k),
//                                  lados(m, g, S), chifre: [cor base, cor ponta] }
//   S(dx, dy, dz) converte um deslocamento no espaço da máscara comum (cornerstone.js/wellspring.js) para o
//   mundo já escalado pela réplica gigante.
const P = require('./proprio');
const A = require('./a2_comum');
const B = require('./ogerpon_base');
const { grupo } = P;

// Facetas de cristal: riscos claros em diagonal sobre a face (brilho de Terastal).
function facetas(p, cor, n = 3) {
  for (let i = 0; i < n; i++) {
    const u = Math.round(p.w * (0.15 + 0.3 * i));
    P.linha(p, u, 0, Math.min(p.w - 1, u + Math.round(p.h * 0.4)), p.h - 1, cor);
  }
}

// Cristal: face dividida em facetas triangulares (claro/base/escuro alternados), borda branca e reflexo.
function cristal(base, claro, escuro, borda = '#ffffff') {
  return (p) => {
    const t = Math.max(3, Math.round(Math.min(p.w, p.h) / 3));
    for (let v = 0; v < p.h; v++) for (let u = 0; u < p.w; u++) {
      const i = Math.floor(u / t), j = Math.floor(v / t), d = (u % t) > (v % t) ? 1 : 0;
      const n = (i * 3 + j * 5 + d * 7) % 3;
      p.px(u, v, n === 0 ? claro : (n === 1 ? base : escuro));
    }
    p.ret(0, 0, p.w, 1, borda); p.ret(0, 0, 1, p.h, borda); p.ret(0, p.h - 1, p.w, 1, borda); p.ret(p.w - 1, 0, 1, p.h, borda);
    P.linha(p, 1, Math.round(p.h * 0.35), Math.round(p.w * 0.35), 1, borda);
  };
}

// Símbolo Terastal simplificado: losango branco com miolo colorido.
function simboloTera(p, cx, cy, r, miolo) {
  P.losango(p, cx, cy, r, r * 1.2, '#ffffff');
  P.losango(p, cx, cy, r * 0.5, r * 0.6, miolo);
}

function montarTera(slug, cfg) {
  const k = cfg.k || 2.2, C = cfg.C || [0, 24.5, -7.6];
  return B.montar(slug, { semente: cfg.semente, manga: cfg.manga, mascara: (m) => {
    // A réplica fica num grupo próprio preso ao corpo (flutua à frente, segue o tronco nas animações).
    grupo(m, 'mascara_tera', C, 'corpo');
    const g = 'mascara_tera';
    const S = (dx, dy, dz) => [C[0] + dx * k, C[1] + dy * k, C[2] + dz * k];
    cfg.mascara(m, g, S, C, k);
    // dois chifres de cristal irregulares (em degraus) na testa
    const [c0, c1] = cfg.chifre;
    for (const s of [1, -1]) {
      const a = S(s * 1.9, cfg.chifreY || 1.0, 0), b = S(s * 3.4, (cfg.chifreY || 1.0) + 3.4, 0.2);
      A.ponta(m, { nome: 'chifre_tera_' + (s > 0 ? 'dir' : 'esq'), grupo: g, a, b, r0: (cfg.chifreR || 1.4) * k, r1: 0.3 * k, n: 3, curva: [s * 0.8, 0, 0], esp: 0.9, cor: (i) => (i < 2 ? c0 : c1) });
      A.ponta(m, { nome: 'chifre_tera_galho_' + (s > 0 ? 'dir' : 'esq'), grupo: g, a: S(s * 2.5, (cfg.chifreY || 1.0) + 1.6, 0), b: S(s * 3.9, (cfg.chifreY || 1.0) + 2.4, 0.1), r0: (cfg.chifreR || 1.4) * 0.5 * k, r1: 0.2 * k, n: 1, esp: 0.8, cor: c1 });
    }
    if (cfg.lados) cfg.lados(m, g, S);
  } });
}

module.exports = { montarTera, facetas, simboloTera, cristal };
