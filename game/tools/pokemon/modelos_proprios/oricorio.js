'use strict';
// Oricorio (#741, estilo Baile) — passarinho vermelho em pose de flamenco: corpo esguio, pescoço curvo,
// cabecinha redonda com o redemoinho branco no alto, olhos azul-violeta semicerrados, bico rosado curto
// com o tufo branco embaixo; uma asa erguida bem alto (comprida, com babados de borda preta) e a outra
// varrendo para baixo e para fora até perto do chão, terminando em leque de penas de ponta preta; atrás,
// a "saia" de babados vermelhos com barra preta; pernas finas rosadas de três dedos.
// Referências: arte oficial #741 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide } = P;

const VERM = '#ef4e5b';
const VERM_ESC = '#cf3b48';
const VERM_CLARO = '#f66b74';
const PRETO = '#2b2225';
const ROSA = '#f2b4b0';
const ROSA_ESC = '#d98d8c';
const BRANCO = '#f7f1f1';
const ESPIRAL = '#e48d96';
const IRIS = '#5146b0';
const PERNA = '#eaa3ab';
const D = Math.PI / 180;

// Barra preta com o topo em festões (babado) na parte de baixo da face: frac = altura da barra.
function babado(frac, n) {
  return (p) => {
    const per = p.w / n;
    for (let x = 0; x < p.w; x++) {
      const k = ((x + 0.5) % per) / per;
      const topo = p.h * (1 - frac) + p.h * frac * 0.45 * (1 - Math.sin(k * Math.PI));
      for (let y = Math.floor(topo); y < p.h; y++) p.px(x, y, PRETO);
    }
  };
}

// Faixa preta larga no meio da prancha da asa, com a borda em festões (babado de saia flamenca).
function listra(p) {
  for (let y = 0; y < p.h; y++) {
    const k = Math.abs(Math.sin((y + 0.5) / p.h * Math.PI * 2));
    const a = Math.round(p.w * (0.3 - 0.08 * k)), b = Math.round(p.w * (0.62 + 0.06 * k));
    for (let x = a; x < b; x++) p.px(x, y, PRETO);
  }
}

// Rotação composta → ângulos de Euler na ordem do Blockbench (X, depois Y, depois Z: M = Rz·Ry·Rx).
function mat(eixo, g) {
  const c = Math.cos(g * D), s = Math.sin(g * D);
  if (eixo === 'x') return [[1, 0, 0], [0, c, -s], [0, s, c]];
  if (eixo === 'y') return [[c, 0, s], [0, 1, 0], [-s, 0, c]];
  return [[c, -s, 0], [s, c, 0], [0, 0, 1]];
}
const mm = (A, B) => A.map((l, i) => [0, 1, 2].map(j => l[0] * B[0][j] + l[1] * B[1][j] + l[2] * B[2][j]));
const mv = (A, v) => A.map(l => l[0] * v[0] + l[1] * v[1] + l[2] * v[2]);
function euler(M) {
  const b = Math.asin(Math.max(-1, Math.min(1, -M[2][0])));
  return [Math.atan2(M[2][1], M[2][2]) / D, b / D, Math.atan2(M[1][0], M[0][0]) / D];
}

// Asa de babados num plano vertical girado psi graus em torno de Y (u = para fora no plano, v = para
// cima), presa no ombro. pts = [[u, v, largura]]. Cada segmento é uma prancha vermelha; do lado
// "ladoBab" (+1 = direita do sentido de percurso, −1 = esquerda) pendem fileiras de penas com barra preta
// em festões. Devolve o último ponto (mundo) e o ângulo final no plano.
function asa(m, nome, g, ombro, psi, pts, o = {}) {
  const Ry = mat('y', psi);
  const mundo = (u, v, n) => { const r = mv(Ry, [u, v, n || 0]); return [ombro[0] + r[0], ombro[1] + r[1], ombro[2] + r[2]]; };
  const peca = (n, cu, cv, cn, du, dv, dn, ang, extra) => {
    const c = mundo(cu, cv, cn), rot = euler(mm(Ry, mat('z', ang)));
    cubo(m, { nome: n, grupo: g, de: [c[0] - du / 2, c[1] - dv / 2, c[2] - dn / 2], ate: [c[0] + du / 2, c[1] + dv / 2, c[2] + dn / 2], rot, origem: c, ...extra });
  };
  const fil = o.fileiras == null ? 2 : o.fileiras;
  for (let i = 0; i < pts.length - 1; i++) {
    const [ua, va, wa] = pts[i], [ub, vb, wb] = pts[i + 1];
    const du = ub - ua, dv = vb - va, L = Math.hypot(du, dv), cu = (ua + ub) / 2, cv = (va + vb) / 2, w = (wa + wb) / 2;
    const ang = Math.atan2(-du, dv) / D, a = ang * D;
    peca(`${nome}_${i}`, cu, cv, 0, w, L + 0.6, o.espessura || 1.2, ang, { cor: i % 2 ? VERM : VERM_CLARO, faces: { up: { cor: VERM_ESC }, north: { pintar: listra }, south: { pintar: listra } } });
    if (i >= (o.semBabado || pts.length)) continue;
    const s = o.ladoBab || 1;
    for (let k = 0; k < fil; k++) {
      // perpendicular à direita do percurso: (cos a, sin a); a barra preta fica para fora.
      const off = w / 2 + 0.8 + k * 1.5;
      const pu = cu + s * Math.cos(a) * off, pv = cv + s * Math.sin(a) * off;
      peca(`${nome}_bab_${i}_${k}`, pu, pv, (1 - k) * 0.45, L + 0.8 - k * 0.4, 2.7, 0.9, ang + (s > 0 ? 90 : -90),
        { cor: k ? VERM_ESC : VERM, faces: { north: { pintar: babado(0.55, 3) }, south: { pintar: babado(0.55, 3) }, down: { cor: PRETO } } });
    }
  }
  const [ul, vl] = pts[pts.length - 1], [up, vp] = pts[pts.length - 2];
  return { fim: mundo(ul, vl), ang: Math.atan2(-(ul - up), vl - vp) / D, mundo, peca };
}

function montar() {
  const m = P.criar('oricorio', { semente: 741 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 8, 0], 'raiz');
  grupo(m, 'cabeca', [0, 16.5, -1.6], 'corpo');
  grupo(m, 'asa_dir', [2.2, 13.6, -0.2], 'corpo');
  grupo(m, 'asa_esq', [-2.2, 14.0, 0.4], 'corpo');
  grupo(m, 'cauda', [0, 11, 2.6], 'corpo');
  grupo(m, 'perna_dir', [1.3, 8.4, 0.6], 'corpo');
  grupo(m, 'perna_esq', [-1.3, 8.4, 0.6], 'corpo');

  // Corpo esguio e pescoço curvo para a frente; cabeça redonda.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 11.6, 0.6], raios: [3.0, 4.2, 3.6], passo: 0.9, cor: VERM_ESC, cor_topo: VERM });
  elipsoide(m, { nome: 'pescoco', grupo: 'corpo', centro: [0, 15.6, -1.4], raios: [2.1, 2.6, 2.2], camadas: 4, cor: VERM, cor_topo: VERM });
  const H = [0, 19.6, -3.2];
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: H, raios: [4.3, 4.2, 4.2], passo: 0.7, cor: VERM, cor_topo: VERM_CLARO, escala: 2 });

  // Olhos semicerrados azul-violeta nas laterais (pálpebra vermelha em cima).
  const pintaOlho = (p) => {
    P.elipse(p, p.w * 0.5, p.h * 0.55, p.w * 0.5, p.h * 0.45, PRETO);
    P.elipse(p, p.w * 0.5, p.h * 0.6, p.w * 0.36, p.h * 0.32, IRIS);
    p.ret(0, 0, p.w, Math.round(p.h * 0.42), VERM);
    p.ret(0, Math.round(p.h * 0.42), p.w, 1, PRETO);
    p.ret(Math.round(p.w * 0.3), Math.round(p.h * 0.55), 1, 1, '#c9c4f2');
  };
  const ze = H[2] - 1.9, ye = H[1] - 0.2, xe = P.lado(cab, ye, ze);
  const olho = { nome: 'olho_dir', grupo: 'cabeca', de: [xe - 0.9, ye - 1.5, ze - 1.6], ate: [xe + 0.25, ye + 1.5, ze + 1.6], cor: VERM, semBorda: true, ruido: 0, escala: 5,
    rot: [0, 30, 0], origem: [xe, ye, ze], faces: { east: { pintar: pintaOlho } } };
  cubo(m, olho); cubo(m, espelhar(olho, 'olho_esq'));

  // Bico rosado curto, ponta curvada para baixo; tufo branco sob o bico.
  const zf = P.frente(cab, 0, H[1] - 0.4);
  cubo(m, { nome: 'bico', grupo: 'cabeca', de: [-0.9, H[1] - 1.3, zf - 1.8], ate: [0.9, H[1] + 0.3, zf + 0.6], cor: ROSA, faces: { down: { cor: ROSA_ESC } } });
  cubo(m, { nome: 'bico_ponta', grupo: 'cabeca', de: [-0.6, H[1] - 2.1, zf - 1.9], ate: [0.6, H[1] - 1.0, zf - 1.0], cor: ROSA_ESC });
  cubo(m, { nome: 'tufo', grupo: 'cabeca', de: [-1.8, H[1] - 3.4, zf - 0.2], ate: [1.8, H[1] - 1.3, zf + 1.8], cor: BRANCO });

  // Redemoinho branco nas laterais do alto da cabeça (disco com espiral rosada), saltando do contorno.
  const espiral = (p) => {
    const cx = p.w / 2, cy = p.h / 2, R = Math.min(p.w, p.h) / 2;
    P.elipse(p, cx, cy, R, R, BRANCO);
    for (let t = 0; t < 4.2 * Math.PI; t += 0.04) { const r = R * 0.85 * t / (4.2 * Math.PI); p.px(cx + Math.cos(t) * r, cy + Math.sin(t) * r, ESPIRAL); }
  };
  const ys = H[1] + 2.3, zs = H[2] - 0.6, xs = P.lado(cab, ys - 0.8, zs) - 0.6;
  const red = { nome: 'redemoinho_dir', grupo: 'cabeca', de: [xs - 1.0, ys - 1.9, zs - 1.9], ate: [xs + 0.5, ys + 1.9, zs + 1.9], cor: VERM, escala: 6, semBorda: true, ruido: 0, rot: [0, 35, 0], origem: [xs, ys, zs],
    faces: { east: { pintar: espiral }, up: { cor: BRANCO } } };
  cubo(m, red); cubo(m, espelhar(red, 'redemoinho_esq'));
  cubo(m, { nome: 'topete', grupo: 'cabeca', de: [-1.2, H[1] + 3.4, H[2] - 1.6], ate: [1.2, H[1] + 4.9, H[2] + 1.4], cor: BRANCO });

  // Asa erguida (−X, lado de longe na arte): sobe alto inclinada para trás, num plano diagonal
  // (aparece larga de frente e de lado); babados de borda preta do lado de baixo/fora.
  asa(m, 'asa_esq', 'asa_esq', [-2.2, 14.0, 0.4], -120, [
    [0, 0, 3.4], [2.8, 2.6, 4.6], [5.4, 6.4, 5.2], [7.4, 11.2, 5.4], [8.4, 16.4, 5.2], [8.4, 21.2, 4.8], [7.4, 24.8, 3.8], [5.6, 27.0, 2.2],
  ], { ladoBab: -1, semBabado: 5, fileiras: 3 });
  // Asa baixa (+X): varre para a frente, para fora e para baixo até perto do chão; leque de penas na ponta.
  const B = asa(m, 'asa_dir', 'asa_dir', [2.2, 13.6, -0.2], 40, [
    [0, 0, 3.0], [3.6, -1.6, 3.6], [7.4, -4.4, 3.6], [10.4, -7.2, 3.4], [12.4, -9.2, 3.0],
  ], { ladoBab: 1, fileiras: 2 });
  // Leque na ponta: penas abertas em volta da direção da asa, pontas pretas.
  const pontaP = (p) => { p.ret(0, 0, p.w, Math.round(p.h * 0.38), PRETO); for (let x = 0; x < p.w; x++) if (x % 3 === 1) p.px(x, Math.round(p.h * 0.38), PRETO); };
  [0, 22, 44, 66].forEach((d, i) => {
    const ang = B.ang + d, a = ang * D, u0 = 12.4, v0 = -9.2, Lp = 4.4;
    const cu = u0 - Math.sin(a) * Lp / 2, cv = v0 + Math.cos(a) * Lp / 2;
    B.peca('leque_' + i, cu, cv, (i - 1.5) * 0.3, 2.2, Lp, 0.8, ang, { cor: i % 2 ? VERM : VERM_CLARO,
      faces: { north: { pintar: pontaP }, south: { pintar: pontaP }, east: { pintar: pontaP }, west: { pintar: pontaP }, up: { cor: PRETO } } });
  });

  // Saia de babados atrás: penas em leque no plano YZ (duas colunas), barra preta na ponta.
  const pontaPreta = (p) => { const h = Math.round(p.h * 0.16); p.ret(0, 0, p.w, h, PRETO); for (let x = 0; x < p.w; x++) if (x % 4 < 2) p.px(x, h, PRETO); };
  const penas = [[-35, 6.0], [-10, 7.6], [15, 8.8], [40, 9.4], [65, 8.6], [88, 6.8]];
  for (const lado of [1, -1]) penas.forEach(([alfa, comp], i) => {
    const ox = lado * 1.5, oy = 11.4, oz = 2.6;
    cubo(m, { nome: `saia_${lado > 0 ? 'd' : 'e'}_${i}`, grupo: 'cauda', de: [ox - 1.6, oy, oz - 1.2], ate: [ox + 1.6, oy + comp, oz + 1.2], cor: i % 2 ? VERM : VERM_CLARO,
      rot: [90 - alfa, lado * 16, 0], origem: [ox, oy, oz], faces: { east: { pintar: pontaPreta }, west: { pintar: pontaPreta }, north: { pintar: pontaPreta }, south: { pintar: pontaPreta }, up: { cor: PRETO }, down: { cor: VERM_ESC } } });
  });

  // Pernas finas rosadas com três dedos para a frente e um atrás.
  const perna = [
    { nome: 'perna_dir', grupo: 'perna_dir', de: [0.95, 0.6, 0.2], ate: [1.65, 8.6, 0.9], cor: PERNA },
    { nome: 'dedo_dir_1', grupo: 'perna_dir', de: [0.95, 0, -2.4], ate: [1.65, 0.6, 0.9], cor: PERNA },
    { nome: 'dedo_dir_2', grupo: 'perna_dir', de: [1.5, 0, -1.9], ate: [2.1, 0.6, 0.6], cor: PERNA, rot: [0, -25, 0], origem: [1.3, 0, 0.5] },
    { nome: 'dedo_dir_3', grupo: 'perna_dir', de: [0.5, 0, -1.9], ate: [1.1, 0.6, 0.6], cor: PERNA, rot: [0, 25, 0], origem: [1.3, 0, 0.5] },
    { nome: 'dedo_dir_4', grupo: 'perna_dir', de: [1.0, 0, 0.8], ate: [1.6, 0.6, 2.0], cor: PERNA },
  ];
  for (const c of perna) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // Asas animadas aqui (pose assimétrica): no desmaio a asa erguida dobra para trás sobre as costas e a
  // baixa desce junto ao corpo, para nada atravessar o chão depois do tombo.
  const asas = {
    ground_idle: [P.rot('asa_esq', [[0, 0, 0, 0], [1.2, 0, 0, 6], [2.4, 0, 0, 0]]), P.rot('asa_dir', [[0, 0, 0, 0], [1.2, 0, 0, 6], [2.4, 0, 0, 0]])],
    ground_walk: [P.rot('asa_esq', [[0, 0, 0, 0], [0.5, 0, 0, 10], [1, 0, 0, 0]]), P.rot('asa_dir', [[0, 0, 0, 0], [0.5, 0, 0, 10], [1, 0, 0, 0]])],
    cry: [P.rot('asa_esq', [[0, 0, 0, 0], [0.25, 0, 0, -20], [0.45, 0, 0, 8], [0.65, 0, 0, -20], [1, 0, 0, 0]]), P.rot('asa_dir', [[0, 0, 0, 0], [0.25, 0, 0, 35], [0.45, 0, 0, 0], [0.65, 0, 0, 35], [1, 0, 0, 0]])],
    faint: [P.rot('asa_esq', [[0, 0, 0, 0], [0.8, 80, 0, 0], [1.2, 80, 0, 0]]), P.rot('asa_dir', [[0, 0, 0, 0], [0.8, 0, 0, -60], [1.2, 0, 0, -60]])],
  };
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', extras: asas,
    pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pernas', passo: 22,
  });
  // Voo: sobe, as duas asas batem (a erguida abre para fora), pernas recolhidas.
  const alt = P.caixa(m).max[1];
  P.animacao(m, 'air_fly', 0.6, true, [
    P.pos('raiz', [[0, 0, alt * 0.4, 0], [0.3, 0, alt * 0.46, 0], [0.6, 0, alt * 0.4, 0]]), P.rot('corpo', [[0, -10, 0, 0], [0.6, -10, 0, 0]]),
    P.rot('asa_esq', [[0, 0, 0, 10], [0.3, 0, 0, 55], [0.6, 0, 0, 10]]), P.rot('asa_dir', [[0, 0, 0, 45], [0.3, 0, 0, -10], [0.6, 0, 0, 45]]),
    P.rot('perna_dir', [[0, -30, 0, 0], [0.6, -30, 0, 0]]), P.rot('perna_esq', [[0, -30, 0, 0], [0.6, -30, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar };
