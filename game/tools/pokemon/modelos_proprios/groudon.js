'use strict';
// Groudon (#383) — titã da terra, bípede curvado para a frente: corpo vermelho em placas separadas por
// linhas pretas, barriga e mandíbula cinza; cabeça baixa em cunha com crista de 4 placas vermelhas
// varrendo para trás, olho amarelo de pupila preta sob sobrancelha preta, boca com dentes brancos;
// ombros e cotovelos redondos com espinhos brancos; mãos e pés com garras brancas grandes; coxas
// enormes; espinhos brancos nas costas; cauda grossa com nadadeiras-crista vermelhas e espinhos brancos.
// Referência: arte oficial #383 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a3_formas');
const { cubo, grupo, elipsoide } = P;

const VERMELHO = '#d6402c';
const VERMELHO_CL = '#ec6248';
const VERMELHO_ESC = '#a82c22';
const CINZA = '#9a8f88';
const CINZA_CL = '#b4aaa2';
const CINZA_ESC = '#6e6560';
const PRETO = '#26161c';
const BRANCO = '#f2f0f2';
const BRANCO_SOMBRA = '#cfcbd2';
const AMARELO = '#f4d63a';

// Linhas pretas entre as placas (por coordenada de mundo).
const placas = (x, y, z) => {
  // faixas largas inclinadas (placas) e uma costura longitudinal no alto
  const a = (y * 0.22 + z * 0.1 + 50) % 1;
  return a < 0.1 || (Math.abs(Math.abs(x) - 3.4) < 0.35 && y > 18) ? PRETO : null;
};

function espinho(m, nome, g, a, b, r = 1.3) {
  return F.ponta(m, { nome, grupo: g, a, b, r0: r * 1.35, r1: 0.25, n: 2, cor: (k) => (k === 0 ? BRANCO_SOMBRA : BRANCO) });
}

function montar() {
  const m = P.criar('groudon', { semente: 383 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 2], 'raiz');
  grupo(m, 'cabeca', [0, 22, -7], 'corpo');
  grupo(m, 'braco_dir', [7.2, 21, -3], 'corpo');
  grupo(m, 'braco_esq', [-7.2, 21, -3], 'corpo');
  grupo(m, 'perna_dir', [5.6, 12, 4], 'corpo');
  grupo(m, 'perna_esq', [-5.6, 12, 4], 'corpo');
  grupo(m, 'cauda', [0, 13, 10], 'corpo');

  // Tronco curvado: barriga cinza embaixo/na frente, dorso vermelho em placas.
  const barriga = (x, y, z) => (y < 13.5 || (z < -1.5 && Math.abs(x) < 5.2 && y < 22.5) ? CINZA : null);
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 16.0, 3.0], raios: [7.4, 7.0, 8.6], passo: 1.2, cor: VERMELHO_ESC, cor_topo: VERMELHO,
    mundo: (x, y, z, f) => barriga(x, y, z) || (f === 'down' ? CINZA : placas(x, y, z)) });
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 20.6, -2.6], raios: [6.6, 6.0, 5.6], passo: 1.1, cor: VERMELHO, cor_topo: VERMELHO_CL,
    mundo: (x, y, z) => barriga(x, y, z) || placas(x, y, z) });
  // Espinhos brancos nas costas e ombros.
  for (const s of [1, -1]) {
    espinho(m, `costas_${s > 0 ? 'd' : 'e'}_0`, 'corpo', [s * 4.0, 25.4, -1.0], [s * 6.4, 29.0, 1.4], 1.5);
    espinho(m, `costas_${s > 0 ? 'd' : 'e'}_1`, 'corpo', [s * 5.4, 23.0, 3.6], [s * 8.6, 26.0, 6.4], 1.5);
    espinho(m, `costas_${s > 0 ? 'd' : 'e'}_2`, 'corpo', [s * 6.0, 19.4, 7.6], [s * 8.4, 21.6, 10.6], 1.4);
  }

  // ---------- Cabeça ----------
  const C = 'cabeca';
  const cabPint = { up: { pintar: (p) => { p.ret(0, Math.round(p.h * 0.5), p.w, 1, PRETO); } } };
  cubo(m, { nome: 'cranio', grupo: C, de: [-3.6, 21.0, -14.6], ate: [3.6, 26.4, -6.6], cor: VERMELHO, faces: cabPint });
  cubo(m, { nome: 'focinho', grupo: C, de: [-2.9, 20.6, -17.6], ate: [2.9, 24.6, -14.4], cor: VERMELHO, faces: { up: { cor: VERMELHO_CL } } });
  // bico vermelho descendo sobre a boca
  cubo(m, { nome: 'bico', grupo: C, de: [-2.0, 18.6, -18.2], ate: [2.0, 21.0, -16.4], cor: VERMELHO_ESC });
  // mandíbula cinza grande com dentes
  cubo(m, { nome: 'mandibula', grupo: C, de: [-3.2, 15.4, -16.4], ate: [3.2, 19.4, -8.4], cor: CINZA, faces: { up: { cor: '#3a1a1c' }, down: { cor: CINZA_ESC } } });
  cubo(m, { nome: 'boca', grupo: C, de: [-3.0, 19.4, -16.6], ate: [3.0, 21.0, -9.0], cor: '#3a1a1c' });
  for (const s of [1, -1]) for (let i = 0; i < 3; i++) {
    espinho(m, `dente_${s > 0 ? 'd' : 'e'}_${i}`, C, [s * 2.6, 21.0, -15.6 + i * 2.2], [s * 2.6, 19.2, -15.6 + i * 2.2], 0.9);
    espinho(m, `dente_b_${s > 0 ? 'd' : 'e'}_${i}`, C, [s * 2.4, 18.4, -14.8 + i * 2.2], [s * 2.4, 20.2, -14.8 + i * 2.2], 0.7);
  }
  // olhos amarelos com pupila e sobrancelha preta (nos lados da cara)
  for (const s of [1, -1]) {
    const pint = (p) => {
      p.preencher(VERMELHO);
      P.elipse(p, p.w * 0.5, p.h * 0.58, p.w * 0.36, p.h * 0.3, AMARELO);
      P.elipse(p, p.w * 0.5, p.h * 0.6, p.w * 0.1, p.h * 0.24, PRETO);
      P.linha(p, 0, p.h * 0.18, p.w - 1, p.h * 0.32, PRETO); P.linha(p, 0, p.h * 0.22, p.w - 1, p.h * 0.36, PRETO);
    };
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: C, de: [s > 0 ? 3.5 : -3.9, 22.0, -14.4], ate: [s > 0 ? 3.9 : -3.5, 25.2, -10.6], cor: VERMELHO, semBorda: true, ruido: 0, escala: 5,
      faces: s > 0 ? { east: { pintar: pint } } : { west: { pintar: pint } } });
    // frente: também aparece o olho em 3/4 (borda da cara)
    cubo(m, { nome: s > 0 ? 'olho_f_dir' : 'olho_f_esq', grupo: C, de: [s > 0 ? 2.4 : -3.7, 22.6, -14.9], ate: [s > 0 ? 3.7 : -2.4, 24.6, -14.5], cor: VERMELHO, semBorda: true, ruido: 0, escala: 6,
      faces: { north: { pintar: (p) => { P.elipse(p, p.w / 2, p.h * 0.6, p.w * 0.45, p.h * 0.32, AMARELO); P.elipse(p, p.w / 2, p.h * 0.62, p.w * 0.12, p.h * 0.28, PRETO); P.linha(p, 0, 1, p.w - 1, 1, PRETO); } } } });
  }
  // crista: 4 placas vermelhas subindo e varrendo para trás
  for (let i = 0; i < 4; i++) {
    const z = -13.6 + i * 2.2, alt = 5.4 - i * 0.6;
    F.tubo(m, { nome: 'crista_' + i, grupo: C, esp: 0.45, pts: [[0, 25.6, z, 6.2 - i * 0.6], [0, 25.6 + alt * 0.6, z + 2.0, 5.0 - i * 0.5], [0, 25.6 + alt, z + 4.6, 1.2]],
      cor: (k) => (k === 0 ? VERMELHO : VERMELHO_CL), pintar: (p) => p.ret(0, 0, 1, p.h, PRETO) });
  }

  // ---------- Braços ----------
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    const ombro = elipsoide(m, { nome: g + '_ombro', grupo: g, centro: [s * 7.6, 20.6, -3.0], raios: [3.4, 3.4, 3.4], passo: 1.0, cor: VERMELHO, cor_topo: VERMELHO_CL, mundo: placas });
    void ombro;
    F.tubo(m, { nome: g + '_sup', grupo: g, esp: 1, pts: [[s * 8.0, 19.0, -4.0, 3.6], [s * 8.8, 15.2, -6.6, 3.2]], cor: VERMELHO });
    elipsoide(m, { nome: g + '_cotovelo', grupo: g, centro: [s * 9.0, 14.6, -7.0], raios: [2.6, 2.6, 2.6], passo: 1.0, cor: VERMELHO, cor_topo: VERMELHO_CL });
    F.tubo(m, { nome: g + '_ante', grupo: g, esp: 1, pts: [[s * 9.0, 14.0, -7.6, 3.2], [s * 8.4, 9.4, -10.4, 3.4]], cor: VERMELHO_ESC, pintar: (p) => p.ret(0, Math.round(p.h * 0.5), p.w, 1, PRETO) });
    cubo(m, { nome: g + '_mao', grupo: g, de: [s * 8.4 - 2.0, 7.0, -12.6], ate: [s * 8.4 + 2.0, 9.6, -8.8], cor: VERMELHO });
    for (let k = 0; k < 3; k++) espinho(m, `${g}_garra_${k}`, g, [s * 8.4 + (k - 1) * 1.3, 7.6, -12.0], [s * 8.4 + (k - 1) * 1.6, 4.4, -13.4], 0.9);
    espinho(m, g + '_esp_ombro', g, [s * 9.4, 23.0, -2.6], [s * 10.8, 26.6, 0.2], 1.4);
    espinho(m, g + '_esp_cotovelo', g, [s * 10.4, 15.0, -6.2], [s * 11.2, 16.6, -2.6], 1.2);
    espinho(m, g + '_esp_cotovelo_b', g, [s * 9.4, 12.6, -5.4], [s * 10.6, 10.2, -3.0], 1.0);
  }

  // ---------- Pernas ----------
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [s * 6.6, 10.4, 3.6], raios: [4.0, 4.6, 4.8], passo: 1.1, cor: VERMELHO_ESC, cor_topo: VERMELHO, mundo: placas });
    elipsoide(m, { nome: g + '_joelho', grupo: g, centro: [s * 7.0, 8.4, -0.6], raios: [2.8, 2.8, 2.6], passo: 1.0, cor: VERMELHO, cor_topo: VERMELHO_CL });
    cubo(m, { nome: g + '_canela', grupo: g, de: [s * 6.6 - 2.6, 1.6, -1.6], ate: [s * 6.6 + 2.6, 7.0, 3.4], cor: VERMELHO, faces: { north: { pintar: (p) => p.ret(0, Math.round(p.h * 0.45), p.w, 1, PRETO) } } });
    cubo(m, { nome: g + '_pe', grupo: g, de: [s * 6.6 - 3.0, 0, -4.4], ate: [s * 6.6 + 3.0, 2.4, 3.8], cor: VERMELHO_ESC, faces: { up: { cor: VERMELHO } } });
    for (let k = 0; k < 3; k++) espinho(m, `${g}_garra_${k}`, g, [s * 6.6 + (k - 1) * 2.0, 1.2, -4.0], [s * 6.6 + (k - 1) * 2.4, 0.4, -7.2], 1.1);
    espinho(m, g + '_esp_coxa', g, [s * 9.8, 12.4, 5.0], [s * 10.8, 14.4, 8.6], 1.3);
  }

  // ---------- Cauda ----------
  const cauda = F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 1, pts: [[0, 13.0, 9.0, 8.0], [0, 9.6, 15.0, 6.6], [0, 7.2, 21.0, 5.0], [0, 6.4, 26.0, 3.6], [0, 6.8, 29.6, 2.4]],
    cor: VERMELHO, faces: { down: { cor: CINZA } } });
  void cauda;
  // cristas vermelhas no alto da cauda
  for (let i = 0; i < 4; i++) {
    const z = 16.0 + i * 3.0, y = 9.6 - i * 0.9 + 2.6;
    F.tubo(m, { nome: 'cauda_crista_' + i, grupo: 'cauda', esp: 0.4, pts: [[0, y - 1.2, z, 4.0 - i * 0.4], [0, y + 3.0 - i * 0.3, z + 2.0, 2.4], [0, y + 4.4 - i * 0.4, z + 3.6, 0.8]], cor: VERMELHO_CL, pintar: (p) => p.ret(0, 0, 1, p.h, PRETO) });
  }
  for (const s of [1, -1]) for (let i = 0; i < 3; i++) {
    const z = 13.0 + i * 5.4, y = 11.0 - i * 2.0, w = 3.6 - i * 0.8;
    espinho(m, `cauda_esp_${s > 0 ? 'd' : 'e'}_${i}`, 'cauda', [s * w, y, z], [s * (w + 2.4), y + 0.6, z + 2.0], 1.2);
  }

  const ergue = Math.max(0, -P.caixa(m).min[0]) * 0.9;
  const desce = Math.max(0, ergue - 10.0);
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 18,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    extras: { faint: [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])] },
  });
  return m;
}
module.exports = { montar };
