'use strict';
// Zygarde (#718, forma 50%) — serpente-guardiã negra e verde, erguida: cabeça estreita e comprida
// apontando para a frente, preta com placas verdes e o olho branco em hexágono; atrás da cabeça o grande
// leque de 7 lâminas pretas pontudas, cada uma com hexágonos verdes; tronco preto com hexágonos brancos e
// os "dedos" verde-limão ramificados saindo dos lados; espinhos pretos sob o pescoço; a parte de baixo é
// a cauda de serpente verde (dorso preto, hexágonos claros) que se enrola no chão para trás e termina numa
// ponta verde em mão aberta. Referência: arte oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const PRETO = '#2e2b2c';
const PRETO_CL = '#4a4547';
const CINZA = '#6a6264';
const VERDE = '#8fd040';
const VERDE_CL = '#b6e86a';
const VERDE_ESC = '#5f9a26';
const BRANCO = '#f6f8f2';

function montar() {
  const m = P.criar('zygarde', { semente: 718 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, -3], 'corpo');
  grupo(m, 'leque', [0, 25, 3], 'corpo');
  grupo(m, 'braco_dir', [4.6, 17, -1], 'corpo');
  grupo(m, 'braco_esq', [-4.6, 17, -1], 'corpo');
  grupo(m, 'cauda', [0, 4, 3], 'corpo');

  // Cauda de serpente verde enrolada no chão, dorso preto, terminando em mão verde.
  const caudaPts = [[0, 6.0, 0.6, 6.4], [0, 3.6, 4.6, 5.4], [3.6, 3.4, 8.6, 4.8], [8.6, 3.0, 9.6, 4.2], [12.6, 3.0, 7.0, 3.6], [15.0, 3.4, 3.4, 3.0], [16.4, 4.8, 0.4, 2.4]];
  A.segs(m, { nome: 'cauda', grupo: 'cauda', pts: caudaPts, esp: 0.75, cor: (i) => (i % 2 ? VERDE : VERDE_CL),
    pintar: (i) => (p, face) => { if (face === 'south' || face === 'up') p.ret(0, 0, p.w, p.h, i % 2 ? PRETO : PRETO_CL); else if (face === 'east' || face === 'west') { p.ret(0, 0, Math.round(p.w * 0.45), p.h, PRETO); if (i === 1 || i === 3) A.hexa(p, p.w * 0.72, p.h / 2, Math.min(p.w * 0.2, p.h * 0.3), BRANCO); } } });
  // ponta em mão aberta: três dedos verdes.
  [[-20, 0], [0, 1], [24, 0]].forEach(([r, k], i) => F.ponta(m, { nome: 'mao_cauda_' + i, grupo: 'cauda', a: [16.4, 4.8, 0.4], b: [16.4 + Math.sin(r * Math.PI / 180) * 4, 8.4 + k, 0.4 - Math.cos(r * Math.PI / 180) * 1.6], r0: 1.4, r1: 0.5, cor: VERDE_CL, n: 2 }));

  // Corpo erguido: base verde, tronco preto; hexágonos brancos na frente.
  const base = elipsoide(m, { nome: 'base', grupo: 'corpo', centro: [0, 10.4, 0], raios: [4.4, 7.0, 3.8], chao: 3.4, passo: 0.9, cor: VERDE, cor_topo: VERDE_CL });
  F.pintarCubos(m, base.cubos, (x, y, z, face) => {
    if (z > 1.2) return PRETO;
    for (const [a, b, r] of [[-1.6, 9.0, 0.9], [1.4, 6.4, 0.8]]) { const dx = Math.abs(x - a), dy = Math.abs(y - b); if (face === 'north' && dx < r * 0.87 && dy < r - dx * 0.58) return BRANCO; }
    return null;
  });
  const tronco = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 19.6, 0], raios: [5.6, 6.6, 4.6], passo: 0.9, cor: PRETO, cor_topo: PRETO_CL });
  F.pintarCubos(m, tronco.cubos, (x, y, z, face) => {
    if (face !== 'north') return null;
    // borda de baixo verde em dentes (onde o tronco encontra a base verde)
    if (y < 15.0 + 1.2 * Math.abs(Math.sin(x * 1.1))) return VERDE;
    for (const [a, b, r] of [[-2.6, 17.2, 1.2], [2.0, 15.8, 1.0], [-0.6, 21.4, 0.8]]) { const dx = Math.abs(x - a), dy = Math.abs(y - b); if (dx < r * 0.87 && dy < r - dx * 0.58) return BRANCO; }
    return null;
  });
  // Dedos verdes ramificados saindo dos lados do tronco.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g + '_0', grupo: g, esp: 0.7, cor: VERDE, pts: [[4.4 * s, 17.0, -1.2, 2.4], [7.4 * s, 16.4, -1.6, 2.0], [10.2 * s, 17.0, -1.8, 1.4]] });
    [[8.0, 16.4, 9.4, 19.4], [8.6, 16.6, 10.8, 14.6], [6.4, 16.6, 6.6, 13.8], [9.6, 16.8, 12.4, 17.6]].forEach(([ax, ay, bx, by], i) =>
      F.ponta(m, { nome: `${g}_dedo_${i}`, grupo: g, a: [ax * s, ay, -1.7], b: [bx * s, by, -1.9], r0: 1.2, r1: 0.5, cor: i % 2 ? VERDE_CL : VERDE, n: 2, esp: 0.7 }));
  }

  // Pescoço curto para a frente, espinhos pretos por baixo.
  F.tubo(m, { nome: 'pescoco', grupo: 'cabeca', esp: 0.9, cor: PRETO, pts: [[0, 24.0, -0.6, 4.6], [0, 26.6, -3.0, 3.8]] });
  [[22.6, -4.4], [24.0, -5.0], [25.4, -5.6]].forEach(([y, z], i) => F.ponta(m, { nome: 'espinho_' + i, grupo: 'cabeca', a: [0, y + 0.6, z + 1.6], b: [0, y - 0.6, z - 1.4], r0: 1.2, r1: 0.2, cor: PRETO_CL, n: 2 }));
  // Cabeça estreita e comprida: preta em cima, placa verde nas laterais e embaixo.
  F.tubo(m, { nome: 'cab', grupo: 'cabeca', esp: 0.8, cor: PRETO, faces: { north: { cor: VERDE } }, pts: [[0, 28.0, -2.4, 5.4], [0, 28.0, -7.0, 5.0], [0, 27.2, -11.0, 3.4], [0, 26.2, -13.6, 1.6]] });
  for (const s of [1, -1]) {
    // placa verde lateral com o olho branco em hexágono
    cubo(m, { nome: s > 0 ? 'placa_dir' : 'placa_esq', grupo: 'cabeca', de: [s > 0 ? 2.6 : -2.9, 25.8, -11.0], ate: [s > 0 ? 2.9 : -2.6, 29.4, -2.6], cor: VERDE, ruido: 0, semBorda: true, escala: 6,
      rot: [0, 8 * s, 0], origem: [2.75 * s, 27.6, -6.8], faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => {
        p.ret(0, 0, p.w, Math.round(p.h * 0.25), PRETO);
        A.hexa(p, p.w * (s > 0 ? 0.42 : 0.58), p.h * 0.52, p.h * 0.32, BRANCO);
        p.ret(0, Math.round(p.h * 0.88), p.w, 1, VERDE_ESC);
      } } } });
  }
  // risco branco na testa (reflexo das linhas da arte)
  cubo(m, { nome: 'testa', grupo: 'cabeca', de: [-0.3, 29.7, -9.0], ate: [0.3, 30.0, -3.0], cor: '#9a9294' });

  // Leque de 7 lâminas pretas pontudas atrás da cabeça, com hexágonos verdes.
  const ang = [-78, -52, -26, 0, 26, 52, 78];
  ang.forEach((a, i) => {
    const comp = 15 - Math.abs(a) * 0.035, larg = 3.8;
    const base = [0, 24.4, 3.4];
    const inc = { rot: [-14, 0, a], origem: base };
    const hexa = (p) => { const r = Math.min(p.w * 0.36, p.h * 0.1); A.hexa(p, p.w / 2, p.h * 0.22, r, VERDE); A.hexa(p, p.w / 2, p.h * 0.48, r * 0.8, VERDE); };
    cubo(m, { nome: 'lamina_' + i, grupo: 'leque', de: [-larg / 2, base[1] + 3, base[2] - 0.6], ate: [larg / 2, base[1] + 3 + comp, base[2] + 0.6], cor: i % 2 ? PRETO : PRETO_CL, ...inc,
      faces: { north: { pintar: hexa }, south: { pintar: hexa } } });
    cubo(m, { nome: 'lamina_ponta_' + i, grupo: 'leque', de: [-larg / 4, base[1] + 3 + comp, base[2] - 0.5], ate: [larg / 4, base[1] + 5.4 + comp, base[2] + 0.5], cor: PRETO_CL, ...inc });
    cubo(m, { nome: 'lamina_raiz_' + i, grupo: 'leque', de: [-larg / 3, base[1], base[2] - 0.5], ate: [larg / 3, base[1] + 3.2, base[2] + 0.5], cor: PRETO, ...inc });
  });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['leque'], bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'deslizar' });
  return m;
}
module.exports = { montar };
