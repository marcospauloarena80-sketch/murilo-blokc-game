'use strict';
// Utilitários comuns do lote A1 (frente MODELOS-A, 08/11/2026): decalque encostado na frente de um
// elipsoide, hexágono pintado e ponta de garra. Só acrescenta por cima de lib/proprio.js e lib/formas.js.
const P = require('./proprio');

// Decalque: cubo fino encostado na superfície frontal (−Z) do elipsoide e, com a face norte pintada.
// o = { nome, grupo, x:[x0,x1], y:[y0,y1], cor, pintar, saliencia?, fundo?, escala?, z? }
function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = o.z != null ? o.z : Math.min(P.frente(e, x0, (y0 + y1) / 2), P.frente(e, x1, (y0 + y1) / 2), P.frente(e, (x0 + x1) / 2, y0), P.frente(e, (x0 + x1) / 2, y1), P.frente(e, (x0 + x1) / 2, (y0 + y1) / 2));
  return P.cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    faces: { north: { pintar: o.pintar } } });
}

// Hexágono "deitado" (pontas à esquerda e à direita) cheio, ocupando a face toda, com contorno opcional.
function hexagono(p, c, contorno) {
  const w = p.w, h = p.h, k = Math.max(1, Math.round(w * 0.22));
  for (let y = 0; y < h; y++) {
    const t = Math.abs((y + 0.5) - h / 2) / (h / 2);
    const rec = Math.round(k * t);
    for (let x = rec; x < w - rec; x++) p.px(x, y, c);
    if (contorno) { p.px(rec, y, contorno); p.px(w - rec - 1, y, contorno); }
  }
  if (contorno) { p.linhaH(k, w - k - 1, 0, contorno); p.linhaH(k, w - k - 1, h - 1, contorno); }
}

module.exports = { decal, hexagono };

// Tubo redondo (cadeia de cubos) com giro [X, Y, 0]: na ordem do Blockbench (X, depois Y, depois Z) o
// eixo local Y de cada cubo aponta exatamente para o próximo ponto em qualquer direção — útil quando o
// segmento anda ao mesmo tempo em X e em Z (caudas que saem de lado, bigodes, braços).
// o = { nome, grupo, pts: [[x,y,z,largura]], cor (cor | fn(i,n)), esp?, sobra?, escala?, faces? }
function tuboR(m, o) {
  const G = 180 / Math.PI, out = [], pts = o.pts;
  for (let i = 0; i < pts.length - 1; i++) {
    const a = pts[i], b = pts[i + 1];
    const dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2], L = Math.hypot(dx, dy, dz);
    if (L < 1e-6) continue;
    const c = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2];
    const w = ((a[3] != null ? a[3] : 1) + (b[3] != null ? b[3] : 1)) / 2, e = o.esp != null ? o.esp : 1;
    const sobra = o.sobra != null ? o.sobra : Math.min(0.4, w * 0.3);
    const th = Math.acos(Math.max(-1, Math.min(1, dy / L))) * G, ps = Math.atan2(dx, dz) * G;
    const cor = typeof o.cor === 'function' ? o.cor(i, pts.length - 1) : o.cor;
    out.push(P.cubo(m, { nome: `${o.nome}_${i}`, grupo: o.grupo, de: [c[0] - w / 2, c[1] - L / 2 - sobra, c[2] - w * e / 2], ate: [c[0] + w / 2, c[1] + L / 2 + sobra, c[2] + w * e / 2],
      cor, rot: [th, ps, 0], origem: c, escala: o.escala || 2, faces: o.faces, ruido: o.ruido }));
  }
  return out;
}

module.exports.tuboR = tuboR;
