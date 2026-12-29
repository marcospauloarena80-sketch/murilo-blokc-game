'use strict';
// Darkrai (#491) — mítico do breu, paira sem pernas: corpo preto-acinzentado esguio; cabeça pequena
// escura com um penacho branco de fumaça enorme que sobe e varre para um lado em arco, cobrindo um
// olho; o outro olho azul-ciano brilhando; gola vermelha sob a cabeça caindo em pontas sobre o peito; ombros com mantos negros esfarrapados que se abrem em pontas de sombra; braços finos com
// mãos de dedos longos; o corpo afina e se abre embaixo em uma saia de sombra serrilhada.
// Referência: arte oficial #491 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
// F.tubo gira para o lado errado os segmentos que DESCEM (dy < 0) com deslocamento em x (o giro X de 180°
// inverte o sinal do giro Z). Um segmento invertido (b→a) é a mesma peça, então cada segmento é montado
// sempre de baixo para cima.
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
const { cubo, grupo, elipsoide } = P;

const PRETO = '#3a3a44';
const PRETO_ESC = '#24242c';
const CINZA = '#55555f';
const BRANCO = '#eeeef0';
const BRANCO_SOMBRA = '#c8c8d0';
const VERMELHO = '#d44a3c';
const VERMELHO_ESC = '#a83228';
const CIANO = '#3ad0d8';

function montar() {
  const m = P.criar('darkrai', { semente: 491 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 0], 'raiz');
  grupo(m, 'cabeca', [0, 21, -0.4], 'corpo');
  grupo(m, 'braco_dir', [4.2, 18.6, 0], 'corpo');
  grupo(m, 'braco_esq', [-4.2, 18.6, 0], 'corpo');
  grupo(m, 'manto_dir', [3.6, 19.4, 0.6], 'corpo');
  grupo(m, 'manto_esq', [-3.6, 19.4, 0.6], 'corpo');

  // Tronco: peito largo que afina para a cintura; saia de sombra serrilhada embaixo.
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 16.4, 0.2], raios: [3.8, 3.4, 2.6], passo: 0.7, cor: PRETO, cor_topo: CINZA });
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 12.2, 0.2], raios: [2.0, 2.4, 1.8], passo: 0.7, cor: PRETO_ESC, cor_topo: PRETO });
  // saia de sombra: miolo cônico e um anel de lâminas largas e esfarrapadas que descem e se abrem
  elipsoide(m, { nome: 'saia_miolo', grupo: 'corpo', centro: [0, 9.8, 0.2], raios: [2.6, 2.2, 2.2], passo: 0.6, cor: PRETO_ESC, cor_topo: PRETO });
  for (let i = 0; i < 10; i++) {
    const a = (i / 10) * Math.PI * 2, r = 1.8, x = Math.sin(a) * r, z = -Math.cos(a) * r;
    const comp = 4.6 + (i % 3) * 1.3;
    F.pontaC(m, { nome: 'saia_' + i, grupo: 'corpo', a: [x, 10.4, z], b: [x * 3.4, 10.4 - comp, z * 2.9], r0: 4.0, r1: 0.3, cor: i % 2 ? PRETO_ESC : PRETO, n: 3, esp: 0.35 });
  }

  // Gola vermelha: anel sob a cabeça que cai sobre o peito em pontas para BAIXO (como na arte), mais
  // alta atrás; não cobre o rosto.
  elipsoide(m, { nome: 'gola_base', grupo: 'corpo', centro: [0, 19.4, -0.2], raios: [3.5, 1.4, 2.9], camadas: 4, cor: VERMELHO, cor_topo: VERMELHO });
  for (let i = 0; i < 9; i++) {
    const a = ((i - 4) / 4) * Math.PI * 0.62, x = Math.sin(a) * 3.0, z = -Math.cos(a) * 2.6;
    F.pontaC(m, { nome: 'gola_' + i, grupo: 'corpo', a: [x, 19.2, z], b: [x * 1.12, 15.6 + Math.abs(i - 4) * 0.5, z * 1.15 - 0.2], r0: 2.0, r1: 0.3, cor: i % 2 ? VERMELHO_ESC : VERMELHO, n: 2, esp: 0.55 });
  }
  // gola alta atrás da cabeça
  for (let i = 0; i < 3; i++) F.pontaC(m, { nome: 'gola_tras_' + i, grupo: 'corpo', a: [(i - 1) * 1.8, 19.6, 1.8], b: [(i - 1) * 2.4, 22.6, 2.8], r0: 2.0, r1: 0.4, cor: VERMELHO_ESC, n: 2, esp: 0.5 });

  // Cabeça pequena escura, À FRENTE da gola; olho ciano visível do lado +X (o outro coberto pela mecha).
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 22.2, -1.4], raios: [1.9, 2.0, 1.9], passo: 0.5, cor: PRETO });
  const zf = P.frente(cab, 0, 22.0);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-1.7, 20.8, zf - 0.2], ate: [1.7, 23.2, zf + 0.6], cor: PRETO, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    // na face norte u cresce para −X: olho em u ≈ 0,3 fica do lado +X (fora da mecha)
    P.elipse(p, p.w * 0.3, p.h * 0.5, p.w * 0.22, p.h * 0.3, CIANO);
    P.elipse(p, p.w * 0.3, p.h * 0.52, p.w * 0.08, p.h * 0.17, PRETO_ESC);
    p.ret(Math.round(p.w * 0.22), Math.round(p.h * 0.38), 2, 2, '#c8fbff');
    // sobrancelha/contorno escuro em diagonal
    for (let x = 0; x < p.w * 0.5; x++) p.px(x + Math.round(p.w * 0.06), Math.round(p.h * 0.12 + x * 0.14), PRETO_ESC);
  } } } });
  // penacho: sai do alto da cabeça e VARRE para o lado (−X) e para trás em arco de lua crescente
  const pena = [[0.2, 23.6, -2.0, 2.6], [-0.6, 26.0, -1.4, 3.4], [-2.0, 28.4, -0.2, 3.7], [-4.0, 30.2, 1.0, 3.4], [-6.4, 31.2, 2.0, 2.7], [-8.8, 31.2, 2.6, 1.8], [-10.6, 30.4, 2.9, 0.6]];
  F.tuboC(m, { nome: 'penacho', grupo: 'cabeca', pts: pena, cor: (i) => (i < 1 ? BRANCO_SOMBRA : BRANCO), esp: 0.7 });
  // mecha que desce pela frente cobrindo o olho do lado −X
  F.pontaC(m, { nome: 'mecha_olho', grupo: 'cabeca', a: [-0.7, 24.6, -2.9], b: [-1.1, 21.0, -3.5], r0: 2.2, r1: 0.8, cor: BRANCO, n: 2, esp: 0.55 });

  // Mantos de sombra nos ombros: lâminas esfarrapadas que sobem e abrem para os lados.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'manto_dir' : 'manto_esq', l = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'ombro_' + l, grupo: g, centro: [s * 4.0, 18.8, 0.4], raios: [2.0, 1.8, 2.0], camadas: 3, cor: PRETO });
    [[6.6, 25.0, 2.0, 2.6], [8.6, 21.6, 2.4, 2.2], [8.0, 16.6, 2.2, 2.0]].forEach(([x, y, z, r], i) =>
      ponta(m, { nome: `manto_${l}${i}`, grupo: g, a: [s * 4.4, 19.4, 0.8], b: [s * x, y, z], r0: r * 2.3, r1: 0.4, cor: i % 2 ? PRETO_ESC : PRETO, n: 3, esp: 0.3, curva: [s * 0.6, i === 0 ? 1.4 : -0.6, 0.4] }));
  }

  // Braços finos que descem à frente; mãos com quatro dedos compridos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', l = s > 0 ? 'dir' : 'esq';
    tubo(m, { nome: 'braco_' + l, grupo: g, pts: [[s * 4.0, 18.6, 0, 1.4], [s * 5.2, 15.0, -1.0, 1.2], [s * 5.4, 11.6, -2.0, 1.0]], cor: PRETO, esp: 1 });
    elipsoide(m, { nome: 'mao_' + l, grupo: g, centro: [s * 5.4, 11.0, -2.2], raios: [0.9, 0.8, 0.9], camadas: 3, cor: PRETO });
    for (let k = 0; k < 4; k++) ponta(m, { nome: `dedo_${l}${k}`, grupo: g, a: [s * 5.4, 10.6, -2.2], b: [s * (5.0 + k * 0.4), 8.2, -3.4 + k * 0.5], r0: 0.45, r1: 0.15, cor: PRETO_ESC, n: 2 });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['manto_dir', 1], ['manto_esq', -1]], andar: 'flutuar',
  });
  return m;
}
module.exports = { montar };
