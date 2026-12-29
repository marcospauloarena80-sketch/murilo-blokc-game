'use strict';
// Utilitários do lote A2 (frente MODELOS-A): só acrescenta por cima de lib/proprio.js e lib/formas.js.
//   decal(m, e, o)    placa fina encostada na frente (−Z) de um elipsoide, com pintura na face north
//                     (olhos, bocas, marcas). o = { nome, grupo, x:[x0,x1], y:[y0,y1], cor, pintar, saliencia?, fundo?, escala? }
//   par(m, o)         cubo + espelho em −X (troca _dir/_esq no nome e no grupo).
//   parTubo(m, o)     tubo + espelho em −X.
//   moldura(cor, borda, l)  pintura: preenche a face com cor e deixa uma borda de largura l na cor borda.
//   pontos(cor, n, semente) pintura: salpica n pontinhos (brilho das peças amarelas dos Paradoxo).
//   tubo(m, o) / ponta(m, o)  iguais aos de lib/formas.js (mesmos parâmetros), mas com os ângulos na ordem
//                     do Blockbench (X aplicado antes de Z): ax = atan2(dz, hypot(dx, dy)), az = atan2(−dx, dy).
//                     O tubo de formas.js inverte o lado em segmentos que descem na diagonal (dy < 0 com
//                     dx ≠ 0) e deixa a cadeia em pedaços soltos; aqui vale para qualquer direção.
const P = require('./proprio');
const F = require('./formas');

const GRAU = 180 / Math.PI;
function tubo(m, o) {
  const pts = o.pts, out = [];
  for (let i = 0; i < pts.length - 1; i++) {
    const a = pts[i], b = pts[i + 1];
    const dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2];
    const L = Math.hypot(dx, dy, dz);
    if (L < 1e-6) continue;
    const cx = (a[0] + b[0]) / 2, cy = (a[1] + b[1]) / 2, cz = (a[2] + b[2]) / 2;
    const w = ((a[3] != null ? a[3] : 1) + (b[3] != null ? b[3] : 1)) / 2;
    const ex = o.esp != null ? o.esp : 0.75;
    const angX = Math.atan2(dz, Math.hypot(dx, dy)) * GRAU;
    const angZ = Math.atan2(-dx, dy) * GRAU;
    const cor = typeof o.cor === 'function' ? o.cor(i, pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
    const sobra = o.sobra != null ? o.sobra : Math.min(0.3, w * 0.25);
    const faces = typeof o.faces === 'function' ? o.faces(i, pts.length - 1) : o.faces;
    out.push(P.cubo(m, {
      nome: `${o.nome}_${i}`, grupo: o.grupo, de: [cx - w / 2, cy - L / 2 - sobra, cz - w * ex / 2], ate: [cx + w / 2, cy + L / 2 + sobra, cz + w * ex / 2],
      cor, rot: [angX, 0, angZ], origem: [cx, cy, cz], escala: o.escala || 2, ruido: o.ruido, semBorda: o.semBorda, pintar: o.pintar, faces,
    }));
  }
  return out;
}
function ponta(m, o) {
  const n = o.n || 3, pts = [], cv = o.curva || [0, 0, 0];
  for (let i = 0; i <= n; i++) {
    const t = i / n;
    pts.push([o.a[0] + (o.b[0] - o.a[0]) * t + cv[0] * t * t, o.a[1] + (o.b[1] - o.a[1]) * t + cv[1] * t * t, o.a[2] + (o.b[2] - o.a[2]) * t + cv[2] * t * t, o.r0 + (o.r1 - o.r0) * t]);
  }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
}

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = Math.min(P.frente(e, x0, (y0 + y1) / 2), P.frente(e, x1, (y0 + y1) / 2), P.frente(e, (x0 + x1) / 2, y0), P.frente(e, (x0 + x1) / 2, y1), P.frente(e, (x0 + x1) / 2, (y0 + y1) / 2));
  return P.cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    faces: { north: { pintar: o.pintar } } });
}

const trocaNome = (s) => s.replace(/_dir(_|$)/, '_esq$1');
function par(m, o) {
  const a = P.cubo(m, o);
  const e = P.espelhar(o, trocaNome(o.nome), o.grupoEsq || trocaNome(o.grupo));
  return [a, P.cubo(m, e)];
}
function parTubo(m, o) {
  return [tubo(m, o), tubo(m, { ...o, nome: trocaNome(o.nome), grupo: o.grupoEsq || trocaNome(o.grupo), pts: F.espX(o.pts) })];
}

const moldura = (cor, borda, l = 1) => (p) => { p.ret(0, 0, p.w, p.h, borda); p.ret(l, l, Math.max(0, p.w - 2 * l), Math.max(0, p.h - 2 * l), cor); };
function pontos(cor, n, semente = 1) {
  return (p) => {
    let s = semente * 9301 + 49297;
    const r = () => { s = (s * 9301 + 49297) % 233280; return s / 233280; };
    for (let i = 0; i < n; i++) p.px(Math.floor(r() * p.w), Math.floor(r() * p.h), cor);
  };
}
const junta = (...fs) => (p, f) => { for (const fn of fs) if (fn) fn(p, f); };

module.exports = { tubo, ponta, decal, par, parTubo, moldura, pontos, junta, trocaNome };
