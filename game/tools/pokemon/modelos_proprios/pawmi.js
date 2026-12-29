'use strict';
// Pawmi (#921) — roedor elétrico laranja, deitado de bruços como um pão: cabeça grande e redonda na
// frente fundida ao corpo comprido que vai para trás; topete laranja em gota no alto (ponta curvada para
// a esquerda da criatura), orelhas compridas de ponta redonda com o miolo verde-azulado e um lobo laranja
// na base; olhos grandes castanhos baixos, bochechas amarelas, focinho creme com boquinha de bico;
// patinhas dianteiras creme com garrinhas esparramadas na frente, pés de trás com almofada marrom e a
// cauda creme espetada para trás/cima. Referências: arte oficial #921 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const LARANJA = '#f5902a';
const LARANJA_ESC = '#e0781c';
const LARANJA_CLARO = '#f9aa48';
const CREME = '#f6e6bc';
const CREME_ESC = '#d9c08c';
const AMARELO = '#f4cf46';
const VERDE = '#1d8a76';
const MARROM = '#9a6236';
const OLHO = '#2e1a12';
const IRIS = '#6b3a22';
const TRACO = '#3a2216';

// Decalque fino encostado na frente de um elipsoide (olhos, bochechas, focinho).
function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = Math.min(frente(e, x0, (y0 + y1) / 2), frente(e, x1, (y0 + y1) / 2), frente(e, (x0 + x1) / 2, y0), frente(e, (x0 + x1) / 2, y1));
  return cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    faces: { north: { cor: o.fundoCor || o.cor, pintar: o.pintar } }, rot: o.rot, origem: o.origem });
}

function montar() {
  const m = P.criar('pawmi', { semente: 921 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 3], 'raiz');
  grupo(m, 'cabeca', [0, 6, -1], 'corpo');
  grupo(m, 'topete', [0, 15, -4], 'cabeca');
  grupo(m, 'orelha_dir', [7.6, 13.5, -1.5], 'cabeca');
  grupo(m, 'orelha_esq', [-7.6, 13.5, -1.5], 'cabeca');
  grupo(m, 'pata_dir', [8, 2.5, -6], 'corpo');
  grupo(m, 'pata_esq', [-8, 2.5, -6], 'corpo');
  grupo(m, 'pe_dir', [7, 2.5, 9.5], 'corpo');
  grupo(m, 'pe_esq', [-7, 2.5, 9.5], 'corpo');
  grupo(m, 'cauda', [-2, 10, 11.5], 'corpo');

  // Corpo curto e redondo (bola achatada) atrás da cabeça grande e redonda na frente (achatada embaixo, "deitado").
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 7.4, 4.2], raios: [10.8, 7.8, 8.0], chao: 0, passo: 1.1, cor: LARANJA_ESC, cor_topo: LARANJA });
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 8, -2.5], raios: [11.6, 8.2, 8.6], chao: 0, passo: 1.1, cor: LARANJA_ESC, cor_topo: LARANJA_CLARO });
  // Dobras do corpo (as "fatias" que a arte marca nos flancos).
  for (const s of [1, -1]) for (const [z, h] of [[3.5, 11.5], [7.5, 10.5]]) {
    cubo(m, { nome: `dobra_${s > 0 ? 'dir' : 'esq'}_${z}`, grupo: 'corpo', de: [s > 0 ? 10.0 : -10.7, 1.4, z - 0.4], ate: [s > 0 ? 10.7 : -10.0, h, z + 0.4], cor: LARANJA_ESC, semBorda: true });
  }

  // Rosto.
  const olhoPintura = (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OLHO); P.elipse(p, p.w / 2, p.h * 0.58, p.w * 0.36, p.h * 0.34, IRIS); p.ret(Math.round(p.w * 0.52), Math.round(p.h * 0.18), 3, 3, '#ffffff'); p.ret(Math.round(p.w * 0.28), Math.round(p.h * 0.66), 2, 2, '#f0d8c0'); };
  decal(m, cab, { nome: 'olho_dir', grupo: 'cabeca', x: [2.8, 6.8], y: [4.9, 9.3], cor: LARANJA, pintar: olhoPintura });
  decal(m, cab, { nome: 'olho_esq', grupo: 'cabeca', x: [-6.8, -2.8], y: [4.9, 9.3], cor: LARANJA, pintar: olhoPintura });
  // Focinho creme com nariz e boca de bico (curva para baixo).
  decal(m, cab, { nome: 'focinho', grupo: 'cabeca', x: [-4.2, 4.2], y: [0.4, 4.8], cor: LARANJA, saliencia: 0.55, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, CREME);
    p.ret(p.w / 2 - 1, Math.round(p.h * 0.28), 2, 1, TRACO);
    P.linha(p, p.w / 2 - 3, Math.round(p.h * 0.62), p.w / 2, Math.round(p.h * 0.5), TRACO); P.linha(p, p.w / 2, Math.round(p.h * 0.5), p.w / 2 + 3, Math.round(p.h * 0.62), TRACO);
  } });
  // Bochechas amarelas nos cantos de baixo.
  for (const s of [1, -1]) {
    decal(m, cab, { nome: s > 0 ? 'bochecha_dir' : 'bochecha_esq', grupo: 'cabeca', x: s > 0 ? [6.6, 10.8] : [-10.8, -6.6], y: [2.2, 6.4], cor: LARANJA, saliencia: 0.4, pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, AMARELO) });
  }

  // Topete: tufo grande e bulboso no meio da testa (~40% da altura da cabeça), com vinco escuro na base
  // e a ponta curvada para −X.
  elipsoide(m, { nome: 'topete', grupo: 'topete', centro: [0, 19.6, -5.4], raios: [6.4, 6.2, 5.6], chao: 14.4, passo: 0.8, cor: LARANJA_ESC, cor_topo: LARANJA_CLARO });
  cubo(m, { nome: 'topete_vinco', grupo: 'topete', de: [-5.4, 14.4, -10.6], ate: [5.4, 15.2, -7.0], cor: LARANJA_ESC, semBorda: true });
  [[24.8, 26.4, -1.4, 4.2, 3.8], [26.4, 27.8, -2.8, 3.2, 2.9], [27.8, 28.8, -4.1, 2.1, 2.0], [28.8, 29.5, -5.3, 1.2, 1.2]].forEach(([y0, y1, dx, w, d], i) =>
    cubo(m, { nome: 'topete_ponta_' + i, grupo: 'topete', de: [dx - w, y0, -5.4 - d], ate: [dx + w, y1, -5.4 + d], cor: LARANJA_CLARO }));

  // Orelhas: grandes, ponta redonda, abrindo para fora; miolo verde em meia-lua e lobo laranja na base.
  const orelha = (lado) => {
    const g = lado > 0 ? 'orelha_dir' : 'orelha_esq', n = lado > 0 ? 'dir' : 'esq';
    const cx = 7.6 * lado, inc = { rot: [0, 12 * lado, -24 * lado], origem: [cx, 13.5, -1.5] };
    const seg = [[12.5, 15, 2.6], [15, 18, 3.5], [18, 23, 4.1], [23, 25.4, 3.7], [25.4, 26.8, 2.8], [26.8, 27.7, 1.6]];
    seg.forEach(([y0, y1, w], i) => cubo(m, { nome: `orelha_${n}_${i}`, grupo: g, de: [cx - w, y0, -3], ate: [cx + w, y1, 0], cor: LARANJA, ...inc }));
    cubo(m, { nome: `orelha_${n}_miolo`, grupo: g, de: [cx - 3.4, 17.6, -3.25], ate: [cx + 3.4, 25.8, -2.9], cor: LARANJA, semBorda: true, ruido: 0, escala: 4, ...inc,
      faces: { north: { pintar: (p) => { P.elipse(p, p.w * 0.56, p.h * 0.5, p.w * 0.36, p.h * 0.46, VERDE); P.elipse(p, p.w * 0.36, p.h * 0.72, p.w * 0.3, p.h * 0.42, LARANJA); } } } });
    cubo(m, { nome: `orelha_${n}_lobo`, grupo: g, de: [cx - 1.4 - 1.6 * lado, 13.4, -4.0], ate: [cx + 1.4 - 1.6 * lado, 17.8, -2.6], cor: LARANJA_CLARO, ...inc });
  };
  orelha(1); orelha(-1);

  // Patinhas dianteiras creme esparramadas para fora, com garrinhas.
  const pata = { nome: 'pata_dir', grupo: 'pata_dir', de: [6.6, 0, -10.6], ate: [11.6, 2.6, -5.4], cor: CREME, faces: { up: { cor: CREME } } };
  const garras = [[7.2, -11.4], [9.0, -11.6], [10.8, -11.4]].map(([x, z], i) => ({ nome: 'garra_dir_' + i, grupo: 'pata_dir', de: [x - 0.35, 0, z], ate: [x + 0.35, 0.7, z + 0.9], cor: CREME_ESC, semBorda: true }));
  const pulso = { nome: 'pulso_dir', grupo: 'pata_dir', de: [7.2, 0.6, -6], ate: [10.6, 3.4, -3.6], cor: LARANJA_ESC };
  for (const c of [pata, pulso, ...garras]) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'pata_esq')); }

  // Pés de trás: almofada marrom virada para trás.
  const pe = { nome: 'pe_dir', grupo: 'pe_dir', de: [5.4, 0, 8.6], ate: [10.0, 2.8, 13.2], cor: LARANJA_ESC, faces: { south: { cor: MARROM, pintar: (p) => p.ret(1, 1, p.w - 2, p.h - 2, '#7d4a26') } } };
  cubo(m, pe); cubo(m, espelhar(pe, 'pe_esq', 'pe_esq'));

  // Cauda: pá creme larga e achatada, erguida para trás e um pouco para a esquerda, base marrom.
  const incC = { rot: [40, 0, 12], origem: [-2, 10, 11.5] };
  cubo(m, { nome: 'cauda_base', grupo: 'cauda', de: [-3.8, 8.6, 10.4], ate: [-0.2, 11.6, 12.8], cor: MARROM, ...incC });
  [[11.6, 13.4, 2.4], [13.4, 15.4, 4.0], [15.4, 20.6, 5.0], [20.6, 23.0, 4.4], [23.0, 24.6, 3.2], [24.6, 25.4, 1.8]].forEach(([y0, y1, w], i) =>
    cubo(m, { nome: 'cauda_' + i, grupo: 'cauda', de: [-2 - w, y0, 11.0], ate: [-2 + w, y1, 12.4], cor: CREME, ...incC }));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['orelha_dir', 'orelha_esq', 'topete'],
    pernas: [['pata_dir', 1], ['pata_esq', -1], ['pe_dir', -1], ['pe_esq', 1]], andar: 'pernas', passo: 22,
  });
  return m;
}
module.exports = { montar };
