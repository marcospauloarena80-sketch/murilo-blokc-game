'use strict';
// Marshadow (#802) — criança-sombra cinza: cabeça grande e arredondada, com um tufo em chama no alto que
// termina num cacho enrolado para o lado e duas "orelhas" em espiral nos cantos de cima; faixa escura de
// máscara atravessando os olhos vermelho-alaranjados de pupila amarela em chama; bochechas em gomos; gola
// de fumaça franzida (cachecol) com uma ponta solta; corpo curto que escurece até quase preto sob a gola,
// mãos redondas, perninhas curtas e um fio de sombra arrastando no chão. Referência: arte oficial #802.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : o.cor;
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});

const CINZA = '#5f6272';
const CINZA_CLARO = '#727587';
const CINZA_ESC = '#454857';
const MASCARA = '#2a2b33';
const VERMELHO = '#e2452a';
const AMARELO = '#f6d54a';
const PRETO = '#1b1b20';

function montar() {
  const m = P.criar('marshadow', { semente: 802 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 5, 0], 'raiz');
  grupo(m, 'cabeca', [0, 13, 0], 'corpo');
  grupo(m, 'tufo', [0, 26, 0.3], 'cabeca');
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    grupo(m, 'braco_' + l, [s * 4.2, 10.4, 0], 'corpo');
    grupo(m, 'perna_' + l, [s * 2, 5, 0.2], 'corpo');
  }

  // Cabeça com a faixa de máscara escura pintada na frente (até ~70° para os lados).
  const C = [0, 19.6, 0];
  const mascara = (x, y, z) => {
    const az = Math.abs(P.angulo(x - C[0], z - C[2]));
    const lim = 16.6 + 0.6 * Math.cos(az * Math.PI / 180), top = 20.4 - (az > 40 ? (az - 40) * 0.05 : 0);
    if (az < 75 && y > lim && y < top) return MASCARA;
    return null;
  };
  elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: C, raios: [6.6, 6.2, 6.0], passo: 0.8, cor: CINZA, cor_topo: CINZA_CLARO, mundo: mascara });
  elipsoide(m, { nome: 'cab_topo', grupo: 'cabeca', centro: [0, 24.4, 0.2], raios: [3.8, 3.4, 3.6], passo: 0.8, cor: CINZA, cor_topo: CINZA_CLARO });
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'bochecha_' + l, grupo: 'cabeca', centro: [s * 5.6, 16.0, -0.4], raios: [2.4, 2.2, 2.6], camadas: 4, cor: CINZA_ESC, cor_topo: CINZA });
    // orelha em espiral: bola com a espiral pintada
    elipsoide(m, { nome: 'orelha_' + l, grupo: 'cabeca', centro: [s * 6.4, 25.6, 0.4], raios: [2.6, 2.8, 2.0], camadas: 6, cor: CINZA, cor_topo: CINZA_CLARO });
    cubo(m, { nome: 'espiral_' + l, grupo: 'cabeca', de: [s * 6.4 - 1.7, 24.0, -2.0], ate: [s * 6.4 + 1.7, 27.2, -1.4], cor: CINZA_CLARO, escala: 5, semBorda: true,
      faces: { north: { pintar: (p) => { for (let k = 0; k < 40; k++) { const t = k / 40 * Math.PI * 3.2, r = 0.42 * (1 - k / 46); p.px(Math.round(p.w / 2 + Math.cos(t) * r * p.w * s), Math.round(p.h / 2 + Math.sin(t) * r * p.h), CINZA_ESC); } } } } });
    ponta1(m, 'orelha_ponta_' + l, 'cabeca', [s * 8.4, 27.0, 0.4], [s * 9.6, 25.6, 0.4], 1.5, 0.5);
    // olho: oval vermelho com pupila amarela em chama, levemente virado para fora
    const x = s * 2.9;
    cubo(m, { nome: 'olho_' + l, grupo: 'cabeca', de: [x - 1.6, 16.2, -6.2], ate: [x + 1.6, 21.2, -4.6], cor: MASCARA, escala: 6, semBorda: true, ruido: 0,
      rot: [0, -s * 22, 0], origem: [x, 18.7, -5.4], faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.48, p.h * 0.48, VERMELHO);
        P.elipse(p, p.w / 2, p.h * 0.58, p.w * 0.2, p.h * 0.26, AMARELO);
        P.elipse(p, p.w / 2, p.h * 0.22, p.w * 0.08, p.h * 0.1, AMARELO);
      } } } });
  }
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-0.7, 15.0, -6.3], ate: [0.7, 15.4, -5.6], cor: PRETO });
  // Tufo em chama no alto, com cacho enrolando para o lado (+X).
  elipsoide(m, { nome: 'tufo_haste', grupo: 'tufo', centro: [0, 27.2, 0.3], raios: [1.7, 2.0, 1.6], camadas: 3, cor: CINZA, cor_topo: CINZA_CLARO });
  elipsoide(m, { nome: 'tufo_bola', grupo: 'tufo', centro: [-0.4, 29.6, 0.3], raios: [2.2, 1.9, 1.8], camadas: 4, cor: CINZA, cor_topo: CINZA_CLARO });
  tubo(m, { nome: 'tufo_cacho', grupo: 'tufo', esp: 0.8, cor: CINZA_CLARO, pts: [[1.2, 30.4, 0.3, 1.4], [3.0, 31.6, 0.3, 1.1], [4.6, 31.4, 0.3, 0.9], [5.2, 30.2, 0.3, 0.7]] });

  // Gola de fumaça franzida: anel + gomos em volta + ponta solta para o lado.
  elipsoide(m, { nome: 'gola', grupo: 'corpo', centro: [0, 13.0, 0.2], raios: [6.0, 1.8, 5.0], camadas: 3, cor: CINZA_ESC, cor_topo: CINZA_CLARO });
  for (let k = 0; k < 10; k++) {
    const a = k / 10 * Math.PI * 2;
    elipsoide(m, { nome: 'gola_gomo_' + k, grupo: 'corpo', centro: [Math.sin(a) * 5.6, 12.6 + (k % 2) * 0.6, -Math.cos(a) * 4.6 + 0.2], raios: [1.8, 1.4, 1.8], camadas: 3, cor: CINZA, cor_topo: CINZA_CLARO });
  }
  tubo(m, { nome: 'gola_ponta', grupo: 'corpo', esp: 0.5, cor: CINZA, pts: [[-5.8, 13.0, 0.4, 2.0], [-8.4, 13.8, 0.8, 1.6], [-10.2, 13.2, 1.2, 1.0]] });

  // Corpo curto que escurece até quase preto sob a gola.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 8.0, 0.2], raios: [4.0, 4.4, 3.4], passo: 0.8, cor: CINZA, cor_topo: PRETO });
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'mao_' + l, grupo: 'braco_' + l, centro: [s * 5.0, 7.6, -0.2], raios: [1.8, 2.2, 1.8], camadas: 4, cor: CINZA_ESC, cor_topo: CINZA });
    elipsoide(m, { nome: 'perna_' + l, grupo: 'perna_' + l, centro: [s * 1.9, 2.6, 0.2], raios: [1.5, 2.9, 1.6], camadas: 5, chao: 0, cor: CINZA_ESC, cor_topo: CINZA });
  }
  // Fio de sombra arrastando no chão atrás da perna esquerda.
  tubo(m, { nome: 'fio', grupo: 'perna_esq', esp: 0.5, cor: PRETO, pts: [[-2.4, 0.4, 0.8, 1.0], [-3.4, 0.4, 2.4, 1.0], [-4.6, 0.4, 3.8, 0.9], [-5.8, 0.4, 4.8, 0.9], [-6.8, 0.4, 6.2, 0.8], [-7.4, 0.4, 7.6, 0.7]] });

  // Desmaio: corpo desce até a cabeça encostar no chão (a gola solta e o fio não seguram no ar).
  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 * 0.97 - 6.8);
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 24, antenas: ['tufo'],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    extras: { faint: [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])] },
  });
  return m;
}
function ponta1(m, nome, g, a, b, r0, r1) {
  const pts = [0, 1, 2].map(t => [a[0] + (b[0] - a[0]) * t / 2, a[1] + (b[1] - a[1]) * t / 2, a[2] + (b[2] - a[2]) * t / 2, r0 + (r1 - r0) * t / 2]);
  return tubo(m, { nome, grupo: g, pts, esp: 0.9, cor: CINZA });
}
module.exports = { montar };
