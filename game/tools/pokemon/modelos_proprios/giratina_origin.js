'use strict';
// Giratina (#487, Forma Origem) — serpente sem pernas que paira: corpo cinza grosso em "S" (pescoço desce
// da cabeça para a frente/baixo, o corpo corre rente ao chão para trás e a cauda se estende para trás
// subindo em ponta, sem fechar anel) com faixas pretas e vermelhas; poucos espinhos dourados GRANDES em
// pares nos flancos e na cauda; gola dourada larga no peito; cabeça com face cinza-escura e bico, olhos
// vermelhos, envolvida pelo elmo dourado (viseira, coroa de pontas para trás, bochechas); seis
// tentáculos pretos em FITAS largas e achatadas saindo das costas para trás, com pontas vermelhas.
// Referência: arte oficial (Origem), só olhada.
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo } = P;

const CINZA = '#c2c3cb';
const PRETO = '#2a2830';
const TENTACULO = '#2e2632';
const TENTACULO_CLARO = '#4a3a50';
const VERMELHO = '#c8484a';
const OURO = '#e8c54a';
const OURO_ESC = '#b8902a';
const OLHO = '#d42a2a';
const FACE = '#5a5660';

// Faixas: listras transversais ao longo do segmento (eixo da altura da face).
const faixas = (p) => {
  for (let y = 0; y < p.h; y++) {
    const k = y % 10;
    const c = k < 2 ? PRETO : (k < 4 ? VERMELHO : (k < 5 ? PRETO : null));
    if (c) p.ret(0, y, p.w, 1, c);
  }
};
const facesFaixas = { north: { pintar: faixas }, south: { pintar: faixas }, east: { pintar: faixas }, west: { pintar: faixas } };

function montar() {
  const m = P.criar('giratina_origin', { semente: 4870 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 4], 'raiz');
  grupo(m, 'cabeca', [0, 29, -7], 'corpo');
  grupo(m, 'cauda', [0, 7, 9], 'corpo');
  const tent = [];

  // Corpo em S: desce da cabeça para a frente e para baixo e corre rente ao chão para trás.
  const corpo = [[0, 28, -6.0, 6.0], [0, 22.5, -9.0, 7.4], [0, 16.5, -9.6, 8.2], [0, 11.0, -6.8, 8.4], [0, 7.4, -1.6, 8.0], [0, 6.6, 4.4, 7.4], [0, 7.0, 9.4, 6.8]];
  F.tubo(m, { nome: 'corpo', grupo: 'corpo', pts: corpo, esp: 0.95, cor: CINZA, escala: 2, faces: facesFaixas });
  // Cauda estendida para trás, subindo em ponta (não fecha o anel).
  const cauda = [[0, 7.0, 9.4, 6.8], [0, 7.8, 14.6, 6.0], [0, 9.6, 19.4, 5.0], [0, 12.4, 23.4, 4.0], [0, 16.0, 26.4, 3.0], [0, 19.8, 28.4, 1.8], [0, 22.6, 29.4, 0.6]];
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', pts: cauda, esp: 0.95, cor: CINZA, escala: 2, faces: facesFaixas });

  // Poucos espinhos dourados grandes, em pares, achatados e curvos para trás.
  const espinho = (nome, grupoE, pt, s, comp, r0, sobe) => F.ponta(m, { nome, grupo: grupoE, a: [s * pt[3] * 0.35, pt[1], pt[2]], b: [s * (pt[3] * 0.45 + comp), pt[1] + sobe, pt[2] + 3.0], curva: [0, 0, 2.0], r0, r1: 0.3, n: 3, esp: 0.5, cor: (i) => (i ? OURO : OURO_ESC) });
  for (const s of [1, -1]) {
    const l = s > 0 ? 'd' : 'e';
    espinho('espinho_c0_' + l, 'corpo', corpo[3], s, 9.0, 4.6, -1.0);
    espinho('espinho_c1_' + l, 'corpo', corpo[5], s, 8.0, 4.2, -1.6);
    espinho('espinho_t0_' + l, 'cauda', cauda[2], s, 6.4, 3.4, 0.6);
    espinho('espinho_t1_' + l, 'cauda', cauda[4], s, 4.6, 2.4, 1.2);
  }

  // Gola dourada larga no peito: duas placas grandes por lado que abraçam o pescoço e apontam para trás/baixo.
  [[24.8, -7.2, 3.8], [20.6, -9.0, 4.4]].forEach(([y, z, r], i) => {
    for (const s of [1, -1]) F.tubo(m, { nome: `gola_${i}_${s > 0 ? 'd' : 'e'}`, grupo: 'corpo', esp: 0.6, cor: (k) => (k === 0 ? OURO_ESC : OURO),
      pts: [[s * (r - 1.6), y + 0.8, z - 3.4, 3.6], [s * (r + 1.0), y, z - 1.4, 4.2], [s * (r + 2.6), y - 1.4, z + 1.6, 3.4], [s * (r + 3.4), y - 3.6, z + 4.6, 0.6]] });
  });

  // Cabeça (maior): face cinza-escura visível com olhos vermelhos e bico; elmo dourado só em volta.
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.8, 26.4, -11.8], ate: [2.8, 31.6, -6.0], cor: FACE, escala: 4, faces: { north: { pintar: (p) => {
    p.preencher(FACE);
    for (const fx of [0.27, 0.73]) { P.elipse(p, p.w * fx, p.h * 0.36, p.w * 0.19, p.h * 0.14, PRETO); P.elipse(p, p.w * fx, p.h * 0.36, p.w * 0.12, p.h * 0.1, OLHO); }
    p.ret(0, Math.round(p.h * 0.66), p.w, 1, PRETO);
  } } } });
  F.ponta(m, { nome: 'bico', grupo: 'cabeca', a: [0, 28.4, -11.6], b: [0, 26.4, -15.0], r0: 3.0, r1: 0.6, n: 2, esp: 0.9, cor: FACE });
  P.elipsoide(m, { nome: 'elmo', grupo: 'cabeca', centro: [0, 31.4, -5.4], raios: [3.6, 2.6, 3.6], passo: 0.7, cor: OURO, cor_topo: OURO });
  F.ponta(m, { nome: 'viseira', grupo: 'cabeca', a: [0, 31.8, -10.6], b: [0, 37.4, -12.6], r0: 2.2, r1: 0.3, n: 3, esp: 0.8, cor: OURO });
  F.ponta(m, { nome: 'coroa_topo', grupo: 'cabeca', a: [0, 33.2, -6.0], b: [0, 35.6, 2.4], r0: 2.8, r1: 0.3, n: 2, esp: 0.8, cor: OURO });
  for (const s of [1, -1]) {
    const l = s > 0 ? 'd' : 'e';
    F.tubo(m, { nome: 'bochecha_' + l, grupo: 'cabeca', esp: 1.1, cor: (k) => (k < 2 ? OURO : OURO_ESC),
      pts: [[s * 3.0, 31.2, -9.6, 2.0], [s * 3.4, 29.0, -8.8, 2.4], [s * 4.2, 27.2, -6.6, 1.9], [s * 5.4, 26.2, -3.6, 0.5]] });
    F.ponta(m, { nome: 'coroa_lat_' + l, grupo: 'cabeca', a: [s * 2.8, 32.4, -7.0], b: [s * 5.4, 34.0, 1.8], r0: 2.6, r1: 0.3, n: 2, esp: 0.8, cor: OURO });
    F.ponta(m, { nome: 'mandibula_' + l, grupo: 'cabeca', a: [s * 2.4, 26.8, -10.4], b: [s * 3.6, 24.2, -11.6], r0: 1.6, r1: 0.3, n: 2, cor: OURO });
  }

  // Seis tentáculos em fitas largas e achatadas (altas, finas de lado), das costas para trás.
  [[3.2, 25, 4, 26, 8], [7.0, 21, 5, 24, 4], [10.0, 17, 6, 20, 0]].forEach(([x, y, z, comp, sobe], k) => {
    for (const s of [1, -1]) {
      const g = `tentaculo_${k}_${s > 0 ? 'd' : 'e'}`;
      grupo(m, g, [s * x * 0.35, y, z - 4], 'corpo');
      tent.push([g, s]);
      const pts = [];
      for (let i = 0; i <= 6; i++) {
        const t = i / 6;
        pts.push([s * (x * 0.35 + x * 0.9 * t), y + sobe * t + 1.8 * Math.sin(t * Math.PI * 2 + k), z - 4 + comp * t, 2.0 - 0.9 * t]);
      }
      F.tubo(m, { nome: g, grupo: g, pts, esp: 2.6, cor: (i) => (i % 2 ? TENTACULO_CLARO : TENTACULO) });
      const u = pts[6], v = pts[5];
      F.ponta(m, { nome: g + '_ponta', grupo: g, a: [u[0], u[1], u[2] - 0.3], b: [u[0] + (u[0] - v[0]) * 0.8, u[1] + (u[1] - v[1]) * 0.8 - 0.6, u[2] + (u[2] - v[2]) * 0.8], r0: 1.1, r1: 0.2, n: 1, esp: 2.2, cor: VERMELHO });
    }
  });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', asas: tent.map(([g, s]) => [g, s]), andar: 'flutuar', voa: true,
  });
  return m;
}
module.exports = { montar };
