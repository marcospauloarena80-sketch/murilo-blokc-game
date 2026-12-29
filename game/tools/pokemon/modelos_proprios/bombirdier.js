'use strict';
// Bombirdier (#962) — cegonha branca-lilás esguia: pescoço longo em S, cabecinha com o leque branco atrás,
// olho semicerrado de pálpebra preta (ar convencido), bico longo vermelho de ponta rosada; peito com
// tufinho branco e o "avental" branco que desce do peito até o chão e termina num pé oval virado para a
// frente (onde carrega pedras) — refeito no lote A9: tronco em ovo alto e estreito e a tipoia larga em
// gomos que curva para a frente até o bojo em gota no chão; asas de cobertura branca em festões e rêmiges pretas que clareiam para
// cinza na ponta — a esquerda aberta para fora e para trás, a direita recolhida com as penas pretas
// pendendo atrás; pernas vermelhas finas atrás do avental, garras escuras.
// Referências: arte oficial #962 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide } = P;

const BRANCO = '#fffafd';
const BRANCO_TOPO = '#ffffff';
const LILAS = '#f1e2f2';
const LILAS_SOMBRA = '#d9c6e0';
const PEDRA = '#8b8279';
const PEDRA_CL = '#a69c90';
const PRETO = '#2c2729';
const CINZA = '#6f696c';
const BICO = '#e14d57';
const BICO_PONTA = '#f39295';
const PERNA = '#cc3340';
const GARRA = '#2a2224';
const D = Math.PI / 180;

function mat(eixo, g) {
  const c = Math.cos(g * D), s = Math.sin(g * D);
  if (eixo === 'x') return [[1, 0, 0], [0, c, -s], [0, s, c]];
  if (eixo === 'y') return [[c, 0, s], [0, 1, 0], [-s, 0, c]];
  return [[c, -s, 0], [s, c, 0], [0, 0, 1]];
}
const mm = (A, B) => A.map((l) => [0, 1, 2].map(j => l[0] * B[0][j] + l[1] * B[1][j] + l[2] * B[2][j]));
const mv = (A, v) => A.map(l => l[0] * v[0] + l[1] * v[1] + l[2] * v[2]);
// Euler na ordem do Blockbench (X, depois Y, depois Z: M = Rz·Ry·Rx).
function euler(M) {
  const b = Math.asin(Math.max(-1, Math.min(1, -M[2][0])));
  return [Math.atan2(M[2][1], M[2][2]) / D, b / D, Math.atan2(M[1][0], M[0][0]) / D];
}
// Plano vertical girado psi em torno de Y, preso em "ombro" (u = para fora, v = para cima, n = normal).
// peca(): cubo de tamanho (du, dv, dn) centrado em (cu, cv, cn), girado ang graus no próprio plano.
function plano(m, g, ombro, psi) {
  const Ry = mat('y', psi);
  const mundo = (u, v, n) => { const r = mv(Ry, [u, v, n || 0]); return [ombro[0] + r[0], ombro[1] + r[1], ombro[2] + r[2]]; };
  const peca = (nome, cu, cv, cn, du, dv, dn, ang, extra) => {
    const c = mundo(cu, cv, cn);
    cubo(m, { nome, grupo: g, de: [c[0] - du / 2, c[1] - dv / 2, c[2] - dn / 2], ate: [c[0] + du / 2, c[1] + dv / 2, c[2] + dn / 2], rot: euler(mm(Ry, mat('z', ang))), origem: c, ...extra });
  };
  return { mundo, peca };
}
// Corrente de cubos no plano YZ (x = 0) seguindo pontos {y, z, w, d}: pescoço, bico.
function corrente(m, nome, g, pts, cor) {
  for (let i = 0; i < pts.length - 1; i++) {
    const a = pts[i], b = pts[i + 1];
    const dy = b.y - a.y, dz = b.z - a.z, L = Math.hypot(dy, dz), cy = (a.y + b.y) / 2, cz = (a.z + b.z) / 2, w = (a.w + b.w) / 2, d = (a.d + b.d) / 2;
    cubo(m, { nome: `${nome}_${i}`, grupo: g, de: [-w / 2, cy - L / 2 - 0.25, cz - d / 2], ate: [w / 2, cy + L / 2 + 0.25, cz + d / 2], cor: typeof cor === 'function' ? cor(i) : cor,
      rot: [Math.atan2(dz, dy) / D, 0, 0], origem: [0, cy, cz] });
  }
}
// Cobertura branca com a borda de baixo em festões sobre o preto das rêmiges.
const festoes = (n) => (p) => {
  const per = p.w / n;
  for (let x = 0; x < p.w; x++) {
    const k = ((x + 0.5) % per) / per, lim = p.h * (0.62 + 0.3 * Math.sin(k * Math.PI));
    for (let y = Math.ceil(lim); y < p.h; y++) p.px(x, y, PRETO);
  }
};
const remige = (p) => P.degrade(p, CINZA, PRETO);

// Asa: tira de cobertura branca ao longo da borda (pts [u, v, largura]) e rêmiges pretas penduradas,
// a direção de cada uma (graus a partir de +u) indo de betaIni (perto do corpo) a betaFim (ponta).
function asa(m, g, ombro, psi, pts, o) {
  const pl = plano(m, g, ombro, psi);
  const segs = [];
  for (let i = 0; i < pts.length - 1; i++) {
    const [ua, va, wa] = pts[i], [ub, vb, wb] = pts[i + 1];
    const du = ub - ua, dv = vb - va, L = Math.hypot(du, dv), w = (wa + wb) / 2, ang = Math.atan2(-du, dv) / D, a = ang * D;
    // centro um pouco abaixo da borda (para o lado de baixo do percurso)
    const cu = (ua + ub) / 2 + Math.cos(a) * o.lado * w * 0.35, cv = (va + vb) / 2 + Math.sin(a) * o.lado * w * 0.35;
    pl.peca(`${g}_cob_${i}`, cu, cv, 0, L + 0.6, w, 1.6, ang + (o.lado > 0 ? 90 : -90), { cor: BRANCO, escala: 3,
      faces: { north: { pintar: festoes(2) }, south: { pintar: festoes(2) }, up: { cor: LILAS }, down: { cor: LILAS } } });
    segs.push({ ua, va, ub, vb, w });
  }
  const n = o.n;
  for (let k = 0; k < n; k++) {
    const t = (k + 0.5) / n, si = Math.min(segs.length - 1, Math.floor(t * segs.length)), s = segs[si], f = t * segs.length - si;
    const bu = s.ua + (s.ub - s.ua) * f, bv = s.va + (s.vb - s.va) * f - s.w * 0.45;
    const beta = (o.betaIni + (o.betaFim - o.betaIni) * t) * D, L = o.compIni + (o.compFim - o.compIni) * t;
    const cu = bu + Math.cos(beta) * L / 2, cv = bv + Math.sin(beta) * L / 2;
    pl.peca(`${g}_remige_${k}`, cu, cv, (k % 2 ? 0.25 : -0.25), 2.4, L, 0.5, beta / D - 90, { cor: PRETO, escala: 2,
      faces: { north: { pintar: remige }, south: { pintar: remige }, east: { pintar: remige }, west: { pintar: remige }, up: { cor: CINZA } } });
  }
}

function montar() {
  const m = P.criar('bombirdier', { semente: 962 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0.5], 'raiz');
  grupo(m, 'cabeca', [0, 28, -0.5], 'corpo');
  grupo(m, 'asa_esq', [-4.6, 27.0, 1.0], 'corpo');
  grupo(m, 'asa_dir', [4.8, 27.0, 1.0], 'corpo');
  grupo(m, 'perna_dir', [2.0, 15, 3.6], 'corpo');
  grupo(m, 'perna_esq', [-2.0, 15, 3.4], 'corpo');

  // Tronco esguio em ovo alto (a arte é uma cegonha estreita, não um barril): frente branca, flanco direito
  // sombreado de lilás. Embaixo dele pende a tipoia de penas brancas: uma bolsa larga e funda que desce
  // na frente das pernas, curva para a frente e termina num bojo achatado em gota apoiado no chão.
  const sombra = (rx) => (x, y, z, face) => (x > rx * 0.42 || face === 'east' ? LILAS_SOMBRA : null);
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 24.0, 1.2], raios: [5.3, 8.6, 5.8], passo: 1.0, cor: BRANCO, cor_topo: BRANCO_TOPO, mundo: sombra(5.3) });
  // dorso: as costas descem um pouco mais atrás (onde saem as pernas)
  elipsoide(m, { nome: 'dorso', grupo: 'corpo', centro: [0, 17.6, 3.6], raios: [3.6, 4.0, 3.4], passo: 1.0, cor: LILAS, cor_topo: BRANCO });
  // tipoia: gomos encadeados que estreitam e depois abrem no bojo
  const tip = [[15.4, -0.6, 3.1, 2.8], [12.6, -0.3, 3.2, 2.8], [9.8, -0.6, 3.5, 3.0], [7.2, -1.6, 3.9, 3.3], [5.0, -3.2, 4.5, 3.8]];
  tip.forEach(([y, z, rx, rz], i) => elipsoide(m, { nome: 'tipoia_' + i, grupo: 'corpo', centro: [0, y, z], raios: [rx, 2.0, rz], camadas: 3, cor: BRANCO, cor_topo: BRANCO_TOPO, mundo: sombra(rx) }));
  // bojo em gota deitada: larga atrás, alongada para a frente com a ponta erguida
  elipsoide(m, { nome: 'bojo', grupo: 'corpo', centro: [0, 2.8, -6.2], raios: [5.9, 2.8, 7.0], chao: 0, passo: 0.8, cor: LILAS, cor_topo: BRANCO_TOPO, mundo: sombra(5.9) });
  elipsoide(m, { nome: 'bojo_ponta', grupo: 'corpo', centro: [0, 2.6, -12.6], raios: [3.4, 2.2, 2.8], chao: 0, passo: 0.8, cor: LILAS, cor_topo: BRANCO_TOPO });
  // vinco da bolsa: friso lilás onde a tipoia encosta no bojo (separa a bolsa do chão na leitura)
  cubo(m, { nome: 'bojo_friso', grupo: 'corpo', de: [-4.6, 5.0, -8.6], ate: [4.6, 5.5, -2.6], cor: LILAS_SOMBRA, ocultar: ['down'] });
  // Tufinho branco no peito (a asa direita dobrada à frente).
  cubo(m, { nome: 'tufo_1', grupo: 'corpo', de: [-1.8, 24.0, -5.9], ate: [1.8, 26.6, -4.0], cor: BRANCO_TOPO, rot: [-20, 0, 0], origem: [0, 25.2, -4.9] });
  cubo(m, { nome: 'tufo_2', grupo: 'corpo', de: [-1.2, 22.2, -5.6], ate: [1.2, 24.2, -3.8], cor: BRANCO_TOPO, rot: [-35, 0, 0], origem: [0, 23.2, -4.7] });

  // Pescoço longo em S e cabeça pequena.
  const pesc = [{ y: 29.0, z: -0.6, w: 3.4, d: 3.4 }, { y: 31.6, z: 0.4, w: 2.7, d: 2.7 }, { y: 35.2, z: 1.4, w: 2.4, d: 2.4 }, { y: 38.6, z: 0.4, w: 2.3, d: 2.3 }, { y: 41.0, z: -2.0, w: 2.4, d: 2.4 }, { y: 42.2, z: -3.6, w: 2.5, d: 2.5 }];
  corrente(m, 'pescoco', 'cabeca', pesc, BRANCO_TOPO);
  const H = [0, 43.4, -4.4];
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: H, raios: [2.8, 2.7, 3.5], passo: 0.6, cor: BRANCO, cor_topo: BRANCO_TOPO, escala: 2 });

  // Bico longo, apontando para a frente e um pouco para baixo, afinando; ponta rosada.
  const z0 = P.frente(cab, 0, H[1] - 0.4) + 0.8;
  const bico = [{ y: H[1] - 0.2, z: z0, w: 1.7, d: 1.7 }, { y: H[1] - 0.9, z: z0 - 3.5, w: 1.4, d: 1.4 }, { y: H[1] - 1.6, z: z0 - 7.0, w: 1.1, d: 1.1 }, { y: H[1] - 2.1, z: z0 - 9.4, w: 0.9, d: 0.9 }, { y: H[1] - 2.4, z: z0 - 10.6, w: 0.7, d: 0.7 }];
  corrente(m, 'bico', 'cabeca', bico, (i) => (i >= 3 ? BICO_PONTA : BICO));

  // Olhos semicerrados: pálpebra preta arqueada com cílios para trás.
  const pintaOlho = (p) => {
    for (let x = 0; x < p.w; x++) {
      const t = x / (p.w - 1), y = Math.round(p.h * (0.42 + 0.22 * Math.sin(t * Math.PI)));
      p.px(x, y, PRETO); p.px(x, y - 1, PRETO);
      if (t > 0.25 && t < 0.85) p.px(x, y + 1, '#4a3f48');
    }
    p.px(1, Math.round(p.h * 0.32), PRETO); p.px(0, Math.round(p.h * 0.24), PRETO); p.px(2, Math.round(p.h * 0.26), PRETO);
  };
  const ye = H[1] + 0.5, ze = H[2] - 0.6, xe = P.lado(cab, ye, ze);
  const olho = { nome: 'olho_dir', grupo: 'cabeca', de: [xe - 0.5, ye - 1.0, ze - 1.5], ate: [xe + 0.2, ye + 1.0, ze + 1.5], cor: BRANCO, semBorda: true, ruido: 0, escala: 5,
    rot: [0, -12, 0], origem: [xe, ye, ze], faces: { east: { pintar: pintaOlho } } };
  cubo(m, olho); cubo(m, espelhar(olho, 'olho_esq'));

  // Leque branco atrás no alto da cabeça (lâminas em leque no plano YZ, com sulcos).
  const sulco = (p) => { for (let y = 0; y < p.h; y += 2) p.ret(0, y, p.w, 1, LILAS); };
  [-5, 18, 40, 62].forEach((g, i) => {
    const o = [0, H[1] + 1.7, H[2] + 1.6];
    cubo(m, { nome: 'leque_' + i, grupo: 'cabeca', de: [-0.5, o[1], o[2] - 1.15], ate: [0.5, o[1] + 4.4 - i * 0.25, o[2] + 1.15], cor: BRANCO, escala: 4,
      rot: [g, 0, 0], origem: o, faces: { east: { pintar: sulco }, west: { pintar: sulco } } });
  });

  // Asa esquerda (−X) aberta para fora, para cima e para trás.
  asa(m, 'asa_esq', [-4.6, 27.0, 1.0], -150, [[0, 0, 5.0], [5.0, 4.0, 4.8], [10, 7.6, 4.2], [14.6, 10.4, 3.4], [18.6, 11.8, 2.6]],
    { lado: 1, n: 11, betaIni: -100, betaFim: -8, compIni: 8.5, compFim: 12 });
  // Asa direita (+X) recolhida: cobertura no flanco, rêmiges pretas pendendo para trás.
  asa(m, 'asa_dir', [4.8, 27.0, 1.0], -90, [[-1.5, 1, 5.0], [3.0, -2.0, 4.6], [6.5, -5.5, 3.6]],
    { lado: 1, n: 6, betaIni: -78, betaFim: -64, compIni: 9, compFim: 11 });

  // Pernas vermelhas finas atrás do avental, com joelho para trás e garras escuras.
  const perna = [
    { nome: 'coxa_dir', grupo: 'perna_dir', de: [1.4, 9.0, 2.8], ate: [2.6, 17.0, 4.0], cor: PERNA, rot: [-12, 0, 0], origem: [2.0, 15, 3.4] },
    { nome: 'canela_dir', grupo: 'perna_dir', de: [1.5, 0.6, 3.2], ate: [2.5, 9.6, 4.2], cor: PERNA, rot: [8, 0, 0], origem: [2.0, 9.4, 3.7] },
    { nome: 'dedo_dir_1', grupo: 'perna_dir', de: [1.5, 0, 0.2], ate: [2.5, 0.8, 3.8], cor: PERNA },
    { nome: 'dedo_dir_2', grupo: 'perna_dir', de: [2.2, 0, 0.8], ate: [3.0, 0.8, 3.8], cor: PERNA, rot: [0, -28, 0], origem: [2.0, 0, 3.4] },
    { nome: 'dedo_dir_3', grupo: 'perna_dir', de: [1.0, 0, 0.8], ate: [1.8, 0.8, 3.8], cor: PERNA, rot: [0, 28, 0], origem: [2.0, 0, 3.4] },
    { nome: 'garra_dir', grupo: 'perna_dir', de: [1.6, 0, -0.5], ate: [2.4, 0.6, 0.2], cor: GARRA },
    { nome: 'dedo_dir_tras', grupo: 'perna_dir', de: [1.6, 0, 3.8], ate: [2.4, 0.7, 5.4], cor: PERNA },
  ];
  for (const c of perna) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // Animações: as asas são animadas aqui (pose assimétrica), não pelo gerador.
  const asas = {
    ground_idle: [P.rot('asa_esq', [[0, 0, 0, 0], [1.2, 0, 0, -5], [2.4, 0, 0, 0]]), P.rot('asa_dir', [[0, 0, 0, 0], [1.2, 0, 0, 3], [2.4, 0, 0, 0]])],
    ground_walk: [P.rot('asa_esq', [[0, 0, 0, 0], [0.5, 0, 0, -8], [1, 0, 0, 0]])],
    cry: [P.rot('asa_esq', [[0, 0, 0, 0], [0.3, 0, 0, -25], [0.8, 0, 0, -25], [1, 0, 0, 0]]), P.rot('asa_dir', [[0, 0, 0, 0], [0.3, 0, 0, 40], [0.8, 0, 0, 40], [1, 0, 0, 0]])],
  };
  // Desmaio: o gerador tomba para −X e ergue a raiz pela ponta da asa aberta; a asa aberta dobra para
  // cima (fica deitada no chão depois do tombo) e o corpo desce até o flanco encostar no chão.
  const cx = P.caixa(m), ergue = Math.max(0, -cx.min[0]) * 0.9 * 0.97;
  const desce = Math.max(0, ergue - 7.6);
  asas.faint = [P.rot('asa_esq', [[0, 0, 0, 0], [0.8, 0, 0, -75], [1.2, 0, 0, -75]]), P.rot('asa_dir', [[0, 0, 0, 0], [0.8, 0, 0, 20], [1.2, 0, 0, 20]]),
    P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', pernas: [['perna_dir', 1], ['perna_esq', -1]], andar: 'pernas', passo: 18, extras: asas,
  });
  // Voo: sobe, inclina para a frente, as duas asas abertas batendo e as pernas para trás.
  const alt = cx.max[1];
  P.animacao(m, 'air_fly', 0.8, true, [
    P.pos('raiz', [[0, 0, alt * 0.5, 0], [0.4, 0, alt * 0.56, 0], [0.8, 0, alt * 0.5, 0]]),
    P.rot('corpo', [[0, -14, 0, 0], [0.8, -14, 0, 0]]),
    P.rot('asa_esq', [[0, 0, 0, -30], [0.4, 0, 0, 25], [0.8, 0, 0, -30]]),
    P.rot('asa_dir', [[0, 0, 0, 95], [0.4, 0, 0, 40], [0.8, 0, 0, 95]]),
    P.rot('perna_dir', [[0, -40, 0, 0], [0.8, -40, 0, 0]]), P.rot('perna_esq', [[0, -40, 0, 0], [0.8, -40, 0, 0]]),
  ]);
  return m;
}
module.exports = { montar };
