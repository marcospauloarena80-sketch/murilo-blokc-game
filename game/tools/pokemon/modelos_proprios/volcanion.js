'use strict';
// Volcanion (#721) — quadrúpede robusto vinho, de cabeça baixa: elmo com orelhas pontudas para os lados
// e crista para trás, maxilar e "bigode" amarelos, olhos azuis; peito com losango amarelo; pernas
// grossas em bota com juntas verde-petróleo e garras amarelas; nas costas, o grande arco de "braços"
// tubulares que se unem no alto, com faixas azul-claras, bocais azuis redondos e botões amarelos;
// espinhos curtos na cauda. Referência: arte oficial #721 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const { cubo, grupo, elipsoide } = P;

const VINHO = '#9c2c36';
const VINHO_ESC = '#6c1c26';
const VINHO_CLARO = '#b84450';
const AMARELO = '#eab43c';
const AMARELO_ESC = '#c08a22';
const AZUL = '#5ac6ec';
const JUNTA = '#2f5a62';
const GARRA = '#efcf7a';

function montar() {
  const m = P.criar('volcanion', { semente: 721 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 10, -6.5], 'corpo');
  grupo(m, 'arco', [0, 14, 1.5], 'corpo');
  grupo(m, 'cauda', [0, 9, 7], 'corpo');

  // Pernas em bota.
  for (const [g, x, z] of [['perna_df', 5.6, -4.6], ['perna_ef', -5.6, -4.6], ['perna_dt', 5.2, 5.0], ['perna_et', -5.2, 5.0]]) {
    grupo(m, g, [x, 9, z], 'corpo');
    elipsoide(m, { nome: 'junta_' + g, grupo: g, centro: [x, 8.0, z], raios: [1.8, 1.6, 1.8], camadas: 4, cor: JUNTA });
    elipsoide(m, { nome: 'ombro_' + g, grupo: g, centro: [x * 0.92, 10.0, z], raios: [2.4, 2.0, 2.4], camadas: 4, cor: VINHO, cor_topo: VINHO_CLARO });
    cubo(m, { nome: 'bota_' + g, grupo: g, de: [x - 2.4, 0.6, z - 2.8], ate: [x + 2.4, 7.0, z + 2.6], cor: VINHO,
      faces: { north: { pintar: (p) => p.linhaH(0, p.w - 1, 1, VINHO_CLARO) }, up: { pintar: (p) => p.moldura(VINHO_ESC) } } });
    cubo(m, { nome: 'sola_' + g, grupo: g, de: [x - 2.6, 0, z - 3.2], ate: [x + 2.6, 1.0, z + 2.8], cor: VINHO_ESC });
    for (let k = -1; k <= 1; k++) F.ponta(m, { nome: `garra_${g}_${k + 1}`, grupo: g, a: [x + k * 1.5, 0.8, z - 3.0], b: [x + k * 1.7, 0.2, z - 4.6], r0: 1.0, r1: 0.25, n: 1, cor: GARRA });
  }

  // Tronco e peito com losangos amarelos.
  const gema = (cx, cy, rx, ry) => (p) => { P.losango(p, p.w * cx, p.h * cy, p.w * rx, p.h * ry, AMARELO_ESC); P.losango(p, p.w * cx, p.h * cy, p.w * rx * 0.7, p.h * ry * 0.7, AMARELO); };
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 10.4, 1.2], raios: [5.4, 4.4, 6.4], passo: 0.9, cor: VINHO_ESC, cor_topo: VINHO });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 9.2, -4.2], raios: [4.4, 3.8, 3.0], passo: 0.9, cor: VINHO_ESC, cor_topo: VINHO });
  cubo(m, { nome: 'gema_peito', grupo: 'corpo', de: [-1.4, 6.6, -7.4], ate: [1.4, 10.6, -6.6], cor: VINHO, escala: 4, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => { p.preencher(VINHO_ESC); gema(0.5, 0.5, 0.5, 0.5)(p); } } } });
  for (const s of [1, -1]) cubo(m, { nome: 'gema_lado_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', de: [s * 5.3 - 0.4, 8.6, -0.4], ate: [s * 5.3 + 0.4, 11.4, 2.8], cor: VINHO, escala: 4, semBorda: true, ruido: 0,
    faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => { p.preencher(VINHO); gema(0.5, 0.5, 0.5, 0.5)(p); } } } });

  // Cabeça baixa: elmo vinho, orelhas para os lados, crista para trás, maxilar amarelo, olhos azuis.
  const cab = 'cabeca';
  cubo(m, { nome: 'elmo', grupo: cab, de: [-2.6, 8.6, -10.6], ate: [2.6, 12.6, -6.4], cor: VINHO,
    faces: { north: { pintar: (p) => {
      for (const fx of [0.25, 0.75]) { P.elipse(p, p.w * fx, p.h * 0.45, 1.6, 1.3, '#f4f4f4'); P.elipse(p, p.w * fx, p.h * 0.47, 1.0, 1.0, AZUL); p.px(Math.round(p.w * fx), Math.round(p.h * 0.47), '#1a2a40'); }
      p.linhaH(1, p.w - 2, Math.round(p.h * 0.3), VINHO_ESC);
    } } } });
  cubo(m, { nome: 'focinho', grupo: cab, de: [-2.0, 7.0, -12.0], ate: [2.0, 9.6, -9.0], cor: AMARELO,
    faces: { north: { pintar: (p) => { p.linhaH(1, p.w - 2, Math.round(p.h * 0.55), AMARELO_ESC); p.px(Math.round(p.w * 0.3), 1, VINHO_ESC); p.px(Math.round(p.w * 0.7), 1, VINHO_ESC); } } } });
  cubo(m, { nome: 'nariz', grupo: cab, de: [-0.9, 9.4, -12.0], ate: [0.9, 10.6, -10.2], cor: VINHO });
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    F.ponta(m, { nome: 'orelha_' + l, grupo: cab, a: [s * 2.2, 11.4, -8.4], b: [s * 6.2, 13.4, -7.6], r0: 2.2, r1: 0.3, n: 2, cor: VINHO, esp: 0.6 });
    cubo(m, { nome: 'bochecha_' + l, grupo: cab, de: [s * 2.2 - (s > 0 ? 0 : 1.6), 7.2, -10.2], ate: [s * 2.2 + (s > 0 ? 1.6 : 0), 9.4, -7.0], cor: AMARELO });
  }
  F.ponta(m, { nome: 'crista', grupo: cab, a: [0, 12.2, -8.6], b: [0, 16.2, -3.0], r0: 1.2, r1: 0.3, n: 3, cor: VINHO_CLARO, esp: 4.0, curva: [0, 0.8, 0] });

  // Arco de braços tubulares sobre as costas.
  const pts = [];
  const N = 12;
  for (let i = 0; i <= N; i++) {
    const t = (-12 + i * (204 / N)) * Math.PI / 180;
    pts.push([8.4 * Math.cos(t), 14.6 + 14.2 * Math.sin(t), 1.8 + 1.2 * Math.sin(t), 4.0]);
  }
  F.tubo(m, { nome: 'arco', grupo: 'arco', pts, cor: (i) => (i % 2 ? VINHO : VINHO_CLARO), esp: 1, escala: 2,
    pintar: (p) => p.linhaH(0, p.w - 1, Math.round(p.h * 0.5), AZUL) });
  // bocais azuis e botões amarelos pelo arco (por fora, de frente)
  for (let i = 1; i < N; i += 2) {
    const [x, y, z] = pts[i];
    const nx = x / 8.4, ny = (y - 14.6) / 14.2, n = Math.hypot(nx, ny);
    cubo(m, { nome: 'bocal_' + i, grupo: 'arco', de: [x - 1.0, y - 1.0, z - 2.5], ate: [x + 1.0, y + 1.0, z - 1.6], cor: AZUL, ruido: 0, escala: 4,
      faces: { north: { pintar: (p) => { p.moldura('#2a6a88'); } } } });
    cubo(m, { nome: 'botao_' + i, grupo: 'arco', de: [x + nx / n * 1.8 - 0.8, y + ny / n * 1.8 - 0.6, z - 0.8], ate: [x + nx / n * 1.8 + 0.8, y + ny / n * 1.8 + 0.6, z + 0.8], cor: AMARELO });
  }
  // pontas do arco: aberturas azuis
  for (const k of [0, N]) { const [x, y, z] = pts[k]; cubo(m, { nome: 'boca_arco_' + k, grupo: 'arco', de: [x - 1.6, y - 2.2, z - 1.6], ate: [x + 1.6, y - 1.2, z + 1.6], cor: '#1d3a48' }); }

  // Espinhos da cauda.
  [[0, 12.4, 10.0], [2.4, 10.6, 10.4], [-2.4, 10.6, 10.4]].forEach(([x, y, z], i) => F.ponta(m, { nome: 'cauda_' + i, grupo: 'cauda', a: [x * 0.5, 10.0, 6.8], b: [x, y, z], r0: 1.8, r1: 0.3, n: 2, cor: VINHO_ESC }));

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 16,
    pernas: [['perna_df', 1], ['perna_et', 1], ['perna_ef', -1], ['perna_dt', -1]],
  });
  return m;
}
module.exports = { montar };
