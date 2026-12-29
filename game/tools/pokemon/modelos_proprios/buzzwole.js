'use strict';
// Buzzwole (#794) — Ultracriatura mosquito fisiculturista: tronco vermelho enorme com dois peitorais
// laranja-dourados separados por um sulco preto; cabeça pequena escura enfiada entre os ombros, com aro
// cinza espetado; probóscide longa prateada com anéis vermelhos subindo em diagonal e uma antena fina
// cruzando; braços gigantescos de músculos vermelhos em gomos (deltoide, bíceps, antebraço) com punhos
// cinza-escuros e espinhos pretos no ombro e no cotovelo; abdome em anéis vermelhos e pretos; asas
// translúcidas cor de âmbar nas costas; pernas finas segmentadas terminando em pontas. Referência: arte
// oficial #794 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;
// F.tubo inverte segmentos que descem: monta cada segmento de baixo para cima.
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : o.cor;
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const ponta = (m, o) => {
  const n = o.n || 3, cv = o.curva || [0, 0, 0], pts = [];
  for (let i = 0; i <= n; i++) { const t = i / n; pts.push([0, 1, 2].map(e => o.a[e] + (o.b[e] - o.a[e]) * t + cv[e] * t * t).concat([o.r0 + (o.r1 - o.r0) * t])); }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
};

const VERM = '#e2332c';
const VERM_CLARO = '#f2584a';
const VERM_ESC = '#9c1e1e';
const PRETO = '#2a1d1f';
const PUNHO = '#4a4044';
const LARANJA = '#ee7a2a';
const DOURADO = '#f8b84a';
const PRATA = '#dfe3e8';
const CINZA = '#8c8a90';
const ASA = '#f3c47a';

function montar() {
  const m = P.criar('buzzwole', { semente: 794 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 0], 'raiz');
  grupo(m, 'cabeca', [0, 30, -1], 'corpo');
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    grupo(m, 'braco_' + l, [s * 9.5, 28, 0], 'corpo');
    grupo(m, 'perna_' + l, [s * 3, 13, 0.5], 'raiz');
    grupo(m, 'asa_' + l, [s * 2, 26, 5], 'corpo');
  }

  // Tronco: barril vermelho largo; peitorais laranja-dourados; sulco preto central.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 24, 0.5], raios: [8.6, 7.2, 6.2], passo: 1.0, cor: VERM_ESC, cor_topo: VERM });
  for (const s of [1, -1]) {
    elipsoide(m, { nome: 'peito_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', centro: [s * 3.8, 24.8, -4.2], raios: [4.0, 3.3, 2.4], passo: 0.8, cor: LARANJA, cor_topo: DOURADO });
    // costelas/oblíquos vermelhos sob os peitorais
    elipsoide(m, { nome: 'obliquo_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', centro: [s * 4.2, 19.6, -2.6], raios: [3.0, 2.0, 3.0], passo: 0.8, cor: VERM_ESC, cor_topo: VERM_CLARO });
  }
  cubo(m, { nome: 'sulco', grupo: 'corpo', de: [-0.45, 18.4, -7.0], ate: [0.45, 28.6, -4.0], cor: PRETO });
  cubo(m, { nome: 'sulco_baixo', grupo: 'corpo', de: [-5.4, 21.0, -6.2], ate: [5.4, 21.7, -3.6], cor: PRETO });
  // Abdome em anéis vermelhos e pretos.
  elipsoide(m, { nome: 'anel_preto_1', grupo: 'corpo', centro: [0, 17.6, 0.8], raios: [4.6, 1.0, 4.0], camadas: 2, cor: PRETO });
  elipsoide(m, { nome: 'abdome_1', grupo: 'corpo', centro: [0, 16.0, 0.8], raios: [4.4, 1.6, 3.9], camadas: 3, cor: VERM_ESC, cor_topo: VERM });
  elipsoide(m, { nome: 'abdome_2', grupo: 'corpo', centro: [0, 13.6, 1.0], raios: [3.2, 1.5, 3.0], camadas: 3, cor: VERM_ESC, cor_topo: VERM });

  // Cabeça pequena escura com aro cinza espetado; olhinhos laranja.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 31.6, -0.6], raios: [3.0, 2.4, 3.0], camadas: 4, cor: PRETO, cor_topo: '#4a3236' });
  cubo(m, { nome: 'aro', grupo: 'cabeca', de: [-4.2, 29.6, -4.0], ate: [4.2, 30.6, 3.4], cor: CINZA });
  for (const [x, z] of [[-3.8, -3.6], [3.8, -3.6], [-4, 2.8], [4, 2.8], [0, 3.6]]) ponta(m, { nome: `aro_espinho_${x}_${z}`, grupo: 'cabeca', a: [x, 30.4, z], b: [x * 1.15, 32.6, z * 1.1], r0: 1.0, r1: 0.3, cor: PRETO, n: 1 });
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [s * 1.4 - 0.7, 31.4, -3.5], ate: [s * 1.4 + 0.7, 32.4, -3.0], cor: '#f6a03a' });
  // Probóscide prateada com anéis vermelhos, em diagonal para cima-esquerda; antena fina cruzando.
  ponta(m, { nome: 'probo', grupo: 'cabeca', a: [0, 30.8, -3.4], b: [-7.4, 19.0, -9.6], r0: 1.0, r1: 0.5, n: 6, cor: (i) => (i % 2 ? VERM : PRATA) });
  // Antenas finas saindo do alto da cabeça e se cruzando em X logo acima dela.
  ponta(m, { nome: 'antena_a', grupo: 'cabeca', a: [1.4, 33.4, -0.4], b: [-8.6, 46.0, -2.4], r0: 0.6, r1: 0.3, n: 5, cor: (i) => (i === 4 ? VERM : (i % 2 ? VERM_ESC : PRATA)) });
  ponta(m, { nome: 'antena_b', grupo: 'cabeca', a: [-1.4, 33.4, 0.2], b: [8.6, 46.0, -1.8], r0: 0.6, r1: 0.3, n: 5, cor: (i) => (i === 4 ? VERM : (i % 2 ? VERM_ESC : PRATA)) });

  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq', b = 'braco_' + l;
    // Deltoide, bíceps e antebraço em gomos; punho cinza-escuro.
    elipsoide(m, { nome: 'deltoide_' + l, grupo: b, centro: [s * 11.2, 28.2, 0.6], raios: [4.2, 3.8, 4.4], passo: 0.9, cor: VERM, cor_topo: VERM_CLARO });
    elipsoide(m, { nome: 'biceps_' + l, grupo: b, centro: [s * 14.2, 23.0, -0.4], raios: [4.0, 4.6, 4.2], passo: 0.9, cor: VERM_ESC, cor_topo: VERM });
    elipsoide(m, { nome: 'antebraco_' + l, grupo: b, centro: [s * 15.0, 15.4, -1.4], raios: [4.8, 5.4, 4.8], passo: 0.9, cor: VERM_ESC, cor_topo: VERM_CLARO });
    cubo(m, { nome: 'faixa_' + l, grupo: b, de: [s * 15.0 - 4.4, 18.9, -6.0], ate: [s * 15.0 + 4.4, 19.6, 3.0], cor: PRETO });
    elipsoide(m, { nome: 'punho_' + l, grupo: b, centro: [s * 14.6, 8.6, -2.4], raios: [3.4, 2.8, 3.4], camadas: 5, cor: PUNHO, cor_topo: '#5c5458' });
    // nós dos dedos
    for (let k = 0; k < 4; k++) cubo(m, { nome: `dedo_${l}_${k}`, grupo: b, de: [s * 14.6 - 2.6 + k * 1.35, 7.0, -5.8], ate: [s * 14.6 - 1.5 + k * 1.35, 9.4, -4.6], cor: '#3a3236' });
    // Espinhos pretos: ombro (para cima), cotovelo (para fora/trás), antebraço.
    ponta(m, { nome: 'esp_ombro_' + l, grupo: b, a: [s * 11.6, 31.4, 0.8], b: [s * 12.6, 35.4, 1.0], r0: 1.6, r1: 0.3, cor: PRETO, n: 2 });
    ponta(m, { nome: 'esp_cotovelo_' + l, grupo: b, a: [s * 17.6, 20.4, 2.0], b: [s * 21.6, 21.0, 4.4], r0: 1.6, r1: 0.3, cor: PRETO, n: 2 });
    ponta(m, { nome: 'esp_antebraco_' + l, grupo: b, a: [s * 19.0, 15.0, -0.6], b: [s * 22.2, 13.6, -0.2], r0: 1.2, r1: 0.25, cor: PRETO, n: 2 });

    // Asas âmbar translúcidas (placas finas com nervura).
    const asa = (p) => { p.preencher(ASA); for (let y = 0; y < p.h; y += 3) p.ret(0, y, p.w, 1, '#e3a656'); p.ret(0, 0, 1, p.h, '#d08a3a'); };
    cubo(m, { nome: 'asa_' + l, grupo: 'asa_' + l, de: [s > 0 ? 2 : -9, 17.0, 5.6], ate: [s > 0 ? 9 : -2, 27.0, 6.2], cor: ASA, rot: [-12, s * 20, s * -24], origem: [s * 2, 26, 5.8], escala: 2,
      faces: { north: { pintar: asa }, south: { pintar: asa } } });

    // Perna fina segmentada: coxa vermelha, joelho escuro, canela afinando em ponta.
    const pr = 'perna_' + l;
    elipsoide(m, { nome: 'coxa_' + l, grupo: pr, centro: [s * 3.4, 10.4, 0.6], raios: [2.3, 3.0, 2.3], camadas: 4, cor: VERM_ESC, cor_topo: VERM });
    elipsoide(m, { nome: 'joelho_' + l, grupo: pr, centro: [s * 3.8, 7.4, 0.2], raios: [1.3, 1.0, 1.3], camadas: 2, cor: PRETO });
    ponta(m, { nome: 'canela_' + l, grupo: pr, a: [s * 3.9, 0.0, -1.2], b: [s * 3.8, 7.0, 0.2], r0: 0.7, r1: 2.2, n: 3, cor: (i) => (i === 0 ? PRETO : VERM) });
    ponta(m, { nome: 'esp_joelho_' + l, grupo: pr, a: [s * 4.4, 7.6, 0.8], b: [s * 6.0, 9.4, 2.4], r0: 0.8, r1: 0.2, cor: PRETO, n: 1 });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 22,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  return m;
}
module.exports = { montar };
