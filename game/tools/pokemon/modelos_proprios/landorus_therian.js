'use strict';
// Landorus (#645, forma Totêmica/Therian) — felino quadrúpede laranja e robusto: cabeça larga de leão
// com a tora branca atravessada atrás do alto da cabeça, três chifrinhos vermelhos na testa, olhos
// amarelos bravos, focinho com nariz marrom e barba branca em mechas caindo das bochechas; manchas
// rosadas redondas no dorso e nas ancas; pernas grossas com faixa vermelho-rosada e a parte de dentro
// marrom, patas envoltas em nuvenzinhas brancas com garras rosadas; cauda marrom-escura nodosa, com bolotas
// rosadas, erguida bem alto atrás e curvada para a frente por cima do dorso. Referência: arte oficial (só
// olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const LARANJA = '#f08a3e';
const LARANJA_CL = '#fba760';
const LARANJA_ESC = '#c8652a';
const ROSA = '#d8606c';
const VERMELHO = '#c83a40';
const MARROM = '#6a5446';
const MARROM_ESC = '#4e3e34';
const BRANCO = '#ffffff';
const BRANCO_SOMBRA = '#e6e9f0';
const NUVEM = '#c6ccd8';
const AMARELO = '#f2c640';
const PRETO = '#221a1a';

function montar() {
  const m = P.criar('landorus_therian', { semente: 6452 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 11, 0], 'raiz');
  grupo(m, 'cabeca', [0, 14, -7], 'corpo');
  grupo(m, 'perna_fd', [3.2, 10, -5], 'corpo');
  grupo(m, 'perna_fe', [-3.2, 10, -5], 'corpo');
  grupo(m, 'perna_td', [3.2, 10, 5.6], 'corpo');
  grupo(m, 'perna_te', [-3.2, 10, 5.6], 'corpo');
  grupo(m, 'cauda', [0, 13, 8], 'corpo');

  // Tronco: peito alto e ancas, com manchas rosadas.
  const spots = [[4.2, 13.4, 3.6, 1.6], [-4.2, 13.4, 3.6, 1.6], [3.8, 11.2, -3.4, 1.3], [-3.8, 11.2, -3.4, 1.3], [0, 15.0, 1.6, 1.4], [4.4, 12.6, 7.0, 1.2], [-4.4, 12.6, 7.0, 1.2]];
  const tronco = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 11.6, 0.6], raios: [4.2, 3.6, 7.6], passo: 0.8, cor: LARANJA_ESC, cor_topo: LARANJA_CL });
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 12.2, -4.0], raios: [4.4, 4.0, 3.6], passo: 0.8, cor: LARANJA_ESC, cor_topo: LARANJA_CL });
  F.pintarCubos(m, tronco.cubos.concat(peito.cubos), A.manchas(spots, ROSA));

  // Cabeça larga de leão.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 16.0, -8.6], raios: [3.8, 3.4, 3.2], passo: 0.7, cor: LARANJA, cor_topo: LARANJA_CL });
  elipsoide(m, { nome: 'focinho', grupo: 'cabeca', centro: [0, 14.6, -11.2], raios: [2.0, 1.5, 1.4], camadas: 3, cor: LARANJA_ESC, cor_topo: LARANJA });
  cubo(m, { nome: 'nariz', grupo: 'cabeca', de: [-0.8, 15.0, -12.8], ate: [0.8, 16.0, -12.0], cor: MARROM_ESC });
  A.decal(m, cab, { nome: 'olhos', grupo: 'cabeca', x: [-3.0, 3.0], y: [16.0, 18.2], cor: LARANJA, saliencia: 0.3, escala: 6, pintar: (p) => {
    for (const s of [-1, 1]) {
      const cx = p.w / 2 + s * p.w * 0.28;
      P.elipse(p, cx, p.h * 0.6, p.w * 0.16, p.h * 0.32, PRETO);
      P.elipse(p, cx, p.h * 0.6, p.w * 0.13, p.h * 0.26, AMARELO);
      P.elipse(p, cx - s * p.w * 0.02, p.h * 0.62, p.w * 0.05, p.h * 0.16, PRETO);
      for (let k = 0; k < p.w * 0.36; k++) p.ret(Math.round(cx - s * p.w * 0.2 + s * k), Math.round(p.h * 0.1 + k * 0.28), 1, 2, LARANJA_ESC);
    }
  } });
  // presas
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'presa_dir' : 'presa_esq', grupo: 'cabeca', a: [0.8 * s, 14.0, -12.0], b: [0.8 * s, 12.6, -12.2], r0: 0.6, r1: 0.15, cor: BRANCO, n: 1 });
  // Barba branca em mechas caindo das bochechas.
  for (const s of [1, -1]) {
    [[2.6, 14.2, -10.2, 3.6, 11.0, -10.6], [3.6, 15.0, -9.0, 5.4, 12.0, -8.8], [1.4, 13.8, -11.2, 1.6, 10.8, -11.4]].forEach(([ax, ay, az, bx, by, bz], i) =>
      F.ponta(m, { nome: `barba_${s > 0 ? 'dir' : 'esq'}_${i}`, grupo: 'cabeca', a: [ax * s, ay, az], b: [bx * s, by, bz], r0: 2.0, r1: 0.4, cor: i % 2 ? BRANCO_SOMBRA : BRANCO, n: 2 }));
  }
  // Tora branca atravessada atrás do alto da cabeça (prisma octogonal) com anel nas pontas.
  const tora = (de, ate) => cubo(m, { nome: 'tora_' + de[1], grupo: 'cabeca', de, ate, cor: BRANCO, escala: 2,
    faces: { east: { cor: BRANCO_SOMBRA, pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w * 0.3, p.h * 0.3, BRANCO) }, west: { cor: BRANCO_SOMBRA, pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w * 0.3, p.h * 0.3, BRANCO) }, down: { cor: BRANCO_SOMBRA } } });
  tora([-6.4, 17.6, -8.6], [6.4, 21.6, -4.6]);
  tora([-6.6, 18.2, -9.2], [6.6, 21.0, -4.0]);
  tora([-6.0, 17.0, -8.0], [6.0, 22.2, -5.2]);
  // Três chifrinhos vermelhos na testa.
  [[-1.4, -14], [0, 0], [1.4, 14]].forEach(([x, r], i) => F.ponta(m, { nome: 'chifre_' + i, grupo: 'cabeca', a: [x, 18.4, -10.4], b: [x + Math.sin(r * Math.PI / 180) * 1.4, 21.4, -11.0], r0: 1.0, r1: 0.25, cor: VERMELHO, n: 2 }));

  // Pernas grossas: coxa laranja com o lado de dentro marrom, faixa rosada, pata em nuvem com garras.
  const perna = (g, x, z, tras) => {
    const s = Math.sign(x);
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 8.6, z], raios: [1.9, 2.8, tras ? 2.6 : 2.2], camadas: 5, cor: LARANJA_ESC, cor_topo: LARANJA });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.4, 2.4, z - 1.5], ate: [x + 1.4, 7.0, z + 1.5], cor: LARANJA, faces: { [s > 0 ? 'west' : 'east']: { cor: MARROM } } });
    cubo(m, { nome: g + '_faixa', grupo: g, de: [x - 1.6, 4.4, z - 1.7], ate: [x + 1.6, 5.6, z + 1.7], cor: ROSA, faces: { [s > 0 ? 'west' : 'east']: { cor: VERMELHO } } });
    A.nuvem(m, { nome: g + '_nuvem', grupo: g, cor: NUVEM, cor_topo: BRANCO, chao: 0, bolas: [[x, 1.4, z, 2.4, 1.6, 2.4], [x + 1.4 * s, 2.2, z + 0.8, 1.4, 1.2, 1.4], [x - 1.2 * s, 2.0, z + 1.2, 1.2, 1.1, 1.2]] });
    [-1, 0, 1].forEach((k) => F.ponta(m, { nome: `${g}_garra_${k + 1}`, grupo: g, a: [x + k * 0.9, 1.0, z - 1.8], b: [x + k * 1.1, 0.4, z - 3.4], r0: 0.7, r1: 0.15, cor: ROSA, n: 1 }));
  };
  perna('perna_fd', 3.2, -5, false); perna('perna_fe', -3.2, -5, false);
  perna('perna_td', 3.4, 5.6, true); perna('perna_te', -3.4, 5.6, true);

  // Cauda marrom nodosa erguida alto e curvada para a frente por cima do dorso, com bolotas rosadas.
  const pts = [[0, 13.4, 7.6, 2.4], [0, 17.4, 10.6, 2.8], [0, 22.6, 12.0, 3.2], [0, 27.2, 10.4, 3.4], [0, 29.6, 6.4, 3.2], [0, 29.4, 2.2, 3.0], [0, 27.6, -0.6, 2.6]];
  A.segs(m, { nome: 'cauda', grupo: 'cauda', pts, esp: 0.9, cor: (i) => (i % 2 ? MARROM : MARROM_ESC) });
  [[0, 27.0, -1.4, 2.0], [0, 31.4, 4.4, 1.4], [0, 29.6, 11.8, 1.4], [0, 20.4, 13.0, 1.3], [1.8, 25.0, 11.6, 1.0], [-1.8, 25.0, 11.6, 1.0]].forEach(([x, y, z, r], i) =>
    elipsoide(m, { nome: 'bolota_' + i, grupo: 'cauda', centro: [x, y, z], raios: [r, r, r], camadas: 3, cor: ROSA, cor_topo: '#e87c88' }));

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 24,
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]] });
  return m;
}
module.exports = { montar };
