'use strict';
// Oricorio (#741, estilo Sensu) — passarinho lilás-azulado em reverência de dança japonesa: corpo oval
// inclinado para a frente, cabeça baixa com olhos semicerrados mal-humorados e bico rosado curvo; no alto
// da cabeça o coque com "pente": um leque de penas finas abertas em raio, de ponta verde-água clara com
// barra azul-escura, e um babado lilás-claro em escamas na base; uma asa dobrada sobre o peito (manga do
// quimono) e a outra erguida atrás como um leque aberto verde-água com escamas lilás na base; cauda longa
// para trás com leque verde-água na ponta e, embaixo dela, as penas compridas roxo-escuras com reflexo
// verde; barra do corpo lilás-clara e verde-água; pernas finas rosadas em passo largo (uma à frente, uma
// atrás). A silhueta é toda diferente do estilo Baile (oricorio.js), então a geometria é própria.
// Referência: arte oficial da forma (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const C = require('./lib/c_c4');
const { cubo, grupo, elipsoide } = P;

const LILAS = '#8c86d2';
const LILAS_ESC = '#6a62b4';
const LILAS_CL = '#aaa4e2';
const ROSA_LILAS = '#d6b8e6';
const VERDE_AGUA = '#a8e8dc';
const VERDE_AGUA_ESC = '#6cc4b8';
const BARRA = '#3a4688';
const ROXO = '#4e4884';
const REFLEXO = '#6aa898';
const BICO = '#f0909a';
const OLHO = '#1d1a2a';
const PERNA = '#e48c8c';

// Pena de leque: verde-água com a barra azul-escura perto da ponta.
const facesPena = (k, n) => (k === n - 1 ? { north: { pintar: (p) => p.ret(0, Math.round(p.h * 0.6), p.w, Math.max(1, Math.round(p.h * 0.18)), BARRA) }, south: { pintar: (p) => p.ret(0, Math.round(p.h * 0.6), p.w, Math.max(1, Math.round(p.h * 0.18)), BARRA) } } : undefined);
function leque(m, nome, g, origem, plano, angs, L, larg) {
  angs.forEach((ang, i) => C.lamina(m, { nome: `${nome}_${i}`, grupo: g, origem: [origem[0], origem[1], origem[2] + (i % 2) * 0.2], rot: C.rotDir(plano, ang),
    perfil: [[0, L * 0.45, larg * 0.7], [L * 0.45, L * 0.75, larg], [L * 0.75, L, larg]], esp: 0.45,
    cor: (k) => (k === 0 ? ROSA_LILAS : VERDE_AGUA), faces: (k) => facesPena(k, 3) }));
}

function montar() {
  const m = P.criar('oricorio_sensu', { semente: 7413 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 9, 0], 'raiz');
  grupo(m, 'cabeca', [0, 19.0, -3.0], 'corpo');
  grupo(m, 'asa_dir', [3.0, 17.0, -1.4], 'corpo');
  grupo(m, 'asa_esq', [-3.0, 17.4, 0.6], 'corpo');
  grupo(m, 'cauda', [0, 12.6, 3.6], 'corpo');
  grupo(m, 'perna_dir', [1.3, 10.0, -0.6], 'corpo');
  grupo(m, 'perna_esq', [-1.3, 10.0, 1.0], 'corpo');

  // Corpo oval em reverência: três ovos encadeados (barriga, peito, pescoço) puxando para a frente.
  const barra = (x, y, z) => (y < 10.2 ? (y < 9.2 ? VERDE_AGUA_ESC : VERDE_AGUA) : (y < 11.8 ? ROSA_LILAS : null));
  elipsoide(m, { nome: 'barriga', grupo: 'corpo', centro: [0, 12.6, 1.0], raios: [4.2, 4.2, 4.6], passo: 0.7, cor: LILAS_ESC, cor_topo: LILAS, mundo: barra });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 16.0, -1.6], raios: [3.6, 3.6, 3.4], passo: 0.7, cor: LILAS, cor_topo: LILAS_CL });
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 18.6, -2.8], raios: [2.3, 2.4, 2.3], camadas: 4, cor: LILAS });

  // Cabeça baixa, olhos semicerrados, bico rosado curvo para baixo.
  const H = [0, 21.2, -4.4];
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: H, raios: [3.0, 2.9, 3.0], passo: 0.6, cor: LILAS, cor_topo: LILAS_CL, escala: 3 });
  for (const s of [1, -1]) {
    const x = 1.35 * s, y = H[1] + 0.2, z = P.frente(cab, x, y) - 0.1;
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [x - 0.75, y - 0.7, z - 0.3], ate: [x + 0.75, y + 0.7, z + 1.0], cor: LILAS, semBorda: true, ruido: 0, escala: 8,
      rot: [0, -26 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.45, p.h * 0.42, '#f4f2ea');
        P.elipse(p, p.w * (s > 0 ? 0.42 : 0.58), p.h * 0.62, p.w * 0.26, p.h * 0.3, OLHO);
        // pálpebra caída, inclinada para o meio (cara de enfado)
        for (let u = 0; u < p.w; u++) { const yb = Math.round(p.h * (0.5 + 0.12 * (s > 0 ? -1 : 1) * (u / p.w - 0.5))); p.ret(u, 0, 1, yb, LILAS); p.ret(u, yb, 1, 1, '#2a2450'); }
      } } } });
  }
  const zf = P.frente(cab, 0, H[1] - 0.6);
  F.ponta(m, { nome: 'bico', grupo: 'cabeca', a: [0, H[1] - 0.4, zf + 0.4], b: [0, H[1] - 2.2, zf - 1.8], r0: 1.5, r1: 0.4, n: 3, curva: [0, -0.6, 0.6], cor: BICO });

  // Coque com pente: babado lilás-claro em escamas e leque de penas finas em raio, de frente para −Z.
  for (let k = 0; k < 5; k++) {
    const a = (k - 2) * 30 * Math.PI / 180;
    elipsoide(m, { nome: 'coque_' + k, grupo: 'cabeca', centro: [Math.sin(a) * 1.8, H[1] + 2.6 + Math.cos(a) * 0.8, H[2] + 0.6], raios: [1.1, 0.9, 0.9], camadas: 3, cor: ROSA_LILAS, cor_topo: '#e8d8f2' });
  }
  [-82, -58, -32, -10, 10, 32, 58, 82].forEach((ang, i) => {
    const L = 5.4 - Math.abs(ang) / 82 * 0.8;
    C.lamina(m, { nome: 'pente_' + i, grupo: 'cabeca', origem: [0, H[1] + 2.8, H[2] + 1.2 + (i % 2) * 0.2], rot: C.rotDir(90, ang),
      perfil: [[0, L * 0.6, 0.45], [L * 0.6, L, 1.5]], esp: 0.4, cor: (k) => (k ? VERDE_AGUA : LILAS_ESC), faces: (k) => facesPena(k, 2) });
  });

  // Asa direita (+X) dobrada sobre o peito, como a manga do quimono.
  F.tubo(m, { nome: 'asa_d', grupo: 'asa_dir', esp: 0.8, cor: [LILAS, LILAS_CL, LILAS], pts: [[3.6, 17.2, -1.8, 2.6], [3.0, 15.6, -5.2, 2.4], [-0.4, 15.0, -6.0, 2.2], [-3.0, 15.6, -5.2, 1.8]] });
  // Asa esquerda (−X) erguida atrás: braço curto e leque verde-água aberto para cima e para fora.
  F.tubo(m, { nome: 'asa_e', grupo: 'asa_esq', esp: 0.8, cor: LILAS, pts: [[-3.0, 17.4, 0.6, 2.4], [-5.0, 19.0, 2.0, 2.0], [-6.0, 20.0, 2.6, 1.8]] });
  leque(m, 'asa_leque', 'asa_esq', [-6.0, 20.0, 2.6], -110, [-10, 12, 34, 56, 78], 6.6, 2.2);

  // Cauda longa para trás com leque verde-água na ponta; embaixo, penas compridas roxo-escuras.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.7, cor: [LILAS_ESC, LILAS, LILAS], pts: [[0, 12.6, 3.4, 3.0], [0, 13.6, 7.6, 2.6], [0, 14.6, 11.4, 2.0]] });
  leque(m, 'cauda_leque', 'cauda', [0, 14.6, 11.2], 180, [40, 62, 84, 106], 6.0, 2.0);
  for (const s of [-1, 1]) {
    F.tubo(m, { nome: 'cauda_longa_' + (s > 0 ? 'd' : 'e'), grupo: 'cauda', esp: 0.4, cor: [ROXO, REFLEXO, ROXO, LILAS_ESC],
      pts: [[s * 0.9, 11.0, 3.0, 2.4], [s * 1.2, 10.0, 7.0, 2.4], [s * 1.4, 8.8, 11.0, 2.2], [s * 1.5, 7.6, 14.6, 1.8], [s * 1.5, 7.0, 16.6, 1.0]] });
  }

  // Pernas finas rosadas em passo largo: a direita à frente, a esquerda atrás.
  const pe = (g, s, base, joelho, tornozelo, dir) => {
    F.tubo(m, { nome: g + '_coxa', grupo: g, esp: 1, cor: PERNA, pts: [[...base, 0.9], [...joelho, 0.8], [...tornozelo, 0.7]] });
    const [x, , z] = tornozelo;
    for (const [k, dx, dz] of [[0, 0, -2.2 * dir], [1, 1.0, -1.8 * dir], [2, -1.0, -1.8 * dir], [3, 0, 1.2 * dir]]) {
      cubo(m, { nome: `${g}_dedo_${k}`, grupo: g, de: [Math.min(x, x + dx) - 0.3, 0, Math.min(z, z + dz) - 0.3], ate: [Math.max(x, x + dx) + 0.3, 0.6, Math.max(z, z + dz) + 0.3], cor: PERNA });
    }
  };
  pe('perna_dir', 1, [1.3, 10.4, -0.6], [1.5, 5.6, -2.6], [1.6, 0.4, -4.4], 1);
  pe('perna_esq', -1, [-1.3, 10.4, 1.0], [-1.5, 5.4, 3.6], [-1.6, 0.4, 5.6], 1);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: [['asa_dir', 1], ['asa_esq', -1]],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pernas', passo: 14, voa: true,
  });
  return m;
}
module.exports = { montar };
