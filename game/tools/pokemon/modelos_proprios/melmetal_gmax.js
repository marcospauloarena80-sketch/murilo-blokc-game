'use strict';
// Melmetal Gigantamax (#809, forma Gmax) — o metal líquido escorre e se avoluma: o corpo vira um ARCO
// largo de duas pernas cromadas compridas que descem em diagonal a partir de uma corcova central e
// terminam em pés espalhados como gotas no chão (porca cinza-escura grudada em cada pé); cabeça pequena no
// alto da corcova: cúpula prateada, porca sextavada dourada deitada em volta e o olho = porca prateada
// com furo preto virada para a frente; braço ESQUERDO colossal — ombro com porcas escuras, braço curto e
// um punho em forma de ovo/gota cromado maior que o corpo inteiro, cravejado de porcas-cubo escuras; braço
// direito pequeno com punho redondo e uma porca escura; anel de bolinhas vermelhas (energia Gigantamax)
// subindo do alto da cabeça. Cromo com contraste forte (base escura, alto quase branco).
// Referência: arte oficial e render HOME da forma (só olhados). Paleta a partir de melmetal.js.
const P = require('./lib/proprio');
const { cubo, grupo, elipsoide } = P;

const PRATA = '#3a3c44';
const PRATA_CL = '#f6f7fa';
const PRATA_MED = '#b9bcc4';
const PORCA = '#3c3d43';
const PORCA_CL = '#56575e';
const OURO = '#e2bd5a';
const OURO_ESC = '#a9842c';
const PRETO = '#141418';
const VERMELHO = '#e0304a';

// Prisma sextavado (como em melmetal.js).
function porca(m, nome, g, c, R, len, eixo, cor, faces) {
  const a = R / 2, b = R * Math.sqrt(3) / 2, h = len / 2;
  return [0, 60, 120].map((ang, k) => {
    let de, ate, rot;
    if (eixo === 'y') { de = [c[0] - a, c[1] - h, c[2] - b]; ate = [c[0] + a, c[1] + h, c[2] + b]; rot = [0, ang, 0]; }
    else if (eixo === 'x') { de = [c[0] - h, c[1] - a, c[2] - b]; ate = [c[0] + h, c[1] + a, c[2] + b]; rot = [ang, 0, 0]; }
    else { de = [c[0] - a, c[1] - b, c[2] - h]; ate = [c[0] + a, c[1] + b, c[2] + h]; rot = [0, 0, ang]; }
    return cubo(m, { nome: `${nome}_${k}`, grupo: g, de, ate, cor: k === 1 ? cor : (k === 0 ? P.mult(cor, 1.06) : P.mult(cor, 0.94)), rot, origem: c, faces });
  });
}
// Cubo escuro "cravado" (porca-cubo da arte): girado, com face da frente um pouco mais clara.
function bloco(m, nome, g, c, t, rot) {
  return cubo(m, { nome, grupo: g, de: [c[0] - t, c[1] - t, c[2] - t], ate: [c[0] + t, c[1] + t, c[2] + t], cor: PORCA, rot, origem: c,
    faces: { north: { cor: PORCA_CL }, up: { cor: PORCA_CL } } });
}
// Metal líquido: cadeia de elipsoides sobrepostos por pontos [x, y, z, r] (pernas, braços).
function gotas(m, nome, g, pts, o = {}) {
  pts.forEach(([x, y, z, r], i) => elipsoide(m, { nome: `${nome}_${i}`, grupo: g, centro: [x, y, z], raios: [r, r * (o.ry || 1), r * (o.rz || 0.95)],
    passo: o.passo || 1.1, chao: o.chao, cor: o.cor || PRATA, cor_topo: o.topo || PRATA_CL }));
}

function montar() {
  const m = P.criar('melmetal_gmax', { semente: 8091 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [3, 19, 0], 'raiz');
  grupo(m, 'cabeca', [6.5, 23.5, 0], 'corpo');
  grupo(m, 'perna_dir', [5, 19, 0], 'corpo');
  grupo(m, 'perna_esq', [1, 19, 0], 'corpo');
  grupo(m, 'braco_dir', [9, 24.5, 0], 'corpo');
  grupo(m, 'braco_esq', [1, 27, 0], 'corpo');

  // Corcova central do arco.
  elipsoide(m, { nome: 'corcova', grupo: 'corpo', centro: [3.2, 20.0, 0], raios: [8.0, 4.6, 5.4], passo: 0.8, cor: PRATA, cor_topo: PRATA_CL });

  // Pernas do arco: afinam no meio e se espalham em gota no pé.
  gotas(m, 'perna_dir', 'perna_dir', [[6.6, 18.4, 0, 5.0], [8.0, 16.4, 0, 4.4], [9.4, 14.4, 0, 3.9], [10.6, 12.4, 0, 3.6], [11.7, 10.4, 0, 3.4], [12.7, 8.4, 0, 3.5], [13.5, 6.4, 0, 3.8], [14.1, 4.6, 0, 4.2]], { passo: 0.8 });
  elipsoide(m, { nome: 'pe_dir', grupo: 'perna_dir', centro: [15.0, 1.8, -0.2], raios: [6.4, 2.8, 5.8], passo: 0.8, chao: 0, cor: PRATA, cor_topo: PRATA_CL });
  bloco(m, 'pe_dir_porca', 'perna_dir', [20.6, 1.8, -1.6], 1.9, [0, -20, 0]);
  gotas(m, 'perna_esq', 'perna_esq', [[0.0, 18.4, 0, 5.0], [-1.4, 16.4, 0, 4.4], [-2.8, 14.4, 0, 3.9], [-4.0, 12.4, 0, 3.6], [-5.1, 10.4, 0, 3.4], [-6.1, 8.4, 0, 3.5], [-6.9, 6.4, 0, 3.8], [-7.5, 4.6, 0, 4.3]], { passo: 0.8 });
  elipsoide(m, { nome: 'pe_esq', grupo: 'perna_esq', centro: [-8.2, 1.8, -0.4], raios: [6.8, 2.8, 6.2], passo: 0.8, chao: 0, cor: PRATA, cor_topo: PRATA_CL });
  bloco(m, 'pe_esq_porca', 'perna_esq', [-8.6, 2.0, -6.0], 2.1, [0, 15, 0]);

  // Cabeça pequena: pescoço, porca dourada deitada, cúpula prateada e o olho-porca virado para a frente.
  elipsoide(m, { nome: 'pescoco', grupo: 'cabeca', centro: [6.4, 23.8, 0], raios: [3.4, 2.0, 3.4], camadas: 3, cor: PRATA_MED, cor_topo: PRATA_CL });
  porca(m, 'porca_cabeca', 'cabeca', [6.6, 26.4, -0.2], 4.8, 2.6, 'y', OURO, { up: { cor: OURO_ESC } });
  elipsoide(m, { nome: 'cupula', grupo: 'cabeca', centro: [6.4, 29.4, 0.4], raios: [3.4, 3.0, 3.4], passo: 0.7, cor: PRATA, cor_topo: PRATA_CL });
  porca(m, 'olho', 'cabeca', [6.6, 24.0, -4.4], 2.4, 2.2, 'z', PRATA_MED, {
    north: { cor: PRATA_CL, pintar: (p) => { P.elipse(p, p.w / 2, p.h / 2, p.w * 0.3, p.h * 0.3, PRETO); } } });
  // Energia Gigantamax: anel de bolinhas vermelhas encadeadas subindo da cúpula.
  for (let i = 0; i < 9; i++) {
    const a = i * 40 * Math.PI / 180, r = 3.2, y = 32.2 + i * 0.32, t = 0.55 - i * 0.025;
    const c = [6.4 + Math.sin(a) * r * Math.min(1, i / 2), y, 0.4 - Math.cos(a) * r * Math.min(1, i / 2)];
    cubo(m, { nome: 'gmax_' + i, grupo: 'cabeca', de: [c[0] - t, c[1] - t, c[2] - t], ate: [c[0] + t, c[1] + t, c[2] + t], cor: VERMELHO, ruido: 0 });
    if (i < 8) { // elo entre bolinhas (nada solto)
      const r2 = 3.2, a2 = (i + 1) * 40 * Math.PI / 180, f2 = Math.min(1, (i + 1) / 2);
      const c2 = [6.4 + Math.sin(a2) * r2 * f2, y + 0.32, 0.4 - Math.cos(a2) * r2 * f2];
      const mm = [(c[0] + c2[0]) / 2, (c[1] + c2[1]) / 2, (c[2] + c2[2]) / 2], e = 0.28;
      cubo(m, { nome: 'gmax_elo_' + i, grupo: 'cabeca', de: [mm[0] - e, mm[1] - e, mm[2] - e], ate: [mm[0] + e, mm[1] + e, mm[2] + e], cor: P.mult(VERMELHO, 0.85), ruido: 0 });
    }
  }

  // Braço esquerdo colossal: porcas escuras no ombro, braço curto e o punho-gota gigante.
  porca(m, 'ombro_esq', 'braco_esq', [0.6, 26.8, 0], 2.6, 3.4, 'x', PORCA);
  gotas(m, 'braco_esq', 'braco_esq', [[-1.2, 27.6, -0.4, 3.0], [-4.0, 28.2, -1.0, 3.2]], { cor: PRATA_MED });
  porca(m, 'cotovelo_esq', 'braco_esq', [-6.2, 28.0, -1.2], 3.0, 2.8, 'x', PORCA);
  const ovo = elipsoide(m, { nome: 'punho_esq', grupo: 'braco_esq', centro: [-13.2, 23.4, -2.0], raios: [9.0, 8.0, 7.8], passo: 1.1, cor: PRATA, cor_topo: PRATA_CL });
  elipsoide(m, { nome: 'punho_esq_ponta', grupo: 'braco_esq', centro: [-18.6, 17.4, -3.0], raios: [6.6, 6.0, 6.2], passo: 1.0, cor: PRATA, cor_topo: PRATA_MED });
  bloco(m, 'punho_porca_frente', 'braco_esq', [-13.0, 22.6, P.frente(ovo, -13.0, 22.6) + 0.8], 2.0, [0, 12, 18]);
  bloco(m, 'punho_porca_cima', 'braco_esq', [-11.0, 30.6, -4.2], 1.8, [20, 0, 25]);
  bloco(m, 'punho_porca_ponta', 'braco_esq', [-23.4, 13.6, -3.6], 2.0, [0, 20, 40]);
  bloco(m, 'punho_porca_baixo', 'braco_esq', [-16.4, 12.6, -5.4], 1.7, [10, -15, 0]);
  bloco(m, 'punho_porca_tras', 'braco_esq', [-14.0, 24.0, 5.4], 1.8, [0, 30, 10]);

  // Braço direito pequeno: porca no ombro, braço de gotas e punho redondo com porca escura.
  porca(m, 'ombro_dir', 'braco_dir', [10.6, 24.6, 0], 1.8, 2.4, 'x', PORCA);
  gotas(m, 'braco_dir', 'braco_dir', [[11.4, 23.6, -0.6, 1.9], [13.2, 22.0, -1.0, 1.9]], { cor: PRATA_MED });
  elipsoide(m, { nome: 'punho_dir', grupo: 'braco_dir', centro: [15.6, 20.0, -1.2], raios: [2.9, 2.8, 2.8], passo: 0.8, cor: PRATA, cor_topo: PRATA_CL });
  bloco(m, 'punho_dir_porca', 'braco_dir', [17.8, 21.4, -1.4], 1.3, [0, 0, -20]);

  // Desmaio próprio: o arco tomba de costas (gira em X), apoiado nas costas do punho e nas pernas.
  const ang = 80 * Math.PI / 180;
  let menor = Infinity;
  for (const c of m.cubos) {
    const [rx, ry, rz] = (c.rotacao || [0, 0, 0]).map(g => g * Math.PI / 180), o = c.origem || c.from;
    for (let i = 0; i < 8; i++) {
      let p = [(i & 1 ? c.to[0] : c.from[0]) - o[0], (i & 2 ? c.to[1] : c.from[1]) - o[1], (i & 4 ? c.to[2] : c.from[2]) - o[2]];
      p = [p[0], p[1] * Math.cos(rx) - p[2] * Math.sin(rx), p[1] * Math.sin(rx) + p[2] * Math.cos(rx)];
      p = [p[0] * Math.cos(ry) + p[2] * Math.sin(ry), p[1], -p[0] * Math.sin(ry) + p[2] * Math.cos(ry)];
      p = [p[0] * Math.cos(rz) - p[1] * Math.sin(rz), p[0] * Math.sin(rz) + p[1] * Math.cos(rz), p[2]];
      const y = p[1] + o[1], z = p[2] + o[2];
      menor = Math.min(menor, y * Math.cos(ang) - z * Math.sin(ang));
    }
  }
  const ergue = Math.max(0, -menor) * 0.97;
  const desmaio = [P.rot('raiz', [[0, 0, 0, 0], [0.25, -8, 0, 0], [0.8, 80, 0, 0], [1.2, 80, 0, 0]]),
    P.pos('raiz', [[0, 0, 0, 0], [0.8, 0, ergue, 0], [1.2, 0, ergue, 0]]),
    P.rot('braco_dir', [[0, 0, 0, 0], [0.8, 0, 0, -30], [1.2, 0, 0, -30]])];

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'pernas', passo: 8, extras: {},
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -0.4]],
  });
  m.animacoes = m.animacoes.filter(a => a.nome !== 'faint');
  P.animacao(m, 'faint', 1.2, false, desmaio);
  return m;
}
module.exports = { montar };
