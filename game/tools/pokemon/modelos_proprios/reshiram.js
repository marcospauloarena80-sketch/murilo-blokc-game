'use strict';
// Reshiram (#643) — dragão branco de pé, tronco inclinado para a frente sobre coxas grossas e pernas de
// garras cinza; pescoço comprido com gola de penas em ponta; cabeça pequena de focinho fino, olho azul
// e uma juba branca longa caindo para trás; braços curtos erguidos à frente com bracelete de anéis
// cinza-lavanda e garras; asas enormes de penas brancas em ponta, abertas para cima e para trás; tufos de
// penas nos quadris; cauda-turbina cilíndrica cinza-lavanda com anéis, deitada atrás, envolta em penas
// brancas e com uma chama branca saindo pela ponta. Sombra lilás/rosada no ventre.
// Referência: arte oficial #643 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const D = require('./lib/a4_dragao');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#f6f6fc';
const BRANCO_SOMBRA = '#d8dbee';
const LAVANDA = '#b4b6d6';
const LAVANDA_ESC = '#8c8eb4';
const ROSADO = '#e6cfe2';
const GARRA = '#9c9ebc';
const AZUL = '#2a8ce6';
const PRETO = '#1c1c28';

function montar() {
  const m = P.criar('reshiram', { semente: 643 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 2], 'raiz');
  grupo(m, 'pescoco', [0, 23, -1], 'corpo');
  grupo(m, 'cabeca', [0, 33, -5], 'pescoco');
  grupo(m, 'braco_dir', [4.4, 21.5, -2.6], 'corpo');
  grupo(m, 'braco_esq', [-4.4, 21.5, -2.6], 'corpo');
  grupo(m, 'asa_dir', [3.0, 24, 3.0], 'corpo');
  grupo(m, 'asa_esq', [-3.0, 24, 3.0], 'corpo');
  grupo(m, 'perna_dir', [4.4, 12, 2.6], 'corpo');
  grupo(m, 'perna_esq', [-4.4, 12, 2.6], 'corpo');
  grupo(m, 'cauda', [0, 12, 7], 'corpo');

  // Tronco inclinado, ventre com sombra rosada.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 17.0, 1.4], raios: [5.0, 7.4, 5.0], passo: 1.0, cor: BRANCO_SOMBRA, cor_topo: BRANCO, escala: 2,
    mundo: (x, y, z) => (y < 13 && z < 1 ? ROSADO : null) });
  // Pescoço comprido e gola de penas em ponta.
  F.tubo(m, { nome: 'pescoco', grupo: 'pescoco', esp: 1, pts: [[0, 22.0, -0.6, 4.6], [0, 27.0, -2.4, 3.6], [0, 31.0, -3.8, 3.0], [0, 33.4, -4.8, 2.8]], cor: BRANCO });
  for (let i = 0; i < 9; i++) {
    const a = (-80 + i * 20) * Math.PI / 180;
    const bx = Math.sin(a) * 3.6, bz = -1.6 - Math.cos(a) * 3.4;
    F.ponta(m, { nome: 'gola_' + i, grupo: 'pescoco', a: [bx, 23.4, bz], b: [bx * 1.7, 20.0, bz - Math.cos(a) * 1.6], r0: 1.8, r1: 0.3, n: 2, esp: 0.5, cor: i % 2 ? BRANCO : BRANCO_SOMBRA });
  }

  // Cabeça: focinho fino, olho azul, juba longa caindo para trás.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 34.6, -6.0], raios: [2.4, 2.4, 3.2], camadas: 5, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  F.ponta(m, { nome: 'focinho', grupo: 'cabeca', a: [0, 34.2, -8.4], b: [0, 33.4, -12.2], r0: 2.6, r1: 1.0, n: 3, cor: BRANCO });
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-1.0, 32.8, -12.0], ate: [1.0, 33.2, -8.4], cor: LAVANDA_ESC });
  for (const s of [1, -1]) {
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [1.9 * s - 0.5, 34.4, -8.4], ate: [1.9 * s + 0.5, 35.8, -6.4], cor: BRANCO, escala: 6, semBorda: true, rot: [0, 25 * s, 0], origem: [1.9 * s, 35, -7.4],
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.48, p.h * 0.4, PRETO); P.elipse(p, p.w / 2, p.h * 0.52, p.w * 0.34, p.h * 0.28, AZUL); P.elipse(p, p.w * 0.45, p.h * 0.4, p.w * 0.1, p.h * 0.1, '#ffffff'); } } } });
  }
  // Juba: mechas longas saindo do alto/trás da cabeça.
  [[0, 0.0, 12, 3.6], [1.6, 0.8, 10, 2.8], [-1.6, 0.8, 10, 2.8], [0.8, -1.6, 8, 2.4], [-0.8, -1.6, 8, 2.4]].forEach(([x, dy, L, w], i) =>
    F.tubo(m, { nome: 'juba_' + i, grupo: 'cabeca', esp: 0.5, pts: [[x, 36.4 + dy * 0.3, -6.0, w], [x * 1.4, 37.6 + dy, -2.0, w * 0.8], [x * 1.8, 36.8 + dy, -6 + L * 0.85, w * 0.55], [x * 2.0, 34.6 + dy, -6 + L * 1.15, 0.5]],
      cor: i ? BRANCO_SOMBRA : BRANCO }));
  F.ponta(m, { nome: 'chifrinho', grupo: 'cabeca', a: [0, 36.6, -7.6], b: [0, 38.4, -6.4], r0: 1.6, r1: 0.4, n: 2, cor: BRANCO });

  // Braços curtos erguidos à frente, bracelete de anéis e garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g + '_sup', grupo: g, esp: 1, pts: [[4.2 * s, 21.6, -2.4, 2.6], [5.6 * s, 20.0, -6.0, 2.2], [5.8 * s, 23.0, -9.0, 2.0]], cor: BRANCO });
    for (let k = 0; k < 3; k++) {
      const y = 20.9 + k * 0.85, z = -6.4 - k * 0.8;
      cubo(m, { nome: `${g}_anel_${k}`, grupo: g, de: [5.7 * s - 1.5, y - 0.35, z - 1.5], ate: [5.7 * s + 1.5, y + 0.35, z + 1.5], cor: k % 2 ? LAVANDA : LAVANDA_ESC, rot: [-45, 0, 0], origem: [5.7 * s, y, z] });
    }
    for (const [dx, dz] of [[-0.6, -0.4], [0.2, -0.8], [0.8, 0.2]])
      F.ponta(m, { nome: `${g}_garra_${dx}`, grupo: g, a: [5.8 * s + dx, 23.6, -9.2 + dz], b: [5.8 * s + dx * 1.8, 25.6, -10.4 + dz * 1.5], r0: 0.7, r1: 0.2, n: 2, cor: GARRA });
  }

  // Asas enormes de penas, abertas para cima e para trás.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    D.asaPenas(m, { nome: g, grupo: g, base: [3.0 * s, 24, 3.0], rot: [0, -28, 0], s, dir: [0.62, 0.78], comp: 24, larg: 2.8, penas: 5, incl: 0.5,
      compPena: (t) => 5 + 9 * t, cor: BRANCO, corPena: BRANCO, corPonta: BRANCO_SOMBRA, esp: 1.0 });
  }

  // Pernas: coxa grossa, canela para trás, pé com garras cinza; tufos de penas nos quadris.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [4.6 * s, 11.4, 2.4], raios: [3.0, 4.4, 4.0], passo: 1.0, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
    F.tubo(m, { nome: g + '_canela', grupo: g, esp: 1, pts: [[4.8 * s, 9.0, 1.0, 2.8], [5.0 * s, 5.0, 3.4, 2.2], [5.0 * s, 1.6, 2.0, 2.0]], cor: BRANCO });
    cubo(m, { nome: g + '_pe', grupo: g, de: [5.0 * s - 1.6, 0, -1.6], ate: [5.0 * s + 1.6, 1.6, 2.8], cor: BRANCO_SOMBRA });
    for (const dx of [-1.0, 0, 1.0]) F.ponta(m, { nome: `${g}_garra_${dx}`, grupo: g, a: [5.0 * s + dx, 0.8, -1.4], b: [5.0 * s + dx * 1.4, 0.3, -3.6], r0: 0.8, r1: 0.25, n: 2, cor: GARRA });
    F.ponta(m, { nome: g + '_esporao', grupo: g, a: [5.0 * s, 0.8, 2.6], b: [5.0 * s, 0.3, 4.4], r0: 0.8, r1: 0.25, n: 1, cor: GARRA });
    for (let k = 0; k < 4; k++)
      F.ponta(m, { nome: `${g}_tufo_${k}`, grupo: g, a: [6.6 * s, 13.6 - k * 1.2, 1.0 + k * 1.4], b: [10.4 * s, 15.2 - k * 2.0, 3.0 + k * 2.2], r0: 1.8, r1: 0.3, n: 2, esp: 0.45, cor: k % 2 ? BRANCO_SOMBRA : BRANCO });
  }

  // Cauda-turbina deitada atrás, com anéis; penas em volta da boca e chama branca saindo pela ponta.
  F.tubo(m, { nome: 'cauda_base', grupo: 'cauda', esp: 1, pts: [[0, 13.0, 5.0, 4.4], [0, 11.6, 9.0, 3.8]], cor: BRANCO });
  D.turbina(m, { nome: 'turbina', grupo: 'cauda', centro: [0, 11.0, 0], z0: 9.0, z1: 19.0, raio: 4.0, cor: LAVANDA, corAnel: LAVANDA_ESC, borda: BRANCO_SOMBRA,
    aneis: [[11.2, 12.0], [13.4, 14.2], [15.6, 16.4]], tampa: LAVANDA_ESC,
    pintarTras: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.45, p.h * 0.45, '#6e7096'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.25, p.h * 0.25, BRANCO_SOMBRA); } });
  for (let i = 0; i < 8; i++) {
    const a = (i * 45 + 22) * Math.PI / 180;
    F.ponta(m, { nome: 'pena_turbina_' + i, grupo: 'cauda', a: [Math.sin(a) * 3.8, 11.0 + Math.cos(a) * 3.8, 9.4], b: [Math.sin(a) * 6.4, 11.0 + Math.cos(a) * 6.0, 12.6], r0: 1.8, r1: 0.3, n: 2, esp: 0.45, cor: BRANCO });
  }
  [[0, 0, 7.0, 2.8], [1.6, 1.6, 5.4, 2.0], [-1.6, -1.2, 5.4, 2.0]].forEach(([dx, dy, L, w], i) =>
    F.ponta(m, { nome: 'chama_' + i, grupo: 'cauda', a: [dx * 0.6, 11.0 + dy * 0.6, 18.6], b: [dx * 1.6, 12.4 + dy, 18.6 + L], r0: w, r1: 0.4, n: 3, esp: 0.6, cor: i ? BRANCO_SOMBRA : BRANCO }));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 20, voa: true,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  return m;
}
module.exports = { montar };
