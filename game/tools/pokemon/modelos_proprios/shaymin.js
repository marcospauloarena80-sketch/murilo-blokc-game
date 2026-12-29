'use strict';
// Shaymin, Forma Terrestre (#492) — ouriço pequenino e roliço: corpo branco-lilás em ovo deitado sobre
// quatro patinhas curtas; focinho pontudo com narizinho preto, olho verde grande, boquinha aberta rosada;
// uma massa de "grama" verde fofa cobrindo o alto da cabeça e as costas, com tufos em folha arrepiados
// para cima e para trás e algumas pintas amarelas; flor rosa de cinco pétalas no lado esquerdo da cabeça
// (miolo com risquinhos escuros) e folhas verde-escuras grandes encostadas no flanco, abaixo da flor.
// Referência: arte oficial #492 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const BRANCO = '#f2f2fb';
const LILAS = '#cfd0e6';
const GRAMA = '#8cc35e';
const GRAMA_CL = '#a9d77a';
const GRAMA_ESC = '#6ea546';
const FOLHA = '#3f9a45';
const FOLHA_CL = '#5ab25a';
const AMARELO = '#f2cc3a';
const ROSA = '#f19aa6';
const ROSA_CL = '#f8bcc4';
const ROSA_ESC = '#d4707e';
const VERDE_OLHO = '#3fae4a';
const PRETO = '#18161c';
const BOCA = '#b0465a';
const LINGUA = '#ef8a9a';

function montar() {
  const m = P.criar('shaymin', { semente: 492 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 2, 0], 'raiz');
  grupo(m, 'cabeca', [0, 7, -4], 'corpo');
  grupo(m, 'flor', [-6.1, 8.6, -3.4], 'cabeca');
  const PERNAS = [['perna_fd', 1, -3.4], ['perna_fe', -1, -3.4], ['perna_td', 1, 5.6], ['perna_te', -1, 5.6]];
  for (const [g, s, z] of PERNAS) grupo(m, g, [3 * s, 2.6, z], 'corpo');

  // Corpo em ovo deitado, branco com a barriga lilás.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 6.4, 1.6], raios: [5.4, 4.6, 7.4], chao: 1.6, passo: 0.8, cor: LILAS, cor_topo: BRANCO, escala: 2 });
  // Cabeça: focinho pontudo à frente, fundido no corpo.
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 7.2, -5.0], raios: [3.8, 3.6, 3.4], passo: 0.8, cor: LILAS, cor_topo: BRANCO, escala: 2 });
  F.ponta(m, { nome: 'focinho', grupo: 'cabeca', a: [0, 7.0, -7.4], b: [0, 7.3, -10.0], r0: 2.6, r1: 1.0, n: 3, cor: BRANCO, esp: 0.9 });
  cubo(m, { nome: 'nariz', grupo: 'cabeca', de: [-0.6, 6.8, -10.6], ate: [0.6, 7.8, -9.6], cor: PRETO });
  // Boca aberta rosada, na parte de baixo do focinho.
  cubo(m, { nome: 'boca', grupo: 'cabeca', de: [-1.5, 5.0, -8.6], ate: [1.5, 6.6, -6.4], cor: BOCA, escala: 6, semBorda: true,
    faces: { north: { pintar: (p) => { p.preencher(BOCA); P.elipse(p, p.w / 2, p.h * 0.75, p.w * 0.35, p.h * 0.3, LINGUA); } },
      east: { pintar: (p) => { p.preencher(BOCA); P.elipse(p, p.w * 0.3, p.h * 0.75, p.w * 0.3, p.h * 0.3, LINGUA); } }, west: { pintar: (p) => { p.preencher(BOCA); P.elipse(p, p.w * 0.7, p.h * 0.75, p.w * 0.3, p.h * 0.3, LINGUA); } } } });
  // Olhos verdes nas laterais da cabeça, virados um pouco para a frente.
  for (const s of [1, -1]) {
    cubo(m, { nome: s > 0 ? 'olho_dir' : 'olho_esq', grupo: 'cabeca', de: [2.5 * s - 0.6, 7.0, -8.0], ate: [2.5 * s + 0.6, 9.6, -6.2], cor: BRANCO, escala: 6, semBorda: true, rot: [0, 38 * s, 0], origem: [2.5 * s, 8.3, -7.1],
      faces: { [s > 0 ? 'east' : 'west']: { pintar: (p) => {
        P.elipse(p, p.w / 2, p.h / 2, p.w * 0.46, p.h * 0.48, PRETO);
        P.elipse(p, p.w / 2, p.h * 0.55, p.w * 0.36, p.h * 0.36, VERDE_OLHO);
        P.elipse(p, p.w / 2, p.h * 0.58, p.w * 0.16, p.h * 0.2, PRETO);
        P.elipse(p, p.w * (s > 0 ? 0.62 : 0.38), p.h * 0.35, p.w * 0.12, p.h * 0.1, '#ffffff');
      } } } });
  }

  // Massa de grama nas costas e no alto da cabeça.
  const GC = [0, 10.6, 3.2], GR = [6.6, 4.8, 8.2];
  elipsoide(m, { nome: 'grama', grupo: 'corpo', centro: GC, raios: GR, chao: 6.4, passo: 0.8, cor: GRAMA_ESC, cor_topo: GRAMA_CL, escala: 2 });
  // Tufos em folha arrepiados (para cima e para trás), na superfície da grama.
  const tufos = [];
  for (let i = 0; i < 26; i++) {
    const az = (-150 + (i * 137.5) % 300) * Math.PI / 180; // 0 = frente
    const el = (12 + ((i * 53) % 62)) * Math.PI / 180;
    const d = [Math.sin(az) * Math.cos(el), Math.sin(el), -Math.cos(az) * Math.cos(el)];
    const a = [GC[0] + d[0] * GR[0] * 0.88, GC[1] + d[1] * GR[1] * 0.88, GC[2] + d[2] * GR[2] * 0.88];
    if (a[2] < -3.5 && a[1] < 12) continue; // não cobrir o rosto
    const comp = 2.6 + (i % 3) * 0.8;
    const b = [a[0] + d[0] * comp, a[1] + Math.max(0.6, d[1]) * comp * 0.9, a[2] + (d[2] + 0.55) * comp];
    tufos.push(...F.ponta(m, { nome: 'tufo_' + i, grupo: 'corpo', a, b, r0: 2.6, r1: 0.5, n: 2, esp: 0.45, cor: i % 2 ? GRAMA : GRAMA_CL }));
  }
  // Pintas amarelas na grama.
  [[-2.5, 15.2, 0.5], [2.6, 15.0, 3.4], [4.8, 13.4, 6.0], [-4.6, 13.6, 4.8], [0.4, 14.6, 8.0]].forEach(([x, y, z], i) =>
    cubo(m, { nome: 'pinta_' + i, grupo: 'corpo', de: [x - 0.8, y - 0.2, z - 0.5], ate: [x + 0.8, y + 0.6, z + 0.5], cor: AMARELO }));

  // Folhas verde-escuras no flanco esquerdo, sob a flor.
  // (placa no plano local XY girada 90° em Y: x local → −Z do mundo; a folha aponta para trás/baixo.)
  for (const [k, y, z, ang, L] of [[0, 7.6, -2.0, 200, 7.0], [1, 9.0, -1.2, 165, 6.0]]) {
    const ux = Math.cos(ang * Math.PI / 180), uy = Math.sin(ang * Math.PI / 180);
    F.placa(m, { nome: 'folha_' + k, grupo: 'corpo', base: [-5.5 - k * 0.25, y, z], rot: [0, 90, 0], s: 1, esp: 0.5, h: 0.5, ext: [-L - 1, L + 1, -L - 1, L + 1], cor: FOLHA,
      dentro: (x, yy) => { const al = x * ux + yy * uy, at = -x * uy + yy * ux; return al > 0 && al < L && Math.abs(at) <= 2.3 * Math.sin(Math.PI * al / L) ** 0.8; },
      cores: (x, yy) => { const at = -x * uy + yy * ux; return Math.abs(at) < 0.25 ? FOLHA_CL : null; } });
  }
  // Flor rosa de cinco pétalas no lado esquerdo da cabeça (plano YZ, virada para −X).
  const FC = [-6.1, 8.6, -3.4];
  cubo(m, { nome: 'haste', grupo: 'flor', de: [-6.0, 8.0, -4.0], ate: [-2.8, 9.2, -2.8], cor: FOLHA });
  // Pétalas: placas finas em X (plano YZ), giradas em volta do miolo, com a ponta afinando.
  for (let k = 0; k < 5; k++) {
    const ang = k * 72 + 10, r = ang * Math.PI / 180;
    const c = [FC[0] - 0.05, FC[1] + Math.cos(r) * 2.4, FC[2] + Math.sin(r) * 2.4];
    cubo(m, { nome: 'petala_larga_' + k, grupo: 'flor', de: [c[0] - 0.25, c[1] - 1.5, c[2] - 1.2], ate: [c[0] + 0.25, c[1] + 1.5, c[2] + 1.2], cor: ROSA, rot: [ang, 0, 0], origem: c, escala: 4,
      faces: { west: { pintar: (p) => { p.ret(0, 0, p.w, 2, ROSA_CL); p.ret(Math.round(p.w / 2) - 1, p.h - 4, 2, 4, ROSA_ESC); } } } });
    const t = [FC[0] - 0.05, FC[1] + Math.cos(r) * 4.3, FC[2] + Math.sin(r) * 4.3];
    cubo(m, { nome: 'petala_ponta_' + k, grupo: 'flor', de: [t[0] - 0.22, t[1] - 0.6, t[2] - 0.6], ate: [t[0] + 0.22, t[1] + 0.6, t[2] + 0.6], cor: ROSA_CL, rot: [ang + 45, 0, 0], origem: t });
  }
  cubo(m, { nome: 'miolo', grupo: 'flor', de: [FC[0] - 0.45, FC[1] - 0.9, FC[2] - 0.9], ate: [FC[0] + 0.3, FC[1] + 0.9, FC[2] + 0.9], cor: ROSA_ESC, escala: 6,
    faces: { west: { pintar: (p) => { p.preencher(ROSA); for (let k = 0; k < 5; k++) { const a = k * 72 * Math.PI / 180; P.linha(p, p.w / 2 + Math.sin(a) * 1.5, p.h / 2 - Math.cos(a) * 1.5, p.w / 2 + Math.sin(a) * 4, p.h / 2 - Math.cos(a) * 4, '#5a2a34'); } } } } });

  // Patinhas curtas.
  for (const [g, s, z] of PERNAS) {
    cubo(m, { nome: g, grupo: g, de: [3 * s - 1.3, 0, z - 1.4], ate: [3 * s + 1.3, 3.0, z + 1.4], cor: LILAS, faces: { up: { cor: BRANCO } } });
    cubo(m, { nome: g + '_pe', grupo: g, de: [3 * s - 1.4, 0, z - 1.8], ate: [3 * s + 1.4, 1.0, z + 1.2], cor: BRANCO });
  }

  // Desmaio: tomba sobre o lado esquerdo (o da flor); ergue o corpo para a flor não entrar no chão.
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, 2.0, 0, 0], [1.2, 2.0, 0, 0]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 30, extras: { faint: desmaio },
    pernas: [['perna_fd', 1], ['perna_te', 1], ['perna_fe', -1], ['perna_td', -1]],
  });
  return m;
}
module.exports = { montar };
