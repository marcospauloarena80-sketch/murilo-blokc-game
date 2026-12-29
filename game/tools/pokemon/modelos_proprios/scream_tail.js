'use strict';
// Scream Tail (#985) — paradoxo antigo da Jigglypuff: corpo redondo rosa-claro quase esférico, orelhas
// triangulares com interior preto, olhos enormes amarelos com contorno escuro e brilho, bochechas rosa,
// sorriso com dois caninos; topete grosso que nasce na testa, passa por cima da cabeça e desce pelas costas
// (lado esquerdo, −X) como uma cauda comprida rosa-escura com franjas e ponta enrolada. Braços curtos,
// pés pequenos com dedinhos. Referência: arte oficial #985 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

// segmentos sempre montados de baixo para cima (contorna o giro errado de F.tubo em dy < 0)
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : o.cor;
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});

const ROSA = '#f6cfd8';
const ROSA_CLARO = '#fbe2e8';
const ROSA_SOMBRA = '#e6b2c0';
const ROSA_ESC = '#e0707e';
const ROSA_MEDIO = '#ec98a6';
const BOCHECHA = '#f08aa0';
const PRETO = '#26222a';
const AMARELO = '#e2b218';
const AMARELO_ESC = '#a6800c';

function montar() {
  const m = P.criar('scream_tail', { semente: 985 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 2, 0], 'raiz');
  grupo(m, 'cabeca', [0, 10, 0], 'corpo');
  grupo(m, 'cauda', [-2, 18, 4], 'cabeca');
  grupo(m, 'braco_dir', [8, 8, -1], 'corpo');
  grupo(m, 'braco_esq', [-8, 8, -1], 'corpo');
  grupo(m, 'perna_dir', [4, 2, -1], 'corpo');
  grupo(m, 'perna_esq', [-4, 2, -1], 'corpo');

  // Corpo-cabeça esférico; bochechas e boca pintadas direto na superfície (coordenadas de mundo).
  const C = [0, 11, 0], R = [9.4, 9, 8.8];
  const D = 180 / Math.PI;
  const rosto = (x, y, z) => {
    if (z > -3) return null;
    const az = Math.atan2(x, -z) * D, el = Math.asin(Math.max(-1, Math.min(1, (y - C[1]) / R[1]))) * D;
    if (Math.hypot((Math.abs(az) - 30) / 9, (el + 20) / 6) < 1) return BOCHECHA;
    // sorriso em "w" e dois caninos
    const curva = -23 + Math.abs(Math.abs(az) - 4) * 0.5;
    if (Math.abs(az) < 9 && Math.abs(el - curva) < 1.3) return PRETO;
    if (Math.abs(Math.abs(az) - 5.5) < 1.4 && el < curva - 1 && el > curva - 5) return '#ffffff';
    return null;
  };
  const corpo = elipsoide(m, { nome: 'bola', grupo: 'cabeca', centro: C, raios: R, chao: 1.6, passo: 0.8, cor: ROSA_SOMBRA, cor_topo: ROSA_CLARO, escala: 3, mundo: rosto });

  // Olhos enormes: placas finas encostadas na esfera, viradas para fora.
  for (const s of [1, -1]) {
    const x = 3.9 * s, y = 12.2, z = frente(corpo, x, y) + 0.2;
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [x - 2.9, y - 3.1, z - 0.4], ate: [x + 2.9, y + 3.1, z + 1.6], cor: ROSA, semBorda: true, ruido: 0, escala: 6,
      rot: [0, -24 * s, 0], origem: [x, y, z], faces: { north: { pintar: (p) => {
        p.preencher(ROSA);
        P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, PRETO);
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.44, p.h * 0.44, '#ffffff');
        P.elipse(p, p.w / 2, p.h * 0.54, p.w * 0.34, p.h * 0.36, AMARELO);
        P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.2, p.h * 0.2, AMARELO_ESC);
        P.elipse(p, p.w * 0.4, p.h * 0.36, p.w * 0.11, p.h * 0.11, '#ffffff');
        p.ret(Math.round(p.w * (s > 0 ? 0.55 : 0.1)), 0, Math.round(p.w * 0.35), 2, ROSA_ESC);
      } } } });
  }

  // Orelhas triangulares grandes (degraus), rosa por fora e pretas por dentro, inclinadas para fora.
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    const inc = { rot: [-6, 0, -s * 28], origem: [s * 5.8, 17.4, -1.6] };
    [[5.4, 0, 1.8], [4.0, 1.8, 3.4], [2.6, 3.4, 4.8], [1.2, 4.8, 6.0]].forEach(([w, y0, y1], k) => {
      cubo(m, { nome: `orelha_${n}_${k}`, grupo: 'cabeca', de: [s * 5.8 - w / 2, 16.4 + y0, -3.2], ate: [s * 5.8 + w / 2, 16.4 + y1, -0.6], cor: ROSA, ...inc,
        faces: { north: { pintar: (p) => p.ret(1, 0, Math.max(1, p.w - 2), p.h, PRETO) } } });
    });
  }

  // Antenas finas na frente das orelhas (dois fios curvos de cada lado da testa).
  for (const s of [1, -1]) {
    tubo(m, { nome: 'fio_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', pts: [[s * 8.2, 14, -3], [s * 9.4, 16.6, -3.4], [s * 9.0, 18.4, -3.2]].map(q => q.concat([0.6])), cor: ROSA_MEDIO });
  }

  // Topete: rolo grosso por cima da cabeça, da testa até a nuca, deslocado para a esquerda (−X).
  elipsoide(m, { nome: 'topete', grupo: 'cabeca', centro: [-0.6, 20.8, 1.2], raios: [5.4, 3.8, 8.2], passo: 0.8, cor: ROSA, cor_topo: ROSA_CLARO, escala: 2,
    mundo: (x, y, z) => (Math.abs(((x + 0.6) * 1.3 + z * 0.3) % 3) < 0.35 && y > 21.5 ? ROSA_SOMBRA : null) });
  elipsoide(m, { nome: 'topete_frente', grupo: 'cabeca', centro: [0.6, 21.4, -5.2], raios: [4.2, 3.2, 3.0], passo: 0.8, cor: ROSA, cor_topo: ROSA_CLARO });
  tubo(m, { nome: 'topete_nuca', grupo: 'cabeca', pts: [[-1.6, 21.0, 6.8, 5.2], [-3.2, 17.6, 8.8, 4.6], [-4.2, 16.0, 9.6, 4.4]], cor: ROSA_MEDIO, esp: 0.9, escala: 2 });

  // Cauda: desce pelas costas e enrola para fora no fim, com franjas no lado de fora.
  const cauda = [[-4.2, 16.4, 8.6, 4.4], [-5.4, 12.0, 10.2, 3.8], [-6.4, 7.6, 11.0, 3.4], [-7.0, 3.6, 11.2, 3.0], [-7.6, 1.4, 12.6, 2.8], [-8.2, 1.6, 14.6, 2.6], [-8.4, 3.6, 15.4, 2.4], [-8.2, 5.2, 14.0, 2.2]];
  tubo(m, { nome: 'cauda', grupo: 'cauda', pts: cauda, cor: (i) => [ROSA_MEDIO, ROSA_ESC, ROSA_ESC, ROSA_ESC, ROSA_MEDIO, ROSA_MEDIO, ROSA_MEDIO][i], esp: 0.9, escala: 2 });
  [[12.6, 10.6], [9.6, 11.0], [6.6, 11.2]].forEach(([y, z], k) => {
    cubo(m, { nome: 'franja_' + k, grupo: 'cauda', de: [-8.6 - k * 0.2, y - 0.5, z - 0.6], ate: [-5.6 - k * 0.2, y + 0.5, z + 0.6], cor: ROSA_ESC, rot: [0, 0, -30], origem: [-6, y, z] });
  });

  // Braços curtos e grossos, abertos.
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [7.6, 5.2, -3.0], ate: [11.6, 8.4, 0.2], cor: ROSA, rot: [0, 0, 25], origem: [8, 8, -1] };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  // Pés: pequenos, com três dedinhos.
  const pe = { nome: 'pe_dir', grupo: 'perna_dir', de: [2.0, 0, -6.2], ate: [6.8, 2.2, -1.0], cor: ROSA, escala: 3,
    faces: { north: { pintar: (p) => { for (let k = 1; k < 3; k++) p.ret(Math.round(p.w * k / 3), 0, 1, p.h, ROSA_SOMBRA); } } } };
  cubo(m, pe); cubo(m, espelhar(pe, 'pe_esq', 'perna_esq'));

  P.animacoes(m, {
    corpo: 'corpo', cauda: 'cauda', bracos: [['braco_dir', 1], ['braco_esq', -1]],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pulo',
  });
  return m;
}
module.exports = { montar };
