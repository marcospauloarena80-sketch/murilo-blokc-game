'use strict';
// Utilitários da frente MODELOS-D (lote D1). Só acrescenta por cima de lib/proprio.js (não o altera):
//   fuso(m, o)  sólido de revolução em fatias horizontais (planta arredondada de 3 caixas, como o
//               elipsoide), com perfil livre r(y) → [rx, rz] — cones, gotas, troncos de cone.
//               o = { nome, grupo, y0, y1, n, r(y), centro:[cx, cz], cor, cor_topo?, mundo?, escala?,
//                     rot?:[rx,ry,rz], origem? (todas as fatias giram juntas em volta da origem) }
//               Com rot, a pintura "mundo" recebe coordenadas locais (sem a rotação).
const P = require('./proprio');

function fuso(m, o) {
  const n = o.n || 8, h = (o.y1 - o.y0) / n;
  const [cx, cz] = o.centro || [0, 0];
  const cubos = [];
  for (let i = 0; i < n; i++) {
    const a = o.y0 + i * h, b = a + h;
    const [rx, rz] = o.r((a + b) / 2);
    if (rx <= 0.01) continue;
    const t = n > 1 ? i / (n - 1) : 0;
    const cor = o.cor_topo ? P.mistura(o.cor, o.cor_topo, t) : o.cor;
    const formas = o.redondo === false ? [[1, 1, 0]] : [[1, 0.62, 0], [0.62, 1, 0.02], [0.86, 0.86, 0.04]];
    formas.forEach(([fx, fz, d], k) => {
      const de = [cx - rx * fx, a + d, cz - rz * fz], ate = [cx + rx * fx, b - d, cz + rz * fz];
      const ocultar = [];
      if (i > 0 && o.r(a - h / 2)[0] >= rx) ocultar.push('down');
      if (i < n - 1 && o.r(b + h / 2)[0] >= rx) ocultar.push('up');
      cubos.push(P.cubo(m, { nome: `${o.nome}_${i}${k ? '_' + k : ''}`, grupo: o.grupo, de, ate, cor,
        pintar: o.mundo ? P.pintarNoMundo(de, ate, o.pintar, o.mundo) : o.pintar, escala: o.escala || 1,
        semBorda: true, ruido: o.ruido != null ? o.ruido : 0.01, ocultar, rot: o.rot, origem: o.rot ? o.origem : undefined }));
    });
  }
  return cubos;
}

module.exports = { fuso };
