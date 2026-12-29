'use strict';
// Iron Thorns (#995) — paradoxo futuro do Tyranitar, robô verde-limão: tronco em cone que se funde com a
// cabeça (chifre curto para cima e para trás, bocarra escura com dentes), painéis-janela verde-água
// translúcidos no peito e nos ombros, barriga cinza-chumbo, fileira de espinhos translúcidos verdes nas
// costas, braços curtos com junta escura e garras, pernas grossas com pés de garras escuras e cauda com
// espinhos terminando em ponta. Referência: arte oficial #995 (só olhada).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const GRAU = 180 / Math.PI;
const tubo = (m, o) => o.pts.slice(1).map((b, i) => {
  const a = o.pts[i];
  const d = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], L = Math.hypot(...d);
  const u = d.map(v => v / L), c = [0, 1, 2].map(e => (a[e] + b[e]) / 2), w = (a[3] + b[3]) / 2, e = (o.esp != null ? o.esp : 1) * w, sb = Math.min(0.3, w * 0.25);
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : o.cor;
  return cubo(m, { nome: `${o.nome}_${i}`, grupo: o.grupo, de: [c[0] - w / 2, c[1] - L / 2 - sb, c[2] - e / 2], ate: [c[0] + w / 2, c[1] + L / 2 + sb, c[2] + e / 2],
    cor, rot: [Math.asin(u[2]) * GRAU, 0, Math.atan2(-u[0], u[1]) * GRAU], origem: c, escala: o.escala || 2 });
});
const ponta = (m, o) => { const n = o.n || 3, pts = []; for (let i = 0; i <= n; i++) { const t = i / n; pts.push([0, 1, 2].map(e => o.a[e] + (o.b[e] - o.a[e]) * t).concat([o.r0 + (o.r1 - o.r0) * t])); } return tubo(m, { ...o, pts }); };

const VERDE = '#7cc83a';
const VERDE_CLARO = '#a6e05a';
const VERDE_ESC = '#4e9426';
const JANELA = '#5ec89a';
const JANELA_CLARA = '#9ae8c4';
const CHUMBO = '#3c3c44';
const CHUMBO_CLARO = '#5a5a64';
const BRANCO = '#f0f0f0';

function montar() {
  const m = P.criar('iron_thorns', { semente: 995 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 24, -1], 'corpo');
  grupo(m, 'braco_dir', [7, 18, -1], 'corpo');
  grupo(m, 'braco_esq', [-7, 18, -1], 'corpo');
  grupo(m, 'perna_dir', [5, 9, 0], 'corpo');
  grupo(m, 'perna_esq', [-5, 9, 0], 'corpo');
  grupo(m, 'cauda', [0, 8, 5], 'corpo');

  // Tronco em cone (largo embaixo, afina até a cabeça) com janelas translúcidas pintadas.
  const janelas = (x, y, z) => {
    const ax = Math.abs(x);
    // janela em losango no peito (centro) e duas nos ombros/flancos
    if (z < -2 && Math.abs(x) * 0.9 + Math.abs(y - 18.5) * 0.7 < 1.8) return JANELA;
    if (ax > 3.5 && ax < 7.5 && Math.abs(y - 16) + Math.abs(ax - 5.6) * 0.8 < 2.2 && z < 2) return JANELA;
    return null;
  };
  const tronco = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 15, 0.6], raios: [8.0, 10.4, 6.8], chao: 5, passo: 0.8, cor: VERDE_ESC, cor_topo: VERDE, escala: 3, mundo: janelas });
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 22.4, -0.2], raios: [5.4, 4.2, 5.0], passo: 0.8, cor: VERDE, cor_topo: VERDE_CLARO });
  // Barriga cinza-chumbo (placa arredondada à frente, embaixo).
  elipsoide(m, { nome: 'barriga', grupo: 'corpo', centro: [0, 10.6, -2.6], raios: [5.8, 4.8, 4.6], passo: 0.8, cor: CHUMBO, cor_topo: CHUMBO_CLARO });
  // janelas triangulares nas laterais da barriga
  for (const s of [1, -1]) cubo(m, { nome: 'janela_lado_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', de: [s * 5.6 - 1.4, 9.4, frente(tronco, s * 5.6, 11) - 0.2], ate: [s * 5.6 + 1.4, 13.4, frente(tronco, s * 5.6, 11) + 1.2], cor: JANELA, rot: [0, -s * 30, 0], origem: [s * 5.6, 11, frente(tronco, s * 5.6, 11)] });

  // Cabeça: bloco verde com mandíbula escura aberta e dentes, olhos pequenos, chifre curto.
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-3.6, 25.0, -5.6], ate: [3.6, 29.0, 1.2], cor: VERDE, escala: 3, faces: { north: { pintar: (p) => {
    p.preencher(VERDE);
    for (const fx of [0.22, 0.78]) p.ret(Math.round(p.w * fx) - 1, Math.round(p.h * 0.5), 3, 2, CHUMBO);
  } }, up: { pintar: (p) => p.ret(0, 0, p.w, Math.round(p.h * 0.4), VERDE_CLARO) } } });
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-3.0, 22.4, -6.0], ate: [3.0, 25.4, -1.0], cor: CHUMBO, escala: 3, faces: { north: { pintar: (p) => {
    p.preencher(CHUMBO); for (let k = 0; k < 4; k++) p.ret(Math.round(p.w * (0.15 + k * 0.22)), 0, 2, 2, BRANCO);
  } } } });
  cubo(m, { nome: 'queixo', grupo: 'cabeca', de: [-3.4, 21.6, -6.2], ate: [3.4, 22.6, -1.0], cor: VERDE });
  ponta(m, { nome: 'chifre', grupo: 'cabeca', a: [0, 28.4, -1.6], b: [0, 33.6, 2.6], r0: 2.4, r1: 0.6, cor: VERDE_CLARO, n: 3 });
  for (const s of [1, -1]) ponta(m, { nome: 'orelha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [s * 3.0, 28.4, 0], b: [s * 4.8, 31.0, 2.6], r0: 1.6, r1: 0.4, cor: VERDE, n: 2 });

  // Espinhos translúcidos das costas, do pescoço à base da cauda.
  [[26, 3.2, 5.6], [22.4, 5.0, 6.6], [18.6, 6.4, 7.4], [14.6, 6.0, 7.6], [10.8, 4.4, 7.2]].forEach(([y, h, z], i) => {
    [[3.6, 0, 0.4], [2.4, 0.4, 0.75], [1.0, 0.75, 1]].forEach(([w, a, b], k) => cubo(m, { nome: `espinho_${i}_${k}`, grupo: 'corpo', de: [-0.5, y - w / 2, z + h * a], ate: [0.5, y + w / 2, z + h * b],
      cor: k === 2 ? JANELA_CLARA : JANELA, rot: [-30, 0, 0], origem: [0, y, z] }));
  });

  // Braços curtos para fora: ombro verde, junta escura, antebraço e garras escuras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', n = s > 0 ? 'dir' : 'esq';
    cubo(m, { nome: 'ombro_' + n, grupo: g, de: [s * 6.6 - 2.2, 16.0, -3.4], ate: [s * 6.6 + 2.2, 20.4, 1.0], cor: VERDE });
    cubo(m, { nome: 'junta_' + n, grupo: g, de: [s * 9.2 - 1.2, 16.6, -2.6], ate: [s * 9.2 + 1.2, 19.4, 0.2], cor: CHUMBO });
    cubo(m, { nome: 'antebraco_' + n, grupo: g, de: [s * 11.4 - 1.6, 16.2, -3.2], ate: [s * 11.4 + 1.6, 19.8, 0.8], cor: VERDE_CLARO });
    for (let k = 0; k < 3; k++) cubo(m, { nome: `garra_${n}_${k}`, grupo: g, de: [s * 13.6 - 0.6, 16.4 + k * 1.2, -2.6], ate: [s * 13.6 + 1.0 * s + 0.6, 17.2 + k * 1.2, -1.4], cor: CHUMBO });
    ponta(m, { nome: 'espinho_cotovelo_' + n, grupo: g, a: [s * 11.4, 19.6, 0], b: [s * 12.2, 21.6, 2.0], r0: 1.0, r1: 0.3, cor: CHUMBO, n: 1 });
  }

  // Pernas grossas e pés com garras.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq', n = s > 0 ? 'dir' : 'esq';
    elipsoide(m, { nome: 'coxa_' + n, grupo: g, centro: [s * 6.0, 6.4, 0.2], raios: [3.6, 4.6, 4.2], passo: 0.8, cor: VERDE_ESC, cor_topo: VERDE });
    cubo(m, { nome: 'canela_' + n, grupo: g, de: [s * 6.2 - 2.4, 1.4, -2.4], ate: [s * 6.2 + 2.4, 4.0, 2.2], cor: VERDE });
    cubo(m, { nome: 'pe_' + n, grupo: g, de: [s * 6.2 - 2.8, 0, -5.0], ate: [s * 6.2 + 2.8, 1.6, 2.4], cor: CHUMBO_CLARO });
    for (let k = -1; k <= 1; k++) cubo(m, { nome: `unha_${n}_${k + 1}`, grupo: g, de: [s * 6.2 + k * 1.8 - 0.6, 0, -6.4], ate: [s * 6.2 + k * 1.8 + 0.6, 1.2, -4.8], cor: CHUMBO });
  }

  // Cauda com faixas e espinhos, ponta erguida.
  tubo(m, { nome: 'cauda', grupo: 'cauda', pts: [[0, 8.6, 5.0, 4.4], [0, 6.4, 9.0, 3.6], [0, 5.0, 12.6, 2.8], [0, 5.0, 15.6, 2.0]], cor: (i) => [VERDE, VERDE_ESC, VERDE][i], esp: 1 });
  ponta(m, { nome: 'cauda_ponta', grupo: 'cauda', a: [0, 5.4, 15.6], b: [0, 10.0, 18.0], r0: 1.8, r1: 0.4, cor: VERDE_CLARO, n: 2 });
  for (const s of [1, -1]) ponta(m, { nome: 'cauda_esp_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cauda', a: [s * 1.0, 5.6, 14.4], b: [s * 3.4, 7.8, 15.6], r0: 1.0, r1: 0.3, cor: CHUMBO, n: 1 });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', bracos: [['braco_dir', 1], ['braco_esq', -1]],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pernas', passo: 16,
  });
  return m;
}
module.exports = { montar };
