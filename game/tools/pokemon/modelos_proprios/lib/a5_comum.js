'use strict';
// Utilitários do lote A5 (frente MODELOS-A, 08/11/2026): landorus, keldeo, genesect, zygarde, hoopa,
// castform_snowy e formas. Só acrescenta por cima de lib/proprio.js e lib/formas.js (não os altera).
//   decal(m, e, o)         placa fina encostada na frente de um elipsoide (olhos, boca, marcas)
//   manchas(lista, cor)    fn(x, y, z) para pintarCubos: pinta esferas [x, y, z, r] com a cor dada
//   segs(m, o)             tubo com pintura/cor por segmento (o.pintar(i) → pintar da face, o.cor(i))
//   nuvem(m, o)            nuvem de bolotas (lista de [x, y, z, rx, ry, rz]) com degradê
//   hexa(p, cx, cy, r, c)  hexágono cheio (pontas em cima/baixo) em coordenadas de texel
//   anel(m, o)             aro (toro grosseiro) em segmentos, no plano frontal ou deitado
const P = require('./proprio');
const F = require('./formas');

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = o.z != null ? o.z : Math.min(P.frente(e, x0, (y0 + y1) / 2), P.frente(e, x1, (y0 + y1) / 2), P.frente(e, (x0 + x1) / 2, y0), P.frente(e, (x0 + x1) / 2, y1), P.frente(e, (x0 + x1) / 2, (y0 + y1) / 2));
  return P.cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    rot: o.rot, origem: o.rot ? [(x0 + x1) / 2, (y0 + y1) / 2, z] : undefined, faces: { north: { pintar: o.pintar } } });
}

function manchas(lista, cor, base) {
  return (x, y, z) => {
    for (const [a, b, c, r, k] of lista) if (Math.hypot(x - a, y - b, z - c) < r) return k || cor;
    return base ? base(x, y, z) : null;
  };
}

function segs(m, o) {
  const out = [];
  for (let i = 0; i < o.pts.length - 1; i++) {
    out.push(...F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: [o.pts[i], o.pts[i + 1]], cor: typeof o.cor === 'function' ? o.cor(i) : o.cor,
      pintar: o.pintar ? o.pintar(i) : undefined }));
  }
  return out;
}

function nuvem(m, o) {
  const out = [];
  o.bolas.forEach(([x, y, z, rx, ry, rz], i) => {
    const e = P.elipsoide(m, { nome: `${o.nome}_${i}`, grupo: o.grupo, centro: [x, y, z], raios: [rx, ry, rz], chao: o.chao, passo: o.passo || 1.0, cor: o.cor, cor_topo: o.cor_topo, escala: o.escala || 2, ruido: 0.01 });
    out.push(...e.cubos);
  });
  return out;
}

function hexa(p, cx, cy, r, c) {
  for (let y = Math.floor(cy - r); y <= Math.ceil(cy + r); y++) for (let x = Math.floor(cx - r); x <= Math.ceil(cx + r); x++) {
    const dx = Math.abs(x + 0.5 - cx), dy = Math.abs(y + 0.5 - cy);
    if (dx <= r * 0.866 && dy <= r - dx * 0.577) p.px(x, y, c);
  }
}

// Anel (toro grosseiro) de n segmentos: centro c, raio r, espessura e; eixo 'z' = anel no plano frontal
// (XY), eixo 'y' = anel deitado (XZ).
function anel(m, o) {
  const n = o.n || 16;
  for (let i = 0; i < n; i++) {
    const a = (i + 0.5) / n * Math.PI * 2, g = a * 180 / Math.PI;
    const L = 2 * Math.PI * o.r / n + 0.25;
    const c = o.eixo === 'y' ? [o.c[0] + Math.cos(a) * o.r, o.c[1], o.c[2] + Math.sin(a) * o.r] : [o.c[0] + Math.cos(a) * o.r, o.c[1] + Math.sin(a) * o.r, o.c[2]];
    const de = o.eixo === 'y' ? [c[0] - o.e / 2, c[1] - o.e / 2, c[2] - L / 2] : [c[0] - o.e / 2, c[1] - L / 2, c[2] - o.e / 2];
    const ate = o.eixo === 'y' ? [c[0] + o.e / 2, c[1] + o.e / 2, c[2] + L / 2] : [c[0] + o.e / 2, c[1] + L / 2, c[2] + o.e / 2];
    P.cubo(m, { nome: `${o.nome}_${i}`, grupo: o.grupo, de, ate, cor: i % 2 ? o.cor : (o.cor2 || o.cor), rot: o.eixo === 'y' ? [0, -g, 0] : [0, 0, g], origem: c, escala: 3, ruido: 0.01 });
  }
}

module.exports = { decal, manchas, segs, nuvem, hexa, anel };
