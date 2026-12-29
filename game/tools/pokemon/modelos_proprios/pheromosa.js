'use strict';
// Pheromosa (#795) — Ultra Beast inseto esguio e elegante, todo branco-marfim: pernas longuíssimas e
// finíssimas (metade da altura) terminando em pés pontudos dourados como salto alto, com um botão
// dourado no joelho; tronco minúsculo em camadas (saia curta e um "colar" de três abas sobrepostas
// que afinam para cima); pescoço fino; cabeça pequena com coroa dourada e olhos azuis semicerrados;
// braços finos (o direito com a mão na cintura); duas antenas compridíssimas que saem do alto da
// cabeça, abrem num arco largo e descem até perto do chão, com ponta dourada em gota; e o "véu"
// translúcido branco que desce da cabeça por trás do corpo, em gomos que se fecham numa ponta
// bifurcada perto do chão.
// Referência: arte oficial #795 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#fffaee';
const MARFIM = '#fbecc8';
const CREME = '#e6c88e';
const OURO = '#ecc04a';
const OURO_ESC = '#c08c2a';
const VEU = '#fffcf2';
const BORDA = { east: { cor: '#d8bc84' }, west: { cor: '#d8bc84' } }; // contorno creme nas laterais dos tubos (lê a 10 m)
const VEU_SOMBRA = '#fbfaf6';

function montar() {
  const m = P.criar('pheromosa', { semente: 795 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 0], 'raiz');
  grupo(m, 'cabeca', [0, 27, 0], 'corpo');
  grupo(m, 'antena_dir', [0.8, 30, 0], 'cabeca');
  grupo(m, 'antena_esq', [-0.8, 30, 0], 'cabeca');
  grupo(m, 'braco_dir', [2.2, 22.8, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.2, 22.8, 0], 'corpo');
  grupo(m, 'perna_dir', [0.9, 16, 0], 'corpo');
  grupo(m, 'perna_esq', [-0.9, 16, 0], 'corpo');
  grupo(m, 'veu', [0, 28, 1], 'corpo');

  // Tronco: saia curta (abdome) e colar de três abas sobrepostas.
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 16.8, 0], raios: [1.8, 1.4, 1.4], camadas: 3, cor: MARFIM });
  elipsoide(m, { nome: 'saia', grupo: 'corpo', centro: [0, 17.8, 0], raios: [2.3, 1.6, 1.8], camadas: 4, cor: BRANCO, cor_topo: MARFIM });
  cubo(m, { nome: 'saia_barra', grupo: 'corpo', de: [-2.0, 16.3, -1.7], ate: [2.0, 16.7, -1.2], cor: CREME });
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 19.8, 0], raios: [1.2, 0.9, 1.0], camadas: 3, cor: MARFIM });
  // gola/peito em babado: quatro abas largas sobrepostas, cada uma com a borda creme
  [[20.2, 3.6, 2.4], [21.4, 3.1, 2.1], [22.6, 2.5, 1.8], [23.6, 1.8, 1.4]].forEach(([y, rx, rz], k) => {
    elipsoide(m, { nome: 'aba_' + k, grupo: 'corpo', centro: [0, y + 0.55, 0], raios: [rx, 0.7, rz], camadas: 2, cor: k % 2 ? MARFIM : BRANCO, chao: y });
    elipsoide(m, { nome: 'aba_borda_' + k, grupo: 'corpo', centro: [0, y + 0.1, 0], raios: [rx * 1.04, 0.25, rz * 1.04], camadas: 1, cor: CREME });
  });
  cubo(m, { nome: 'pescoco', grupo: 'corpo', de: [-0.4, 24.0, -0.4], ate: [0.4, 27.2, 0.4], cor: MARFIM });

  // Cabeça pequena com coroa dourada e olhos azuis semicerrados.
  const C = 'cabeca';
  const cab = elipsoide(m, { nome: 'cabeca', grupo: C, centro: [0, 28.4, -0.2], raios: [1.5, 1.45, 1.3], camadas: 4, cor: BRANCO });
  const zf = P.frente(cab, 0, 28.3);
  cubo(m, { nome: 'rosto', grupo: C, de: [-1.3, 27.5, zf - 0.2], ate: [1.3, 29.1, zf + 0.6], cor: BRANCO, escala: 10, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    for (const fx of [0.28, 0.72]) {
      P.elipse(p, p.w * fx, p.h * 0.55, p.w * 0.17, p.h * 0.16, '#2a2c48');
      P.elipse(p, p.w * fx, p.h * 0.62, p.w * 0.11, p.h * 0.09, '#5a8ae0');
      p.ret(Math.round(p.w * (fx - 0.2)), Math.round(p.h * 0.38), Math.round(p.w * 0.4), 1, '#1a1a28');
    }
  } } } });
  cubo(m, { nome: 'coroa', grupo: C, de: [-1.6, 29.2, -1.6], ate: [1.6, 30.0, 0.7], cor: OURO });
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'coroa_dir' : 'coroa_esq', grupo: C, a: [s * 1.0, 29.3, -1.0], b: [s * 2.4, 30.2, -1.4], r0: 0.6, r1: 0.15, n: 1, cor: OURO });
  F.ponta(m, { nome: 'coroa_meio', grupo: C, a: [0, 29.4, -1.2], b: [0, 30.0, -1.6], r0: 0.5, r1: 0.15, n: 1, cor: OURO_ESC });

  // Antenas: sobem, abrem num arco largo e descem até perto do chão; ponta dourada.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'antena_dir' : 'antena_esq';
    const pts = [[0.8, 30, 0.2], [2.0, 33.6, 0.4], [4.5, 36.0, 0.6], [7.5, 36.6, 0.8], [10.0, 35.0, 1.0], [11.8, 31.0, 1.2], [12.8, 25.0, 1.3], [13.3, 18.0, 1.4], [13.5, 11.0, 1.4], [13.4, 5.0, 1.4]]
      .map(([x, y, z]) => [s * x, y, z, 1.0]);
    F.tubo(m, { nome: g, grupo: g, pts, cor: BRANCO, esp: 0.6, faces: BORDA });
    const fim = pts[pts.length - 1];
    elipsoide(m, { nome: g + '_ponta', grupo: g, centro: [fim[0], fim[1] - 1.0, fim[2]], raios: [0.95, 1.6, 0.8], camadas: 4, cor: OURO_ESC, cor_topo: OURO });
  }

  // Véu: gomos brancos que descem da cabeça por trás do corpo, abrem e se fecham numa ponta bifurcada.
  const gomos = 6;
  for (let k = 0; k < gomos; k++) {
    const phi = ((k / (gomos - 1)) * 2 - 1) * 95 * Math.PI / 180; // 0 = atrás; ±95° = envolve os lados
    const pts = [];
    for (let i = 0; i <= 8; i++) {
      const t = i / 8;
      const y = 29.4 - t * 25.0;
      const larg = 6.4 * Math.sin(Math.PI * Math.min(1, t * 1.15)) + 0.4;
      pts.push([Math.sin(phi) * larg, y, 0.6 + Math.cos(phi) * larg * 0.75, 0.9]);
    }
    F.tubo(m, { nome: 'veu_' + k, grupo: 'veu', pts, cor: VEU, esp: 0.28, ruido: 0, faces: BORDA });
  }
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'veu_cauda_dir' : 'veu_cauda_esq', grupo: 'veu', a: [0, 4.6, 1.8], b: [s * 4.4, 1.4, 2.4], r0: 1.6, r1: 0.3, n: 2, esp: 0.3, cor: VEU_SOMBRA });

  // Braços finos: o direito com a mão na cintura, o esquerdo caído.
  F.tubo(m, { nome: 'braco_dir', grupo: 'braco_dir', pts: [[2.2, 22.8, 0, 0.8], [4.8, 20.6, 0.4, 0.75], [2.4, 18.8, -0.6, 0.7]], cor: MARFIM, esp: 1 });
  F.ponta(m, { nome: 'mao_dir', grupo: 'braco_dir', a: [2.4, 18.8, -0.6], b: [1.4, 18.2, -1.4], r0: 0.8, r1: 0.2, n: 1, cor: OURO });
  F.tubo(m, { nome: 'braco_esq', grupo: 'braco_esq', pts: [[-2.2, 22.8, 0, 0.8], [-3.0, 19.4, -0.2, 0.75], [-3.3, 16.0, -0.8, 0.7]], cor: MARFIM, esp: 1 });
  F.ponta(m, { nome: 'mao_esq', grupo: 'braco_esq', a: [-3.3, 16.0, -0.8], b: [-3.2, 14.6, -1.0], r0: 0.8, r1: 0.2, n: 1, cor: OURO });

  // Pernas longuíssimas com joelho dourado e pé pontudo dourado (salto).
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    F.tubo(m, { nome: g + '_coxa', grupo: g, pts: [[s * 1.0, 16.4, 0, 1.8], [s * 0.85, 8.8, -0.4, 1.2]], cor: BRANCO, esp: 1, faces: BORDA });
    elipsoide(m, { nome: g + '_joelho', grupo: g, centro: [s * 0.7, 8.8, -0.6], raios: [0.8, 1.0, 0.7], camadas: 3, cor: OURO });
    F.tubo(m, { nome: g + '_canela', grupo: g, pts: [[s * 0.85, 8.6, -0.3, 1.15], [s * 0.6, 1.8, 0.2, 0.8]], cor: MARFIM, esp: 1, faces: BORDA });
    F.ponta(m, { nome: g + '_pe', grupo: g, a: [s * 0.6, 2.0, 0.2], b: [s * 0.6, 0.1, -2.2], r0: 0.7, r1: 0.15, n: 2, cor: OURO });
    F.ponta(m, { nome: g + '_salto', grupo: g, a: [s * 0.6, 1.8, 0.3], b: [s * 0.6, 0, 0.8], r0: 0.4, r1: 0.15, n: 1, cor: OURO_ESC });
  }

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 20,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_esq', -1]], antenas: ['antena_dir', 'antena_esq'] });
  return m;
}
module.exports = { montar };
