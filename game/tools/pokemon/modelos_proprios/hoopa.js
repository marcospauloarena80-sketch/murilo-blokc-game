'use strict';
// Hoopa (#720, forma Contida) — diabrete pequeno que flutua: cabeça grande e redonda cinza-lilás com aro
// rosa-magenta nas laterais, topete magenta em rabo de cavalo enrolado para trás, joia dourada na testa,
// olhos verdes de contorno amarelo, sorriso largo de dentes brancos e bochechas rosadas; dois chifres
// cinza-escuros curvos para fora, com um aro dourado pendurado no chifre esquerdo; corpinho com gola
// magenta em V e conta dourada; braços em cone com punhos magenta (o direito erguido segurando o grande
// aro dourado); a parte de baixo afina numa ponta cinza, com um aro dourado em volta da cintura.
// Referência: arte oficial (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a5_comum');
const { cubo, grupo, elipsoide } = P;

const LILAS = '#aeaacb';
const LILAS_CL = '#cecbe6';
const LILAS_ESC = '#8a85a8';
const MAGENTA = '#e0477a';
const MAGENTA_ESC = '#b02e5c';
const OURO = '#f2d23a';
const OURO_ESC = '#c9a524';
const CINZA = '#5a5662';
const VERDE = '#7ccc3c';
const PRETO = '#1e1a22';

function montar() {
  const m = P.criar('hoopa', { semente: 720 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 0], 'raiz');
  grupo(m, 'cabeca', [0, 11, 0], 'corpo');
  grupo(m, 'braco_dir', [3.0, 9.6, 0], 'corpo');
  grupo(m, 'braco_esq', [-3.0, 9.6, 0], 'corpo');
  grupo(m, 'topete', [0.8, 20.6, 1.2], 'cabeca');

  // Corpinho: tronco curto que afina numa ponta cinza embaixo.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 8.2, 0.2], raios: [2.6, 2.6, 2.3], passo: 0.6, cor: LILAS_ESC, cor_topo: LILAS });
  F.ponta(m, { nome: 'ponta', grupo: 'corpo', a: [0, 6.6, 0.4], b: [0.4, 1.0, 1.2], r0: 3.2, r1: 0.4, cor: LILAS_ESC, n: 4 });
  F.ponta(m, { nome: 'ponta_fim', grupo: 'corpo', a: [0.3, 2.4, 1.0], b: [0.5, 0.2, 1.4], r0: 1.2, r1: 0.2, cor: CINZA, n: 2 });
  // Gola magenta em V com conta dourada.
  for (const s of [1, -1]) cubo(m, { nome: s > 0 ? 'gola_dir' : 'gola_esq', grupo: 'corpo', de: [s > 0 ? 0 : -1.4, 7.6, -2.7], ate: [s > 0 ? 1.4 : 0, 11.0, -2.0], cor: MAGENTA, rot: [0, 0, -34 * s], origem: [0, 7.8, -2.3] });
  cubo(m, { nome: 'conta', grupo: 'corpo', de: [-0.6, 7.0, -2.9], ate: [0.6, 8.2, -2.2], cor: OURO });
  // Aro dourado na cintura (deitado).
  A.anel(m, { nome: 'aro_cintura', grupo: 'corpo', c: [0, 5.4, 0.4], r: 4.0, e: 0.9, eixo: 'y', cor: OURO, cor2: OURO_ESC, n: 18 });

  // Cabeça grande.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 15.0, 0], raios: [5.4, 4.8, 4.6], passo: 0.6, cor: LILAS, cor_topo: LILAS_CL });
  // Aros magenta nas laterais da cabeça.
  for (const s of [1, -1]) {
    elipsoide(m, { nome: s > 0 ? 'aro_cab_dir' : 'aro_cab_esq', grupo: 'cabeca', centro: [4.9 * s, 14.0, 0.4], raios: [1.0, 3.4, 3.2], camadas: 6, cor: MAGENTA_ESC, cor_topo: MAGENTA });
    // chifres cinza curvos, saindo dos lados e subindo para fora
    F.tubo(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: 'cabeca', esp: 1, cor: CINZA, pts: [[5.6 * s, 14.4, 1.0, 1.8], [8.2 * s, 15.0, 1.4, 1.4], [9.8 * s, 16.8, 1.6, 0.9], [10.4 * s, 18.8, 1.6, 0.4]] });
  }
  // aro dourado pendurado no chifre esquerdo.
  A.anel(m, { nome: 'aro_chifre', grupo: 'cabeca', c: [-8.4, 13.4, 1.4], r: 2.4, e: 0.6, eixo: 'z', cor: OURO, cor2: OURO_ESC, n: 12 });
  // Rosto.
  A.decal(m, cab, { nome: 'olhos', grupo: 'cabeca', x: [-3.8, 3.8], y: [14.2, 17.2], cor: LILAS, saliencia: 0.3, escala: 6, pintar: (p) => {
    for (const s of [-1, 1]) {
      const cx = p.w / 2 + s * p.w * 0.27;
      P.elipse(p, cx, p.h * 0.52, p.w * 0.2, p.h * 0.44, PRETO);
      P.elipse(p, cx, p.h * 0.52, p.w * 0.17, p.h * 0.38, OURO);
      P.elipse(p, cx, p.h * 0.55, p.w * 0.13, p.h * 0.3, VERDE);
      P.elipse(p, cx, p.h * 0.55, p.w * 0.04, p.h * 0.2, PRETO);
      for (let k = 0; k < p.w * 0.16; k++) p.px(Math.round(cx - s * p.w * 0.04 + s * k), Math.round(p.h * 0.1 + k * 0.4), PRETO);
    }
  } });
  A.decal(m, cab, { nome: 'boca', grupo: 'cabeca', x: [-2.6, 2.6], y: [11.8, 13.8], cor: LILAS, saliencia: 0.4, escala: 6, pintar: (p) => {
    for (let x = 0; x < p.w; x++) { const t = (x + 0.5) / p.w - 0.5; const yb = Math.round(p.h * (0.1 + 0.9 * (1 - 4 * t * t))); p.ret(x, 0, 1, yb, PRETO); p.ret(x, 1, 1, Math.max(0, yb - 3), '#ffffff'); }
    for (let x = 2; x < p.w; x += 4) p.ret(x, 1, 1, p.h * 0.5, '#9a96ae');
  } });
  for (const s of [1, -1]) A.decal(m, cab, { nome: s > 0 ? 'bochecha_dir' : 'bochecha_esq', grupo: 'cabeca', x: s > 0 ? [3.0, 4.6] : [-4.6, -3.0], y: [12.8, 14.0], cor: LILAS, escala: 6, pintar: (p) => P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, '#f0a0c0') });
  // Joia dourada na testa.
  A.decal(m, cab, { nome: 'joia', grupo: 'cabeca', x: [-1.0, 1.0], y: [17.6, 19.4], cor: LILAS, saliencia: 0.5, escala: 8, pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, OURO); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.25, p.h * 0.28, LILAS); } });
  // Topete magenta: coque no alto e rabo de cavalo enrolando para trás/direita.
  elipsoide(m, { nome: 'coque', grupo: 'topete', centro: [0.4, 20.2, 0.6], raios: [1.8, 1.4, 1.8], camadas: 3, cor: MAGENTA_ESC, cor_topo: MAGENTA });
  A.segs(m, { nome: 'rabo', grupo: 'topete', esp: 0.6, cor: MAGENTA, pts: [[1.2, 20.6, 1.2, 1.8], [3.4, 21.4, 2.2, 1.6], [5.6, 20.8, 3.0, 1.4], [7.2, 21.6, 3.2, 1.0], [8.6, 20.6, 3.4, 0.5]] });

  // Braços em cone com punho magenta e mãozinha cinza; o direito erguido com o grande aro.
  const braco = (s, g, pts) => {
    A.segs(m, { nome: g, grupo: g, esp: 1, cor: (i) => [LILAS, MAGENTA, LILAS_CL][i] || LILAS, pts });
    const f = pts[pts.length - 1];
    elipsoide(m, { nome: g + '_mao', grupo: g, centro: [f[0], f[1], f[2]], raios: [1.0, 1.0, 1.0], camadas: 2, cor: CINZA });
  };
  braco(1, 'braco_dir', [[2.6, 9.6, 0, 2.4], [4.6, 9.8, -0.2, 2.8], [5.6, 10.4, -0.4, 2.6], [7.2, 12.6, -0.6, 1.4]]);
  braco(-1, 'braco_esq', [[-2.6, 9.6, 0, 2.4], [-4.4, 8.8, -0.4, 2.8], [-5.2, 8.0, -0.6, 2.6], [-6.4, 6.4, -1.0, 1.4]]);
  // grande aro dourado na mão direita (no plano frontal).
  A.anel(m, { nome: 'aro_grande', grupo: 'braco_dir', c: [9.4, 18.4, -0.6], r: 5.6, e: 0.9, eixo: 'z', cor: OURO, cor2: OURO_ESC, n: 24 });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', antenas: ['topete'], andar: 'flutuar', bracos: [['braco_esq', -1]] });
  return m;
}
module.exports = { montar };
