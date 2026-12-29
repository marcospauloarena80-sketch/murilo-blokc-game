'use strict';
// Arceus (#493) — quadrúpede equino branco de pescoço longo, ventre e listras cinza; roda/cruz dourada
// vertical em volta da cintura com quatro braços em forquilha e gemas verdes; cascos dourados pontudos e
// esporões brancos nas pernas; crina de espinhos na nuca; cabeça com focinho cinza, olhos verdes de
// pupila vermelha sobre máscara cinza-escura, ponta dourada no focinho, juba escura atrás do pescoço, duas pontas de orelha e a grande crista em arco que curva para
// trás; cauda branca longa com listra cinza. Referência: arte oficial #493 (só olhada).
//
// API estável (MODELOS-A reusa para as formas de Placa): montar({ tipo, nome }) — tipo ∈ PALETAS (18 tipos).
// Nas formas de tipo, o anel/cruz, os cascos, a faixa do rosto, os olhos e as listras/ventre assumem a
// paleta do tipo; o corpo branco fica igual.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

// anel = roda/cruz/cascos/faixa do rosto; anel_esc = sombra; joia = gemas da cruz; olho = íris;
// listra = ventre/crina/listras do corpo; faixa (opcional, padrão = listra) = faixa sob a crista e a cauda.
const PALETAS = {
  normal: { anel: '#d9b94e', anel_esc: '#a8862c', joia: '#3fa34d', olho: '#36a846', listra: '#8d8e98', faixa: '#5e5f6c' },
  fire: { anel: '#f4502a', anel_esc: '#b8301a', joia: '#ffd04a', olho: '#f4502a', listra: '#d0583a', faixa: '#a83a24' },
  water: { anel: '#3f8ef0', anel_esc: '#2662b8', joia: '#a8e0ff', olho: '#3f8ef0', listra: '#4f86c8' },
  grass: { anel: '#5cc04a', anel_esc: '#3a8a2e', joia: '#d8f070', olho: '#5cc04a', listra: '#5a9c4e' },
  electric: { anel: '#f6d23a', anel_esc: '#c09a18', joia: '#fff4a0', olho: '#f6d23a', listra: '#c8a83a' },
  ice: { anel: '#7ad8e6', anel_esc: '#48a6b8', joia: '#e0fbff', olho: '#7ad8e6', listra: '#80b8c8' },
  fighting: { anel: '#c0602e', anel_esc: '#8a3e1a', joia: '#f0a060', olho: '#c0602e', listra: '#a8603e' },
  poison: { anel: '#a64ec0', anel_esc: '#74308a', joia: '#e0a0f0', olho: '#a64ec0', listra: '#8e5aa0' },
  ground: { anel: '#bc7a3a', anel_esc: '#7e4c20', joia: '#f2d070', olho: '#c8843c', listra: '#9a7454', faixa: '#74502e' },
  flying: { anel: '#8eb8f0', anel_esc: '#5e88c4', joia: '#e6f0ff', olho: '#8eb8f0', listra: '#8ea4c8' },
  psychic: { anel: '#f2609a', anel_esc: '#b83a6c', joia: '#ffc0d8', olho: '#f2609a', listra: '#c86a90' },
  bug: { anel: '#a8c42a', anel_esc: '#76901a', joia: '#e6f27a', olho: '#a8c42a', listra: '#8ea040' },
  rock: { anel: '#8c7e62', anel_esc: '#5e5440', joia: '#e0d0a0', olho: '#a8904e', listra: '#867a64', faixa: '#5a5040' },
  ghost: { anel: '#6a4690', anel_esc: '#442c60', joia: '#c8a8e8', olho: '#9a70d0', listra: '#5e4a78', faixa: '#3e2c58' },
  dragon: { anel: '#3a52d8', anel_esc: '#22329a', joia: '#a8b8ff', olho: '#5a6ae0', listra: '#4c5aa8', faixa: '#2a3680' },
  dark: { anel: '#5a4a42', anel_esc: '#362a24', joia: '#a89080', olho: '#c8402e', listra: '#4e4a4c' },
  steel: { anel: '#a8acc0', anel_esc: '#767a8e', joia: '#e6e8f2', olho: '#8a90b0', listra: '#8e92a4' },
  fairy: { anel: '#f2a0c8', anel_esc: '#c06e98', joia: '#ffe0f0', olho: '#f08ec0', listra: '#d896b8' },
};

const BRANCO = '#efeff2';
const BRANCO_SOMBRA = '#d4d4dc';
const PRETO = '#22222a';
const PUPILA = '#d23a2a';

// Tubo paralelo a `pts` (plano YZ), deslocado em direção a `centro` por `frac` da espessura de cada ponto,
// um pouco mais estreito em X — vira a faixa colorida do lado de dentro de um arco (crista, cauda).
function faixaInterna(m, nome, g, pts, centro, frac, cor) {
  const out = pts.map((p, i) => {
    const a = pts[Math.max(0, i - 1)], b = pts[Math.min(pts.length - 1, i + 1)];
    let ty = b[1] - a[1], tz = b[2] - a[2]; const L = Math.hypot(ty, tz) || 1; ty /= L; tz /= L;
    let ny = -tz, nz = ty;
    if (ny * (centro[1] - p[1]) + nz * (centro[2] - p[2]) < 0) { ny = -ny; nz = -nz; }
    const d = p[3] * frac;
    return [p[0], p[1] + ny * d, p[2] + nz * d, p[3] * 0.82];
  });
  F.tubo(m, { nome, grupo: g, pts: out, esp: 0.75, cor });
}

function montar(o = {}) {
  const tipo = o.tipo || 'normal';
  const nome = o.nome || 'arceus';
  const C = PALETAS[tipo];
  if (!C) throw new Error('tipo sem paleta: ' + tipo);
  const faixa = C.faixa || C.listra;
  // máscara do rosto = cinza-escuro da arte (no tipo, puxa um pouco para a faixa do tipo)
  const mascara = C.mascara || P.mistura('#4a4b56', faixa, 0.35);
  const m = P.criar(nome, { semente: 493 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 2], 'raiz');
  grupo(m, 'cabeca', [0, 26, -10], 'corpo');
  grupo(m, 'cauda', [0, 15.5, 11], 'corpo');
  grupo(m, 'perna_fd', [3.2, 12, -4], 'corpo');
  grupo(m, 'perna_fe', [-3.2, 12, -4], 'corpo');
  grupo(m, 'perna_td', [3.2, 12, 8], 'corpo');
  grupo(m, 'perna_te', [-3.2, 12, 8], 'corpo');

  // Tronco: branco em cima, ventre na cor da listra.
  const ventre = (x, y) => (y < 13.0 ? C.listra : (y < 14.0 ? P.mistura(C.listra, BRANCO, 0.5) : null));
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 14.5, 2], raios: [5.8, 5.4, 10.0], passo: 1.0, cor: BRANCO, mundo: ventre });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 16, -5.6], raios: [5.0, 5.4, 4.6], passo: 1.0, cor: BRANCO, mundo: ventre });
  elipsoide(m, { nome: 'anca', grupo: 'corpo', centro: [0, 15.2, 8.8], raios: [5.4, 5.0, 4.8], passo: 1.0, cor: BRANCO, mundo: ventre });

  // Pescoço longo em arco de cisne: sai do peito para a frente, sobe e recua sob a cabeça (frente convexa),
  // afinando; mais fundo (Z) que largo (X), como na arte. Listra lateral na cor da listra.
  const ladoPesc = { east: { pintar: (p) => p.ret(Math.round(p.w * 0.6), 0, Math.round(p.w * 0.22), p.h, C.listra) }, west: { pintar: (p) => p.ret(Math.round(p.w * 0.18), 0, Math.round(p.w * 0.22), p.h, C.listra) } };
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', correto: true, pts: [[0, 16.6, -5.4, 5.6], [0, 19.2, -9.2, 4.6], [0, 22.2, -11.6, 3.9], [0, 24.8, -11.6, 3.5], [0, 26.8, -10.2, 3.4]], esp: 1.25, cor: BRANCO, escala: 2, faces: ladoPesc });
  // juba escura atrás do pescoço (faixa contínua com a da crista, como na arte)
  faixaInterna(m, 'juba', 'corpo', [[0, 17.4, -3.6, 4.6], [0, 20.0, -7.0, 4.0], [0, 22.8, -9.0, 3.5], [0, 25.4, -9.2, 3.2], [0, 27.6, -8.4, 3.0]], [0, 24.0, 6.0], 0.55, faixa);
  // garganta: volume branco que arredonda a curva da frente do pescoço
  elipsoide(m, { nome: 'garganta', grupo: 'corpo', centro: [0, 19.8, -9.6], raios: [2.2, 2.8, 2.0], passo: 1.0, cor: BRANCO });
  [[18.4, -4.6, 5.4], [21.0, -7.0, 4.8], [23.6, -8.4, 4.2], [26.0, -8.6, 3.4]].forEach(([y, z, c], i) => {
    F.ponta(m, { nome: 'crina_' + i, grupo: 'corpo', a: [0, y, z], b: [0, y - 1.2, z + c], r0: 2.0, r1: 0.4, n: 2, esp: 0.8, cor: i % 2 ? BRANCO : BRANCO_SOMBRA });
  });
  // Esporões no peito (dois dentes dos lados do peito).
  for (const s of [1, -1]) F.ponta(m, { nome: 'esporao_peito_' + (s > 0 ? 'd' : 'e'), grupo: 'corpo', a: [s * 3.6, 15.6, -8.6], b: [s * 4.8, 13.6, -11.6], r0: 1.4, r1: 0.3, n: 2, cor: BRANCO });

  // Cabeça: crânio branco, focinho cinza, faixa da cor do anel, olhos nas laterais.
  const lateral = (s) => (p) => {
    // olho perto da frente: na face east a frente (−Z) fica à direita; na west, à esquerda
    const fx = s > 0 ? 0.74 : 0.26;
    const cx = p.w * fx, cy = p.h * 0.42;
    // máscara escura da face (bochecha/lado do focinho), do olho para baixo, da frente até perto da nuca
    p.ret(s > 0 ? Math.round(p.w * 0.14) : 0, Math.round(p.h * 0.32), Math.round(p.w * 0.86), Math.round(p.h * 0.6), mascara);
    P.elipse(p, cx, cy, p.w * 0.16, p.h * 0.17, PRETO);
    P.elipse(p, cx, cy, p.w * 0.12, p.h * 0.13, C.olho);
    P.elipse(p, cx + (s > 0 ? 1 : -1), cy + 0.5, p.w * 0.05, p.h * 0.07, PUPILA);
    // dois sulcos claros na máscara (como as listras da arte)
    p.ret(s > 0 ? Math.round(p.w * 0.3) : Math.round(p.w * 0.1), Math.round(p.h * 0.66), Math.round(p.w * 0.6), 1, P.mistura(mascara, BRANCO, 0.35));
  };
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-2.5, 25.6, -14.0], ate: [2.5, 31.0, -8.4], cor: BRANCO, escala: 4,
    faces: { east: { pintar: lateral(1) }, west: { pintar: lateral(-1) }, north: { pintar: (p) => { p.ret(0, Math.round(p.h * 0.4), p.w, Math.round(p.h * 0.6), mascara); } } } });
  // Focinho afilado em cunha: queixo cinza que estreita até a ponta, ponte do nariz branca por cima,
  // linha da boca preta e faixa da cor do anel na base do focinho.
  const cinzaF = mascara;
  F.ponta(m, { nome: 'focinho', grupo: 'cabeca', correto: true, a: [0, 26.6, -13.4], b: [0, 25.6, -17.6], r0: 3.4, r1: 0.9, n: 3, esp: 0.75, cor: () => cinzaF,
    faces: { north: { pintar: (p) => p.ret(0, Math.round(p.h * 0.55), p.w, 1, PRETO) } } });
  F.ponta(m, { nome: 'nariz', grupo: 'cabeca', correto: true, a: [0, 28.4, -13.2], b: [0, 26.9, -17.0], r0: 3.0, r1: 0.7, n: 3, esp: 0.6, cor: (i) => (i ? BRANCO : C.anel) });
  cubo(m, { nome: 'testa', grupo: 'cabeca', de: [-2.0, 30.6, -13.4], ate: [2.0, 32.0, -8.8], cor: BRANCO });
  for (const s of [1, -1]) F.ponta(m, { nome: 'orelha_' + (s > 0 ? 'd' : 'e'), grupo: 'cabeca', a: [s * 1.7, 31.4, -11.4], b: [s * 2.4, 35.6, -10.4], r0: 1.4, r1: 0.25, n: 2, cor: BRANCO });
  // Crista: grande arco que sobe e curva para trás, com listra escura por baixo.
  const crista = [[0, 30.8, -10.4, 4.16], [0, 34.4, -10.2, 3.9], [0, 37.8, -8.8, 3.38], [0, 40.4, -6.0, 2.73], [0, 41.6, -2.2, 2.08], [0, 41.2, 1.8, 1.43], [0, 39.6, 5.0, 0.78], [0, 37.6, 6.8, 0.39]];
  F.tubo(m, { nome: 'crista', grupo: 'cabeca', pts: crista, esp: 0.7, cor: (i) => (i < 2 ? BRANCO_SOMBRA : BRANCO) });
  // Faixa da cor do tipo no lado de dentro (côncavo) do arco: tubo paralelo deslocado para o centro da
  // curva, que aparece como listra larga de perfil e por baixo.
  faixaInterna(m, 'crista_faixa', 'cabeca', crista.slice(1), [0, 34.0, -3.0], 0.42, faixa);
  // Roda/cruz vertical (plano XY) em volta da cintura, com braços em forquilha e gemas.
  const RC = [0, 14.5, 3.0], RR = 8.0;
  const anelPts = [];
  for (let i = 0; i <= 24; i++) { const a = i / 24 * Math.PI * 2; anelPts.push([RC[0] + RR * Math.cos(a), RC[1] + RR * Math.sin(a), RC[2], 1.3]); }
  F.tubo(m, { nome: 'anel', grupo: 'corpo', pts: anelPts, esp: 1.1, cor: (i) => (i % 2 ? C.anel : C.anel_esc), sobra: 0.35 });
  const gema = (p) => { p.preencher(C.joia); P.elipse(p, p.w * 0.35, p.h * 0.35, p.w * 0.18, p.h * 0.18, '#ffffff'); };
  [45, 135, 225, 315].forEach((g, k) => {
    const a = g * Math.PI / 180, ux = Math.cos(a), uy = Math.sin(a);
    const p0 = [RC[0] + ux * (RR - 1), RC[1] + uy * (RR - 1), RC[2]], p1 = [RC[0] + ux * (RR + 6.4), RC[1] + uy * (RR + 6.4), RC[2]];
    F.ponta(m, { nome: 'braco_cruz_' + k, grupo: 'corpo', a: p0, b: p1, r0: 1.9, r1: 0.7, n: 2, esp: 0.8, cor: C.anel });
    // forquilha: dois dentes perpendiculares perto da ponta
    const q = [RC[0] + ux * (RR + 3.6), RC[1] + uy * (RR + 3.6), RC[2]];
    for (const s of [1, -1]) F.ponta(m, { nome: `dente_cruz_${k}_${s > 0 ? 'a' : 'b'}`, grupo: 'corpo', a: q, b: [q[0] + (-uy * s + ux * 0.6) * 2.8, q[1] + (ux * s + uy * 0.6) * 2.8, q[2]], r0: 0.9, r1: 0.3, n: 1, esp: 0.8, cor: C.anel_esc });
    // gema no braço (placa fina virada para frente e para trás)
    const gc = [RC[0] + ux * (RR + 1.6), RC[1] + uy * (RR + 1.6), RC[2]];
    cubo(m, { nome: 'gema_' + k, grupo: 'corpo', de: [gc[0] - 0.8, gc[1] - 0.8, gc[2] - 0.75], ate: [gc[0] + 0.8, gc[1] + 0.8, gc[2] + 0.75], cor: C.joia, escala: 4, semBorda: true,
      rot: [0, 0, g], origem: gc, faces: { north: { pintar: gema }, south: { pintar: gema } } });
  });

  // Pernas: coxa branca, canela fina, casco dourado pontudo, esporão branco atrás da canela.
  const perna = (g, x, z, tras) => {
    const s = x > 0 ? 1 : -1;
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 9.6, z], raios: [2.3, 3.2, 2.7], camadas: 4, cor: BRANCO, cor_topo: BRANCO });
    F.tubo(m, { nome: g + '_canela', grupo: g, pts: [[x, 8, z + (tras ? 0.6 : -0.4), 2.2], [x, 5.4, z + (tras ? 1.0 : 0.2), 1.8], [x, 3.2, z, 1.7]], esp: 1, cor: BRANCO });
    F.ponta(m, { nome: g + '_casco', grupo: g, a: [x, 3.6, z], b: [x, 0, z - 0.6], r0: 2.1, r1: 0.35, n: 2, esp: 1, cor: (i) => (i ? C.anel : C.anel_esc) });
    F.ponta(m, { nome: g + '_esporao', grupo: g, a: [x, 6.4, z + 1.0], b: [x + s * 0.3, 5.0, z + 3.4], r0: 1.1, r1: 0.25, n: 1, cor: BRANCO_SOMBRA });
    F.ponta(m, { nome: g + '_ponta_coxa', grupo: g, a: [x, 9.0, z + 1.8], b: [x, 7.6, z + 4.0], r0: 1.2, r1: 0.3, n: 1, cor: BRANCO });
  };
  perna('perna_fd', 3.4, -4.6, false); perna('perna_fe', -3.4, -4.6, false);
  perna('perna_td', 3.4, 8.8, true); perna('perna_te', -3.4, 8.8, true);

  // Cauda longa curva, com faixa da cor do tipo por baixo (lado de dentro da curva).
  const cauda = [[0, 16.0, 12.4, 2.8], [0, 18.2, 16.0, 2.4], [0, 18.6, 19.8, 2.0], [0, 17.2, 23.2, 1.3], [0, 15.0, 25.4, 0.5]];
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', pts: cauda, esp: 0.8, cor: BRANCO });
  faixaInterna(m, 'cauda_faixa', 'cauda', cauda, [0, 12.0, 19.0], 0.45, faixa);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]], andar: 'pernas', passo: 22,
  });
  return m;
}
module.exports = { montar, PALETAS };
