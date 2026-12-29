'use strict';
// Deoxys (#386) — Forma Normal: alienígena esguio laranja; cabeça estreita com duas abas laterais
// horizontais (fenda azul em cada uma) formando um "T", rosto com a faixa azul vertical e olho escuro;
// cristal roxo num aro cinza no peito; cintura cinza estreita em anéis; pernas compridas que afinam até a
// ponta, com aleta subindo do lado do quadril e fenda azul na canela; cada braço são dois tentáculos
// (laranja e azul) trançados em hélice — o direito pende até o chão, o esquerdo se estende para o lado.
// Geometria comum em lib/deoxys_base.js. Referência: arte oficial #386 (só olhada).
const P = require('./lib/proprio');
const D = require('./lib/deoxys_base');
const { cubo } = P;
const { COR } = D;

function montar() {
  const m = D.criar('deoxys', 386);
  D.tronco(m);
  D.cabeca(m);
  // Abas laterais da cabeça (o "T"), com ponta alargada e fenda azul na frente.
  for (const s of [1, -1]) {
    const x0 = s > 0 ? 1.8 : -5.4, x1 = s > 0 ? 5.4 : -1.8;
    cubo(m, { nome: s > 0 ? 'aba_dir' : 'aba_esq', grupo: 'cabeca', de: [x0, 27.8, -1.0], ate: [x1, 30.0, 1.0], cor: COR.LARANJA, escala: 4,
      faces: { north: { pintar: (p) => p.ret(Math.round(p.w * 0.2), Math.round(p.h * 0.42), Math.round(p.w * 0.6), Math.max(1, Math.round(p.h * 0.2)), COR.AZUL) }, up: { cor: COR.LARANJA_CL } } });
    cubo(m, { nome: s > 0 ? 'aba_ponta_dir' : 'aba_ponta_esq', grupo: 'cabeca', de: [s > 0 ? 5.2 : -6.4, 27.0, -1.1], ate: [s > 0 ? 6.4 : -5.2, 30.8, 1.1], cor: COR.LARANJA, faces: { up: { cor: COR.LARANJA_CL } } });
  }
  D.pernas(m);
  // Braços: dois tentáculos trançados por lado.
  const dir = [[3.4, 22.6, 0], [6.4, 21.6, -0.6], [8.4, 17.6, -1.0], [9.0, 12.0, -1.0], [8.2, 6.6, -0.6], [9.0, 2.6, -0.4]];
  const esq = [[-3.4, 22.6, 0], [-7.0, 21.6, -0.8], [-11.0, 19.6, -1.2], [-14.0, 16.4, -1.0], [-15.6, 12.6, -0.4], [-15.0, 10.2, 0]];
  for (const [g, ctrl] of [['braco_dir', dir], ['braco_esq', esq]]) {
    D.tentaculo(m, g + '_laranja', g, ctrl, [1.4, 1.1], COR.LARANJA, { torcao: { raio: 0.75, voltas: 3, fase: 0 } });
    D.tentaculo(m, g + '_azul', g, ctrl, [1.3, 1.0], COR.AZUL, { torcao: { raio: 0.75, voltas: 3, fase: Math.PI } });
  }
  D.animar(m);
  return m;
}
module.exports = { montar };
