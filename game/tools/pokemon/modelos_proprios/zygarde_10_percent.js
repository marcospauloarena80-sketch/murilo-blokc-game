'use strict';
// Zygarde (#718, forma 10%) — cão preto esguio de pernas compridas: cabeça alongada erguida com a bocarra
// aberta de interior verde-limão e presas brancas, olho branco pequeno, orelhas compridas pretas deitadas
// para trás; gola verde no pescoço com o núcleo vermelho no peito e hexágonos verdes no peito/ombros; a
// faixa verde em zigue-zague que sai da gola e esvoaça reta para trás por cima do dorso; patas pretas com
// almofada; traseira com três pontas pretas em leque (cauda). Referência: arte oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const PRETO = '#484852'; // cinza-escuro (a arte é grafite com brilho, não preto chapado)
const PRETO_CL = '#6c6c78';
const VERDE = '#9ad43c';
const VERDE_ESC = '#6ea828';
const VERDE_CL = '#c2ec6a';
const VERMELHO = '#de5c78'; // núcleo rosa-avermelhado (arte: hexágono rosa-vermelho com faceta clara)
const ROSA_CL = '#f6a6b6';
const BRANCO = '#f4f6f0';

function montar() {
  const m = P.criar('zygarde_10_percent', { semente: 7181 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 16.4, -8.8], 'corpo');
  grupo(m, 'perna_fd', [1.8, 12, -3.6], 'corpo');
  grupo(m, 'perna_fe', [-1.8, 12, -3.6], 'corpo');
  grupo(m, 'perna_td', [1.9, 12.4, 6], 'corpo');
  grupo(m, 'perna_te', [-1.9, 12.4, 6], 'corpo');
  grupo(m, 'cauda', [0, 13.6, 8.4], 'corpo');
  grupo(m, 'faixa', [0, 16.8, -5.8], 'corpo');

  // Tronco esguio: peito fundo, barriga recolhida, anca.
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 13.8, -3.0], raios: [2.3, 3.2, 3.0], passo: 0.7, cor: PRETO, cor_topo: PRETO_CL });
  elipsoide(m, { nome: 'barriga', grupo: 'corpo', centro: [0, 13.8, 1.6], raios: [1.7, 1.7, 4.6], passo: 0.7, cor: PRETO, cor_topo: PRETO_CL });
  elipsoide(m, { nome: 'anca', grupo: 'corpo', centro: [0, 12.9, 6.0], raios: [2.2, 2.4, 2.5], passo: 0.7, cor: PRETO, cor_topo: PRETO_CL });
  // hexágonos verdes no peito/ombros (pintados por coordenada de mundo)
  F.pintarCubos(m, peito.cubos, (x, y, z) => {
    const hx = [[1.8, 12.0, -5.6, 1.1], [-1.8, 12.0, -5.6, 1.1], [2.6, 14.4, -2.6, 0.9], [-2.6, 14.4, -2.6, 0.9]];
    for (const [a, b, c, r] of hx) { const dx = Math.abs(x - a) + Math.abs(z - c) * 0.6, dy = Math.abs(y - b); if (dx < r * 0.87 && dy < r - dx * 0.58) return VERDE; }
    return null;
  });
  // Pescoço curto inclinado para a frente com gola verde e núcleo vermelho.
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1, cor: PRETO, pts: [[0, 14.4, -4.4, 3.0], [0, 16.0, -7.2, 2.5], [0, 17.2, -9.4, 2.3]] });
  F.tubo(m, { nome: 'gola', grupo: 'corpo', esp: 1, cor: VERDE, pts: [[0, 14.8, -5.0, 3.4], [0, 16.2, -7.4, 3.0]] });
  cubo(m, { nome: 'nucleo', grupo: 'corpo', de: [-1.3, 12.2, -6.8], ate: [1.3, 15.0, -5.7], cor: PRETO, escala: 6, ruido: 0, semBorda: true, faces: { north: { pintar: (p) => {
    A.hexa(p, p.w / 2, p.h / 2, p.h / 2, VERMELHO);
    for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w / 2; x++) { const dx = Math.abs(x + 0.5 - p.w / 2), dy = Math.abs(y + 0.5 - p.h / 2), r = p.h / 2 - 1.2; if (dx <= r * 0.866 && dy <= r - dx * 0.577) p.px(x, y, ROSA_CL); }
  } } } });

  // Cabeça (25% maior, baixa e projetada à frente na altura do dorso, como o cão de postura baixa da arte): crânio alongado, maxilar de cima erguido e mandíbula de baixo, interior verde.
  elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 17.6, -10.6], raios: [2.38, 2.25, 2.75], camadas: 4, cor: PRETO, cor_topo: PRETO_CL });
  F.tubo(m, { nome: 'maxilar', grupo: 'cabeca', esp: 0.8, cor: PRETO, faces: { north: { cor: VERDE } }, pts: [[0, 18.6, -12.1, 3.25], [0, 20.35, -15.6, 2.5], [0, 21.6, -17.85, 1.75]] });
  F.tubo(m, { nome: 'mandibula', grupo: 'cabeca', esp: 0.8, cor: PRETO, faces: { south: { cor: VERDE } }, pts: [[0, 16.1, -11.85, 2.75], [0, 15.35, -14.85, 2.25], [0, 15.1, -16.6, 1.5]] });
  // interior da boca verde (lábios verdes visíveis de lado).
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-1, 16.1, -15.1], ate: [1, 19.1, -11.85], cor: VERDE_ESC, faces: { east: { pintar: (p) => p.ret(0, 0, p.w, p.h, VERDE) }, west: { pintar: (p) => p.ret(0, 0, p.w, p.h, VERDE) } } });
  for (const s of [1, -1]) {
    F.ponta(m, { nome: s > 0 ? 'presa_dir' : 'presa_esq', grupo: 'cabeca', a: [(0.6 * s) * 1.25, 19.85, -16.35], b: [(0.6 * s) * 1.25, 18.35, -16.6], r0: 0.62, r1: 0.12, cor: BRANCO, n: 1 });
    // lábio verde do maxilar
    F.tubo(m, { nome: s > 0 ? 'labio_dir' : 'labio_esq', grupo: 'cabeca', esp: 1, cor: VERDE_CL, pts: [[(1.05 * s) * 1.25, 18.1, -12.35, 0.62], [(1.0 * s) * 1.25, 19.6, -15.6, 0.62]] });
    // olho branco pequeno
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [(s > 0 ? 1.7 : -2.0) * 1.25, 18.1, -12.35], ate: [(s > 0 ? 2.0 : -1.7) * 1.25, 19.35, -10.85], cor: BRANCO, ruido: 0 });
    // orelhas compridas deitadas para trás
    F.ponta(m, { nome: s > 0 ? 'orelha_dir' : 'orelha_esq', grupo: 'cabeca', a: [(1.0 * s) * 1.25, 19.1, -10.1], b: [(1.8 * s) * 1.25, 20.1, -4.35], r0: 2, r1: 0.5, cor: PRETO_CL, n: 3, esp: 0.5, curva: [0, -1, 0] });
  }

  // Faixa verde em zigue-zague: sai da gola e esvoaça reta para trás por cima do dorso.
  // Lâmina vertical larga (≈ altura do pescoço) e fina de lado, em degraus de raio, como na arte; cada
  // segmento é um tubo de 0,45 de espessura cuja "profundidade" (esp) vira a altura da faixa.
  const FX = [[0, 16.8, -5.8, 2.4], [0, 18.8, -1.4, 2.3], [0, 18.0, 1.4, 2.2], [0, 19.4, 4.8, 2.1], [0, 18.6, 7.8, 2.0], [0, 19.8, 11.2, 1.8], [0, 19.2, 13.8, 1.6], [0, 19.8, 16.0, 1.2]];
  for (let i = 0; i < FX.length - 1; i++) {
    const a = FX[i], b = FX[i + 1], h = (a[3] + b[3]) / 2;
    F.tubo(m, { nome: 'faixa_' + i, grupo: 'faixa', pts: [[a[0], a[1], a[2], 0.45], [b[0], b[1], b[2], 0.45]], esp: h / 0.45, sobra: 0.2, cor: i % 2 ? VERDE : VERDE_CL, ruido: 0 });
  }

  // Pernas compridas e finas, afinando e com juntas dobradas (cotovelo à frente, jarrete atrás): coxa, canela, pata; hexágono verde nas coxas da frente.
  const perna = (g, x, z, tras) => {
    const s = Math.sign(x);
    if (tras) {
      A.segs(m, { nome: g, grupo: g, esp: 1.1, cor: PRETO, pts: [[x, 13.0, z, 3.0], [x, 9.0, z + 2.6, 1.9], [x, 4.6, z + 0.6, 1.2], [x, 1.0, z + 1.4, 1.0]] });
    } else {
      A.segs(m, { nome: g, grupo: g, esp: 1.1, cor: PRETO, pts: [[x, 12.8, z, 2.6], [x, 8.0, z - 1.4, 1.5], [x, 4.2, z - 0.4, 1.1], [x, 1.0, z - 1.2, 1.0]] });
      cubo(m, { nome: g + '_hexa', grupo: g, de: [x + (s > 0 ? 1.2 : -1.6), 8.8, z - 1.8], ate: [x + (s > 0 ? 1.6 : -1.2), 12.2, z + 0.8], cor: PRETO, ruido: 0, semBorda: true, escala: 6,
        faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => A.hexa(p, p.w / 2, p.h / 2, Math.min(p.w * 0.58, p.h / 2), VERDE) } } });
    }
    cubo(m, { nome: g + '_pata', grupo: g, de: [x - 0.9, 0, z - 2.0 + (tras ? 1.4 : -1.2)], ate: [x + 0.9, 1.2, z + 0.4 + (tras ? 1.4 : -1.2)], cor: PRETO_CL });
  };
  perna('perna_fd', 1.9, -3.6, false); perna('perna_fe', -1.9, -3.6, false);
  perna('perna_td', 2.0, 6.0, true); perna('perna_te', -2.0, 6.0, true);

  // Cauda longa e fina que sai da anca para trás, levemente caída, terminando em três pontas em leque.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 1, cor: PRETO, pts: [[0, 13.4, 7.6, 1.5], [0, 12.6, 11.6, 1.2], [0, 12.0, 15.2, 1.0], [0, 12.2, 18.2, 0.9]] });
  [[0, 0.9, 0], [0.7, -0.2, 22], [-0.7, -0.2, -22]].forEach(([x, dy, r], i) =>
    F.ponta(m, { nome: 'cauda_' + i, grupo: 'cauda', a: [x * 0.5, 12.2, 17.8], b: [x + Math.sin(r * Math.PI / 180) * 3, 12.4 + dy, 21.0], r0: 1.0, r1: 0.25, cor: i ? PRETO : PRETO_CL, n: 2 }));

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['faixa'], andar: 'pernas', passo: 30,
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]] });
  return m;
}
module.exports = { montar };
