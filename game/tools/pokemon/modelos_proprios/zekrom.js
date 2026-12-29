'use strict';
// Zekrom (#644) — dragão bípede negro, musculoso: cabeça pequena com olhos vermelhos e uma grande crista
// que sai do alto e varre para trás; pescoço curto, peito largo em placas, cintura fina com a linha azul
// central; braços fortes com punhos grandes; asas negras em "dedos" que saem das costas; pernas
// grossas com pés de três garras; cauda-gerador: um grande tambor redondo (eixo lateral) com anéis
// concêntricos e espinhos atrás. Detalhes azuis brilhantes nas juntas. Referência: arte oficial #644.
// Exporta asa() e gerador() para Kyurem Negro (que funde partes de Zekrom).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const NEGRO = '#303338';
const NEGRO_ESC = '#202226';
const CINZA = '#4b5057';
const AZUL = '#45b8ff';
const VERMELHO = '#e2353a';

// Asa de placas (lado s = ±1) presa no grupo g a partir do ponto de ombro o = [x, y, z] (x já com lado).
function asa(m, g, s, o, cor = NEGRO, corClara = CINZA, k = 1) {
  const [x, y, z] = o;
  const braco = [[x, y, z, 1.8 * k], [x + s * 4 * k, y + 4.5 * k, z + 1.5 * k, 1.6 * k], [x + s * 9 * k, y + 8.5 * k, z + 2.2 * k, 1.2 * k]];
  F.tubo(m, { nome: 'asa_braco_' + g, grupo: g, pts: braco, cor, esp: 1 });
  const dedos = [[[x + s * 4 * k, y + 4.5 * k], [x + s * 5.4 * k, y - 3.6 * k], 3.2],
    [[x + s * 6.6 * k, y + 6.6 * k], [x + s * 9.6 * k, y - 1.2 * k], 3.0],
    [[x + s * 9 * k, y + 8.5 * k], [x + s * 13.2 * k, y + 2.0 * k], 2.6],
    [[x + s * 9 * k, y + 8.5 * k], [x + s * 14.6 * k, y + 8.8 * k], 2.0]];
  dedos.forEach(([a, b, r], i) => F.ponta(m, { nome: `asa_dedo_${g}_${i}`, grupo: g, a: [a[0], a[1], z + 1.8 * k + i * 0.05], b: [b[0], b[1], z + 1.8 * k + i * 0.05], r0: r * 1.5 * k, r1: r * 1.1 * k, n: 1,
    cor: i % 2 ? corClara : cor, esp: 0.22, pintar: (p) => p.linhaH(0, p.w - 1, p.h - 1, NEGRO_ESC) }));
}

// Tambor-gerador da cauda: disco de eixo X centrado em c, raio r, espessura 2·e.
function gerador(m, g, c, r, e, o = {}) {
  const corA = o.cor || NEGRO, corB = o.corClara || CINZA, brilho = o.brilho || AZUL;
  elipsoide(m, { nome: 'gerador', grupo: g, centro: c, raios: [e, r, r], passo: 0.8, cor: corA, cor_topo: corB,
    mundo: (x, y, z, face) => {
      if (face !== 'east' && face !== 'west') return null;
      const d = Math.hypot(y - c[1], z - c[2]);
      if (d < r * 0.22) return brilho;
      if (d < r * 0.36) return NEGRO_ESC;
      if (Math.abs(d - r * 0.62) < 0.35) return NEGRO_ESC;
      if (Math.abs(d - r * 0.85) < 0.3) return NEGRO_ESC;
      return null;
    } });
  [[1.0, -0.2], [0.75, 0.75], [0.15, 1.05]].forEach(([dy, dz], i) => F.ponta(m, { nome: 'gerador_esp_' + i, grupo: g, a: [c[0], c[1] + dy * r * 0.85, c[2] + dz * r * 0.85],
    b: [c[0], c[1] + dy * r * 1.35, c[2] + dz * r * 1.35], r0: 1.6, r1: 0.3, n: 2, cor: corA, esp: 1 }));
}

function montar() {
  const m = P.criar('zekrom', { semente: 644 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 26.5, -1.5], 'corpo');
  grupo(m, 'braco_dir', [6, 23, 0], 'corpo');
  grupo(m, 'braco_esq', [-6, 23, 0], 'corpo');
  grupo(m, 'perna_dir', [3.6, 13, 0.5], 'corpo');
  grupo(m, 'perna_esq', [-3.6, 13, 0.5], 'corpo');
  grupo(m, 'asa_dir', [4, 24.5, 2.5], 'corpo');
  grupo(m, 'asa_esq', [-4, 24.5, 2.5], 'corpo');
  grupo(m, 'cauda', [0, 12, 3], 'corpo');

  // Pernas grossas: coxa, canela, pé de três garras, junta azul.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: 'coxa_' + g, grupo: g, centro: [s * 3.8, 10.4, 0.6], raios: [2.6, 3.8, 3.0], passo: 0.9, cor: NEGRO_ESC, cor_topo: NEGRO });
    F.tubo(m, { nome: 'canela_' + g, grupo: g, pts: [[s * 4.0, 7.6, 1.2, 2.8], [s * 4.2, 4.6, 0.6, 2.4], [s * 4.2, 2.0, -0.6, 2.4]], cor: NEGRO, esp: 1 });
    cubo(m, { nome: 'joelho_' + g, grupo: g, de: [s * 4.0 - 0.6, 7.4, -1.8], ate: [s * 4.0 + 0.6, 8.4, -1.2], cor: AZUL, ruido: 0 });
    cubo(m, { nome: 'pe_' + g, grupo: g, de: [s * 4.2 - 2.2, 0, -4.6], ate: [s * 4.2 + 2.2, 2.2, 1.6], cor: NEGRO });
    for (let k = -1; k <= 1; k++) F.ponta(m, { nome: `garra_${g}_${k + 1}`, grupo: g, a: [s * 4.2 + k * 1.4, 1.0, -4.4], b: [s * 4.2 + k * 1.6, 0.4, -6.4], r0: 1.0, r1: 0.2, n: 1, cor: CINZA });
  }
  // Quadril, cintura fina e peito largo; linha azul no meio do ventre.
  const linha = (x, y, z, face) => (face === 'north' && Math.abs(x) < 0.4 && y < 21 ? AZUL : null);
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 13.2, 0.6], raios: [4.2, 2.6, 3.0], passo: 0.9, cor: NEGRO_ESC, cor_topo: NEGRO, mundo: linha });
  elipsoide(m, { nome: 'cintura', grupo: 'corpo', centro: [0, 17.2, 0], raios: [3.0, 3.6, 2.6], passo: 0.9, cor: NEGRO, mundo: linha });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 22.6, -0.2], raios: [5.4, 3.4, 3.4], passo: 0.9, cor: NEGRO, cor_topo: CINZA,
    mundo: (x, y, z, face) => (face === 'north' && Math.abs(Math.abs(x) - 2.6) < 0.25 ? NEGRO_ESC : linha(x, y, z, face)) });
  F.tubo(m, { nome: 'pescoco', grupo: 'corpo', pts: [[0, 24.8, -0.6, 3.2], [0, 27.0, -1.4, 2.8]], cor: NEGRO, esp: 1 });

  // Braços com punhos grandes.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    elipsoide(m, { nome: 'ombro_' + g, grupo: g, centro: [s * 6.2, 23.4, 0], raios: [2.6, 2.4, 2.6], passo: 0.9, cor: NEGRO, cor_topo: CINZA });
    F.tubo(m, { nome: 'braco_' + g, grupo: g, pts: [[s * 6.6, 22.4, 0, 2.6], [s * 8.0, 18.6, -1.0, 2.4]], cor: NEGRO, esp: 1 });
    F.tubo(m, { nome: 'antebraco_' + g, grupo: g, pts: [[s * 8.0, 18.6, -1.0, 2.8], [s * 8.6, 15.8, -4.0, 3.2]], cor: NEGRO, esp: 1 });
    elipsoide(m, { nome: 'punho_' + g, grupo: g, centro: [s * 8.8, 15.0, -5.4], raios: [2.2, 2.0, 2.0], camadas: 5, cor: NEGRO_ESC, cor_topo: NEGRO });
    cubo(m, { nome: 'cotovelo_' + g, grupo: g, de: [s * 8.0 - 0.5, 18.2, 0.3], ate: [s * 8.0 + 0.5, 19.2, 0.8], cor: AZUL, ruido: 0 });
  }

  // Cabeça: crânio, focinho, olhos vermelhos, crista grande para trás.
  const cab = 'cabeca';
  elipsoide(m, { nome: 'cranio', grupo: cab, centro: [0, 28.8, -2.6], raios: [2.3, 2.1, 2.6], passo: 0.7, cor: NEGRO, cor_topo: CINZA });
  cubo(m, { nome: 'focinho', grupo: cab, de: [-1.5, 27.4, -6.4], ate: [1.5, 29.4, -4.2], cor: NEGRO,
    faces: { north: { pintar: (p) => p.linhaH(0, p.w - 1, p.h - 2, NEGRO_ESC) } } });
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, de: [s * 1.4 - 0.7, 28.9, -5.0], ate: [s * 1.4 + 0.7, 29.6, -4.3], cor: VERMELHO, ruido: 0 });
  F.tubo(m, { nome: 'crista', grupo: cab, pts: [[0, 30.2, -3.6, 2.0], [0, 32.6, -2.8, 2.6], [0, 34.4, -0.6, 2.8], [0, 34.8, 2.4, 2.4], [0, 33.4, 5.0, 1.4], [0, 31.4, 6.2, 0.6]], cor: NEGRO, esp: 1.2 });
  for (const s of [1, -1]) F.ponta(m, { nome: 'crista_lado_' + (s > 0 ? 'dir' : 'esq'), grupo: cab, a: [s * 1.6, 30.4, -2.0], b: [s * 3.4, 32.2, 1.8], r0: 1.2, r1: 0.3, n: 2, cor: CINZA });

  // Asas.
  asa(m, 'asa_dir', 1, [4, 24.5, 2.5]);
  asa(m, 'asa_esq', -1, [-4, 24.5, 2.5]);

  // Cauda-gerador.
  F.tubo(m, { nome: 'cauda_ligacao', grupo: 'cauda', pts: [[0, 12.6, 2.4, 3.4], [0, 11.6, 5.4, 3.0]], cor: NEGRO, esp: 1 });
  gerador(m, 'cauda', [0, 11.0, 9.6], 5.4, 2.6);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 18, voa: true,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['asa_dir', 1], ['asa_esq', -1]],
  });
  return m;
}
module.exports = { montar, asa, gerador };
