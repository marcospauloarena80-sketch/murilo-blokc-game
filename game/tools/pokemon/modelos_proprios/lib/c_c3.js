'use strict';
// Utilitários do lote C3 (frente MODELOS-C, 08/11/2026): calyrex e calyrex_shadow.
// Só acrescenta por cima de lib/proprio.js e lib/a4_formas.js (não os altera).
//   cabecaCalyrex(m, o)  cabeça do Calyrex (bulbo em coração com coroa lilás, pétalas brancas laterais,
//                        rostinho branco de olhos azuis e colar de contas) montada a partir do ponto do
//                        pescoço o.c = [x, y, z], na escala o.k (1 = Calyrex sozinho, ≈ 32 un de altura).
//                        o.cores = { bulbo, bulbo_cl, bulbo_esc, coroa, branco, branco_som, olho, conta, conta_cl }.
const P = require('./proprio');
const F = require('./a4_formas');

function cabecaCalyrex(m, o) {
  const k = o.k || 1, [ox, oy, oz] = o.c, g = o.grupo, C = o.cores;
  const T = (p) => [ox + p[0] * k, oy + p[1] * k, oz + p[2] * k];
  const R = (r) => r.map(v => v * k);
  const ell = (nome, c, r, e) => P.elipsoide(m, { ...e, nome, grupo: g, centro: T(c), raios: R(r), passo: (e.passo || 0.9) * k });

  // Bulbo em coração: dois lobos e um miolo; vinco escuro descendo no lobo direito da arte (esquerdo dele)
  // e reflexo claro no alto do lobo direito dele. Base do bulbo mais escura.
  const mundo = (x, y, z) => {
    const lx = (x - ox) / k, ly = (y - oy) / k, lz = (z - oz) / k;
    if (Math.abs(lx + 3.6) < 0.5 && lz < 0 && ly > 4.5) return C.bulbo_esc;
    if (lx > 0.5 && lx < 7.5 && ly > 9.8 && ly < 14.0 && lz < -1) return C.bulbo_cl;
    if (ly < 5.0) return C.bulbo_esc;
    return null;
  };
  for (const s of [1, -1]) ell('bulbo_lobo_' + (s > 0 ? 'dir' : 'esq'), [s * 3.8, 9.4, 0.6], [6.6, 6.4, 7.0], { cor: C.bulbo, cor_topo: C.bulbo, mundo });
  ell('bulbo_miolo', [0, 9.6, 0.6], [5.6, 6.6, 7.6], { cor: C.bulbo, mundo });
  // coroa lilás no alto, com a ponta caindo na frente (o "V" da arte)
  ell('coroa', [0, 15.4, 1.2], [5.6, 1.1, 5.4], { cor: C.coroa, camadas: 2 });
  F.ponta(m, { nome: 'coroa_v', grupo: g, a: T([0, 15.8, -3.0]), b: T([0, 13.4, -6.8]), r0: 3.6 * k, r1: 0.6 * k, n: 2, esp: 0.4, cor: C.coroa });

  // Pétalas brancas compridas: saem de baixo do bulbo e sobem rente aos lados, pontas para fora.
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    F.tubo(m, { nome: 'petala_' + n, grupo: g, esp: 0.5, cor: C.branco,
      pts: [[s * 2.4, 1.2, -1.2, 1.8], [s * 7.0, 2.4, -2.2, 2.8], [s * 10.6, 5.0, -2.2, 2.6], [s * 12.6, 9.0, -1.6, 1.8], [s * 13.6, 12.8, -1.0, 0.5]].map(q => T(q).concat([q[3] * k])) });
  }

  // Rosto branco largo logo abaixo da frente do bulbo (sai à frente da base do bulbo, como na arte), com
  // bochechas arredondadas e olhos azuis amendoados de pálpebra escura bem visíveis.
  const rosto = ell('rosto', [0, 2.4, -3.8], [3.5, 3.1, 2.9], { cor: C.branco_som, cor_topo: C.branco, passo: 0.6 });
  for (const s of [1, -1]) ell('bochecha_' + (s > 0 ? 'dir' : 'esq'), [s * 2.5, 1.0, -3.6], [1.7, 1.6, 1.8], { cor: C.branco, camadas: 3 });
  for (const s of [1, -1]) {
    const x = s * 1.35 * k + ox, y = oy + 2.7 * k, z = P.frente(rosto, x, y);
    P.cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: g, de: [x - 0.95 * k, y - 0.7 * k, z - 0.3], ate: [x + 0.95 * k, y + 0.7 * k, z + 0.25], cor: C.olho, escala: 8, semBorda: true, ruido: 0,
      rot: [0, -18 * s, s * -12], origem: [x, y, z], faces: { north: { pintar: (p) => { p.preencher(C.olho); p.ret(0, 0, p.w, 2, '#22283c'); p.ret(s > 0 ? 1 : p.w - 3, 2, 2, 2, '#ffffff'); } } } });
  }

  // Colar de contas grandes em volta do pescoço, logo abaixo do queixo (maiores na frente), losango azul.
  const nC = 10;
  for (let i = 0; i < nC; i++) {
    const a = i / nC * Math.PI * 2, fr = Math.cos(a) > 0.3 ? 1.3 : 1;
    const c = [Math.sin(a) * 3.8, -1.8 + (i % 2) * 0.5, -Math.cos(a) * 3.4 - 0.4];
    ell('conta_' + i, c, [1.3 * fr, 1.3 * fr, 1.3 * fr], { cor: C.conta, camadas: 3, redondo: false,
      faces: { north: { pintar: (p) => { p.preencher(C.conta); P.losango(p, p.w / 2, p.h / 2, p.w * 0.2, p.h * 0.25, C.conta_cl); } } } });
  }
}

module.exports = { cabecaCalyrex };
