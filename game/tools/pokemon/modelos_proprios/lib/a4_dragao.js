'use strict';
// Peças comuns do lote A4 para os dragões (Reshiram e Kyurem Branco), por cima de lib/proprio.js:
//   turbina(m, o)  cilindro deitado no eixo Z (8 placas giradas em volta do eixo + miolo), com anéis
//                  pintados por z e tampas nas pontas — a cauda-turbina de Reshiram/Kyurem Branco.
//   asaPenas(m, o) asa plana (placa no plano local XY): borda de ataque reta saindo da base na direção dir,
//                  com penas em ponta penduradas abaixo dela; girada inteira em volta da base.
const P = require('./proprio');
const A = require('./a4_formas');

function turbina(m, o) {
  const [cx, cy] = o.centro, z0 = o.z0, z1 = o.z1, R = o.raio;
  const w = 2 * R * Math.tan(Math.PI / 8) * 1.06, t = R * 0.42, zm = (z0 + z1) / 2;
  const cubos = [];
  for (let k = 0; k < 8; k++) {
    cubos.push(P.cubo(m, { nome: `${o.nome}_${k}`, grupo: o.grupo, de: [cx - w / 2, cy + R - t, z0], ate: [cx + w / 2, cy + R, z1], cor: o.cor,
      rot: [0, 0, k * 45], origem: [cx, cy, zm], escala: o.escala || 2, ocultar: ['north', 'south'] }));
  }
  cubos.push(P.cubo(m, { nome: o.nome + '_miolo', grupo: o.grupo, de: [cx - R * 0.78, cy - R * 0.78, z0 - 0.05], ate: [cx + R * 0.78, cy + R * 0.78, z1 + 0.05], cor: o.tampa || o.cor, escala: o.escala || 2,
    faces: { north: { pintar: o.pintarFrente }, south: { pintar: o.pintarTras } } }));
  for (let k = 0; k < 8; k++) {
    cubos.push(P.cubo(m, { nome: `${o.nome}_borda_${k}`, grupo: o.grupo, de: [cx - w / 2, cy + R - t, z0 - 0.05], ate: [cx + w / 2, cy + R, z0 + 0.6], cor: o.borda || o.cor,
      rot: [0, 0, k * 45], origem: [cx, cy, zm], escala: o.escala || 2 }));
    cubos.push(P.cubo(m, { nome: `${o.nome}_bordat_${k}`, grupo: o.grupo, de: [cx - w / 2, cy + R - t, z1 - 0.6], ate: [cx + w / 2, cy + R, z1 + 0.05], cor: o.borda || o.cor,
      rot: [0, 0, k * 45], origem: [cx, cy, zm], escala: o.escala || 2 }));
  }
  if (o.aneis) A.pintarCubos(m, cubos.slice(0, 8), (x, y, z) => (o.aneis.some(([a, b]) => z >= a && z <= b) ? o.corAnel : null));
  return cubos;
}

// o = { nome, grupo, base, rot, s, dir:[dx,dy] (borda de ataque), comp, larg (espessura da borda),
//       penas: n, compPena(t) → comprimento da pena na posição t ∈ [0,1], incl (inclinação das penas, em
//       unidades de x por unidade de queda), cor, corPena, corPonta, esp }
function asaPenas(m, o) {
  const [dx, dy] = o.dir, n = Math.hypot(dx, dy), ux = dx / n, uy = dy / n;
  const L = o.comp, E = o.larg || 2.2, N = o.penas || 6, inc = o.incl || 0.35;
  const dentro = (x, y) => {
    const al = x * ux + y * uy, at = -x * uy + y * ux; // at > 0 = acima da borda
    if (al < 0 || al > L + 1.2) return false;
    if (at <= 0.2 && at >= -E && al <= L) return true;
    // penas: abaixo da borda, cada uma um triângulo inclinado.
    const queda = -at - E;
    if (queda < 0) return false;
    const alq = al - inc * queda; // desloca a pena ao cair
    if (alq < 0 || alq > L) return false;
    const fase = (alq / L) * N, k = Math.floor(fase), f = fase - k;
    const comp = o.compPena((k + 0.5) / N);
    return queda <= comp * (1 - Math.abs(f - 0.5) * 2) ** 0.8 * 1.0 && queda <= comp;
  };
  const ext = L + 14;
  return A.placa(m, { nome: o.nome, grupo: o.grupo, base: o.base, rot: o.rot, s: o.s, esp: o.esp || 1.0, h: o.h || 0.8, passo: 0.35, ext: [-2, ext, -ext, ext], cor: o.cor, escala: o.escala || 2,
    dentro, cores: (x, y) => {
      const al = x * ux + y * uy, at = -x * uy + y * ux;
      if (at > -E) return null;
      const queda = -at - E;
      const alq = al - inc * queda, k = Math.floor((alq / L) * N);
      const comp = o.compPena((k + 0.5) / N);
      return queda > comp * 0.6 ? (o.corPonta || o.corPena || null) : (o.corPena || null);
    } });
}

module.exports = { turbina, asaPenas };
