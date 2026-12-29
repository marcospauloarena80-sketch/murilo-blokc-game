'use strict';
// Deoxys Forma Ataque (#386) — corpo mais fino e agressivo: cabeça com crista cônica alta inclinada
// para trás e dois chifres laterais subindo para fora (com fenda azul), rosto da faixa azul e olho
// escuro; peito cinza com bordas laranja e o cristal roxo; cada braço são dois tentáculos separados
// (laranja por fora, azul por dentro) que descem até perto do chão e abrem as pontas para fora;
// pernas laranja pontudas com lâmina azul triangular saindo da canela para fora.
// Geometria comum em lib/deoxys_base.js. Referência: arte oficial de Deoxys Ataque (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a3_formas');
const D = require('./lib/deoxys_base');
const { cubo } = P;
const { COR } = D;

function montar() {
  const m = D.criar('deoxys_attack', 3861);
  D.tronco(m, { peitoCinza: true });
  D.cabeca(m);
  // Crista cônica alta, inclinada para trás, com faixa azul na frente.
  F.tubo(m, { nome: 'crista', grupo: 'cabeca', esp: 0.8, pts: [[0, 30.0, 0, 3.6], [0, 32.6, 0.6, 2.8], [0, 35.0, 1.6, 1.8], [0, 37.2, 2.8, 0.5]], cor: COR.LARANJA,
    faces: { north: { pintar: (p) => p.ret(Math.round(p.w * 0.38), 0, Math.max(1, Math.round(p.w * 0.24)), p.h, COR.AZUL) } } });
  // Chifres laterais subindo para fora.
  for (const s of [1, -1]) {
    F.tubo(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: 'cabeca', esp: 0.6, pts: [[s * 1.6, 28.4, 0.2, 2.4], [s * 4.0, 29.8, 0.6, 1.8], [s * 6.4, 31.6, 1.2, 0.4]], cor: COR.LARANJA,
      faces: { north: { pintar: (p) => p.ret(Math.round(p.w * 0.35), 0, Math.max(1, Math.round(p.w * 0.3)), p.h, COR.AZUL) } } });
  }
  D.pernas(m, { lamina: true });
  // Braços: dois tentáculos separados por lado, pontas abrindo para fora perto do chão.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    const lar = [[3.4, 22.6, -0.3], [6.0, 21.0, -0.6], [7.4, 15.0, -0.8], [7.8, 8.0, -0.6], [9.2, 3.2, -0.4], [11.8, 1.4, -0.2]].map(p => [p[0] * s, p[1], p[2]]);
    const azu = [[3.2, 22.0, 0.6], [5.2, 19.8, 0.9], [6.0, 13.4, 1.1], [6.2, 7.0, 1.1], [7.2, 3.0, 1.2], [9.4, 1.0, 1.4]].map(p => [p[0] * s, p[1], p[2]]);
    D.tentaculo(m, g + '_laranja', g, lar, [1.5, 0.5], COR.LARANJA);
    D.tentaculo(m, g + '_azul', g, azu, [1.3, 0.45], COR.AZUL);
  }
  D.animar(m, { bracoEsqDesmaio: -150 });
  void cubo;
  return m;
}
module.exports = { montar };
