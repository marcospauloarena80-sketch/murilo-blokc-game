'use strict';
// Utilitários do lote A8 (frente MODELOS-A, 08/11/2026): meltan, melmetal_gmax, magearna e outros.
// Só acrescenta por cima de lib/proprio.js e lib/formas.js (não os altera).
//   porca(m, o)   porca sextavada de 6 placas em volta de um furo (eixo Z = olhando para a frente)
//   placa(m, o)   figura plana feita de tiras horizontais (meio-disco, gota, folha), girada em bloco
//   bolota(m, o)  aglomerado de elipsoides (pompom, nuvem, poça) com degradê
//   pintaFace(m, cubos, face, fn)  troca a pintura de uma face dos cubos dados
const P = require('./proprio');

const RAD = Math.PI / 180;

// o = { nome, grupo, centro:[x,y,z], apotema, furo (raio interno), esp (espessura em Z), inclina (graus em Z),
//       cor, cor_cl (frente), cor_esc (verso e rosca interna), escala }
function porca(m, o) {
  const [cx, cy, cz] = o.centro, A = o.apotema, ri = o.furo, e = o.esp;
  const s = 2 * A * Math.tan(30 * RAD) + 0.15;
  const out = [];
  for (let k = 0; k < 6; k++) {
    const d = (k % 2) * 0.06;
    out.push(P.cubo(m, { nome: `${o.nome}_${k}`, grupo: o.grupo, de: [cx - s / 2, cy + ri, cz - e / 2 - d], ate: [cx + s / 2, cy + A, cz + e / 2 + d],
      cor: o.cor, rot: [0, 0, k * 60 + (o.inclina || 0)], origem: [cx, cy, cz], escala: o.escala || 3,
      faces: { north: { cor: o.cor_cl || o.cor }, south: { cor: o.cor_esc || o.cor }, down: { cor: o.cor_esc || o.cor, pintar: o.rosca } } }));
  }
  return out;
}

// o = { nome, grupo, origem:[x,y,z], rot:[rx,ry,rz], v:[v0, v1], passo, forma(v) → [u0, u1] | null,
//       esp (espessura), dz (deslocamento em z local), cor, cor_fn?(i, n), faces? }
function placa(m, o) {
  const [ox, oy, oz] = o.origem, [v0, v1] = o.v, passo = o.passo || 0.6, esp = o.esp || 0.6, dz = o.dz || 0;
  const n = Math.max(1, Math.round((v1 - v0) / passo)), h = (v1 - v0) / n;
  const out = [];
  for (let i = 0; i < n; i++) {
    const a = v0 + i * h, b = a + h, f = o.forma((a + b) / 2);
    if (!f) continue;
    out.push(P.cubo(m, { nome: `${o.nome}_${i}`, grupo: o.grupo, de: [ox + f[0], oy + a, oz - esp / 2 + dz], ate: [ox + f[1], oy + b, oz + esp / 2 + dz],
      cor: o.cor_fn ? o.cor_fn(i, n) : o.cor, rot: o.rot, origem: o.origem, escala: o.escala || 2, semBorda: true, ruido: o.ruido != null ? o.ruido : 0.01, faces: o.faces }));
  }
  return out;
}

// o = { nome, grupo, bolas: [[x, y, z, rx, ry, rz]], cor, cor_topo, passo }
function bolota(m, o) {
  return o.bolas.map((b, i) => P.elipsoide(m, { nome: `${o.nome}_${i}`, grupo: o.grupo, centro: [b[0], b[1], b[2]], raios: [b[3], b[4], b[5]], passo: o.passo || 0.8,
    cor: o.cor, cor_topo: o.cor_topo, chao: o.chao, mundo: o.mundo, escala: o.escala }));
}

function pintaFace(m, cubos, face, fn) {
  const set = new Set(cubos);
  for (const f of m._faces) if (set.has(f.registro) && f.face === face) f.pintar = fn;
}

module.exports = { porca, placa, bolota, pintaFace };
