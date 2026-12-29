'use strict';
// Meloetta (#648, Forma Ária) — pequena cantora: cabeça redonda branca com grandes olhos azul-esverdeados,
// enfeite cinza-escuro em clave de sol no alto (duas "orelhas" e um caracol), cabelo verde-claro longo
// em faixa de pauta musical (linhas verticais e notas azul-esverdeadas) caindo até o chão do lado direito,
// gola verde-clara, vestido cinza-escuro em gota, braços finos escuros com pontas em colher, pernas
// brancas finas. Referência: arte oficial #648 (só olhada).
// montar({ pirueta: true }) = Forma Pirueta (ver meloetta_pirouette.js): cabelo laranja enrolado num
// turbante listrado no alto, olhos rosados, gema laranja na testa, gola laranja e saia cinza rodada.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#f6f6f8';
const BRANCO_SOMBRA = '#d8dae2';
const ESCURO = '#5c5654';
const ESCURO_CLARO = '#7a7471';
const VERDE = '#e0ecb4';
const VERDE_LINHA = '#9fb276';
const TURQ = '#62c6cc';
const LARANJA = '#f39260';
const LARANJA_ESC = '#d66a40';
const ROSA = '#f08c8c';

function montar(o = {}) {
  const pir = !!o.pirueta;
  const m = P.criar(pir ? 'meloetta_pirouette' : 'meloetta', { semente: pir ? 6482 : 648 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 15.6, 0], 'corpo');
  grupo(m, 'braco_dir', [1.2, 14, 0], 'corpo');
  grupo(m, 'braco_esq', [-1.2, 14, 0], 'corpo');
  grupo(m, 'perna_dir', [0.9, 8, 0], 'corpo');
  grupo(m, 'perna_esq', [-0.9, 8, 0], 'corpo');

  // Pernas brancas finas (na Pirueta a esquerda dobra, ponta de bailarina).
  F.tubo(m, { nome: 'perna_dir', grupo: 'perna_dir', pts: [[0.9, 8.4, 0, 1.2], [0.9, 4.0, 0, 1.0], [0.9, 0.3, -0.2, 0.8]], cor: BRANCO, esp: 1 });
  if (pir) F.tubo(m, { nome: 'perna_esq', grupo: 'perna_esq', pts: [[-0.9, 8.4, 0, 1.2], [-1.6, 5.4, -1.8, 1.0], [-0.9, 3.4, -0.2, 0.8]], cor: BRANCO, esp: 1 });
  else F.tubo(m, { nome: 'perna_esq', grupo: 'perna_esq', pts: [[-0.9, 8.4, 0, 1.2], [-1.4, 4.0, -0.6, 1.0], [-1.6, 0.3, -0.8, 0.8]], cor: BRANCO_SOMBRA, esp: 1 });

  // Vestido.
  if (pir) {
    // saia rodada com bordas em caracol
    elipsoide(m, { nome: 'saia', grupo: 'corpo', centro: [0, 9.8, 0], raios: [5.6, 1.6, 5.6], passo: 0.6, cor: ESCURO, cor_topo: ESCURO_CLARO });
    for (let i = 0; i < 6; i++) {
      const a = i * Math.PI / 3 + 0.3, x = Math.sin(a), z = -Math.cos(a);
      elipsoide(m, { nome: 'saia_babado_' + i, grupo: 'corpo', centro: [x * 5.8, 10.0, z * 5.8], raios: [2.6, 1.1, 2.6], camadas: 3, cor: ESCURO, cor_topo: ESCURO_CLARO });
      // borda do babado enrolada para cima (caracol preso à saia, não solto)
      F.tuboC(m, { nome: 'saia_caracol_' + i, grupo: 'corpo', pts: [[x * 7.2, 10.2, z * 7.2, 1.2], [x * 8.5, 10.9, z * 8.5, 1.0], [x * 8.6, 12.0, z * 8.6, 0.9], [x * 7.8, 12.4, z * 7.8, 0.8]], cor: ESCURO_CLARO, esp: 1 });
    }
    elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 12.2, 0], raios: [1.6, 2.4, 1.4], camadas: 5, cor: ESCURO });
  } else {
    elipsoide(m, { nome: 'vestido', grupo: 'corpo', centro: [0, 11.0, 0.2], raios: [2.6, 3.8, 2.2], passo: 0.7, cor: ESCURO, cor_topo: ESCURO_CLARO });
    F.ponta(m, { nome: 'vestido_ponta', grupo: 'corpo', a: [0, 8.2, 0.4], b: [-0.6, 5.2, 0.8], r0: 2.4, r1: 0.3, n: 2, cor: ESCURO });
  }
  elipsoide(m, { nome: 'gola', grupo: 'corpo', centro: [0, 14.4, 0], raios: [1.8, 0.7, 1.6], camadas: 2, cor: pir ? LARANJA : VERDE });
  cubo(m, { nome: 'pescoco', grupo: 'corpo', de: [-0.6, 14.8, -0.6], ate: [0.6, 16.4, 0.6], cor: ESCURO });

  // Braços finos com pontas em colher.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    if (pir) {
      // Pirueta: braços finos abertos na altura dos ombros, um reto e outro curvando para baixo, com a
      // ponta em colher achatada (presos ao tronco; nada solto).
      const fim = s > 0 ? [s * 7.0, 12.2, -1.2] : [s * 7.4, 14.8, -0.6];
      const meio = s > 0 ? [s * 4.4, 14.6, -0.6] : [s * 4.2, 14.6, -0.4];
      F.tuboC(m, { nome: 'braco_' + g, grupo: g, pts: [[s * 0.9, 13.9, 0, 1.0], [...meio, 0.9], [...fim, 0.85]], cor: ESCURO, esp: 1 });
      elipsoide(m, { nome: 'colher_' + g, grupo: g, centro: [fim[0] + s * 1.3, fim[1] - (s > 0 ? 0.5 : 0), fim[2]], raios: [1.6, 0.55, 1.2], camadas: 2, cor: ESCURO_CLARO });
      continue;
    }
    const fim = [s * 6.0, 16.4 - (s > 0 ? 0 : 3.4), -1.0];
    F.tubo(m, { nome: 'braco_' + g, grupo: g, pts: [[s * 1.2, 14.0, 0, 0.7], [(s * 1.2 + fim[0]) / 2, (14 + fim[1]) / 2 + 0.6, fim[2] / 2, 0.6], [...fim, 0.6]], cor: ESCURO, esp: 1 });
    elipsoide(m, { nome: 'colher_' + g, grupo: g, centro: [fim[0] + s * 0.9, fim[1], fim[2]], raios: [1.2, 0.5, 0.9], camadas: 2, cor: ESCURO_CLARO });
  }

  // Cabeça redonda branca, olhos grandes.
  const cab = 'cabeca';
  const C = [0, 19.8, 0];
  const cabE = elipsoide(m, { nome: 'cabeca', grupo: cab, centro: C, raios: [3.9, 4.0, 3.5], passo: 0.6, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  for (const s of [1, -1]) {
    const x = s * 1.6, y = 20.2, z = P.frente(cabE, x, y) + 0.1;
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, de: [x - 1.2, y - 1.5, z - 0.3], ate: [x + 1.2, y + 1.5, z + 1.2], cor: BRANCO, rot: [0, -18 * s, 0], origem: [x, y, z],
      escala: 6, ruido: 0, semBorda: true, faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, '#3a3a3a');
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.42, p.h * 0.44, pir ? ROSA : TURQ);
        P.elipse(p, p.w / 2, p.h * 0.58, p.w * 0.2, p.h * 0.22, pir ? '#b84050' : '#2e8a90');
        P.elipse(p, p.w * 0.36, p.h * 0.3, p.w * 0.13, p.h * 0.1, '#ffffff');
      } } } });
  }
  cubo(m, { nome: 'boca', grupo: cab, de: [-0.5, 17.4, P.frente(cabE, 0, 17.6) - 0.2], ate: [0.5, 18.2, P.frente(cabE, 0, 17.6) + 0.6], cor: pir ? '#c05048' : '#a04848', ruido: 0 });

  if (pir) {
    // Gema laranja na testa.
    cubo(m, { nome: 'gema', grupo: cab, de: [-0.6, 22.2, P.frente(cabE, 0, 22.6) - 0.3], ate: [0.6, 23.6, P.frente(cabE, 0, 22.6) + 0.6], cor: LARANJA, rot: [0, 0, 45], origem: [0, 22.9, P.frente(cabE, 0, 22.6)] });
    // Coque de cabelo laranja enrolado: discos listrados empilhados que se inclinam para o lado direito
    // da Meloetta e alargam no alto, com o rolo grosso do cabelo enrolado por fora.
    const listra = (x, y) => ((((y - 22.6) / 1.6) % 1 + 1) % 1 < 0.38 ? LARANJA_ESC : null);
    [[23.4, 0.2, 4.2, 3.9], [25.0, 1.0, 4.6, 4.1], [26.6, 1.8, 5.0, 4.2], [28.2, 2.6, 5.2, 4.2], [29.6, 3.2, 4.8, 3.9]].forEach(([y, x, rx, rz], i) =>
      elipsoide(m, { nome: 'coque_' + i, grupo: cab, centro: [x, y, 0.6], raios: [rx, 0.95, rz], camadas: 2, cor: LARANJA, cor_topo: i === 4 ? LARANJA_ESC : LARANJA, mundo: listra }));
    elipsoide(m, { nome: 'coque_rolo', grupo: cab, centro: [6.6, 27.6, 0.6], raios: [2.0, 3.0, 3.8], passo: 0.6, cor: LARANJA, mundo: (x, y, z) => ((((z + 4.4) / 1.6) % 1) < 0.38 ? LARANJA_ESC : null) });
    // Enfeite cinza (clave) no alto do lado direito: bola, duas orelhas em folha e o caracol pendendo na frente.
    const en = [3.0, 30.0, -2.0];
    elipsoide(m, { nome: 'enfeite', grupo: cab, centro: en, raios: [1.7, 1.7, 1.3], camadas: 4, cor: ESCURO });
    for (const s2 of [1, -1]) F.tuboC(m, { nome: 'enfeite_orelha_' + (s2 > 0 ? 'dir' : 'esq'), grupo: cab, pts: [[en[0] + s2 * 0.5, en[1] + 1.2, en[2], 1.2], [en[0] + s2 * 1.3, en[1] + 2.6, en[2] + 0.2, 2.8], [en[0] + s2 * 1.9, en[1] + 3.9, en[2] + 0.3, 2.8], [en[0] + s2 * 2.2, en[1] + 4.9, en[2] + 0.3, 1.4], [en[0] + s2 * 2.2, en[1] + 5.3, en[2] + 0.3, 0.4]], cor: ESCURO, esp: 0.4 });
    F.tuboC(m, { nome: 'enfeite_caracol', grupo: cab, pts: [[en[0] + 0.8, en[1] - 1.2, en[2] - 0.6, 0.6], [en[0] + 1.6, en[1] - 3.0, en[2] - 1.6, 0.55], [en[0] + 1.2, en[1] - 4.6, en[2] - 2.2, 0.5], [en[0] + 0.2, en[1] - 4.6, en[2] - 2.2, 0.5], [en[0] + 0.2, en[1] - 3.8, en[2] - 2.2, 0.45]], cor: ESCURO, esp: 1 });
  } else {
    // Enfeite em clave: duas orelhas no alto e caracol descendo pelo lado esquerdo.
    // (folhas arredondadas que afinam na ponta, não placas quadradas)
    for (const [s, k] of [[1, 'dir'], [-1, 'esq']]) F.tuboC(m, { nome: 'orelha_' + k, grupo: cab, pts: [[s * 0.9, 22.6, 0.2, 1.2], [s * 1.9, 24.6, 0.4, 2.4], [s * 2.7, 26.6, 0.6, 2.4], [s * 3.2, 28.2, 0.6, 1.4], [s * 3.3, 28.9, 0.6, 0.5]], cor: ESCURO, esp: 0.45 });
    cubo(m, { nome: 'nota_testa', grupo: cab, de: [-0.8, 22.4, P.frente(cabE, 0, 22.8) - 0.2], ate: [0.8, 23.6, P.frente(cabE, 0, 22.8) + 0.6], cor: TURQ, ruido: 0 });
    F.tubo(m, { nome: 'caracol', grupo: cab, pts: [[3.2, 21.6, 0.4, 0.8], [4.4, 19.6, 0.2, 0.7], [4.6, 17.6, -0.2, 0.6], [3.8, 16.6, -0.4, 0.5], [3.2, 17.4, -0.4, 0.5]], cor: ESCURO, esp: 1 });
    // Cabelo em pauta: faixa larga do alto da cabeça, por trás e pelo lado direito até o chão.
    const pauta = (p) => {
      for (const fx of [-0.2, 0.4, 0.6, 0.8]) p.linhaV(Math.round(p.w * fx), 0, p.h - 1, VERDE_LINHA);
      for (let y = 2; y < p.h; y += 9) P.elipse(p, p.w * (0.3 + 0.4 * ((y / 9) % 2)), y + 1.5, 1.6, 2.0, TURQ);
    };
    // touca de cabelo cobrindo o alto e o lado esquerdo da cabeça (de onde a mecha nasce)
    elipsoide(m, { nome: 'cabelo_touca', grupo: cab, centro: [-1.0, 21.0, 0.6], raios: [3.5, 3.4, 3.5], passo: 0.6, cor: VERDE,
      mundo: (x, y, z, face) => (face !== 'down' && Math.abs(x + 0.2) < 0.25 ? VERDE_LINHA : null) });
    // mecha larga e ondulada (em S para os lados e para trás), com espessura, até a altura dos pés
    const N = 9, pts = [];
    for (let i = 0; i <= N; i++) {
      const t = i / N, y = 22.4 - t * 21.0;
      const w = t < 0.15 ? 4.4 : (t > 0.9 ? 4.6 - (t - 0.9) * 26 : 4.4 + Math.sin(t * Math.PI) * 0.8);
      pts.push([-4.4 - Math.sin(t * Math.PI * 2.2) * 1.3 - t * 0.8, y, 2.2 + Math.sin(t * Math.PI * 2.2 + 1.2) * 1.4, Math.max(1.4, w)]);
    }
    F.tuboC(m, { nome: 'cabelo', grupo: cab, pts, cor: VERDE, esp: 0.42, escala: 3, pintar: pauta });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: pir ? 'deslizar' : 'pulo', passo: 20,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
  });
  return m;
}
module.exports = { montar };
