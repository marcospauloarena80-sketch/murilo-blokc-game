'use strict';
// Utilitários do lote A4 (frente MODELOS-A). Mesma interface de lib/formas.js, com uma correção no tubo:
// a rotação do cubo é aplicada na ordem do Blockbench (X primeiro, depois Z — ver P.caixa), então os
// ângulos são angX = atan2(dz, hypot(dx, dy)) e angZ = atan2(−dx, dy). Com a fórmula de formas.js, os
// segmentos que andam ao mesmo tempo em X e em Z saíam deslocados (antena/caudas em arco "quebradas").
// Também: placa(m, o) — forma plana desenhada no plano local XY por uma função dentro(x, y), em faixas de
// cubos, todos girados juntos em volta da base (asas, nadadeiras, folhas, fitas).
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

// o = { nome, grupo, base:[x,y,z], rot:[rx,ry,rz], dentro(x, y) → bool (plano local, x para fora),
//       ext:[xmin, xmax, ymin, ymax], s: lado (+1 = desenha para +X; −1 espelha x e a rotação),
//       h: altura da faixa (0.7), esp: espessura em Z (0.8), cor, escala, cores(lx, ly) → cor|null (pintura local) }
function placa(m, o) {
  const s = o.s || 1, H = o.h || 0.7, E = (o.esp || 0.8) / 2, st = o.passo || 0.25;
  const [xa, xb, ya, yb] = o.ext;
  const base = o.base, rot = o.rot || [0, 0, 0];
  const cubos = [];
  for (let y = ya; y < yb; y += H) {
    let ini = null;
    for (let x = xa; x <= xb + st; x += st) {
      const ok = x <= xb && o.dentro(x + st / 2, y + H / 2);
      if (ok && ini == null) ini = x;
      if (!ok && ini != null) {
        const x0 = ini, x1 = x;
        const de = [base[0] + (s > 0 ? x0 : -x1), base[1] + y, base[2] - E], ate = [base[0] + (s > 0 ? x1 : -x0), base[1] + y + H, base[2] + E];
        cubos.push(P.cubo(m, { nome: `${o.nome}_${cubos.length}`, grupo: o.grupo, de, ate, cor: o.cor, rot: [rot[0], rot[1] * s, rot[2] * s], origem: base,
          escala: o.escala || 3, semBorda: true, ruido: o.ruido != null ? o.ruido : 0.01, faces: o.faces }));
        ini = null;
      }
    }
  }
  if (o.cores) F.pintarCubos(m, cubos, (x, y, z, face) => o.cores((x - base[0]) * s, y - base[1], z - base[2], face));
  return cubos;
}

module.exports = { tubo, ponta, placa, pintarCubos: F.pintarCubos, ap: F.ap, espX: F.espX };
