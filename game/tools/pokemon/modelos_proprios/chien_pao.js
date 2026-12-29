'use strict';
// Chien-Pao (#1002) — felino branco de neve, quadrúpede, peito erguido e cabeça alta: do lábio superior
// pendem duas espadas compridas (cabo escuro com friso verde-água e lâmina de cristal de gelo na ponta),
// espinhos de gelo saindo das bochechas, olhos estreitos azuis, losangos azuis espalhados pelo corpo e
// pela cauda, cauda comprida que sobe e se enrola na ponta, patas com riscos azuis nas garras.
// Referência: arte oficial #1002 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#f8fbfe';
const BRANCO_SOM = '#dbe6ef';
const AZUL = '#4c84b8';
const AZUL_CL = '#9cc4e4';
const AZUL_ESC = '#2c4f74';
const CABO = '#1f3236';
const FRISO = '#4fb6a6';
const CRISTAL = '#cfe8f8';
const CRISTAL_ESC = '#7ea8c8';

// Losangos azuis espalhados (grade com sorteio), pintados por coordenada de mundo.
function manchas(x, y, z, face) {
  const [u, v] = face === 'east' || face === 'west' ? [z, y] : face === 'north' || face === 'south' ? [x, y] : [x, z];
  const T = 4.2, fila = Math.floor(v / T), cu = Math.floor(u / T + (fila % 2) * 0.5);
  const h = Math.abs(Math.sin(cu * 12.9898 + fila * 78.233) * 43758.5453) % 1;
  if (h > 0.62) return null;
  const pu = (cu + 0.5 - (fila % 2) * 0.5) * T + (h - 0.2) * 1.4, pv = (fila + 0.5) * T;
  const d = Math.abs(u - pu) / 1.25 + Math.abs(v - pv) / 0.8;
  if (d > 1) return null;
  return d > 0.62 ? AZUL_ESC : AZUL;
}

function montar() {
  const m = P.criar('chien_pao', { semente: 1002 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 2], 'raiz');
  grupo(m, 'cabeca', [0, 21, -7], 'corpo');
  grupo(m, 'perna_dir', [3.8, 11, -5], 'corpo');
  grupo(m, 'perna_esq', [-3.8, 11, -5], 'corpo');
  grupo(m, 'pata_tras_dir', [4.0, 10, 9], 'corpo');
  grupo(m, 'pata_tras_esq', [-4.0, 10, 9], 'corpo');
  grupo(m, 'cauda', [0, 12, 13], 'corpo');
  grupo(m, 'espada_dir', [2.2, 19.6, -12], 'cabeca');
  grupo(m, 'espada_esq', [-2.2, 19.6, -12], 'cabeca');

  // Corpo comprido e peito erguido.
  const tronco = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 12.6, 3.4], raios: [6.0, 5.4, 9.6], passo: 1.0, cor: BRANCO_SOM, cor_topo: BRANCO });
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 15.2, -4.4], raios: [5.8, 6.4, 5.6], passo: 1.0, cor: BRANCO_SOM, cor_topo: BRANCO });
  const pesc = elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 19.2, -6.2], raios: [4.6, 4.4, 4.4], passo: 1.0, cor: BRANCO });
  F.pintarCubos(m, tronco.cubos.concat(peito.cubos), manchas);
  // Cristais de gelo nos ombros.
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', a: [s * 4.4, 17.4, -1.6], b: [s * 6.6, 20.0, 1.6], r0: 1.6, r1: 0.4, n: 2, esp: 0.6, cor: CRISTAL });

  // Cabeça: crânio largo, focinho curto, orelhas pequenas redondas, olhos estreitos.
  const cab = elipsoide(m, { nome: 'cranio', grupo: 'cabeca', centro: [0, 23.4, -8.4], raios: [4.8, 3.8, 4.4], passo: 0.9, cor: BRANCO_SOM, cor_topo: BRANCO });
  const zf = P.frente(cab, 0, 22);
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-2.6, 19.8, zf - 2.2], ate: [2.6, 23.0, zf + 1.0], cor: BRANCO, escala: 4,
    faces: { north: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 2, 1, 4, 2, AZUL_ESC); p.linhaV(Math.round(p.w / 2), 3, p.h - 3, AZUL_ESC); p.linhaH(2, p.w - 3, p.h - 3, AZUL_ESC); } } } });
  for (const s of [1, -1]) {
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: s > 0 ? [1.0, 23.4, zf - 0.3] : [-3.8, 23.4, zf - 0.3], ate: s > 0 ? [3.8, 25.0, zf + 0.8] : [-1.0, 25.0, zf + 0.8], cor: BRANCO, escala: 6, semBorda: true,
      faces: { north: { pintar: (p) => { // fenda inclinada azul com contorno escuro
        for (let x = 0; x < p.w; x++) { const t = s > 0 ? x / p.w : 1 - x / p.w; const y = Math.round(p.h * (0.7 - 0.45 * t)); p.ret(x, y - 1, 1, 3, AZUL_ESC); p.px(x, y, x > p.w * 0.25 && x < p.w * 0.75 ? AZUL : AZUL_ESC); }
      } } } });
    cubo(m, { nome: s > 0 ? 'orelha_dir' : 'orelha_esq', grupo: 'cabeca', de: [s * 3.6 - 1.2, 26.0, -8.6], ate: [s * 3.6 + 1.2, 28.0, -7.0], cor: BRANCO, rot: [0, 0, s * -18], origem: [s * 3.6, 26, -7.8] });
    // Espinhos de gelo das bochechas.
    F.ponta(m, { nome: s > 0 ? 'bochecha_dir' : 'bochecha_esq', grupo: 'cabeca', a: [s * 4.2, 22.4, -9.0], b: [s * 9.6, 23.4, -8.0], r0: 1.4, r1: 0.3, n: 2, cor: CRISTAL });
    F.ponta(m, { nome: s > 0 ? 'bochecha2_dir' : 'bochecha2_esq', grupo: 'cabeca', a: [s * 4.0, 20.8, -8.0], b: [s * 7.0, 19.6, -6.4], r0: 1.0, r1: 0.3, n: 1, cor: CRISTAL_ESC });
  }
  // Juba de gelo: franja branca sob o queixo.
  for (let k = -2; k <= 2; k++) F.ponta(m, { nome: 'barba_' + (k + 2), grupo: 'cabeca', a: [k * 1.5, 20.2, -10.6], b: [k * 1.7, 17.6, -11.0], r0: 1.4, r1: 0.3, n: 1, cor: BRANCO });

  // Espadas pendentes do lábio: cabo escuro com friso verde-água, guarda e lâmina de cristal.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'espada_dir' : 'espada_esq', n = s > 0 ? 'dir' : 'esq', x = s * 2.2;
    const friso = (p) => { for (let y = 0; y < p.h; y += 4) { p.ret(1, y, p.w - 2, 1, FRISO); p.px(1 + ((y / 4) % 2), y + 1, FRISO); p.px(p.w - 2 - ((y / 4) % 2), y + 2, FRISO); } };
    cubo(m, { nome: 'cabo_' + n, grupo: g, de: [x - 0.75, 7.4, -13.0], ate: [x + 0.75, 20.0, -11.6], cor: CABO, escala: 4,
      faces: { north: { pintar: friso }, east: { pintar: friso }, west: { pintar: friso }, south: { pintar: friso } } });
    cubo(m, { nome: 'guarda_' + n, grupo: g, de: [x - 1.4, 7.0, -13.4], ate: [x + 1.4, 7.8, -11.2], cor: CABO });
    F.ponta(m, { nome: 'lamina_' + n, grupo: g, a: [x, 7.2, -12.3], b: [x, 1.6, -12.6], r0: 2.0, r1: 0.3, n: 3, esp: 0.55, cor: (i) => (i === 1 ? CRISTAL_ESC : CRISTAL) });
  }

  // Pernas: dianteiras retas e altas, traseiras curvadas; patas com riscos azuis.
  const pata = (p) => { for (let k = 1; k <= 3; k++) p.linhaV(Math.round(p.w * k / 4), 0, p.h - 1, AZUL_ESC); };
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    const gd = s > 0 ? 'perna_dir' : 'perna_esq', gt = s > 0 ? 'pata_tras_dir' : 'pata_tras_esq';
    F.tubo(m, { nome: 'perna_' + n, grupo: gd, esp: 1, pts: [[s * 3.8, 13.0, -4.6, 4.2], [s * 3.9, 6.0, -5.4, 3.6], [s * 3.9, 1.4, -5.6, 3.2]], cor: BRANCO });
    cubo(m, { nome: 'pata_' + n, grupo: gd, de: [s * 3.9 - 1.7, 0, -8.0], ate: [s * 3.9 + 1.7, 1.8, -4.2], cor: BRANCO, escala: 4, faces: { north: { pintar: pata } } });
    elipsoide(m, { nome: 'coxa_' + n, grupo: gt, centro: [s * 3.8, 10.6, 9.4], raios: [2.6, 4.0, 3.8], passo: 1.0, cor: BRANCO_SOM, cor_topo: BRANCO });
    F.tubo(m, { nome: 'canela_' + n, grupo: gt, esp: 1, pts: [[s * 3.9, 8.0, 10.8, 3.0], [s * 3.9, 4.0, 12.6, 2.6], [s * 3.9, 1.2, 11.4, 2.6]], cor: BRANCO });
    cubo(m, { nome: 'pata_t_' + n, grupo: gt, de: [s * 3.9 - 1.6, 0, 8.6], ate: [s * 3.9 + 1.6, 1.6, 12.2], cor: BRANCO, escala: 4, faces: { north: { pintar: pata } } });
  }

  // Cauda comprida que sobe e se enrola, com losangos.
  const cauda = F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 1, pts: [[0, 13.0, 12.4, 3.4], [0, 13.6, 17.0, 3.2], [0, 16.0, 21.0, 3.0], [0, 20.4, 22.8, 2.8], [0, 24.2, 21.4, 2.6], [0, 25.4, 18.0, 2.4], [0, 23.6, 15.8, 2.0], [0, 21.2, 16.6, 1.6]], cor: BRANCO });
  F.pintarCubos(m, cauda, (x, y, z, f) => (f === 'east' || f === 'west' ? manchas(x, y, z * 1.3, f) : null));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['espada_dir', 'espada_esq'],
    pernas: [['perna_dir', 1], ['perna_esq', -1], ['pata_tras_dir', -1], ['pata_tras_esq', 1]], andar: 'pernas', passo: 24,
  });
  return m;
}
module.exports = { montar };
