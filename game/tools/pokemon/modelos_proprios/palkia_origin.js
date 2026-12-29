'use strict';
// Palkia Forma Origem (#484, forma Origin) — dragão do espaço em pose de quadrúpede com tronco erguido
// (como um centauro): corpo branco-lavanda; placa do peito grande e estriada descendo pela frente entre as
// patas dianteiras; ombros em cápsulas roxas com as pérolas grandes rosa-pêssego em moldura roxa viradas para fora; bracinhos
// curtos; cabeça com focinho angular em cunha e crista alta pontuda subindo para trás, faixa roxa e olhos vermelhos; duas asas largas em
// barbatana, claras e translúcidas (azul-claro/lavanda com borda lavanda), subindo das costas; tronco e
// pescoço largos; capacete com crista longa jogada para trás; espirais roxas salientes nos flancos; cauda em leque
// de penas-espinho brancas para trás; quatro patas de cavalo dobradas (joelho dianteiro à frente, uma
// dianteira erguida; jarrete traseiro para trás) com cascos azul-claros. Cores clareadas para a luz da prancha.
// Referência: arte oficial de Palkia Origem (só olhada). A forma comum (palkia) é de outra frente.
const P = require('./lib/proprio');
const F = require('./lib/a3_formas');
const A = require('./lib/a4_formas');
const { cubo, grupo, elipsoide, frente } = P;

const BRANCO = '#fcf0ff';
const LAVANDA = '#f2d6ff';
const LAVANDA_ESC = '#dcbcf4';
const ROXO = '#9a58c0';
const ROXO_ESC = '#6e3a92';
const ROSA = '#ff9a8a';
const ROSA_CL = '#ffc8b4';
const ASA = '#e2f0ff';
const ASA_ROSA = '#f8e6ff';
const VERMELHO = '#d42a3a';
const BORDA_ASA = '#c8a8f0';
const VEIO_ASA = '#bcd6fa';
const CASCO = '#d4e8fa';

// Espiral roxa no quadril (anel com miolo), centrada em (y0, z0) no plano lateral.
const espiral = (y0, z0) => (x, y, z) => {
  if (Math.abs(x) < 2.6) return null;
  const r = Math.hypot(y - y0, z - z0);
  return (r > 1.7 && r < 2.6) || r < 0.7 || (Math.abs(y - y0 + 0.2) < 0.4 && z > z0 && r < 2.6) ? ROXO : null;
};

function montar() {
  const m = P.criar('palkia_origin', { semente: 4840 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 2], 'raiz');
  grupo(m, 'tronco', [0, 18, -2], 'corpo');
  grupo(m, 'cabeca', [0, 29, -2.4], 'tronco');
  grupo(m, 'braco_dir', [5.0, 23.0, -1.6], 'tronco');
  grupo(m, 'braco_esq', [-5.0, 23.0, -1.6], 'tronco');
  grupo(m, 'asa_dir', [2.4, 25, 2.2], 'tronco');
  grupo(m, 'asa_esq', [-2.4, 25, 2.2], 'tronco');
  grupo(m, 'cauda', [0, 15, 9], 'corpo');
  const pernas = [['perna_fd', 2.6, -2.0], ['perna_fe', -2.6, -2.0], ['perna_td', 2.8, 7.4], ['perna_te', -2.8, 7.4]];
  for (const [g, x, z] of pernas) grupo(m, g, [x, 14, z], 'corpo');

  // Corpo de baixo (barril) com espirais roxas nos quadris.
  const barril = elipsoide(m, { nome: 'barril', grupo: 'corpo', centro: [0, 14.6, 3.0], raios: [4.8, 4.4, 6.6], passo: 1.0, cor: LAVANDA, cor_topo: BRANCO, mundo: espiral(14.8, 6.6) });

  // Tronco erguido, cintura com faixa roxa.
  elipsoide(m, { nome: 'torso', grupo: 'tronco', centro: [0, 22.4, -1.6], raios: [5.0, 5.8, 4.2], passo: 0.9, cor: LAVANDA, cor_topo: BRANCO,
    mundo: (x, y) => (Math.abs(y - 19.4) < 0.5 ? ROXO : null) });
  // Placa do peito estriada (estreita em cima, larga embaixo) descendo entre as patas da frente.
  const estrias = (p) => { for (let k = 1; k < 6; k++) p.ret(Math.round(p.w * k / 6), 0, 1, p.h, LAVANDA_ESC); p.ret(0, 0, p.w, 1, ROXO); };
  const zp = -5.3;
  cubo(m, { nome: 'placa_alta', grupo: 'tronco', de: [-2.4, 20.0, zp - 0.4], ate: [2.4, 26.4, zp + 1.6], cor: BRANCO, escala: 3, faces: { north: { pintar: estrias } } });
  cubo(m, { nome: 'placa_baixa', grupo: 'tronco', de: [-3.4, 12.4, zp - 0.9], ate: [3.4, 20.2, zp + 1.6], cor: BRANCO, escala: 3, rot: [8, 0, 0], origem: [0, 20.2, zp], faces: { north: { pintar: estrias } } });
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'placa_ponta_dir' : 'placa_ponta_esq', grupo: 'tronco', a: [s * 2.8, 13.4, zp - 0.6], b: [s * 4.2, 10.6, zp - 1.0], r0: 1.6, r1: 0.3, n: 2, esp: 0.6, cor: BRANCO });

  // Ombros: cápsula roxa com a pérola rosada virada para fora.
  for (const s of [1, -1]) {
    elipsoide(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'tronco', centro: [s * 5.0, 24.6, -1.6], raios: [3.0, 3.4, 3.4], passo: 0.8, cor: ROXO_ESC, cor_topo: ROXO });
    elipsoide(m, { nome: s > 0 ? 'perola_dir' : 'perola_esq', grupo: 'tronco', centro: [s * 7.0, 24.6, -1.6], raios: [2.6, 3.8, 3.8], camadas: 8, cor: ROSA, cor_topo: ROSA_CL,
      mundo: (x, y, z) => (Math.hypot(y - 24.6, z + 1.6) > 3.1 ? ROXO : (y > 25.4 && z < -1.8 ? ROSA_CL : null)) });
  }
  // Bracinhos curtos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g, grupo: g, esp: 1, pts: [[s * 5.2, 22.0, -1.8, 1.8], [s * 5.8, 18.6, -3.0, 1.6], [s * 5.4, 16.0, -4.6, 1.4]], cor: (i) => (i === 0 ? ROXO : BRANCO) });
    for (let k = 0; k < 2; k++) F.ponta(m, { nome: `${g}_garra_${k}`, grupo: g, a: [s * (5.0 + k * 0.8), 16.0, -4.8], b: [s * (5.0 + k * 0.8), 14.6, -5.6], r0: 0.6, r1: 0.2, n: 1, cor: LAVANDA_ESC });
  }

  // ---------- Cabeça ----------
  const C = 'cabeca';
  cubo(m, { nome: 'pescoco', grupo: C, de: [-2.2, 26.4, -4.0], ate: [2.2, 29.8, -0.4], cor: LAVANDA });
  cubo(m, { nome: 'cab', grupo: C, de: [-2.6, 28.8, -5.6], ate: [2.6, 33.4, -0.4], cor: BRANCO, faces: { up: { pintar: (p) => p.ret(Math.round(p.w * 0.4), 0, Math.round(p.w * 0.2), p.h, ROXO) } } });
  // Focinho angular: cunha que afina para a frente, com mandíbula separada por um risco.
  F.ponta(m, { nome: 'focinho', grupo: C, a: [0, 30.8, -5.0], b: [0, 30.0, -10.2], r0: 3.6, r1: 1.0, n: 3, esp: 0.8, cor: BRANCO });
  F.ponta(m, { nome: 'mandibula', grupo: C, a: [0, 29.2, -5.0], b: [0, 28.8, -8.6], r0: 2.6, r1: 0.8, n: 2, esp: 0.6, cor: LAVANDA });
  for (const s of [1, -1]) {
    const pint = (p) => { P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.36, p.h * 0.3, '#fff0f0'); P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.2, p.h * 0.26, VERMELHO); P.linha(p, 0, p.h * 0.2, p.w - 1, p.h * 0.3, ROXO_ESC); };
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: C, de: [s > 0 ? 2.55 : -2.85, 30.4, -5.4], ate: [s > 0 ? 2.85 : -2.55, 32.4, -2.8], cor: BRANCO, semBorda: true, ruido: 0, escala: 6, faces: s > 0 ? { east: { pintar: pint } } : { west: { pintar: pint } } });
    // faixas roxas laterais e chifres para trás
    cubo(m, { nome: s > 0 ? 'faixa_dir' : 'faixa_esq', grupo: C, de: [s > 0 ? 2.5 : -2.8, 29.0, -2.8], ate: [s > 0 ? 2.8 : -2.5, 33.0, -0.6], cor: ROXO });
    F.ponta(m, { nome: s > 0 ? 'chifre_dir' : 'chifre_esq', grupo: C, a: [s * 2.2, 32.2, -1.6], b: [s * 3.6, 33.6, 2.6], r0: 2.0, r1: 0.4, n: 2, cor: BRANCO });
  }
  // Crista: lâmina fina (perfil lateral) que sai da testa e se inclina para trás e para cima, afinando em ponta.
  // Vista de frente é estreita (não uma torre de blocos); de lado mostra a varredura para trás.
  const LC = 12.5;
  const cristaDentro = (x, y) => {
    if (x < 0 || x > LC) return false;
    const t = x / LC, c = 0.78 * x, hw = 2.6 * Math.pow(1 - t, 0.85) + 0.25;
    return Math.abs(y - c) < hw;
  };
  A.placa(m, { nome: 'crista', grupo: C, s: 1, base: [0, 32.4, -4.2], rot: [0, -90, 0], dentro: cristaDentro, ext: [0, LC, -3, 12], h: 0.5, esp: 1.4, cor: BRANCO, escala: 3,
    cores: (lx, ly) => (ly - 0.78 * lx > 2.6 * Math.pow(1 - lx / LC, 0.85) - 0.3 ? LAVANDA_ESC : null) });
  A.placa(m, { nome: 'crista_miolo', grupo: C, s: 1, base: [0, 32.4, -4.2], rot: [0, -90, 0], dentro: (x, y) => x < 5 && cristaDentro(x, y) && Math.abs(y - 0.78 * x) < 1.4, ext: [0, 5, -2, 6], h: 0.5, esp: 2.6, cor: BRANCO, escala: 3 });

  // ---------- Asas largas em barbatana ----------
  // Uma por lado: placa larga, clara e translúcida (azul-claro com reflexo lavanda), contorno de barbatana
  // (base estreita, bojo largo, ponta recurvada para trás) com borda lavanda e veios.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'asa_dir' : 'asa_esq';
    // Plano local: comprimento lx (sobe e vai para trás), largura ly (+ = bordo de fuga, para trás/baixo).
    // Rotação [90, -30·s, 75·s] (ordem X, Y, Z): face larga virada para o lado, ponta acima da crista.
    const L = 25;
    const frenteA = (t) => -1.0 * (1 - t) + 2.2 * t * t;
    const larg = (t) => (1.4 + 8.6 * Math.sin(Math.PI * Math.min(1, t * 1.08)) * Math.pow(1 - t, 0.45)) - 1.3 * ((t * 7) % 1) * (t > 0.2 ? 1 : 0);
    const dentro = (x, y) => { const t = x / L; return t >= 0 && t <= 1 && y >= frenteA(t) && y <= frenteA(t) + larg(t); };
    const cores = (lx, ly) => {
      const t = lx / L, v = (ly - frenteA(t)) / Math.max(0.6, larg(t));
      if (v < 0.12 || v > 0.86 || t > 0.94) return BORDA_ASA;
      if (Math.abs(v - 0.45) < 0.05 || Math.abs(t - 0.55 + 0.2 * v) < 0.018) return VEIO_ASA;
      return v < 0.5 ? ASA : ASA_ROSA;
    };
    A.placa(m, { nome: g, grupo: g, s, base: [s * 2.4, 25.0, 2.2], rot: [90, -40, 72], dentro, ext: [0, L, -2, 11], h: 0.6, esp: 0.7, cor: ASA, escala: 3, cores });
  }

  // Espiral roxa saliente no flanco (quadril), por cima do barril.
  for (const s of [1, -1]) {
    const pts = [];
    for (let k = 0; k <= 14; k++) {
      const a = k / 14 * Math.PI * 1.7, r = 3.6 - 2.4 * k / 14;
      const y = 14.6 + Math.sin(a) * r, z = 4.6 - Math.cos(a) * r;
      pts.push([s * (P.lado(barril, y, z) + 0.15), y, z, 0.9]);
    }
    F.tubo(m, { nome: s > 0 ? 'espiral_dir' : 'espiral_esq', grupo: 'corpo', esp: 1, pts, cor: ROXO });
  }

  // ---------- Cauda em leque ----------
  const penas = [[0, 13.2, 21.6], [2.6, 16.6, 21.0], [-2.6, 16.6, 21.0], [5.2, 19.6, 18.6], [-5.2, 19.6, 18.6], [1.4, 20.4, 20.0], [-1.4, 20.4, 20.0]];
  penas.forEach(([x, y, z], i) => F.tubo(m, { nome: 'pena_' + i, grupo: 'cauda', esp: 0.5, pts: [[x * 0.15, 15.4, 9.0, 2.2], [x * 0.55, (15.4 + y) / 2 + 0.6, (9 + z) / 2, 1.8], [x, y, z, 0.4]], cor: (k) => (k === 0 ? LAVANDA : BRANCO) }));
  elipsoide(m, { nome: 'cauda_base', grupo: 'cauda', centro: [0, 15.4, 9.4], raios: [2.2, 2.2, 2.2], camadas: 4, cor: ROXO_ESC, cor_topo: ROXO });

  // ---------- Patas ----------
  // Patas de cavalo dobradas: dianteiras com joelho à frente (a esquerda erguida e dobrada, como na arte),
  // traseiras com jarrete para trás; canelas finas e cascos azul-claros.
  for (const [g, x, z] of pernas) {
    const s = Math.sign(x), tras = z > 0, erguida = g === 'perna_fe';
    let pts;
    if (tras) {
      elipsoide(m, { nome: g + '_coxa', grupo: g, centro: [x, 12.6, z + 0.6], raios: [2.8, 4.2, 3.6], passo: 1.0, cor: LAVANDA, cor_topo: BRANCO, mundo: espiral(12.6, z + 0.6) });
      pts = [[x, 10.4, z + 0.8, 3.4], [x, 6.4, z + 3.4, 2.4], [x, 4.0, z + 2.8, 1.8], [x, 1.8, z + 2.0, 1.8]];
    } else if (erguida) {
      pts = [[x, 14.0, z, 3.6], [x + s * 0.2, 10.0, z - 3.6, 2.8], [x + s * 0.2, 6.6, z - 2.0, 2.0], [x + s * 0.2, 5.0, z - 1.4, 1.8]];
    } else {
      pts = [[x, 14.0, z, 3.6], [x + s * 0.2, 8.4, z - 1.6, 2.8], [x + s * 0.3, 5.0, z - 0.4, 2.0], [x + s * 0.3, 1.8, z - 0.2, 1.8]];
    }
    F.tubo(m, { nome: g + '_perna', grupo: g, esp: 1, pts, cor: (i) => (i >= 2 ? LAVANDA_ESC : LAVANDA) });
    const [xp, yp, zc] = pts[pts.length - 1];
    const y0 = erguida ? yp - 1.6 : 0;
    cubo(m, { nome: g + '_casco', grupo: g, de: [xp - 1.5, y0, zc - 1.7], ate: [xp + 1.5, y0 + 2.0, zc + 1.4], cor: CASCO, faces: { up: { cor: LAVANDA } } });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', andar: 'pernas', passo: 20,
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    extras: {
      ground_idle: [P.rot('asa_dir', [[0, 0, 0, 0], [1.2, 0, -6, 0], [2.4, 0, 0, 0]]), P.rot('asa_esq', [[0, 0, 0, 0], [1.2, 0, 6, 0], [2.4, 0, 0, 0]])],
      cry: [P.rot('asa_dir', [[0, 0, 0, 0], [0.3, 0, -18, -8], [0.8, 0, -18, -8], [1, 0, 0, 0]]), P.rot('asa_esq', [[0, 0, 0, 0], [0.3, 0, 18, 8], [0.8, 0, 18, 8], [1, 0, 0, 0]])],
    },
  });
  void frente;
  return m;
}
module.exports = { montar };
