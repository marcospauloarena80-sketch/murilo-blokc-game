'use strict';
// Necrozma Asas da Alvorada (#800, forma fundida com Lunala) — o corpo e as asas de Lunala ficam pálidos
// (moldura azul-gelo, membrana quase branca-azulada, estrelas azul-claras) e a armadura de cristal preto
// do Necrozma cobre o corpo: elmo preto pontudo com olho vermelho no lugar da cabeça, peito blindado com
// o círculo rosa, ombreiras enormes de cristal sobre a raiz das asas (com garras pretas por cima),
// espinhos de cristal pretos cravados nas laterais das molduras e pernas pretas longas e finas.
// Geometria das asas reaproveitada de lunala.js (montar com cores e extra). Referência: arte oficial
// (necrozma-dawn, só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cristal } = require('./necrozma');
const lunala = require('./lunala');
const { zOf } = lunala; // as asas de Lunala são encurvadas para a frente: as peças das asas acompanham

const PRETO = '#26262c';
const PRETO_MED = '#34343c';
const ROSA = '#e898c0';

function armadura(m) {
  // elmo do Necrozma no lugar da cabeça
  cristal(m, { nome: 'elmo', grupo: 'cabeca', de: [-2.6, 27.4, -3.0], ate: [2.6, 32.4, 2.2], rot: [0, 45, 0], origem: [0, 30, -0.4] });
  cristal(m, { nome: 'elmo_frente', grupo: 'cabeca', de: [-1.8, 27.0, -4.4], ate: [1.8, 31.0, -2.0], rot: [-10, 0, 0], origem: [0, 29, -3] });
  P.cubo(m, { nome: 'olho', grupo: 'cabeca', de: [-1.2, 28.6, -4.9], ate: [1.2, 30.0, -4.3], cor: PRETO, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    P.elipse(p, p.w * 0.5, p.h * 0.5, p.w * 0.3, p.h * 0.4, '#e03a3a'); P.elipse(p, p.w * 0.5, p.h * 0.5, p.w * 0.1, p.h * 0.15, '#ffd060');
  } } } });
  F.ponta(m, { nome: 'elmo_crista', grupo: 'cabeca', a: [0, 31.0, -0.6], b: [0, 43.0, 0.4], r0: 4.0, r1: 0.3, n: 3, cor: PRETO_MED });
  // cabeça alta e pontuda: chifres de cristal laterais subindo
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'elmo_chifre_dir' : 'elmo_chifre_esq', grupo: 'cabeca', a: [s * 1.8, 30.4, -0.6], b: [s * 5.0, 38.6, 0.4], r0: 2.6, r1: 0.3, n: 2, cor: PRETO });
  // peito blindado com círculo rosa
  cristal(m, { nome: 'peitoral', grupo: 'corpo', de: [-3.6, 17.4, -4.2], ate: [3.6, 26.4, 3.0], rot: [0, 45, 0], origem: [0, 22, -0.6] });
  P.cubo(m, { nome: 'circulo', grupo: 'corpo', de: [-1.8, 20.0, -5.6], ate: [1.8, 23.6, -5.0], cor: PRETO, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, ROSA); p.ret(0, Math.floor(p.h / 2), p.w, 1, PRETO); p.ret(Math.floor(p.w / 2), 0, 1, p.h, PRETO);
  } } } });
  // ombreiras de cristal sobre a raiz das asas + garras
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    cristal(m, { nome: g + '_ombreira', grupo: g, de: [s * 7 - 4.2, 17, -5.6 + zOf(7)], ate: [s * 7 + 4.2, 29, 3.4 + zOf(7)], rot: [0, s * 14, -s * 18], origem: [s * 7, 23, -1 + zOf(7)] });
    cristal(m, { nome: g + '_ombreira2', grupo: g, de: [s * 3.8 - 2.2, 13, -3.0], ate: [s * 3.8 + 2.2, 22, 0.8], rot: [0, 0, s * 12], origem: [s * 3.8, 17, -1], brilho: 0 });
    F.ponta(m, { nome: g + '_lasca_a', grupo: g, a: [s * 6, 24, -2.4 + zOf(6)], b: [s * 17.5, 37, -3.2 + zOf(17.5)], r0: 6.6, r1: 0.5, n: 3, cor: PRETO });
    F.ponta(m, { nome: g + '_lasca_b', grupo: g, a: [s * 7, 19, -2.6 + zOf(7)], b: [s * 19.5, 20, -3.4 + zOf(19.5)], r0: 5.6, r1: 0.4, n: 3, cor: PRETO_MED });
    F.ponta(m, { nome: g + '_lasca_c', grupo: g, a: [s * 4, 26, -1.6], b: [s * 8, 35, -2.0], r0: 3.0, r1: 0.3, n: 2, cor: PRETO_MED });
    [[11.5, 31.5], [13.0, 30.2], [14.2, 28.4]].forEach(([x, y], k) => F.ponta(m, { nome: `${g}_garra_arm_${k}`, grupo: g, a: [s * 10.4, 27, -2.2 + zOf(10.4)], b: [s * x, y, -2.8 + zOf(x)], r0: 1.0, r1: 0.2, n: 2, cor: PRETO_MED }));
    // espinhos pretos cravados nas laterais da moldura
    [[21.0, 38, 29, 41], [22.2, 20, 30, 17]].forEach(([x0, y0, x1, y1], k) => F.ponta(m, { nome: `${g}_espinho_${k}`, grupo: g, a: [s * x0, y0, zOf(x0)], b: [s * x1, y1, zOf(x0) - 5.0], r0: 6.0, r1: 0.4, n: 3, cor: k ? PRETO_MED : PRETO }));
    // lascas de cristal nas costas (dão volume de lado, como as placas traseiras da armadura)
    F.ponta(m, { nome: g + '_costas_a', grupo: 'corpo', a: [s * 2.0, 24, 2.0], b: [s * 6.0, 31, 9.0], r0: 3.4, r1: 0.3, n: 2, cor: PRETO });
    F.ponta(m, { nome: g + '_costas_b', grupo: 'corpo', a: [s * 2.4, 19, 2.0], b: [s * 5.0, 14, 8.0], r0: 2.8, r1: 0.3, n: 2, cor: PRETO_MED });
    // pernas pretas longas e finas (no corpo)
    F.tubo(m, { nome: (s > 0 ? 'perna_dir' : 'perna_esq'), grupo: 'corpo', pts: [[s * 1.8, 18.4, 0, 2.0], [s * 3.6, 10, 0, 1.5], [s * 4.6, 3.0, 0, 1.1]], cor: PRETO });
    cristal(m, { nome: (s > 0 ? 'joelho_dir' : 'joelho_esq'), grupo: 'corpo', de: [s * 3.6 - 1.2, 8.8, -1.2], ate: [s * 3.6 + 1.2, 11.2, 1.2], rot: [0, 45, 0], origem: [s * 3.6, 10, 0] });
    [[-2.0, -1.8], [0, -2.8], [2.0, -1.6], [0, 1.8]].forEach(([dx, dz], k) => F.ponta(m, { nome: `${s > 0 ? 'pe_dir' : 'pe_esq'}_garra_${k}`, grupo: 'corpo', a: [s * 4.6, 3.2, 0], b: [s * 4.6 + dx, 0.2, dz], r0: 1.0, r1: 0.2, n: 2, cor: PRETO_MED }));
  }
}

function montar() {
  const m = lunala.montar({
    nome: 'necrozma_dawn_wings', semCabeca: true, extra: armadura,
    cores: { roxo: '#f8fcff', roxo_esc: '#e4f2fe', lilas: '#ffffff', ouro: '#bce4ff', ouro_esc: '#98d0fa', osso: '#e8f2fc' },
  });
  // Na arte as asas são crescentes azul-gelo com o interior vazado (translúcido): tira a membrana opaca
  // e deixa só a moldura em crescente, os dedos e as estrelas.
  m.cubos = m.cubos.filter((c) => !/_membrana_/.test(c.nome));
  return m;
}
module.exports = { montar };
