'use strict';
// Raging Bolt (#1021) — Paradoxo antigo do Raikou, em forma de saurópode: quatro patas amarelas firmes com
// cascos brancos e chamas vermelho-alaranjadas nos tornozelos; corpo amarelo com chevrons pretos, barriga
// branca contornada por uma linha vermelha que sobe pela frente do pescoço comprido e quase vertical;
// no alto, a cabeça pequena e escura (bico afilado, olho vermelho) metida numa nuvem roxa enorme e fofa
// em disco, com uma crista de penas brancas/cinza por cima; espinhos de raio azuis ao longo das costas
// e uma cauda em zigue-zague de raio azul terminando numa estrela. Referência: arte oficial #1021.
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const { cubo, grupo, elipsoide } = P;

const AMARELO = '#f2cf34';
const AMARELO_ESC = '#c9a224';
const PRETO = '#26262a';
const BRANCO = '#f6f6f2';
const VERMELHO = '#e2552a';
const LARANJA = '#f29436';
const ROXO = '#7d76c4';
const ROXO_CL = '#a7a1de';
const ROXO_ESC = '#5d569e';
const AZUL = '#5ba8dc';
const AZUL_CL = '#aee0f6';
const CINZA = '#c4c4cc';

// chevrons pretos nas laterais/costas do amarelo (por coordenada de mundo)
function chevron(x, y, z, passo, larg) {
  const ax = Math.abs(x);
  const t = (z + (y * 0.0) - ax * 0.6) / passo;
  return (t - Math.floor(t)) < larg ? PRETO : null;
}

function montar() {
  const m = P.criar('raging_bolt', { semente: 1021 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 2], 'raiz');
  grupo(m, 'cabeca', [0, 33, -7], 'corpo');
  grupo(m, 'pata_fd', [4, 13, -3.6], 'corpo');
  grupo(m, 'pata_fe', [-4, 13, -3.6], 'corpo');
  grupo(m, 'pata_td', [4, 13, 7.6], 'corpo');
  grupo(m, 'pata_te', [-4, 13, 7.6], 'corpo');
  grupo(m, 'cauda', [0, 15, 10.5], 'corpo');

  // Corpo amarelo com chevrons; barriga branca contornada de vermelho.
  elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 15.6, 2.4], raios: [6.0, 5.6, 9.4], passo: 0.9, cor: AMARELO_ESC, cor_topo: AMARELO,
    mundo: (x, y, z) => {
      if (y < 12.2) return BRANCO;
      if (y < 13.0) return VERMELHO;
      return y > 14.0 ? chevron(x, y, z, 3.8, 0.3) : null;
    } });

  // Patas: coxa amarela com listra, canela, casco branco e chamas no tornozelo.
  const patas = [['pata_fd', 4, -3.6], ['pata_fe', -4, -3.6], ['pata_td', 4, 7.6], ['pata_te', -4, 7.6]];
  for (const [g, x, z] of patas) {
    const s = Math.sign(x);
    const tras = z > 0;
    const coxa = A.tubo(m, { nome: 'coxa_' + g, grupo: g, esp: 1, cor: AMARELO, pts: [[x, 14.0, z, 4.8], [x + 0.6 * s, 8.0, z + (tras ? 0.8 : -0.6), 3.8]] });
    A.tubo(m, { nome: 'canela_' + g, grupo: g, esp: 1, cor: AMARELO_ESC, pts: [[x + 0.6 * s, 8.2, z + (tras ? 0.8 : -0.6), 3.4], [x + 0.6 * s, 2.0, z, 3.0]] });
    cubo(m, { nome: 'casco_' + g, grupo: g, de: [x + 0.6 * s - 2.1, 0, z - 2.6], ate: [x + 0.6 * s + 2.1, 1.9, z + 1.8], cor: BRANCO,
      faces: { up: { pintar: (p) => p.ret(0, 0, p.w, 1, VERMELHO) } } });
    // listra preta na coxa (face de fora)
    cubo(m, { nome: 'listra_' + g, grupo: g, de: [x + (s > 0 ? 1.9 : -2.3), 10.0, z - 1.2], ate: [x + (s > 0 ? 2.3 : -1.9), 12.4, z + 1.2], cor: PRETO, rot: [30, 0, 0], origem: [x, 11, z] });
    // chamas: três pontas atrás do tornozelo
    [[0, 4.6, 1.8], [-0.7, 3.8, 1.4], [0.7, 3.6, 1.2]].forEach(([dx, h, r], i) =>
      A.ponta(m, { nome: `chama_${g}_${i}`, grupo: g, a: [x + 0.6 * s + dx, 2.0, z + 0.6], b: [x + 0.6 * s + dx * 2, 2.0 + h, z + 2.2 + i * 0.3], r0: r, r1: 0.3, n: 2, cor: i ? LARANJA : VERMELHO }));
    void coxa;
  }

  // Pescoço comprido quase vertical: amarelo atrás com chevrons, frente branca com linha vermelha.
  const pesc = [[0, 17.0, -5.0, 5.8], [0, 22.0, -6.4, 4.8], [0, 27.0, -7.0, 4.0], [0, 31.0, -7.2, 3.6], [0, 34.6, -6.8, 3.2]];
  A.tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1, escala: 3, cor: AMARELO, pts: pesc,
    faces: { north: { cor: BRANCO, pintar: (p) => { p.ret(0, 0, 1, p.h, VERMELHO); p.ret(p.w - 1, 0, 1, p.h, VERMELHO); } },
      south: { pintar: (p) => { for (let v = 1; v < p.h; v += 5) { for (let u = 0; u < p.w; u++) p.px(u, v + Math.round(Math.abs(u - p.w / 2) * 0.6), PRETO); } } } } });

  // Nuvem roxa em disco (com bolotas na borda), cabeça escura de bico e crista de penas.
  elipsoide(m, { nome: 'nuvem', grupo: 'cabeca', centro: [0, 36.8, -6.8], raios: [8.4, 3.0, 7.6], passo: 0.7, cor: ROXO_ESC, cor_topo: ROXO_CL });
  for (let i = 0; i < 10; i++) {
    const a = i * 36 * Math.PI / 180;
    elipsoide(m, { nome: 'bolota_' + i, grupo: 'cabeca', centro: [Math.sin(a) * 8.0, 36.2 + (i % 2) * 0.4, -6.8 - Math.cos(a) * 7.2], raios: [2.8, 2.4, 2.8], camadas: 4, cor: i % 2 ? ROXO : ROXO_CL });
  }
  elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 34.0, -12.8], raios: [1.8, 1.9, 2.8], camadas: 4, cor: PRETO,
    mundo: (x, y, z) => (Math.abs(x) > 1.1 && y > 34.0 && y < 35.0 && z < -13.0 && z > -14.4 ? VERMELHO : null) });
  A.ponta(m, { nome: 'bico', grupo: 'cabeca', a: [0, 33.8, -15.0], b: [0, 32.4, -17.2], r0: 1.6, r1: 0.4, n: 2, cor: PRETO });
  for (const s of [1, -1]) A.ponta(m, { nome: 'raio_rosto_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [1.2 * s, 34.0, -14.0], b: [3.2 * s, 33.0, -15.6], r0: 0.8, r1: 0.2, n: 2, cor: AZUL });
  [[-2.4, -24], [-1.0, -10], [0.4, 4], [1.8, 18], [3.0, 32]].forEach(([dz, r], i) =>
    A.tubo(m, { nome: 'pena_' + i, grupo: 'cabeca', esp: 0.4, cor: i % 2 ? CINZA : BRANCO,
      pts: [[0, 38.8, -7.2 + dz, 1.6], [Math.sin(r * Math.PI / 180) * 1.6, 41.4, -7.2 + dz * 1.4, 1.8], [Math.sin(r * Math.PI / 180) * 2.6, 43.6, -7.0 + dz * 1.8, 0.8]] }));

  // Espinhos de raio azuis nas costas.
  [[-1.0, 3.4], [2.4, 4.2], [5.8, 3.8], [8.8, 3.0]].forEach(([z, h], i) =>
    A.tubo(m, { nome: 'raio_costas_' + i, grupo: 'corpo', esp: 0.4, cor: i % 2 ? AZUL_CL : AZUL,
      pts: [[0, 19.0, z, 1.8], [0, 19.0 + h * 0.6, z + 1.2, 1.4], [0, 19.0 + h * 0.4, z + 1.8, 1.2], [0, 19.0 + h, z + 2.8, 0.5]] }));

  // Cauda em zigue-zague de raio com estrela na ponta.
  A.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 0.6, cor: (i) => (i % 2 ? AZUL_CL : AZUL),
    pts: [[0, 16.0, 10.0, 2.4], [0, 13.0, 14.0, 2.0], [0, 18.0, 15.6, 1.8], [0, 11.6, 19.8, 1.6], [0, 15.2, 22.6, 1.4]] });
  for (let k = 0; k < 6; k++) {
    const a = k * 60 * Math.PI / 180;
    A.ponta(m, { nome: 'estrela_' + k, grupo: 'cauda', a: [0, 15.2, 22.6], b: [0, 15.2 + Math.cos(a) * 2.6, 22.6 + Math.sin(a) * 2.6], r0: 1.0, r1: 0.2, n: 1, esp: 0.6, cor: AZUL_CL });
  }

  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 5.5);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda',
    pernas: [['pata_fd', 1], ['pata_te', 1], ['pata_fe', -1], ['pata_td', -1]], andar: 'pernas', passo: 16, extras: { faint: desmaio },
  });
  return m;
}
module.exports = { montar };
