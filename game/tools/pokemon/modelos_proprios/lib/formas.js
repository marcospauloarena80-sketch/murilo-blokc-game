'use strict';
// Formas compostas extras para os modelos próprios (frente MODELOS-A, 08/11/2026). Só acrescenta
// utilitários por cima de lib/proprio.js (não o altera):
//   tubo(m, o)        cadeia de cubos girados ligando pontos [x, y, z, largura] (chifres, caudas, pescoços,
//                     membros finos, pétalas curvas). o.esp = espessura relativa em Z do segmento (default 0.75).
//   ponta(m, o)       tubo reto que afina de r0 a r1 entre a e b (espinhos, garras, cristas).
//   pintarCubos(m, cubos, fn)  pinta as 6 faces dos cubos (sem rotação) por coordenada de mundo:
//                     fn(x, y, z, face) → cor ou null.
//   ap(m, o)          atalho de cubo com espelho automático (o.espelho = true cria a cópia em −X).
const P = require('./proprio');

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
    // o.correto (ou tuboC): Blockbench gira X, depois Y, depois Z, então R·(0,1,0) = (−cos a·sen c,
    // cos a·cos c, sen a) = d/L. Sem a opção fica o cálculo antigo (aproximado: erra segmentos que andam
    // ao mesmo tempo em X e Z ou descem na diagonal), mantido porque modelos já aprovados foram
    // ajustados em cima dele.
    const angX = o.correto ? Math.asin(Math.max(-1, Math.min(1, dz / L))) * GRAU : Math.atan2(dz, dy) * GRAU;
    const angZ = o.correto ? Math.atan2(-dx, dy) * GRAU : Math.atan2(-dx, Math.hypot(dy, dz)) * GRAU;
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

function pintarCubos(m, cubos, fn) {
  const set = new Set(cubos);
  for (const f of m._faces) {
    if (!set.has(f.registro)) continue;
    const r = f.registro;
    const pintarAnt = f.pintar;
    f.pintar = P.pintarNoMundo(r.from, r.to, pintarAnt, fn);
  }
}

function ap(m, o) {
  const r = [P.cubo(m, o)];
  if (o.espelho) {
    const nome = o.nome.replace(/_dir$/, '') + '_esq';
    const e = { ...o, nome, de: [-o.ate[0], o.de[1], o.de[2]], ate: [-o.de[0], o.ate[1], o.ate[2]], grupo: o.grupoEsq || (o.grupo || '').replace(/_dir$/, '_esq') };
    if (o.rot) e.rot = [o.rot[0], -o.rot[1], -o.rot[2]];
    if (o.origem) e.origem = [-o.origem[0], o.origem[1], o.origem[2]];
    if (o.faces) { e.faces = { ...o.faces }; const w = o.faces.west, ea = o.faces.east; delete e.faces.west; delete e.faces.east; if (w) e.faces.east = w; if (ea) e.faces.west = ea; }
    delete e.espelho;
    r.push(P.cubo(m, e));
  }
  return r;
}

// Espelha uma lista de pontos de tubo em X.
const espX = (pts) => pts.map(p => [-p[0], p[1], p[2], p[3]]);

const tuboC = (m, o) => tubo(m, { ...o, correto: true });
const pontaC = (m, o) => ponta(m, { ...o, correto: true });

module.exports = { tubo, ponta, tuboC, pontaC, pintarCubos, ap, espX };
