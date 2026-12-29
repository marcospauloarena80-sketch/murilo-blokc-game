'use strict';
// Mesprit (#481) — ser da emoção, flutua: corpo azul-claro esguio (peito arredondado, cintura fina,
// quadril em vagem com pontinhas); cabeça azul com touca rosa de onde caem quatro abas rosas compridas
// (duas de cada lado, as de trás mais escuras), gema vermelha na testa, olhos amarelos abertos com
// marca azul-acinzentada em volta; bracinhos curtos abertos; duas caudas finas que descem até o chão e
// sobem de novo dos lados, terminando numa folha de três pontas com gema vermelha e entalhes no talo.
// Referência: arte oficial #481 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a3_formas');
const { cubo, grupo, elipsoide, frente } = P;

const AZUL = '#c6deff';
const AZUL_CL = '#e2f0ff';
const AZUL_ESC = '#9cbce6';
const ROSA = '#ff9cc6';
const ROSA_CL = '#ffbedb';
const ROSA_ESC = '#e67eaa';
const VERMELHO = '#e02a3a';
const AMARELO = '#f6d23a';
const MARCA = '#7c98c4';
const PRETO = '#1c1c24';

function gema(m, nome, g, c, w, h, z) {
  return cubo(m, { nome, grupo: g, de: [c[0] - w / 2, c[1] - h / 2, z - 0.5], ate: [c[0] + w / 2, c[1] + h / 2, z + 0.3], cor: VERMELHO, semBorda: true, ruido: 0, escala: 6,
    faces: { north: { pintar: (p) => { p.preencher(VERMELHO); P.elipse(p, p.w * 0.38, p.h * 0.3, p.w * 0.16, p.h * 0.14, '#ff9aa4'); p.moldura('#9a1424'); } } } });
}

function montar() {
  const m = P.criar('mesprit', { semente: 481 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 16, 0], 'raiz');
  grupo(m, 'cabeca', [0, 24, 0], 'corpo');
  grupo(m, 'orelha_dir', [2.4, 30.2, 0.6], 'cabeca');
  grupo(m, 'orelha_esq', [-2.4, 30.2, 0.6], 'cabeca');
  grupo(m, 'braco_dir', [2.2, 22.6, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.2, 22.6, 0], 'corpo');
  grupo(m, 'cauda_dir', [1.0, 13.2, 0.6], 'corpo');
  grupo(m, 'cauda_esq', [-1.0, 13.2, 0.6], 'corpo');

  // Corpo: peito arredondado, cintura fina, quadril em vagem com pontinhas.
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 20.2, 0.2], raios: [2.6, 3.0, 2.2], passo: 0.8, cor: AZUL, cor_topo: AZUL_CL });
  cubo(m, { nome: 'cintura', grupo: 'corpo', de: [-1.2, 16.6, -0.8], ate: [1.2, 18.2, 1.2], cor: AZUL });
  elipsoide(m, { nome: 'quadril', grupo: 'corpo', centro: [0, 14.8, 0.2], raios: [2.8, 2.4, 2.2], passo: 0.8, cor: AZUL_ESC, cor_topo: AZUL });
  for (const s of [1, -1]) F.ponta(m, { nome: s > 0 ? 'quadril_ponta_dir' : 'quadril_ponta_esq', grupo: 'corpo', a: [s * 2.0, 15.6, 0.2], b: [s * 3.6, 18.4, 0.2], r0: 1.8, r1: 0.3, n: 2, cor: AZUL });
  cubo(m, { nome: 'pescoco', grupo: 'corpo', de: [-0.9, 22.6, -0.4], ate: [0.9, 24.4, 0.8], cor: AZUL });

  // Cabeça azul com touca rosa.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 26.8, 0], raios: [4.2, 3.4, 3.5], passo: 0.7, cor: AZUL, cor_topo: AZUL_CL });
  elipsoide(m, { nome: 'touca', grupo: 'cabeca', centro: [0, 29.2, 0.5], raios: [4.5, 2.5, 3.8], passo: 0.7, cor: ROSA, cor_topo: ROSA_CL });
  // rosto: olhos amarelos com marca azul em volta, boquinha
  const zr = Math.min(frente(cab, 0, 26.8), frente(cab, 0, 25.4), frente(cab, 0, 28.2));
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-3.6, 23.8, zr - 0.25], ate: [3.6, 28.6, zr + 1.4], cor: AZUL, semBorda: true, ruido: 0, escala: 8,
    faces: { north: { pintar: (p) => {
      for (const fx of [0.25, 0.75]) {
        P.elipse(p, p.w * fx, p.h * 0.46, p.w * 0.23, p.h * 0.36, MARCA);
        P.elipse(p, p.w * fx, p.h * 0.5, p.w * 0.18, p.h * 0.28, '#ffffff');
        P.elipse(p, p.w * fx, p.h * 0.53, p.w * 0.14, p.h * 0.23, AMARELO);
        P.elipse(p, p.w * fx, p.h * 0.55, p.w * 0.05, p.h * 0.13, PRETO);
      }
      P.linha(p, p.w * 0.45, p.h * 0.86, p.w * 0.55, p.h * 0.86, '#5a6a8a');
    } } } });
  gema(m, 'gema_testa', 'cabeca', [0, 29.6], 1.4, 2.2, frente(cab, 0, 28.6) - 0.6);

  // Abas rosas compridas caindo dos lados (frente mais clara, trás mais escura).
  for (const s of [1, -1]) {
    const g = s > 0 ? 'orelha_dir' : 'orelha_esq';
    F.tubo(m, { nome: g + '_frente', grupo: g, esp: 0.75, pts: [[s * 2.4, 30.4, 0.0, 3.4], [s * 5.8, 31.6, -0.2, 3.6], [s * 8.6, 29.6, -0.2, 3.6], [s * 9.8, 25.4, 0, 3.4], [s * 9.6, 20.6, 0.2, 3.2], [s * 9.2, 18.6, 0.2, 2.0]],
      cor: (i) => (i === 4 ? ROSA_CL : ROSA) });
    F.tubo(m, { nome: g + '_tras', grupo: g, esp: 0.75, pts: [[s * 2.0, 30.0, 1.8, 3.0], [s * 5.0, 30.8, 2.6, 3.2], [s * 7.4, 28.6, 3.0, 3.2], [s * 8.0, 24.2, 3.0, 3.0], [s * 7.6, 20.4, 2.8, 2.8], [s * 7.2, 18.8, 2.8, 1.8]],
      cor: ROSA_ESC });
  }

  // Bracinhos curtos abertos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g, grupo: g, esp: 0.8, pts: [[s * 2.0, 22.4, 0, 1.4], [s * 4.4, 22.8, -0.3, 1.3], [s * 6.0, 23.0, -0.5, 1.5]], cor: AZUL_CL });
  }

  // Caudas: descem até o chão e sobem dos lados, com a folha de três pontas, gema e entalhes.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'cauda_dir' : 'cauda_esq';
    F.tubo(m, { nome: g, grupo: g, esp: 1, pts: [[s * 1.0, 13.2, 0.6, 1.1], [s * 1.4, 7.0, 0.8, 0.9], [s * 2.0, 2.2, 1.0, 0.9], [s * 3.2, 0.7, 1.1, 0.9], [s * 4.6, 2.2, 1.1, 0.9], [s * 5.2, 6.6, 1.0, 1.0]], cor: AZUL_ESC });
    // talo com entalhes
    cubo(m, { nome: g + '_talo', grupo: g, de: [s * 5.2 - 0.8, 6.4, 0.4], ate: [s * 5.2 + 0.8, 9.0, 1.6], cor: AZUL, escala: 4,
      faces: { north: { pintar: (p) => { for (let y = 1; y < p.h; y += 3) p.ret(0, y, p.w, 1, AZUL_ESC); } } } });
    for (const sx of [1, -1]) cubo(m, { nome: `${g}_dente_${sx > 0 ? 'a' : 'b'}`, grupo: g, de: [s * 5.2 + sx * 0.8 - 0.4, 7.0, 0.6], ate: [s * 5.2 + sx * 0.8 + 0.4, 8.6, 1.4], cor: AZUL_CL });
    // folha: ponta central e duas laterais
    F.tubo(m, { nome: g + '_folha', grupo: g, esp: 0.55, pts: [[s * 5.2, 8.8, 1.0, 2.0], [s * 5.2, 10.6, 1.0, 3.4], [s * 5.2, 12.4, 1.0, 2.0], [s * 5.2, 13.8, 1.0, 0.4]], cor: AZUL_CL });
    for (const sx of [1, -1]) F.ponta(m, { nome: `${g}_folha_${sx > 0 ? 'a' : 'b'}`, grupo: g, a: [s * 5.2 + sx * 0.8, 10.4, 1.0], b: [s * 5.2 + sx * 3.0, 12.6, 1.0], r0: 1.6, r1: 0.3, n: 2, esp: 0.55, cor: AZUL });
    gema(m, g + '_gema', g, [s * 5.2, 10.8], 1.1, 1.8, 0.45);
  }

  // Desmaio: as abas do lado esquerdo (que vai ao chão) giram para cima e o corpo baixa até a folha da
  // cauda encostar (o gerador ergue a raiz pela ponta da aba).
  const ergue = Math.max(0, -P.caixa(m).min[0]) * 0.9;
  let minCorpo = 0;
  for (const c of m.cubos) if (c.grupo !== 'orelha_esq') minCorpo = Math.min(minCorpo, c.from[0], c.to[0]);
  const desce = Math.max(0, ergue + minCorpo * 0.98);
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', andar: 'flutuar', bracos: [['braco_dir', 1], ['braco_esq', -1]], antenas: ['orelha_dir', 'orelha_esq'],
    extras: {
      ground_idle: [P.rot('cauda_dir', [[0, 0, 0, 0], [1.2, 0, 0, 4], [2.4, 0, 0, 0]]), P.rot('cauda_esq', [[0, 0, 0, 0], [1.2, 0, 0, -4], [2.4, 0, 0, 0]])],
      faint: [P.rot('orelha_esq', [[0, 0, 0, 0], [0.8, 0, 0, -120], [1.2, 0, 0, -120]]), P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])],
    },
  });
  return m;
}
module.exports = { montar };
