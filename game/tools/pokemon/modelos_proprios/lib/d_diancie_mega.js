'use strict';
// Geometria própria da Mega Diancie (#719 Mega), frente MODELOS-D. Não usa a geometria de diancie.js.
// Traços (arte oficial + render HOME, só olhados): cabeça pequena cinza-arroxeada com olhos vermelhos e
// lobos laterais; diamante rosa grande lapidado no alto (tiara), com dois cristais pequenos dos lados; tronco branco com o
// losango rosa no peito e dois crescentes amarelos sob os braços; bracinhos cinza; "capa" branca em sino
// com babado; cinta dourada com dentes; saia ENORME e longa de painéis de cristal rosa facetados — a fileira de cima
// abre para fora e desce (a parte mais larga do corpo), a de baixo desce em cone invertido até perto do chão;
// véu branco translúcido por dentro da saia; dois véus brancos largos e ondulados que saem da tiara, abrem
// para os lados e caem em S até perto do chão; diamantinhos presos nas pontas de baixo dos cristais. Flutua.
const P = require('./proprio');
const A = require('./a4_formas');
const { cubo, grupo, elipsoide } = P;

const CINZA = '#8a8cae';
const CINZA_CLARO = '#a6a8c8';
const ROSA = '#ffc4dc';
const ROSA_MED = '#f8a8c8';
const ROSA_ESC = '#ea86b0';
const ROSA_BRILHO = '#fff0f6';
const BRANCO = '#ffffff';
const BRANCO_SOMBRA = '#eceaf4';
const VEU = '#fff2f8';
const OURO = '#f4dc84';
const OURO_ESC = '#d8b858';
const VERMELHO = '#e02c30';

const lapidado = (x, y) => (Math.abs(((x + y) * 1.2) % 2) < 0.22 || Math.abs(((x - y) * 1.2) % 2) < 0.22 ? ROSA_ESC : null);

function montar() {
  const m = P.criar('diancie_mega', { semente: 7192 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 20.2, 0], 'corpo');
  grupo(m, 'braco_dir', [1.8, 18.4, 0], 'corpo');
  grupo(m, 'braco_esq', [-1.8, 18.4, 0], 'corpo');

  // ---------- Saia de cristais ----------
  // Lâminas LARGAS e chatas de cristal facetado (não tubos): cada lâmina alarga um pouco e afina numa ponta
  // de diamante embaixo, com aresta central clara, metades em dois tons de rosa e contorno escuro. Ficam
  // viradas para fora, em volta da cinta: a fileira de cima abre bem (sino largo), a de baixo desce em cone.
  const lamina = (nome, a, R0, y0, H, W, incl, k) => {
    const dentro = (x, y) => { const t = -y / H; if (t < 0 || t > 1) return false; const w = W * (t < 0.3 ? 0.8 + t * 0.67 : (1 - t) / 0.7); return Math.abs(x) < w; };
    const cores = (x, y, z, face) => {
      if (face !== 'north' && face !== 'south') return ROSA_ESC;
      const t = -y / H, w = W * (t < 0.3 ? 0.8 + t * 0.67 : (1 - t) / 0.7);
      if (Math.abs(x) > w - 0.35) return ROSA_ESC;
      if (Math.abs(x) < 0.3) return ROSA_BRILHO;
      if (t < 0.12) return '#ffe2ee';
      return (x < 0) === (k % 2 === 0) ? ROSA : ROSA_MED;
    };
    A.placa(m, { nome, grupo: 'corpo', base: [Math.sin(a) * R0, y0, -Math.cos(a) * R0], rot: [incl, -a * 180 / Math.PI, 0], s: 1, esp: 0.6, h: 0.45, passo: 0.25,
      ext: [-W - 0.3, W + 0.3, -H, 0.01], cor: ROSA, escala: 2, dentro, cores });
  };
  for (let i = 0; i < 10; i++) lamina('saia_alta_' + i, (i + 0.5) * Math.PI / 5, 4.2, 13.4, 9.6 + (i % 2) * 1.2, 3.4, 40, i);
  for (let i = 0; i < 10; i++) lamina('saia_baixa_' + i, i * Math.PI / 5, 2.8, 11.6, 9.8 + (i % 2) * 0.8, 2.6, 15, i + 1);
  // Diamantinhos flutuando em anel abaixo da saia (bipirâmides rosa-claro soltas, como na arte; presas ao
  // grupo do corpo, acompanham a animação).
  // Cada diamantinho = duas plaquinhas quadradas giradas 45° (uma de frente, outra de lado): lê como
  // losango de qualquer ângulo.
  const pendente = (nome, x, y, z, t) => {
    const q = 0.75 * t, e = 0.22 * t;
    const pint = (p) => { p.preencher(ROSA); P.linha(p, 0, 0, p.w - 1, p.h - 1, ROSA_BRILHO); P.linha(p, 0, p.h - 1, p.w - 1, 0, ROSA_ESC); };
    cubo(m, { nome: nome + '_a', grupo: 'corpo', de: [x - q, y - q, z - e], ate: [x + q, y + q, z + e], cor: ROSA, rot: [0, 0, 45], origem: [x, y, z], escala: 4, faces: { north: { pintar: pint }, south: { pintar: pint } } });
    cubo(m, { nome: nome + '_b', grupo: 'corpo', de: [x - e, y - q, z - q], ate: [x + e, y + q, z + q], cor: ROSA_MED, rot: [45, 0, 0], origem: [x, y, z], escala: 4, faces: { east: { pintar: pint }, west: { pintar: pint } } });
  };
  for (let i = 0; i < 10; i++) {
    const a = (i + 0.25) * Math.PI / 5, R = 6.0 + (i % 2) * 2.4;
    pendente('pendente_' + i, Math.sin(a) * R, 2.4 + (i % 3) * 0.9, -Math.cos(a) * R * 0.9, 1.1);
  }
  // Miolo rosa e véu branco translúcido por dentro da saia.
  elipsoide(m, { nome: 'miolo', grupo: 'corpo', centro: [0, 9.6, 0], raios: [3.4, 3.2, 3.0], passo: 0.9, cor: ROSA_MED, cor_topo: ROSA });
  elipsoide(m, { nome: 'veu_interno', grupo: 'corpo', centro: [0, 11.4, 0], raios: [6.2, 2.0, 5.2], passo: 0.7, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  // ---------- Cinta dourada com dentes ----------
  elipsoide(m, { nome: 'cinta', grupo: 'corpo', centro: [0, 13.6, 0], raios: [4.2, 0.8, 3.6], camadas: 2, cor: OURO_ESC, cor_topo: OURO });
  for (let i = 0; i < 10; i++) {
    const a = i * Math.PI / 5, x = Math.sin(a), z = -Math.cos(a);
    A.ponta(m, { nome: 'dente_ouro_' + i, grupo: 'corpo', a: [x * 4.2, 13.4, z * 3.6], b: [x * 4.8, 11.6, z * 4.2], r0: 1.2, r1: 0.2, n: 1, esp: 0.5, cor: OURO });
  }

  // ---------- Capa branca em sino com babado ----------
  elipsoide(m, { nome: 'capa', grupo: 'corpo', centro: [0, 15.4, 0], raios: [5.8, 1.8, 5.0], passo: 0.6, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  for (let i = 0; i < 10; i++) {
    const a = i * Math.PI / 5 + 0.31, x = Math.sin(a), z = -Math.cos(a);
    elipsoide(m, { nome: 'babado_' + i, grupo: 'corpo', centro: [x * 5.4, 14.6, z * 4.6], raios: [1.6, 0.9, 1.6], camadas: 2, cor: BRANCO });
  }

  // ---------- Tronco ----------
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 18.0, 0], raios: [1.8, 1.9, 1.5], passo: 0.6, cor: BRANCO });
  cubo(m, { nome: 'gema_peito', grupo: 'corpo', de: [-0.8, 16.6, -1.9], ate: [0.8, 19.0, -1.2], cor: ROSA, escala: 6, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    p.preencher(BRANCO); P.losango(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, ROSA_ESC); P.losango(p, p.w / 2, p.h * 0.45, p.w * 0.3, p.h * 0.3, ROSA); } } } });
  // Crescentes amarelos sob os braços (pontas para cima).
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    A.tubo(m, { nome: 'crescente_' + l, grupo: 'corpo', pts: [[s * 1.0, 18.6, -1.3, 0.5], [s * 1.5, 17.0, -1.5, 1.1], [s * 2.6, 16.6, -1.2, 1.1], [s * 3.2, 17.8, -0.8, 0.5]], esp: 0.8, cor: OURO, escala: 3 });
  }

  // ---------- Braços ----------
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    A.tubo(m, { nome: g, grupo: g, pts: [[s * 1.6, 18.6, 0, 0.9], [s * 3.6, 18.0, -0.2, 0.7], [s * 5.2, 17.0, -0.4, 0.6]], esp: 1, cor: CINZA_CLARO });
    cubo(m, { nome: g + '_mao', grupo: g, de: [s * 5.4 - 0.5, 16.4, -0.9], ate: [s * 5.4 + 0.5, 17.4, 0.1], cor: CINZA });
  }

  // ---------- Cabeça ----------
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 21.6, 0], raios: [2.2, 1.9, 1.9], passo: 0.5, cor: CINZA, cor_topo: CINZA_CLARO });
  for (const s of [1, -1]) {
    elipsoide(m, { nome: 'lobo_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', centro: [s * 2.5, 22.0, 0.3], raios: [1.0, 1.2, 0.9], camadas: 3, cor: CINZA });
    const x = s * 0.9, y = 21.8, z = P.frente(cab, x, y) + 0.1;
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [x - 0.75, y - 0.85, z - 0.3], ate: [x + 0.75, y + 0.85, z + 0.8], cor: CINZA, escala: 10, ruido: 0, semBorda: true,
      rot: [0, -15 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, '#f4f0f0'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.38, p.h * 0.42, VERMELHO);
        P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.14, p.h * 0.16, '#7a1018'); P.elipse(p, p.w * 0.4, p.h * 0.33, p.w * 0.12, p.h * 0.12, '#ffffff');
      } } } });
  }
  const zb = P.frente(cab, 0, 20.5);
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-0.4, 20.2, zb - 0.2], ate: [0.4, 20.7, zb + 0.4], cor: '#9a2830', ruido: 0 });

  // ---------- Tiara de diamante ----------
  // Diamante rosa grande em lapidação brilhante, de frente (mesa voltada para a frente, como na arte):
  // disco quase redondo levemente em coração, com mesa clara no centro, 8 facetas em estrela alternando
  // claro/escuro e aro escuro; atrás, o pavilhão em cone curto dá volume de lado.
  const GC = [0, 25.8, -0.6], GR = 3.9;
  const dentroGema = (x, y) => Math.hypot(x, y * 1.05) < GR;
  const corGema = (x, y, z, face) => {
    if (face !== 'north') return face === 'up' ? ROSA_BRILHO : ROSA_MED;
    const r = Math.hypot(x, y), ang = Math.atan2(y, x), setor = Math.floor(((ang + Math.PI) / (Math.PI / 4)) + 0.5) % 8;
    if (r > GR - 0.45) return ROSA_ESC;
    if (Math.abs(Math.abs(x) - Math.abs(y)) < 0.18 || Math.abs(x) < 0.12 || Math.abs(y) < 0.12) return r < 1.3 ? ROSA : ROSA_MED;
    if (r < 1.3) return '#ffffff';
    return setor % 2 ? ROSA_BRILHO : ROSA;
  };
  A.placa(m, { nome: 'tiara_disco', grupo: 'cabeca', base: [GC[0], GC[1], GC[2]], s: 1, esp: 1.4, h: 0.4, passo: 0.2, ext: [-GR, GR, -GR, GR], cor: ROSA, escala: 3,
    dentro: dentroGema, cores: (x, y, z, face) => corGema(x, y, z, face) });
  A.placa(m, { nome: 'tiara_mesa', grupo: 'cabeca', base: [GC[0], GC[1], GC[2] - 0.9], s: 1, esp: 0.5, h: 0.3, passo: 0.15, ext: [-1.7, 1.7, -1.7, 1.7], cor: '#fff6fa', escala: 3,
    dentro: (x, y) => Math.abs(x) + Math.abs(y) * 0.41 < 1.7 && Math.abs(y) + Math.abs(x) * 0.41 < 1.7, cores: (x, y, z, face) => (face === 'north' ? (Math.abs(x) + Math.abs(y) > 1.6 ? ROSA_MED : '#fff6fa') : ROSA) });
  elipsoide(m, { nome: 'tiara_pavilhao', grupo: 'cabeca', centro: [0, 25.6, 0.6], raios: [2.6, 2.6, 1.3], passo: 0.6, cor: ROSA_MED, cor_topo: ROSA });
  cubo(m, { nome: 'tiara_brilho', grupo: 'cabeca', de: [-1.0, 26.0, -1.95], ate: [-0.3, 26.9, -1.8], cor: '#ffffff', ruido: 0 });
  for (const s of [1, -1]) A.ponta(m, { nome: 'tiara_lado_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 2.6, 23.4, -0.2], b: [s * 4.4, 24.6, -0.2], r0: 1.6, r1: 0.4, n: 2, esp: 0.8, cor: ROSA_MED });
  cubo(m, { nome: 'tiara_joia', grupo: 'cabeca', de: [-0.5, 23.0, -2.4], ate: [0.5, 24.2, -1.8], cor: ROSA_BRILHO, rot: [0, 0, 45], origem: [0, 23.6, -2.1] });

  // ---------- Véus brancos ----------
  // Fitas largas e onduladas, desenhadas de frente (plano XY, atrás do corpo): saem da tiara, abrem para os
  // lados e caem em S até perto do chão.
  const cv = (y) => (y > 18 ? 3.0 + (24.4 - y) / 6.4 * 5.4 : 8.4 + 1.4 * Math.sin((18 - y) * 0.45));
  const lv = (y) => (y > 18 ? 0.8 + (24.4 - y) * 0.2 : 2.1 - Math.max(0, 4 - y) * 0.2);
  for (const s of [1, -1]) {
    A.placa(m, { nome: 'veu_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', base: [0, 0, 1.6], rot: [0, -34, 0], s, esp: 0.22, h: 0.5, passo: 0.2, ext: [0, 13, 0.6, 24.4], cor: VEU, escala: 2,
      cores: (x, y) => (Math.abs(x - cv(y)) > lv(y) - 0.4 ? '#f6dcea' : null),
      dentro: (x, y) => Math.abs(x - cv(y)) < lv(y) });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
