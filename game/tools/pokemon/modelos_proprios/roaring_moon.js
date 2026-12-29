'use strict';
// Roaring Moon (#1005) — dragão paradoxo (Salamence antigo), quadrúpede: corpo, pescoço, cabeça e patas
// azul-petróleo; crista branco-acinzentada espetada varrida para trás; olhos vermelhos; peito vermelho-escuro
// com laterais amarelas e duas fendas brilhantes; asas vermelhas enormes erguidas em crescente (formam um
// anel aberto por cima do corpo), com a borda externa recortada em penas de ponta azul-clara; por baixo
// das asas, farrapos pretos pendendo como capa; cauda vermelha longa com listras azuis e ponta azul.
// Referência: arte oficial #1005 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
// Tubo local: cada segmento sempre de baixo para cima (F.tubo erra o giro de segmentos que descem).
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const ponta = (m, o) => {
  const n = o.n || 3, cv = o.curva || [0, 0, 0], pts = [];
  for (let i = 0; i <= n; i++) { const t = i / n; pts.push([0, 1, 2].map(e => o.a[e] + (o.b[e] - o.a[e]) * t + cv[e] * t * t).concat([o.r0 + (o.r1 - o.r0) * t])); }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
};
const { cubo, grupo, espelhar, elipsoide } = P;

const AZUL = '#2f8fc0';
const AZUL_CLARO = '#5ab8e0';
const AZUL_ESC = '#1f6690';
const PONTA = '#8fd4f2';
const VERMELHO = '#c81e3c';
const VERMELHO_ESC = '#8e1430';
const VERMELHO_CLARO = '#e03a56';
const PRETO = '#26222c';
const AMARELO = '#f2c832';
const BRANCO = '#e6e8ee';
const CINZA = '#b4b8c4';
const GARRA = '#f0f0f4';

function montar() {
  const m = P.criar('roaring_moon', { semente: 1005 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 19, -9], 'corpo');
  grupo(m, 'asa_dir', [4, 17, 0], 'corpo');
  grupo(m, 'asa_esq', [-4, 17, 0], 'corpo');
  grupo(m, 'cauda', [0, 11, 8], 'corpo');
  for (const [n, x, z] of [['pata_de_dir', 4, -5], ['pata_de_esq', -4, -5], ['pata_tr_dir', 4, 6], ['pata_tr_esq', -4, 6]]) grupo(m, n, [x, 10, z], 'corpo');

  // Tronco azul; peito/ventre vermelho-escuro com laterais amarelas e fendas brilhantes.
  const tr = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 12, 0.5], raios: [5.4, 4.8, 9], passo: 1.0, cor: AZUL_ESC, cor_topo: AZUL });
  const peito = (p) => {
    p.preencher(VERMELHO_ESC);
    p.retf(0, 0, 0.18, 1, AMARELO); p.retf(0.82, 0, 0.18, 1, AMARELO);
    P.elipse(p, p.w * 0.36, p.h * 0.5, p.w * 0.11, p.h * 0.07, '#ff5a3a'); P.elipse(p, p.w * 0.64, p.h * 0.5, p.w * 0.11, p.h * 0.07, '#ff5a3a');
    P.elipse(p, p.w * 0.36, p.h * 0.5, p.w * 0.06, p.h * 0.035, AMARELO); P.elipse(p, p.w * 0.64, p.h * 0.5, p.w * 0.06, p.h * 0.035, AMARELO);
  };
  cubo(m, { nome: 'peito', grupo: 'corpo', de: [-3.4, 7.8, P.frente(tr, 0, 12) - 0.6], ate: [3.4, 16.4, P.frente(tr, 0, 12) + 3], cor: VERMELHO_ESC, escala: 4, faces: { north: { pintar: peito } } });
  cubo(m, { nome: 'ventre', grupo: 'corpo', de: [-2.4, 7.4, -5], ate: [2.4, 8.4, 7], cor: VERMELHO_ESC });

  // Pescoço e cabeça.
  tubo(m, { nome: 'pescoco', grupo: 'cabeca', pts: [[0, 14, -6, 4.2], [0, 17.5, -8.5, 3.4], [0, 20, -10.5, 3.0]], cor: AZUL, esp: 1 });
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-2.6, 19.2, -15.4], ate: [2.6, 23.2, -9.6], cor: AZUL, escala: 4, faces: { north: { pintar: (p) => {
    for (const fx of [0.2, 0.8]) { P.elipse(p, p.w * fx, p.h * 0.32, p.w * 0.14, p.h * 0.1, PRETO); P.elipse(p, p.w * fx, p.h * 0.32, p.w * 0.08, p.h * 0.06, '#ff2a2a'); }
  } } } });
  // focinho e mandíbula aberta (boca vermelha), dentes
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.9, 20.6, -18.4], ate: [1.9, 22.8, -15.2], cor: AZUL, faces: { up: { pintar: (p) => p.retf(0, 0.8, 1, 0.2, AZUL_CLARO) } } });
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-1.6, 19.6, -17.8], ate: [1.6, 20.6, -15.2], cor: '#7a0e1e' });
  cubo(m, { nome: 'mandibula', grupo: 'cabeca', de: [-1.8, 18.2, -17.6], ate: [1.8, 19.6, -14.0], cor: AZUL_ESC, rot: [-14, 0, 0], origem: [0, 19.4, -14] });
  for (const s of [1, -1]) cubo(m, { nome: 'dente_' + s, grupo: 'cabeca', de: [s * 1.2 - 0.3, 19.4, -18.2], ate: [s * 1.2 + 0.3, 20.6, -17.6], cor: GARRA });
  // espinhos da mandíbula/bochecha
  for (const s of [1, -1]) ponta(m, { nome: 'bochecha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.4, 20.4, -12], b: [s * 5.2, 19.2, -9.2], r0: 1.4, r1: 0.3, n: 2, cor: AZUL_CLARO });
  // crista branca espetada, varrida para trás e para cima
  cubo(m, { nome: 'crista_base', grupo: 'cabeca', de: [-2.2, 22.6, -14.6], ate: [2.2, 24.2, -10], cor: BRANCO });
  [[0, 3.6, 10, 8], [1.4, 3.2, 9, 6], [-1.4, 3.2, 9, 6], [2.4, 2.6, 7, 3], [-2.4, 2.6, 7, 3]].forEach(([x, y, z, sub], i) =>
    ponta(m, { nome: 'crista_' + i, grupo: 'cabeca', a: [x * 0.8, 23.4, -13.4 + Math.abs(x) * 0.6], b: [x * 1.6, 23.4 + y + sub * 0.35, -13.4 + z], r0: 1.9, r1: 0.3, n: 3, cor: [BRANCO, BRANCO, CINZA] }));

  // Patas azuis com garras brancas.
  const pata = (g, x, z, tras) => {
    const s = Math.sign(x);
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 1.8, 5, z - 2], ate: [x + 1.8, 12, z + 2], cor: AZUL, rot: [tras ? 10 : -6, 0, 0], origem: [x, 10, z] });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.3, 1, z - 1.4], ate: [x + 1.3, 6, z + 1.2], cor: AZUL_ESC });
    cubo(m, { nome: g + '_pe', grupo: g, de: [x - 1.8, 0, z - 3], ate: [x + 1.8, 1.4, z + 1.2], cor: AZUL_ESC });
    for (let k = -1; k <= 1; k++) cubo(m, { nome: `${g}_garra${k + 1}`, grupo: g, de: [x + k * 1.2 - 0.35, 0, z - 4.2], ate: [x + k * 1.2 + 0.35, 1, z - 2.8], cor: GARRA });
    void s;
  };
  pata('pata_de_dir', 4, -5, false); pata('pata_de_esq', -4, -5, false); pata('pata_tr_dir', 4, 6, true); pata('pata_tr_esq', -4, 6, true);

  // Cauda vermelha com listras azuis, ponta azul.
  tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 11, 8, 3.4], [0, 8.5, 13, 2.8], [0, 5.5, 17.5, 2.2], [0, 3, 21.5, 1.7], [0, 2, 25, 1.2], [0, 2.4, 27.5, 0.8]],
    cor: [VERMELHO, AZUL, VERMELHO, AZUL, PONTA], esp: 0.9 });

  // Asas: faixa larga vermelha em crescente (sobe e curva para dentro) + penas externas de ponta azul.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    const K = 0.8, arco = [[4, 17], [9.5, 16.2], [14.5, 18], [18, 22], [19.6, 27], [19, 32.5], [16.6, 37], [13, 40.2], [9.4, 41.6]].map(([x, y]) => [4 + (x - 4) * K, 17 + (y - 17) * K]);
    const cen = [4 + 3.5 * K, 17 + 9 * K];
    const pts = arco.map(([x, y], i) => [s * x, y, 1.5, i === 0 ? 4 : 7.4 - i * 0.3]);
    tubo(m, { nome: g + '_faixa', grupo: g, pts, cor: (i) => (i < 2 ? VERMELHO_ESC : i % 2 ? VERMELHO : VERMELHO_CLARO), esp: 0.22, escala: 2 });
    // penas da borda externa (para fora do centro do crescente), vermelhas com ponta azul-clara
    arco.forEach(([x, y], i) => {
      if (i < 1) return;
      const dx = x - cen[0], dy = y - cen[1], L = Math.hypot(dx, dy), nx = dx / L, ny = dy / L;
      const r = 2.4 + 0.5 * (7.4 - i * 0.3) * 0.6;
      const comp = 3.8 + (i > 3 && i < 8 ? 1 : 0);
      const a = [s * (x + nx * r * 0.6), y + ny * r * 0.6, 1.5], b = [s * (x + nx * (r + comp)), y + ny * (r + comp), 1.5];
      ponta(m, { nome: `${g}_pena${i}`, grupo: g, a, b, r0: 3.0, r1: 1.4, n: 2, cor: [VERMELHO, PONTA], esp: 0.3 });
      if (i < arco.length - 1) {
        const [x2, y2] = arco[i + 1], mx = (x + x2) / 2, my = (y + y2) / 2;
        const dx2 = mx - cen[0], dy2 = my - cen[1], L2 = Math.hypot(dx2, dy2);
        ponta(m, { nome: `${g}_penb${i}`, grupo: g, a: [s * (mx + dx2 / L2 * r * 0.6), my + dy2 / L2 * r * 0.6, 1.3], b: [s * (mx + dx2 / L2 * (r + comp * 0.8)), my + dy2 / L2 * (r + comp * 0.8), 1.3], r0: 2.6, r1: 1.1, n: 2, cor: [VERMELHO_ESC, PONTA], esp: 0.3 });
      }
    });
    // farrapos pretos pendendo sob a raiz da asa (capa)
    [[4.5, 0.5, 4.5], [6.5, 2.5, 3.2], [8.5, 1.5, 4.5], [10.5, 3, 6.2], [12, 1, 8.5], [7.5, -1.5, 2.6], [5.5, 3.5, 5.5]].forEach(([x, z, y1], k) =>
      ponta(m, { nome: `${g}_farrapo${k}`, grupo: g, a: [s * x, 16.4, z], b: [s * (x + 0.8), y1, z + 0.6], r0: 3.4, r1: 0.5, n: 2, cor: PRETO, esp: 0.3 }));
  }

  // Asas com lado invertido: no desmaio o gerador as gira para CIMA (afasta a asa de baixo do chão);
  // Desmaio: e baixa o corpo até encostar no chão.
  const cx = P.caixa(m);
  const desce = Math.max(0, -cx.min[0] * 0.9 - 7.5);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 22, voa: true,
    pernas: [['pata_de_dir', 1], ['pata_de_esq', -1], ['pata_tr_dir', -1], ['pata_tr_esq', 1]],
    asas: [['asa_dir', -1], ['asa_esq', 1]], extras: { faint: desmaio },
  });
  return m;
}
module.exports = { montar };
