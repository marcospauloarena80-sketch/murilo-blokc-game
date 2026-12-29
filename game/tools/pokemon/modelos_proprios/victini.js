'use strict';
// Victini (#494) — pequenino creme de cabeção redondo e corpinho curto; duas orelhas enormes em ponta
// que formam um "V" no alto da cabeça, laranja por fora e por cima, com o miolo creme e um triângulo preto
// na base; olhos grandes azuis com brilho; boquinha aberta com dentinho; bracinhos abertos com as mãos
// de dedos laranja (fazendo o "V"); duas abas creme em asa nas costas/quadris; pezinhos de dedos laranja.
// Referência: arte oficial #494 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide, frente } = P;

const CREME = '#fdefc0';
const CREME_CL = '#fff8dc';
const CREME_ESC = '#ecd8a0';
const LARANJA = '#f06a2a';
const LARANJA_CL = '#f78a46';
const LARANJA_ESC = '#c84e1c';
const PRETO = '#1a1418';
const AZUL = '#3d8fe6';
const AZUL_ESC = '#1d4fa8';
const BOCA = '#7a2a3a';
const LINGUA = '#e07888';

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = Math.min(frente(e, x0, (y0 + y1) / 2), frente(e, x1, (y0 + y1) / 2), frente(e, (x0 + x1) / 2, y0), frente(e, (x0 + x1) / 2, y1));
  return cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.3)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 6,
    faces: { north: { pintar: o.pintar } } });
}

function montar() {
  const m = P.criar('victini', { semente: 494 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 2, 0], 'raiz');
  grupo(m, 'cabeca', [0, 9.4, 0], 'corpo');
  grupo(m, 'orelha_dir', [2.4, 16.6, 0.4], 'cabeca');
  grupo(m, 'orelha_esq', [-2.4, 16.6, 0.4], 'cabeca');
  grupo(m, 'braco_dir', [2.6, 7.8, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.6, 7.8, 0], 'corpo');
  grupo(m, 'perna_dir', [1.5, 2.6, 0], 'corpo');
  grupo(m, 'perna_esq', [-1.5, 2.6, 0], 'corpo');
  grupo(m, 'asa_dir', [2.0, 5.6, 2.0], 'corpo');
  grupo(m, 'asa_esq', [-2.0, 5.6, 2.0], 'corpo');

  // Corpinho em pera, com o "V" creme-escuro no peito.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 5.6, 0.2], raios: [2.9, 3.8, 2.6], chao: 1.6, passo: 0.8, cor: CREME_ESC, cor_topo: CREME, escala: 3 });
  // Cabeção redondo.
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 12.8, 0], raios: [4.9, 4.4, 4.3], passo: 0.7, cor: CREME, cor_topo: CREME_CL, escala: 3 });

  // Olhos grandes azuis.
  const olho = (p) => {
    P.elipse(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, PRETO);
    P.elipse(p, p.w / 2, p.h / 2, p.w * 0.42, p.h * 0.44, AZUL_ESC);
    P.elipse(p, p.w / 2, p.h * 0.58, p.w * 0.36, p.h * 0.34, AZUL);
    P.elipse(p, p.w * 0.42, p.h * 0.36, p.w * 0.16, p.h * 0.15, '#ffffff');
    P.elipse(p, p.w * 0.62, p.h * 0.7, p.w * 0.07, p.h * 0.06, '#ffffff');
  };
  decal(m, cab, { nome: 'olho_dir', grupo: 'cabeca', x: [1.0, 3.6], y: [11.8, 15.0], cor: CREME, pintar: olho });
  decal(m, cab, { nome: 'olho_esq', grupo: 'cabeca', x: [-3.6, -1.0], y: [11.8, 15.0], cor: CREME, pintar: olho });
  decal(m, cab, { nome: 'boca', grupo: 'cabeca', x: [-1.1, 1.1], y: [9.6, 11.4], cor: CREME, pintar: (p) => {
    P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.46, p.h * 0.42, BOCA);
    p.ret(0, 0, p.w, Math.round(p.h * 0.2), CREME);
    P.elipse(p, p.w / 2, p.h * 0.72, p.w * 0.3, p.h * 0.18, LINGUA);
    p.ret(Math.round(p.w * 0.22), Math.round(p.h * 0.2), 2, 3, '#ffffff');
  } });

  // Orelhas em "V": placas triangulares, laranja por fora, miolo creme e triângulo preto na frente.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'orelha_dir' : 'orelha_esq';
    const L = 13.5, B = 2.5;
    const larg = (y) => B * (1 - y / L);
    F.placa(m, { nome: g, grupo: g, base: [2.4 * s, 16.0, 0.4], rot: [0, 0, -30], s, esp: 1.2, h: 0.6, ext: [-B, B, 0, L], cor: LARANJA, escala: 3,
      dentro: (x, y) => Math.abs(x) <= larg(y) && y >= 0,
      cores: (x, y, z, face) => {
        if (face !== 'north') return y > L * 0.75 ? LARANJA_CL : null;
        const w = larg(y);
        if (y < L * 0.55 && Math.abs(x) < w * 0.72) {
          if (y > L * 0.12 && y < L * 0.42 && Math.abs(x) < w * 0.32 * (1 - (y - L * 0.12) / (L * 0.3))) return PRETO;
          return CREME_CL;
        }
        return y > L * 0.75 ? LARANJA_CL : null;
      } });
  }

  // Bracinhos abertos com mãos de dedos laranja.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g, grupo: g, esp: 1, pts: [[2.4 * s, 7.8, 0, 1.6], [4.8 * s, 7.0, -0.8, 1.3], [5.8 * s, 8.0, -1.2, 1.3]], cor: CREME });
    F.ponta(m, { nome: g + '_dedo1', grupo: g, a: [5.9 * s, 8.4, -1.2], b: [6.6 * s, 10.4, -1.3], r0: 0.75, r1: 0.4, n: 2, cor: LARANJA });
    F.ponta(m, { nome: g + '_dedo2', grupo: g, a: [6.2 * s, 8.2, -1.2], b: [7.8 * s, 9.6, -1.3], r0: 0.75, r1: 0.4, n: 2, cor: LARANJA });
    F.ponta(m, { nome: g + '_dedo3', grupo: g, a: [6.0 * s, 7.6, -1.0], b: [7.0 * s, 6.8, -1.4], r0: 0.6, r1: 0.35, n: 1, cor: LARANJA_ESC });
  }
  // Pezinhos com dedos laranja.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: g, grupo: g, centro: [1.5 * s, 1.8, -0.2], raios: [1.2, 1.6, 1.4], chao: 0.6, camadas: 3, cor: CREME_ESC, cor_topo: CREME });
    for (const dx of [-0.45, 0.45]) cubo(m, { nome: `${g}_dedo_${dx > 0 ? 'a' : 'b'}`, grupo: g, de: [1.5 * s + dx - 0.35, 0, -2.0], ate: [1.5 * s + dx + 0.35, 0.8, -0.4], cor: LARANJA });
  }
  // Abas em asa nas costas (creme, bordas recortadas), apontando para fora e para baixo.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    F.placa(m, { nome: g, grupo: g, base: [2.0 * s, 5.6, 2.0], rot: [0, -40, -20], s, esp: 0.7, h: 0.5, ext: [0, 5.5, -3.5, 2.0], cor: CREME, escala: 3,
      dentro: (x, y) => { const t = x / 5.2; if (t < 0 || t > 1) return false; const topo = 1.6 - t * 1.0, base = -3.2 + t * 2.0 + (Math.floor(x / 1.3) % 2 ? 0.6 : 0); return y <= topo && y >= base; },
      cores: (x, y) => (x > 4.2 ? CREME_ESC : null) });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', antenas: ['orelha_dir', 'orelha_esq'], andar: 'pulo',
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  return m;
}
module.exports = { montar };
