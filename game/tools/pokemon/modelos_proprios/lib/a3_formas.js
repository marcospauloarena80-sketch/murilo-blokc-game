'use strict';
// Utilitários do lote A3 (frente MODELOS-A). Mesma interface de lib/formas.js (tubo, ponta, pintarCubos,
// ap, espX), com a correção do tubo: a rotação do cubo vale na ordem do Blockbench (X primeiro, depois Z —
// ver P.caixa), então angX = atan2(dz, hypot(dx, dy)) e angZ = atan2(−dx, dy). Com a fórmula de formas.js
// os segmentos que descem na diagonal (dy < 0 com dx ≠ 0) saíam inclinados para o lado errado ("escada").
const P = require('./proprio');
const F = require('./formas');

const GRAU = 180 / Math.PI;

function tubo(m, o) {
  const pts = o.pts;
  const out = [];
  for (let i = 0; i < pts.length - 1; i++) {
    const a = pts[i], b = pts[i + 1];
    const dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2];
    const L = Math.hypot(dx, dy, dz);
    if (L < 1e-6) continue;
    const cx = (a[0] + b[0]) / 2, cy = (a[1] + b[1]) / 2, cz = (a[2] + b[2]) / 2;
    const w = ((a[3] != null ? a[3] : 1) + (b[3] != null ? b[3] : 1)) / 2;
    const ex = (o.esp != null ? o.esp : 0.75);
    const angX = Math.atan2(dz, Math.hypot(dx, dy)) * GRAU;
    const angZ = Math.atan2(-dx, dy) * GRAU;
    const cor = typeof o.cor === 'function' ? o.cor(i, pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
    const sobra = o.sobra != null ? o.sobra : Math.min(0.3, w * 0.25);
    out.push(P.cubo(m, {
      nome: `${o.nome}_${i}`, grupo: o.grupo, de: [cx - w / 2, cy - L / 2 - sobra, cz - w * ex / 2], ate: [cx + w / 2, cy + L / 2 + sobra, cz + w * ex / 2],
      cor, rot: [angX, 0, angZ], origem: [cx, cy, cz], escala: o.escala || 2, ruido: o.ruido, semBorda: o.semBorda, pintar: o.pintar, faces: o.faces,
    }));
  }
  return out;
}

function ponta(m, o) {
  const n = o.n || 3;
  const pts = [];
  for (let i = 0; i <= n; i++) {
    const t = i / n;
    const cv = o.curva || [0, 0, 0];
    pts.push([o.a[0] + (o.b[0] - o.a[0]) * t + cv[0] * t * t, o.a[1] + (o.b[1] - o.a[1]) * t + cv[1] * t * t, o.a[2] + (o.b[2] - o.a[2]) * t + cv[2] * t * t, o.r0 + (o.r1 - o.r0) * t]);
  }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
}


module.exports = { tubo, ponta, pintarCubos: F.pintarCubos, ap: F.ap, espX: F.espX };
