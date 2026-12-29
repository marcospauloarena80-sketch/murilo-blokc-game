'use strict';
// Glastrier (#896) — cavalo grande e pesado de corpo branco (sombra lilás no peito, na barriga e por dentro
// das pernas); máscara de gelo azul-clara facetada cobrindo testa e focinho, com fendas escuras dos olhos e
// narinas; chifre de gelo alto saindo da testa e coroa de pontas de gelo irradiando para trás e para os
// lados na nuca, orelhas escuras por dentro; pernas brancas que terminam em "botas" de cristais de gelo
// pontudos (as dianteiras maiores) sobre os cascos; cauda branca curta em arco que termina numa corrente
// de lascas de gelo azul pendurada. Observação: o pedido falava em cavalo preto — o preto é o Spectrier
// (#897); a arte oficial e o render HOME do Glastrier mostram o corpo branco, e foi isso que se seguiu.
// Referências: arte oficial #896 e render HOME (só olhadas); mesma anatomia do Glastrier de calyrex_ice.js.
const P = require('./lib/proprio');
const A = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;
const { tubo, ponta } = A;

const BRANCO = '#ffffff';
const BRANCO_SOMBRA = '#e8e8f8';
const LILAS = '#bcb8ec';
const GELO = '#a8ccf8';
const GELO_CL = '#e4f2ff';
const GELO_ESC = '#6c98dc';
const FENDA = '#3a3a5e';

const facetas = (p) => { for (let k = 3; k < p.w + p.h; k += 9) P.linha(p, k, 0, k - p.h, p.h, GELO_CL); };
const facetado = { north: { pintar: facetas }, east: { pintar: facetas }, west: { pintar: facetas }, south: { pintar: facetas } };

function montar() {
  const m = P.criar('glastrier', { semente: 896 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 18, 0], 'raiz');
  grupo(m, 'cabeca', [0, 28, -11], 'corpo');
  grupo(m, 'cauda', [0, 23, 10], 'corpo');
  const pernas = [['pd_dir', 3.8, -6.8], ['pd_esq', -3.8, -6.8], ['pt_dir', 3.8, 6.6], ['pt_esq', -3.8, 6.6]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 17, z], 'raiz');

  // Corpo grande branco com sombra lilás embaixo e no peito.
  const sombra = (cy) => (x, y) => (y < cy - 2.6 ? LILAS : (y < cy - 1.0 ? BRANCO_SOMBRA : null));
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 20.6, 0.4], raios: [6.4, 5.8, 10.8], passo: 1.0, cor: BRANCO, cor_topo: BRANCO, escala: 2, mundo: sombra(20.6) });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 21.0, -7.8], raios: [6.2, 6.2, 4.8], passo: 1.0, cor: BRANCO, cor_topo: BRANCO, mundo: sombra(21.6) });
  // pescoço grosso subindo (lilás na frente da garganta)
  tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1.0, escala: 2, cor: BRANCO, pts: [[0, 21.4, -8.0, 8.4], [0, 25.6, -10.2, 7.0], [0, 29.4, -11.4, 5.4]],
    faces: { north: { pintar: (p) => { p.preencher(BRANCO); p.ret(0, 0, p.w, Math.round(p.h * 0.6), BRANCO_SOMBRA); } } } });

  // Pernas brancas (canelas lilás) e botas de cristais de gelo.
  for (const [g, x, z] of pernas) {
    const fr = z < 0, r = fr ? 1.0 : 0.8;
    cubo(m, { nome: g + '_coxa', grupo: g, de: [x - 2.7, 10.0, z - 2.8], ate: [x + 2.7, 18.6, z + 2.8], cor: BRANCO,
      faces: { [x > 0 ? 'west' : 'east']: { pintar: (p) => { p.preencher(BRANCO); p.ret(0, Math.round(p.h * 0.5), p.w, p.h, BRANCO_SOMBRA); } } } });
    cubo(m, { nome: g + '_canela', grupo: g, de: [x - 1.9, 3.0, z - 1.9], ate: [x + 1.9, 10.6, z + 1.9], cor: BRANCO_SOMBRA,
      faces: { north: { pintar: (p) => { p.preencher(BRANCO); p.ret(0, Math.round(p.h * 0.6), p.w, p.h, LILAS); } } } });
    cubo(m, { nome: g + '_casco', grupo: g, de: [x - 2.0, 0, z - 2.2], ate: [x + 2.0, 2.6, z + 2.0], cor: GELO, faces: { north: { pintar: facetas }, east: { pintar: facetas }, west: { pintar: facetas } } });
    // coroa de cristais em volta do casco, inclinados para fora e para cima
    for (let k = 0; k < 7; k++) {
      const ang = k / 7 * Math.PI * 2 + 0.3, cx = Math.sin(ang), cz = -Math.cos(ang);
      const alto = (k % 2 ? 5.0 : 8.0) * r + (fr && k === 0 ? 2.4 : 0);
      ponta(m, { nome: `${g}_cristal${k}`, grupo: g, a: [x + cx * 1.7, 1.4, z + cz * 1.7], b: [x + cx * 3.4 * r, 1.4 + alto, z + cz * 3.4 * r], r0: 2.3 * r, r1: 0.3, n: 2, esp: 0.8,
        cor: (i) => (i ? GELO_CL : (k % 2 ? GELO_ESC : GELO)) });
    }
  }

  // Cabeça: crânio e focinho brancos, máscara de gelo facetada, fendas dos olhos e narinas.
  const inc = { rot: [-24, 0, 0] };
  cubo(m, { nome: 'cranio', grupo: 'cabeca', de: [-2.4, 28.4, -14.4], ate: [2.4, 32.6, -9.4], cor: BRANCO, ...inc, origem: [0, 30.5, -11.9] });
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.9, 25.6, -18.2], ate: [1.9, 29.2, -13.6], cor: BRANCO, ...inc, origem: [0, 27.4, -15.9], escala: 3,
    faces: { north: { pintar: (p) => { p.preencher(GELO_CL); p.ret(1, Math.round(p.h * 0.55), 2, 2, FENDA); p.ret(p.w - 3, Math.round(p.h * 0.55), 2, 2, FENDA); } }, down: { pintar: (p) => p.preencher(BRANCO) } } });
  cubo(m, { nome: 'mascara', grupo: 'cabeca', de: [-3.1, 29.2, -17.6], ate: [3.1, 33.8, -8.6], cor: GELO, escala: 3, ...inc, origem: [0, 31.4, -13],
    faces: { north: { pintar: (p) => { facetas(p); for (const fx of [0.22, 0.78]) p.ret(Math.round(p.w * fx) - 2, Math.round(p.h * 0.55), 4, 2, FENDA); } },
      east: { pintar: (p) => { facetas(p); p.ret(Math.round(p.w * 0.25), Math.round(p.h * 0.45), 3, 2, FENDA); } },
      west: { pintar: (p) => { facetas(p); p.ret(p.w - Math.round(p.w * 0.25) - 3, Math.round(p.h * 0.45), 3, 2, FENDA); } }, up: { pintar: facetas } } });
  // chifre alto de gelo
  ponta(m, { nome: 'chifre', grupo: 'cabeca', a: [0, 33.0, -12.0], b: [0, 45.0, -9.0], r0: 4.6, r1: 0.6, n: 4, cor: (i) => (i === 3 ? GELO_CL : (i === 1 ? GELO_ESC : GELO)) });
  // espinhos de gelo nas laterais da máscara (bochechas), apontando para fora e para trás
  for (const s of [1, -1]) [[30.2, -15.0, 3.0], [31.6, -12.6, 3.4]].forEach(([y, z, c], i) =>
    ponta(m, { nome: `mascara_esp_${s > 0 ? 'd' : 'e'}${i}`, grupo: 'cabeca', a: [s * 2.6, y, z], b: [s * (2.6 + c), y + 1.4, z + 2.6], r0: 1.8, r1: 0.3, n: 2, cor: i ? GELO_ESC : GELO }));
  // coroa de pontas de gelo na nuca, irradiando para trás e para os lados
  for (const s of [1, -1]) {
    const lado = s > 0 ? 'dir' : 'esq';
    [[2.4, 4.6, 1.4, 2.0], [3.6, 2.4, 3.6, 1.8], [2.6, 0.4, 4.6, 1.6], [1.4, 3.0, 4.8, 1.4]].forEach(([dx, dy, dz, r0], i) =>
      ponta(m, { nome: `gelo_nuca_${lado}${i}`, grupo: 'cabeca', a: [s * 1.6, 32.0, -10.2], b: [s * (1.6 + dx), 32.0 + dy, -10.2 + dz], r0, r1: 0.3, n: 2, cor: i % 2 ? GELO_ESC : GELO }));
    // orelhas: gelo por fora, escuras por dentro
    ponta(m, { nome: 'orelha_' + lado, grupo: 'cabeca', a: [s * 1.6, 32.8, -11.4], b: [s * 2.4, 36.4, -12.0], r0: 1.6, r1: 0.3, n: 2, cor: GELO,
      faces: { north: { pintar: (p) => { p.preencher(GELO); p.ret(1, 0, Math.max(1, p.w - 2), p.h, FENDA); } } } });
  }

  // Cauda branca curta em arco, terminando em corrente de lascas de gelo pendurada.
  tubo(m, { nome: 'cauda_base', grupo: 'cauda', esp: 1.0, cor: BRANCO, pts: [[0, 23.0, 9.8, 1.6], [0, 24.6, 13.0, 1.4], [0, 24.0, 15.6, 1.2]] });
  [[24.0, 15.6, 2.6], [21.2, 16.4, 2.8], [18.2, 16.0, 2.4], [15.4, 16.8, 2.0], [12.8, 16.4, 1.4]].forEach(([y, z, r], i, arr) => {
    const prox = arr[i + 1] || [y - 2.4, z + 0.4, 0.4];
    ponta(m, { nome: 'cauda_gelo_' + i, grupo: 'cauda', a: [0, y, z], b: [(i % 2 ? 0.6 : -0.6), prox[0], prox[1]], r0: r * 1.3, r1: 0.8, n: 1, cor: i % 2 ? GELO_ESC : GELO });
  });
  for (const s of [1, -1]) ponta(m, { nome: 'cauda_lasca_' + (s > 0 ? 'd' : 'e'), grupo: 'cauda', a: [0, 20.4, 16.2], b: [s * 2.4, 18.0, 17.4], r0: 1.4, r1: 0.3, n: 1, cor: GELO_CL });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pd_dir', 1], ['pt_esq', 1], ['pd_esq', -1], ['pt_dir', -1]], andar: 'pernas', passo: 22,
  });
  return m;
}
module.exports = { montar };
