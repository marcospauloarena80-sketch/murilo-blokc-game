'use strict';
// Utilitários do lote C4 (frente MODELOS-C, 08/11/2026): oricorio_pa_u, oricorio_sensu e as formas do
// lote. Só acrescenta por cima de lib/proprio.js (não o altera).
//   rotDir(g, ang)   Euler (ordem do Blockbench) que leva o +Y local para a direção de azimute g (0 = frente
//                    −Z, 90 = +X) inclinada ang graus a partir da vertical; o X local fica no mesmo plano
//                    vertical (pena de leque: largura no plano, espessura na normal).
//   rotSaia(g, t)    Euler que pendura o −Y local para fora no azimute g, aberto t graus da vertical, com o
//                    X local na tangente (penas de saia, babados em volta de um eixo vertical).
//   lamina(m, o)     peças empilhadas ao longo do Y local a partir de o.origem, todas com a mesma rotação:
//                    o.perfil = [[y0, y1, largura], ...] (negativos = para baixo), o.esp, o.cor (cor ou
//                    fn(i)), o.faces (obj ou fn(i)).
const P = require('./proprio');

const D = Math.PI / 180;
function mat(eixo, g) {
  const c = Math.cos(g * D), s = Math.sin(g * D);
  if (eixo === 'x') return [[1, 0, 0], [0, c, -s], [0, s, c]];
  if (eixo === 'y') return [[c, 0, s], [0, 1, 0], [-s, 0, c]];
  return [[c, -s, 0], [s, c, 0], [0, 0, 1]];
}
const mm = (A, B) => A.map((l) => [0, 1, 2].map(j => l[0] * B[0][j] + l[1] * B[1][j] + l[2] * B[2][j]));
function euler(M) {
  const b = Math.asin(Math.max(-1, Math.min(1, -M[2][0])));
  return [Math.atan2(M[2][1], M[2][2]) / D, b / D, Math.atan2(M[1][0], M[0][0]) / D];
}
const rotDir = (g, ang) => euler(mm(mat('y', 90 - g), mat('z', -ang)));
const rotSaia = (g, t) => [t, -g, 0];

function lamina(m, o) {
  const [ox, oy, oz] = o.origem, e = (o.esp || 0.6) / 2;
  return o.perfil.map(([a, b, w], i) => P.cubo(m, {
    nome: `${o.nome}_${i}`, grupo: o.grupo, de: [ox - w / 2, oy + Math.min(a, b), oz - e], ate: [ox + w / 2, oy + Math.max(a, b), oz + e],
    rot: o.rot, origem: o.origem, cor: typeof o.cor === 'function' ? o.cor(i) : o.cor, faces: typeof o.faces === 'function' ? o.faces(i) : o.faces,
    escala: o.escala || 3, ruido: o.ruido != null ? o.ruido : 0.01, semBorda: o.semBorda,
  }));
}

module.exports = { rotDir, rotSaia, lamina, euler, mat, mm };
