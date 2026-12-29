'use strict';
// Diancie (#719) — princesa de joia: cabeça cinza-arroxeada com olhos vermelhos, lobos laterais e um grande
// diamante rosa lapidado no alto, com leque de cristais rosa pontudos atrás; gola de crescentes amarelos;
// vestido branco bufante com o losango rosa no peito; bracinhos brancos de mãos cinza; base de rocha
// cinza-rosada com um cristal saindo de lado. Referência: arte oficial #719 (só olhada).
// montar({ mega: true }) = Mega Diancie (ver diancie_mega.js): tiara de diamante, saia gigante de
// cristais rosa em cone invertido, véus brancos que caem dos lados, cristais flutuando; sem rocha.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A4 = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const CINZA = '#8a8cae';
const CINZA_CLARO = '#a6a8c8';
const ROSA = '#f4c2d4';
const ROSA_ESC = '#de94b2';
const ROSA_BRILHO = '#fde4ee';
const BRANCO = '#f7f6fa';
const BRANCO_SOMBRA = '#d9d6e4';
const AMARELO = '#efe09a';
const ROCHA = '#8e8aa2';
const ROCHA_ROSA = '#bd9cb2';
const VERMELHO = '#d8302c';
const VEU = '#eceef4';

// Faces lapidadas: linhas diagonais escuras sobre o rosa.
const lapidado = (x, y, z) => (Math.abs(((x + y) * 1.1) % 2) < 0.18 || Math.abs(((x - y) * 1.1) % 2) < 0.18 ? ROSA_ESC : null);

function montar(o = {}) {
  const mega = !!o.mega;
  const m = P.criar(mega ? 'diancie_mega' : 'diancie', { semente: mega ? 7192 : 719 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 10, 0], 'raiz');
  grupo(m, 'cabeca', [0, 16.4, 0], 'corpo');
  grupo(m, 'braco_dir', [2.2, 14.6, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.2, 14.6, 0], 'corpo');

  if (mega) {
    // Saia de cristais em cone invertido + miolo cinza-claro.
    elipsoide(m, { nome: 'miolo', grupo: 'corpo', centro: [0, 7.4, 0], raios: [3.6, 3.6, 3.6], passo: 0.9, cor: ROSA_ESC, cor_topo: ROSA });
    for (let i = 0; i < 12; i++) {
      const a = i * Math.PI / 6, x = Math.sin(a), z = -Math.cos(a), r1 = 3.0 + (i % 2) * 1.4;
      F.ponta(m, { nome: 'saia_cristal_' + i, grupo: 'corpo', a: [x * 4.6, 11.0, z * 4.6], b: [x * r1, 1.2 + (i % 3) * 0.8, z * r1], r0: 5.6, r1: 1.0, n: 2, cor: i % 2 ? ROSA : ROSA_ESC, esp: 0.35 });
    }
    F.ponta(m, { nome: 'saia_cristal_centro', grupo: 'corpo', a: [0, 6, 0], b: [0, 1.0, 0], r0: 2.6, r1: 0.3, n: 2, cor: ROSA });
    // Cristais flutuando embaixo.
    [[-6.6, 2.4, -1], [6.8, 2.8, -0.6], [-4.6, 1.4, -3], [4.2, 1.6, -3.2], [0, 1.2, -5.4], [-8.4, 4.4, 1], [8.6, 4.6, 1]].forEach(([x, y, z], i) =>
      cubo(m, { nome: 'cristal_solto_' + i, grupo: 'raiz', de: [x - 0.5, y - 0.9, z - 0.5], ate: [x + 0.5, y + 0.9, z + 0.5], cor: ROSA, rot: [0, 45, 0], origem: [x, y, z] }));
    // Babado branco da saia e crescentes amarelos.
    elipsoide(m, { nome: 'saia_branca', grupo: 'corpo', centro: [0, 12.0, 0], raios: [5.8, 1.4, 5.2], passo: 0.5, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
    for (let i = 0; i < 8; i++) {
      const a = i * Math.PI / 4 + 0.39, x = Math.sin(a), z = -Math.cos(a);
      elipsoide(m, { nome: 'babado_' + i, grupo: 'corpo', centro: [x * 5.4, 11.4, z * 4.8], raios: [1.6, 0.9, 1.6], camadas: 2, cor: BRANCO });
    }
    for (const s of [1, -1]) cubo(m, { nome: 'crescente_quadril_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', de: [s * 2.6 - 1.0, 9.8, -4.8], ate: [s * 2.6 + 1.0, 11.6, -3.8], cor: AMARELO });
  } else {
    // Base de rocha irregular com manchas rosadas e um cristal de lado.
    const manchas = (x, y, z) => (Math.sin(x * 0.9 + z * 0.6) + Math.sin(y * 0.7) > 1.1 ? ROCHA_ROSA : null);
    // Rocha larga e irregular (mais larga que o vestido), em blocos sobrepostos: corpo principal, um calombo
    // baixo à esquerda, um alto à direita e um calombo saliente na frente; manchas rosadas.
    elipsoide(m, { nome: 'rocha', grupo: 'corpo', centro: [0.4, 4.4, 0.4], raios: [5.6, 4.8, 4.6], chao: 0, passo: 0.8, cor: ROCHA, cor_topo: '#a6a2b8', mundo: manchas, redondo: true });
    elipsoide(m, { nome: 'rocha_b', grupo: 'corpo', centro: [-3.4, 2.6, 0.8], raios: [3.6, 2.8, 3.6], chao: 0, passo: 0.8, cor: ROCHA, mundo: manchas });
    elipsoide(m, { nome: 'rocha_c', grupo: 'corpo', centro: [3.0, 6.6, -0.2], raios: [3.2, 3.0, 3.4], passo: 0.8, cor: ROCHA, cor_topo: '#a6a2b8', mundo: manchas });
    elipsoide(m, { nome: 'rocha_lasca', grupo: 'corpo', centro: [-1.2, 3.2, -3.6], raios: [2.6, 2.2, 1.8], chao: 0, passo: 0.8, cor: '#9a95ab', mundo: manchas });
    F.ponta(m, { nome: 'cristal_rocha', grupo: 'corpo', a: [4.6, 4.0, -0.4], b: [6.6, 2.4, -0.8], r0: 2.4, r1: 0.6, n: 2, cor: ROSA, esp: 0.9 });
    // Vestido branco bufante.
    elipsoide(m, { nome: 'vestido', grupo: 'corpo', centro: [0, 11.4, 0], raios: [4.2, 2.2, 3.6], passo: 0.6, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
    for (let i = 0; i < 5; i++) {
      const a = (i - 2) * 0.55, x = Math.sin(a), z = -Math.cos(a);
      elipsoide(m, { nome: 'babado_' + i, grupo: 'corpo', centro: [x * 3.6, 10.0, z * 3.0], raios: [1.5, 1.1, 1.3], camadas: 2, cor: BRANCO });
    }
  }
  // Tronco branco com losango rosa no peito.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 14.0, 0], raios: [2.4, 2.0, 2.0], passo: 0.7, cor: BRANCO });
  cubo(m, { nome: 'gema_peito', grupo: 'corpo', de: [-0.8, 12.8, -2.4], ate: [0.8, 15.2, -1.6], cor: ROSA, escala: 4, faces: { north: { pintar: (p) => {
    p.preencher(BRANCO); P.losango(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, ROSA_ESC); P.losango(p, p.w / 2, p.h * 0.45, p.w * 0.28, p.h * 0.3, ROSA); } } } });
  for (const s of [1, -1]) cubo(m, { nome: 'gola_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', de: [s * 1.6 - 1.0, 15.0, -1.8], ate: [s * 1.6 + 1.0, 16.4, 0.6], cor: AMARELO, rot: [0, 0, s * 20], origem: [s * 1.6, 15.6, -0.6] });

  // Bracinhos: manga branca curta que alarga em sino (como na arte) e mãozinha cinza de três pontas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    A4.tubo(m, { nome: 'braco_' + g, grupo: g, pts: [[s * 2.0, 14.8, 0, 1.4], [s * 3.6, 14.4, -0.2, 1.8], [s * 5.0, 13.8, -0.3, 2.6]], cor: (i) => (i ? BRANCO : BRANCO_SOMBRA), esp: 0.55, escala: 3 });
    cubo(m, { nome: 'mao_' + g, grupo: g, de: [s * 5.9 - 0.7, 13.0, -0.9], ate: [s * 5.9 + 0.7, 14.2, 0.3], cor: CINZA, rot: [0, 0, -s * 15], origem: [s * 5.9, 13.6, -0.3] });
    for (const [dy, k] of [[0.5, 0], [-0.4, 1]]) A4.ponta(m, { nome: `dedo_${g}_${k}`, grupo: g, a: [s * 6.4, 13.6 + dy, -0.3], b: [s * 7.3, 13.9 + dy * 1.8, -0.3], r0: 0.55, r1: 0.25, n: 1, esp: 1, cor: CINZA });
  }

  // Cabeça cinza com lobos, olhos vermelhos e boquinha.
  const cab = 'cabeca';
  const cabE = elipsoide(m, { nome: 'cabeca', grupo: cab, centro: [0, 18.8, 0], raios: [3.0, 2.6, 2.6], passo: 0.6, cor: CINZA, cor_topo: CINZA_CLARO });
  for (const s of [1, -1]) {
    elipsoide(m, { nome: 'lobo_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, centro: [s * 3.3, 19.4, 0.4], raios: [1.4, 1.6, 1.2], camadas: 4, cor: CINZA });
    const x = s * 1.2, y = 19.0, z = P.frente(cabE, x, y) + 0.1;
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, de: [x - 0.9, y - 1.0, z - 0.3], ate: [x + 0.9, y + 1.0, z + 1.0], cor: CINZA, escala: 8, ruido: 0, semBorda: true,
      rot: [0, -15 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, '#f4f0f0'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.36, p.h * 0.4, VERMELHO); P.elipse(p, p.w * 0.42, p.h * 0.35, p.w * 0.12, p.h * 0.12, '#ffffff');
      } } } });
  }
  const zb = P.frente(cabE, 0, 17.4);
  cubo(m, { nome: 'boca', grupo: cab, de: [-0.6, 17.0, zb - 0.2], ate: [0.6, 17.8, zb + 0.5], cor: '#9a2830', ruido: 0 });
  cubo(m, { nome: 'nariz', grupo: cab, de: [-0.35, 18.2, zb - 0.6], ate: [0.35, 18.8, zb + 0.3], cor: AMARELO, rot: [0, 45, 0], origem: [0, 18.5, zb - 0.1] });

  // Diamante no alto (grande na forma normal, tiara na Mega).
  const dg = mega ? 2.6 : 3.2;
  if (mega) elipsoide(m, { nome: 'diamante', grupo: cab, centro: [0, 21.4 + dg * 0.8, -0.4], raios: [dg, dg, dg * 0.6], passo: 0.6, cor: ROSA, cor_topo: ROSA_BRILHO, mundo: lapidado });
  else {
    // Lapidação brilhante de frente: disco redondo com mesa clara, 8 facetas em estrela e aro escuro;
    // pavilhão curto atrás para dar volume de lado.
    const GR = 4.3, GY = 24.0;
    const corGema = (x, y, z, face) => {
      if (face !== 'north') return face === 'up' ? ROSA_BRILHO : ROSA;
      const r = Math.hypot(x, y), setor = Math.floor((Math.atan2(y, x) + Math.PI) / (Math.PI / 4) + 0.5) % 8;
      if (r > GR - 0.45) return ROSA_ESC;
      if (r < 1.7) return Math.abs(Math.abs(x) - Math.abs(y)) < 0.18 ? ROSA : '#ffffff';
      if (Math.abs(Math.abs(x) - Math.abs(y)) < 0.18 || Math.abs(x) < 0.14 || Math.abs(y) < 0.14) return ROSA;
      return setor % 2 ? ROSA_BRILHO : '#fff6fa';
    };
    A4.placa(m, { nome: 'diamante', grupo: cab, base: [0, GY, -0.6], s: 1, esp: 1.0, h: 0.4, passo: 0.2, ext: [-GR, GR, -GR, GR], cor: ROSA, escala: 3,
      dentro: (x, y) => Math.hypot(x, y) < GR, cores: corGema });
    // Coroa da gema saliente para a frente em degraus (girdle → coroa → mesa): de lado lê como gema lapidada.
    [[3.3, -1.5, ROSA_BRILHO], [2.3, -2.2, '#fff6fa']].forEach(([r, z, c], k) => A4.placa(m, { nome: 'diamante_coroa_' + k, grupo: cab, base: [0, GY, z], s: 1, esp: 0.7, h: 0.35, passo: 0.2, ext: [-r, r, -r, r], cor: c, escala: 3,
      dentro: (x, y) => Math.abs(x) + Math.abs(y) * 0.41 < r * 1.08 && Math.abs(y) + Math.abs(x) * 0.41 < r * 1.08,
      cores: (x, y, zz, face) => { if (face !== 'north') return ROSA; const d = Math.max(Math.abs(x) + Math.abs(y) * 0.41, Math.abs(y) + Math.abs(x) * 0.41); return d > r * 0.98 ? ROSA : (k === 0 && (Math.abs(Math.abs(x) - Math.abs(y)) < 0.2) ? ROSA : c); } }));
    elipsoide(m, { nome: 'diamante_pavilhao', grupo: cab, centro: [0, GY, 0.4], raios: [3.3, 3.3, 1.4], passo: 0.6, cor: ROSA_ESC, cor_topo: ROSA });
  }
  if (mega) {
    for (const s of [1, -1]) F.ponta(m, { nome: 'tiara_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, a: [s * 2.2, 21.4, -0.2], b: [s * 4.4, 24.0, 0.2], r0: 1.4, r1: 0.25, n: 2, cor: ROSA_ESC });
    // Véus brancos caindo dos lados até perto do chão.
    for (const s of [1, -1]) F.tubo(m, { nome: 'veu_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', pts: [[s * 2.4, 20.4, 1.4, 1.4], [s * 4.4, 19.2, 1.7, 1.8], [s * 6.4, 17.2, 2.0, 2.2], [s * 8.0, 14.6, 2.1, 2.4], [s * 9.2, 11.6, 2.2, 2.6], [s * 10.0, 8.4, 2.1, 2.6], [s * 10.3, 5.2, 2.0, 2.6], [s * 10.0, 2.4, 1.8, 2.4], [s * 9.4, 1.4, 1.6, 2.0]],
      cor: '#f6f7fa', esp: 0.25, ruido: 0, sobra: 0.6 });
  } else {
    // Cristais rosa (prismas pontudos facetados): dois sobem em V por trás do diamante e dois grandes
    // descem dos ombros para os lados até a altura da rocha, cada um com um cristal menor na frente.
    // Saem um pouco para trás (+Z), então aparecem de lado também.
    // Lâminas LARGAS e chatas de cristal (prisma pontudo visto de frente): aresta central clara, metade de
    // cima rosa-claro e de baixo rosa-médio, contorno escuro, ponta de diamante. Abertas como asas: duas
    // sobem em V por trás do diamante e duas grandes descem dos ombros para os lados. Giradas ~28° em Y
    // para trás, aparecem largas também de lado.
    const lamina = (nome, g, base, ang, L, W, ry) => {
      const larg = (x) => (x < 0 ? 0 : (x < L * 0.6 ? W * (0.75 + 0.25 * x / (L * 0.6)) : W * (L - x) / (L * 0.4)));
      for (const s of [1, -1]) A4.placa(m, { nome: nome + (s > 0 ? '_dir' : '_esq'), grupo: g, base: [s * base[0], base[1], base[2]], rot: [0, ry, ang], s, esp: 0.7, h: 0.35, passo: 0.25,
        ext: [0, L, -W - 0.2, W + 0.2], cor: ROSA, escala: 2, dentro: (x, y) => Math.abs(y) < larg(x),
        cores: (x, y, z, face) => {
          if (face !== 'north' && face !== 'south') return ROSA_ESC;
          if (Math.abs(y) > larg(x) - 0.35) return ROSA_ESC;
          if (Math.abs(y) < 0.3) return '#ffffff';
          return y > 0 ? ROSA_BRILHO : ROSA;
        } });
    };
    lamina('cristal_alto', cab, [1.6, 24.2, 1.8], 62, 8.4, 2.0, -24);
    lamina('cristal_alto_b', cab, [2.0, 23.4, 1.4], 30, 7.6, 1.9, -30);
    lamina('cristal_alto_c', cab, [2.2, 22.6, 1.0], 8, 6.2, 1.6, -34);
    lamina('cristal_ombro', 'corpo', [2.2, 15.6, 1.4], -22, 14.0, 3.6, -8);
    lamina('cristal_ombro_b', 'corpo', [2.4, 14.2, 0.8], -46, 10.0, 2.6, -8);
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: mega ? 'flutuar' : 'deslizar' });
  return m;
}
module.exports = { montar };
