'use strict';
// Dialga (#483) — dragão do tempo, quadrúpede de aço: corpo azul-marinho percorrido por linhas
// azul-claras; couraça prateada no peito com o diamante azul no centro; pescoço comprido erguido;
// cabeça com crista prateada alta varrendo para trás, placas prateadas nas bochechas, olhos vermelhos;
// leque de lâminas prateadas subindo das costas para trás; cauda longa e afilada; patas grossas com
// argola prateada e garras claras; ombreiras prateadas nas patas da frente.
// Referência: arte oficial #483 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a3_formas');
const { cubo, grupo, elipsoide, frente } = P;

const AZUL = '#4a6aa6';
const AZUL_CL = '#5a7cba';
const AZUL_ESC = '#30477a';
const CIANO = '#96e2fa';
const PRATA = '#dfe6f2';
const PRATA_ESC = '#a8b4ca';
const GEMA = '#4e8cf0';
const GEMA_CL = '#a8d0ff';
const VERMELHO = '#e03a3a';

// Linhas azul-claras pelo corpo (por coordenada de mundo).
const linhas = (x, y, z) => (Math.abs(Math.abs(x) - 3.4 - Math.sin(z * 0.3) * 0.6) < 0.35 && y > 13 ? CIANO : null);

function perna(m, g, x, z, tras) {
  const s = Math.sign(x);
  if (tras) elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 13.6, z + 0.6], raios: [2.8, 4.2, 3.8], passo: 1.1, cor: AZUL_ESC, cor_topo: AZUL,
    mundo: (px, py, pz) => (Math.abs(pz - z - 0.6 + (py - 13.6) * 0.5) < 0.4 ? CIANO : null) });
  else {
    elipsoide(m, { nome: g + '_ombro', grupo: g, centro: [x, 14.0, z], raios: [2.6, 3.6, 3.0], passo: 1.1, cor: AZUL_ESC, cor_topo: AZUL });
    // ombreira prateada
    F.tubo(m, { nome: g + '_ombreira', grupo: g, esp: 0.5, pts: [[x + s * 1.6, 17.4, z - 1.0, 3.6], [x + s * 2.6, 14.6, z - 1.4, 3.0], [x + s * 2.8, 12.0, z - 1.6, 0.8]], cor: PRATA });
  }
  F.tubo(m, { nome: g + '_canela', grupo: g, esp: 1, pts: [[x, 12.0, z, 4.0], [x + s * 0.4, 6.0, z - 0.4, 3.4], [x + s * 0.5, 2.0, z - 0.6, 3.2]], cor: AZUL,
    pintar: (p) => p.ret(Math.round(p.w * 0.45), 0, 1, p.h, CIANO) });
  cubo(m, { nome: g + '_argola', grupo: g, de: [x + s * 0.5 - 2.3, 3.2, z - 2.6], ate: [x + s * 0.5 + 2.3, 5.2, z + 1.8], cor: PRATA, faces: { down: { cor: PRATA_ESC } } });
  cubo(m, { nome: g + '_pe', grupo: g, de: [x + s * 0.5 - 1.9, 0, z - 2.6], ate: [x + s * 0.5 + 1.9, 2.4, z + 1.4], cor: AZUL_ESC });
  for (let k = 0; k < 3; k++) F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [x + s * 0.5 + (k - 1) * 1.3, 1.0, z - 2.4], b: [x + s * 0.5 + (k - 1) * 1.6, 0.25, z - 4.6], r0: 1.0, r1: 0.3, n: 2, cor: PRATA });
}

function montar() {
  const m = P.criar('dialga', { semente: 483 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 15, 2], 'raiz');
  grupo(m, 'pescoco', [0, 19, -6], 'corpo');
  grupo(m, 'cabeca', [0, 33, -8.5], 'pescoco');
  grupo(m, 'cauda', [0, 15, 12], 'corpo');
  grupo(m, 'asa_dir', [1.2, 19, 2], 'corpo');
  grupo(m, 'asa_esq', [-1.2, 19, 2], 'corpo');
  const pernas = [['perna_fd', 4.4, -4.0, false], ['perna_fe', -4.4, -4.0, false], ['perna_td', 4.4, 8.6, true], ['perna_te', -4.4, 8.6, true]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 15, z], 'corpo');

  // Tronco azul-marinho com linhas azul-claras.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 15.6, 2.6], raios: [4.8, 4.6, 9.6], passo: 1.1, cor: AZUL_ESC, cor_topo: AZUL_CL, mundo: linhas });
  // Couraça prateada do peito com o diamante azul.
  const peito = elipsoide(m, { nome: 'couraca', grupo: 'corpo', centro: [0, 16.4, -6.0], raios: [5.0, 4.8, 2.8], passo: 1.0, cor: PRATA_ESC, cor_topo: PRATA });
  const zg = frente(peito, 0, 16.4);
  cubo(m, { nome: 'diamante', grupo: 'corpo', de: [-1.8, 14.0, zg - 0.8], ate: [1.8, 19.0, zg + 0.6], cor: PRATA, semBorda: true, ruido: 0, escala: 6,
    faces: { north: { pintar: (p) => { P.losango(p, p.w / 2, p.h / 2, p.w / 2, p.h / 2, '#2a4c9a'); P.losango(p, p.w / 2, p.h / 2, p.w * 0.38, p.h * 0.4, GEMA); P.losango(p, p.w * 0.42, p.h * 0.38, p.w * 0.12, p.h * 0.12, GEMA_CL); } } } });

  // Pescoço erguido com faixa clara na frente e cristas prateadas na nuca.
  F.tubo(m, { nome: 'pescoco', grupo: 'pescoco', esp: 1, pts: [[0, 18.0, -5.4, 4.6], [0, 23.0, -7.6, 3.8], [0, 28.0, -8.4, 3.4], [0, 33.0, -8.2, 3.0]], cor: AZUL,
    faces: { north: { pintar: (p) => p.ret(Math.round(p.w * 0.35), 0, Math.round(p.w * 0.3), p.h, CIANO) } } });
  for (let i = 0; i < 4; i++) F.ponta(m, { nome: 'nuca_' + i, grupo: 'pescoco', a: [0, 21.0 + i * 3.0, -5.6 - i * 0.6], b: [0, 22.0 + i * 3.0, -2.6 - i * 0.6], r0: 1.6, r1: 0.3, n: 2, esp: 0.5, cor: PRATA });

  // ---------- Cabeça ----------
  const C = 'cabeca';
  cubo(m, { nome: 'cab', grupo: C, de: [-2.6, 32.4, -12.4], ate: [2.6, 37.0, -6.4], cor: AZUL, faces: { up: { cor: AZUL_CL } } });
  cubo(m, { nome: 'focinho', grupo: C, de: [-1.9, 31.8, -16.0], ate: [1.9, 35.4, -12.0], cor: AZUL, faces: { north: { pintar: (p) => p.ret(0, Math.round(p.h * 0.6), p.w, 1, AZUL_ESC) } } });
  cubo(m, { nome: 'queixo', grupo: C, de: [-1.4, 31.0, -14.4], ate: [1.4, 32.2, -9.0], cor: PRATA_ESC });
  // olhos vermelhos nos lados
  for (const s of [1, -1]) {
    const pint = (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.42, p.h * 0.32, '#ffffff'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.26, p.h * 0.28, VERMELHO); P.linha(p, 0, 0, p.w - 1, p.h * 0.25, AZUL_ESC); };
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: C, de: [s > 0 ? 2.5 : -2.8, 34.0, -12.0], ate: [s > 0 ? 2.8 : -2.5, 36.0, -9.4], cor: AZUL, semBorda: true, ruido: 0, escala: 6, faces: s > 0 ? { east: { pintar: pint } } : { west: { pintar: pint } } });
    // placas prateadas das bochechas, para trás
    F.ponta(m, { nome: s > 0 ? 'bochecha_dir' : 'bochecha_esq', grupo: C, a: [s * 2.0, 33.4, -10.4], b: [s * 3.8, 33.0, -5.2], r0: 2.0, r1: 0.4, n: 2, esp: 0.6, cor: PRATA });
    F.ponta(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: C, a: [s * 1.8, 36.2, -9.0], b: [s * 3.6, 38.0, -6.6], r0: 1.2, r1: 0.3, n: 2, cor: PRATA });
  }
  // crista prateada alta varrendo para trás, com faixa azul-clara
  F.tubo(m, { nome: 'crista', grupo: C, esp: 0.55, pts: [[0, 35.8, -12.0, 3.4], [0, 38.6, -9.8, 3.6], [0, 41.6, -7.2, 3.0], [0, 44.0, -4.4, 1.8], [0, 45.0, -2.4, 0.5]], cor: PRATA,
    faces: { east: { pintar: (p) => p.ret(Math.round(p.w * 0.4), 0, Math.max(1, Math.round(p.w * 0.2)), p.h, CIANO) }, west: { pintar: (p) => p.ret(Math.round(p.w * 0.4), 0, Math.max(1, Math.round(p.w * 0.2)), p.h, CIANO) } } });

  // ---------- Lâminas das costas ----------
  const laminas = [[-0.6, 9.0, 4.0, 1.4], [2.0, 12.0, 6.4, 3.0], [4.6, 11.0, 8.4, 4.8], [7.0, 8.0, 9.6, 6.4]];
  for (const s of [1, -1]) laminas.forEach(([z, alt, tras, abre], i) => F.tubo(m, { nome: `lamina_${s > 0 ? 'dir' : 'esq'}_${i}`, grupo: s > 0 ? 'asa_dir' : 'asa_esq', esp: 0.4,
    pts: [[s * 1.4, 19.0, z, 3.2], [s * (1.6 + abre * 0.5), 19.0 + alt * 0.55, z + tras * 0.4, 2.8], [s * (1.8 + abre), 19.0 + alt, z + tras, 0.5]], cor: (k) => (k === 0 ? PRATA_ESC : PRATA) }));

  // ---------- Cauda ----------
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 1, pts: [[0, 15.4, 11.0, 5.0], [0, 13.6, 16.0, 4.0], [0, 12.6, 21.0, 3.0], [0, 12.8, 25.6, 1.8], [0, 13.8, 29.6, 0.5]], cor: AZUL,
    faces: { up: { pintar: (p) => p.ret(Math.round(p.w * 0.4), 0, Math.max(1, Math.round(p.w * 0.2)), p.h, CIANO) } } });

  for (const [g, x, z, tras] of pernas) perna(m, g, x, z, tras);

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 18,
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]],
  });
  return m;
}
module.exports = { montar };
