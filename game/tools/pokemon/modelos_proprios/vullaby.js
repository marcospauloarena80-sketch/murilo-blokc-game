'use strict';
// Vullaby (#629) — filhote de abutre de pé: cabeça redonda rosa com olhos vermelhos zangados (sobrancelhas
// em V) e biquinho cinza curvo, topete de três penas marrom-escuras saindo do alto e pendendo para a
// esquerda, gola felpuda cinza em pontas (barba) no pescoço; corpo dentro de uma "fralda" de osso creme
// redonda, quebrada em bicos no alto, com o furo em coração na frente e rachaduras; coxas marrom-escuras
// saindo por baixo da fralda, pernas e dedos rosados com garras cinza; asinhas marrom-escuras abertas para
// os lados com a ponta das penas cinza-clara. Referências: arte oficial #629 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const ROSA = '#de8c9a';
const ROSA_CLARO = '#eaa3b0';
const ROSA_ESC = '#c4707f';
const MARROM = '#5c4c46';
const MARROM_ESC = '#4a3c37';
const CINZA_PENA = '#a8a09a';
const GOLA = '#8c847e';
const GOLA_CLARA = '#aaa29b';
const OSSO = '#efe2ba';
const OSSO_ESC = '#e2d4a8';
const RACHA = '#a8946a';
const BICO = '#8f8c8e';
const BICO_ESC = '#6c696c';
const GARRA = '#a3a1a1';
const OLHO_BR = '#f4f1ee';
const IRIS = '#d23a3a';
const TRACO = '#2a2024';

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = Math.min(frente(e, x0, (y0 + y1) / 2), frente(e, x1, (y0 + y1) / 2), frente(e, (x0 + x1) / 2, y0), frente(e, (x0 + x1) / 2, y1));
  return cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    rot: o.rot, origem: o.rot ? [(x0 + x1) / 2, (y0 + y1) / 2, z] : undefined, faces: { north: { pintar: o.pintar } } });
}
// Coração (ponta para baixo) ocupando a face.
function coracao(p, c) {
  const w = p.w, h = p.h;
  P.elipse(p, w * 0.29, h * 0.3, w * 0.27, h * 0.27, c);
  P.elipse(p, w * 0.71, h * 0.3, w * 0.27, h * 0.27, c);
  for (let y = Math.floor(h * 0.3); y < h; y++) {
    const t = (y - h * 0.3) / (h * 0.7), meia = (1 - t) * w * 0.5;
    p.ret(Math.round(w / 2 - meia), y, Math.max(1, Math.round(meia * 2)), 1, c);
  }
}

function montar() {
  const m = P.criar('vullaby', { semente: 629 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 4, 0], 'raiz');
  grupo(m, 'cabeca', [0, 20, 0], 'corpo');
  grupo(m, 'topete', [-0.6, 28, 0.6], 'cabeca');
  grupo(m, 'asa_dir', [6.4, 16.6, 0.4], 'corpo');
  grupo(m, 'asa_esq', [-6.4, 16.6, 0.4], 'corpo');
  grupo(m, 'asa_dir_d', [6.4, 16.6, 0.4], 'asa_dir');
  grupo(m, 'asa_esq_d', [-6.4, 16.6, 0.4], 'asa_esq');
  grupo(m, 'perna_dir', [4.2, 4.4, -0.8], 'corpo');
  grupo(m, 'perna_esq', [-4.2, 4.4, -0.8], 'corpo');

  // Fralda de osso: esfera creme aberta no alto; o tronco marrom aparece pela boca quebrada.
  const casca = elipsoide(m, { nome: 'casca', grupo: 'corpo', centro: [0, 11.0, 0.2], raios: [9.8, 9.2, 9.0], chao: 2.4, teto: 16.6, passo: 1.0, cor: OSSO_ESC, cor_topo: OSSO });
  // Bicos quebrados na borda de cima (cubos girados 45° em volta da borda).
  for (let i = 0; i < 14; i++) {
    const ang = i * 360 / 14 + 8, r = ang * Math.PI / 180;
    const x = Math.sin(r) * 7.4, z = 0.2 - Math.cos(r) * 6.8;
    const h = i % 3 === 0 ? 1.9 : i % 3 === 1 ? 1.3 : 1.6;
    cubo(m, { nome: 'bico_osso_' + i, grupo: 'corpo', de: [x - h * 0.8, 16.0, z - 0.45], ate: [x + h * 0.8, 16.0 + h * 1.4, z + 0.45], cor: OSSO,
      rot: [0, -ang, 45], origem: [x, 16.0, z] });
  }
  // Tronco marrom saindo da casca até a gola.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 16.4, 0.4], raios: [7.0, 4.0, 6.6], passo: 1.1, cor: MARROM_ESC, cor_topo: MARROM });

  // Coração (furo) e rachaduras na frente da casca.
  decal(m, casca, { nome: 'coracao', grupo: 'corpo', x: [-2.85, 2.85], y: [9.0, 13.8], cor: OSSO, pintar: (p) => coracao(p, MARROM) });
  const racha = (n, x, y, pts) => decal(m, casca, { nome: n, grupo: 'corpo', x, y, cor: OSSO, saliencia: 0.25, pintar: (p) => {
    for (let k = 0; k + 1 < pts.length; k++) P.linha(p, pts[k][0] * (p.w - 1), pts[k][1] * (p.h - 1), pts[k + 1][0] * (p.w - 1), pts[k + 1][1] * (p.h - 1), RACHA);
  } });
  racha('racha_1', [-6.6, -3.6], [12.6, 15.2], [[0, 0.1], [0.4, 0.5], [0.7, 0.3], [1, 0.9]]);
  racha('racha_2', [3.6, 6.4], [11.8, 14.8], [[0, 1], [0.35, 0.55], [0.7, 0.7], [1, 0.1]]);
  racha('racha_3', [-1.4, 1.8], [5.6, 7.8], [[0, 0.2], [0.5, 0.8], [1, 0.5]]);

  // Coxas marrom-escuras saindo por baixo da fralda, na frente.
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'coxa_dir' : 'coxa_esq', grupo: 'corpo', centro: [4.4 * s, 7.0, -2.6], raios: [4.1, 4.7, 5.8], chao: 2.0, passo: 1.0, cor: MARROM_ESC, cor_topo: MARROM });

  // Pernas e pés rosados com garras cinza (três dedos para a frente e um para trás).
  const pecasPerna = [
    { nome: 'canela_dir', grupo: 'perna_dir', de: [3.3, 0.9, -1.7], ate: [5.1, 3.6, 0.1], cor: ROSA },
    { nome: 'pe_dir', grupo: 'perna_dir', de: [3.0, 0, -2.4], ate: [5.4, 1.2, 0.6], cor: ROSA_ESC },
    { nome: 'dedo_tras_dir', grupo: 'perna_dir', de: [3.7, 0, 0.4], ate: [4.7, 0.9, 2.0], cor: ROSA_ESC },
    { nome: 'garra_tras_dir', grupo: 'perna_dir', de: [3.8, 0, 2.0], ate: [4.6, 0.7, 2.9], cor: GARRA },
  ];
  [-28, 0, 28].forEach((a, k) => {
    const o = [4.2, 0, -2.0];
    pecasPerna.push({ nome: 'dedo_dir_' + k, grupo: 'perna_dir', de: [3.7, 0, -4.4], ate: [4.7, 1.0, -2.0], cor: ROSA, rot: [0, a, 0], origem: o });
    pecasPerna.push({ nome: 'garra_dir_' + k, grupo: 'perna_dir', de: [3.8, 0, -5.6], ate: [4.6, 0.8, -4.4], cor: GARRA, rot: [0, a, 0], origem: o });
  });
  for (const c of pecasPerna) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // Gola felpuda cinza: anel e pontas penduradas (barba na frente, mais longas no meio).
  elipsoide(m, { nome: 'gola', grupo: 'corpo', centro: [0, 19.8, -0.2], raios: [7.4, 2.4, 6.6], camadas: 3, cor: GOLA, cor_topo: GOLA_CLARA });
  // Pontas em triângulo (três degraus estreitando para baixo) em volta do pescoço; mais longas na frente.
  for (let i = 0; i < 18; i++) {
    const ang = -180 + i * 20 + 10, r = ang * Math.PI / 180;
    const x = Math.sin(r) * 7.0, z = -0.2 - Math.cos(r) * 6.2;
    const comp = 2.2 + Math.max(0, Math.cos(r)) * 2.6 + (i % 2) * 0.7, w = 1.7 + (i % 2) * 0.3;
    const cor = i % 2 ? GOLA : GOLA_CLARA;
    [[0, 0.45, 1], [0.45, 0.78, 0.62], [0.78, 1, 0.28]].forEach(([t0, t1, k], j) =>
      cubo(m, { nome: `gola_ponta_${i}_${j}`, grupo: 'corpo', de: [x - w * k, 19.2 - comp * t1, z - 0.7], ate: [x + w * k, 19.2 - comp * t0, z + 0.7], cor, semBorda: j > 0,
        rot: [0, -ang, 0], origem: [x, 19.2, z] }));
  }
  // Pontinhas da gola subindo nas bochechas.
  for (const s of [1, -1]) for (const [x, z, a] of [[6.4, -2.2, 30], [5.0, -4.4, 20], [7.2, 0.8, 38]]) {
    cubo(m, { nome: `gola_alta_${s > 0 ? 'dir' : 'esq'}_${x}`, grupo: 'corpo', de: [s * x - 0.8, 19.6, z - 0.6], ate: [s * x + 0.8, 22.0, z + 0.6], cor: GOLA_CLARA,
      rot: [0, 0, -a * s], origem: [s * x, 19.6, z] });
  }

  // Cabeça rosa redonda.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 24.0, -0.6], raios: [5.4, 4.9, 5.0], passo: 0.9, cor: ROSA_ESC, cor_topo: ROSA_CLARO });
  // Olhos: branco, íris vermelha grande, pupila e brilho; sobrancelhas zangadas em V.
  const olhoP = (lado) => (p) => {
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, TRACO);
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2 - 1, p.h / 2 - 1, OLHO_BR);
    const ix = p.w * (lado > 0 ? 0.58 : 0.42);
    P.elipse(p, ix, p.h * 0.55, p.w * 0.27, p.h * 0.33, IRIS);
    P.elipse(p, ix, p.h * 0.58, p.w * 0.11, p.h * 0.15, '#5a1418');
    p.ret(Math.round(ix - 1), Math.round(p.h * 0.3), 1, 1, '#ffffff');
    // pálpebra de cima reta e inclinada (olhar bravo)
    for (let x = 0; x < p.w; x++) { const t = lado > 0 ? x / p.w : 1 - x / p.w; const yl = Math.round(t * p.h * 0.38); for (let y = 0; y <= yl; y++) p.px(x, y, y === yl ? TRACO : ROSA); }
  };
  // Na face norte o x do pintor cresce para −X (visto de fora): o olho em +X tem o canto de dentro à direita.
  decal(m, cab, { nome: 'olho_dir', grupo: 'cabeca', x: [0.8, 3.6], y: [23.2, 26.2], cor: ROSA, escala: 5, pintar: olhoP(1) });
  decal(m, cab, { nome: 'olho_esq', grupo: 'cabeca', x: [-3.6, -0.8], y: [23.2, 26.2], cor: ROSA, escala: 5, pintar: olhoP(-1) });
  for (const s of [1, -1]) {
    const z = frente(cab, 2.2 * s, 26.6);
    cubo(m, { nome: s > 0 ? 'sobrancelha_dir' : 'sobrancelha_esq', grupo: 'cabeca', de: [0.6 * s - (s < 0 ? 3.0 : 0), 26.1, z - 0.55], ate: [0.6 * s + (s > 0 ? 3.0 : 0), 26.75, z + 0.6],
      cor: TRACO, semBorda: true, ruido: 0, rot: [0, 0, 24 * s], origem: [0.6 * s, 26.1, z] });
  }
  // Bico cinza curvo, saindo entre os olhos e com a ponta para baixo.
  const zb = frente(cab, 0, 23.0);
  cubo(m, { nome: 'bico', grupo: 'cabeca', de: [-1.0, 21.9, zb - 1.6], ate: [1.0, 24.0, zb + 0.6], cor: BICO, faces: { up: { cor: '#a5a2a4' } } });
  cubo(m, { nome: 'bico_ponta', grupo: 'cabeca', de: [-0.7, 21.0, zb - 2.3], ate: [0.7, 22.6, zb - 1.0], cor: BICO_ESC });

  // Topete: três penas compridas marrom-escuras, do alto da cabeça para cima e para a esquerda (−X).
  const pena = (n, ang, comp, larg, dz, cor) => {
    const o = { rot: [-12 + dz * 4, 0, ang], origem: [-0.6, 28, 0.6] };
    cubo(m, { nome: n + '_a', grupo: 'topete', de: [-0.6 - larg / 2, 27.6, 0.0 + dz], ate: [-0.6 + larg / 2, 28 + comp * 0.6, 1.2 + dz], cor, ...o });
    cubo(m, { nome: n + '_b', grupo: 'topete', de: [-0.6 - larg * 0.33, 28 + comp * 0.6, 0.1 + dz], ate: [-0.6 + larg * 0.33, 28 + comp, 1.1 + dz], cor, ...o });
  };
  pena('pena_1', 16, 10.0, 2.8, 0, MARROM);
  pena('pena_2', 38, 8.6, 2.6, 0.3, MARROM_ESC);
  pena('pena_3', 60, 6.6, 2.4, 0.6, MARROM);
  cubo(m, { nome: 'topete_base', grupo: 'topete', de: [-1.8, 27.2, -0.4], ate: [0.6, 29.2, 1.8], cor: MARROM_ESC });

  // Asas abertas para os lados: cobertura marrom e penas com a ponta cinza-clara.
  const inc = { rot: [0, -12, -9], origem: [6.4, 16.6, 0.4] };
  const pecasAsa = [{ nome: 'asa_dir_base', grupo: 'asa_dir_d', de: [5.8, 14.0, -0.8], ate: [13.6, 19.4, 1.8], cor: MARROM, ...inc }];
  [[18.8, 20.6], [17.3, 21.4], [15.8, 20.6], [14.3, 19.0]].forEach(([yt, xf], k) => {
    pecasAsa.push({ nome: 'asa_dir_pena_' + k, grupo: 'asa_dir_d', de: [12.0, yt - 2.0, -0.4], ate: [16.0, yt, 1.4], cor: MARROM_ESC, ...inc, rot: [0, -12, -12 - k * 1.5] });
    const rP = { ...inc, rot: [0, -12, -12 - k * 4], origem: [16.0, yt - 1.0, 0.5] };   // pontas abrindo em leque, separadas
    pecasAsa.push({ nome: 'asa_dir_ponta_' + k, grupo: 'asa_dir_d', de: [15.6, yt - 1.6, -0.3 + k * 0.05], ate: [xf - 1.0, yt - 0.35, 1.3], cor: CINZA_PENA, ...rP });
    pecasAsa.push({ nome: 'asa_dir_ponta_bico_' + k, grupo: 'asa_dir_d', de: [xf - 1.0, yt - 1.3, -0.2 + k * 0.05], ate: [xf + 0.4, yt - 0.65, 1.2], cor: CINZA_PENA, semBorda: true, ...rP });
  });
  for (const c of pecasAsa) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), c.grupo.replace('_dir', '_esq'))); }

  // Desmaio: tomba para −X; recolhe a asa de baixo (sobe para junto da cabeça) e baixa o corpo até a casca
  // encostar no chão.
  const ergue = Math.max(0, -P.caixa(m).min[0]) * 0.9;
  const desce = Math.max(0, ergue - 8.4);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]]),
    P.rot('asa_esq_d', [[0, 0, 0, 0], [0.8, 0, 0, -100], [1.2, 0, 0, -100]]),
    P.rot('asa_dir_d', [[0, 0, 0, 0], [0.8, 0, 0, 20], [1.2, 0, 0, 20]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', antenas: ['topete'],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
    andar: 'pernas', passo: 22, voa: true, extras: { faint: desmaio },
  });
  return m;
}
module.exports = { montar };
