'use strict';
// Deoxys Forma Velocidade (#386) — aerodinâmico: cabeça com uma crista comprida que se estende para trás
// e para cima como um capacete de corrida (faixa azul por cima), rosto da faixa azul e olho escuro;
// peito cinza com bordas laranja e o cristal roxo; um braço só de cada lado, fino e longo, em arco
// até perto do chão, mudando de laranja para azul na ponta; pernas cinza-escuras pontudas com coxas
// cobertas por placas laranja (borda azul) e fenda azul na canela.
// Geometria comum em lib/deoxys_base.js. Referência: arte oficial de Deoxys Velocidade (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a3_formas');
const D = require('./lib/deoxys_base');
const { COR } = D;

function montar() {
  const m = D.criar('deoxys_speed', 3863);
  D.tronco(m, { peitoCinza: true });
  D.cabeca(m);
  // Crista longa para trás e para cima, com faixa azul no alto.
  F.tubo(m, { nome: 'crista', grupo: 'cabeca', esp: 0.75, pts: [[0, 29.4, 0.2, 3.8], [0, 31.6, 2.4, 3.4], [0, 33.6, 5.4, 2.6], [0, 35.0, 8.6, 1.6], [0, 35.6, 11.0, 0.5]], cor: COR.LARANJA,
    faces: { south: { pintar: (p) => p.ret(Math.round(p.w * 0.3), 0, Math.max(1, Math.round(p.w * 0.4)), p.h, COR.AZUL) }, up: { pintar: (p) => p.ret(Math.round(p.w * 0.3), 0, Math.max(1, Math.round(p.w * 0.4)), p.h, COR.AZUL) } } });
  // Abinhas laterais curtas (orelhas do capacete).
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'orelha_dir' : 'orelha_esq', grupo: 'cabeca', a: [s * 1.6, 29.0, 0.4], b: [s * 3.0, 31.0, 2.0], r0: 1.6, r1: 0.3, n: 2, esp: 0.6, cor: COR.LARANJA });
  D.pernas(m, { cor: COR.CINZA_ESC, coxa: COR.CINZA, aletaCor: COR.LARANJA });
  // Placas laranja das coxas com borda azul.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    F.tubo(m, { nome: g + '_placa', grupo: g, esp: 1.2, pts: [[s * 2.2, 15.2, -0.2, 3.4], [s * 3.0, 12.0, -0.1, 3.2], [s * 3.4, 10.4, 0, 2.0]], cor: COR.LARANJA });
    F.tubo(m, { nome: g + '_borda', grupo: g, esp: 1.3, pts: [[s * 3.0, 11.6, -0.1, 3.0], [s * 3.4, 10.2, 0, 2.2]], cor: COR.AZUL });
  }
  // Braço único de cada lado, em arco, laranja → azul.
  const grad = (i, n) => P.mistura(COR.LARANJA, COR.AZUL_CL, Math.min(1, Math.max(0, (i / n - 0.35) / 0.6)));
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    const ctrl = [[3.4, 22.6, 0], [7.0, 22.0, 1.4], [10.6, 18.4, 3.8], [12.2, 11.6, 6.0], [11.8, 5.0, 7.2], [10.6, 1.6, 7.6]].map(p => [p[0] * s, p[1], p[2]]);
    D.tentaculo(m, g, g, ctrl, [1.5, 0.8], grad);
  }
  D.animar(m, { bracoEsqDesmaio: -150 });
  return m;
}
module.exports = { montar };
