'use strict';
// Miraidon (#1008), forma padrão de pé (Ultimate Mode) — dragão-máquina roxo. Cabeça alongada em cúpula
// roxa com visor preto e mandíbula lilás, no alto de um pescoço longo e fino curvado para a frente; duas
// cristas em raio azul-gelo/brancas com miolo amarelo saindo da nuca; peito enorme em bojo azul-lavanda
// com faixa amarela no meio e listras brancas onduladas; cabos roxos enrolados pendendo dos ombros;
// braços roxos com garras brancas abertos para a frente; coxas redondas como pneus roxos com bandas
// cinza-claras; pés com garras brancas; cauda longa roxa de barriga amarela, segmentos brancos na
// ponta e um raio azul-gelo no fim. Referência: arte oficial #1008 (só olhada).
const P = require('./lib/proprio');
const A = require('./lib/a2_comum');
const { cubo, grupo, elipsoide } = P;

const ROXO = '#3d2b8e';
const ROXO_ESC = '#2a1d66';
const VIOLETA = '#5d48bd';
const LAVANDA = '#9aa6ec';
const LAVANDA_CL = '#c3cbf6';
const AMARELO = '#f6ee7c';
const BRANCO = '#f2f4fb';
const CINZA = '#b8b9c8';
const PRETO = '#17141f';
const GELO = '#bfe6ff';

function montar() {
  const m = P.criar('miraidon', { semente: 1008 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 33, -3], 'corpo');
  grupo(m, 'braco_dir', [5.4, 24, -2], 'corpo');
  grupo(m, 'braco_esq', [-5.4, 24, -2], 'corpo');
  grupo(m, 'perna_dir', [5.6, 10, 1.5], 'corpo');
  grupo(m, 'perna_esq', [-5.6, 10, 1.5], 'corpo');
  grupo(m, 'cauda', [0, 9, 5], 'corpo');

  // Pernas: coxa-pneu roxa com banda cinza, canela curta e pé com garras brancas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'perna_dir' : 'perna_esq';
    elipsoide(m, { nome: 'coxa_' + g, grupo: g, centro: [5.8 * s, 9.4, 1.6], raios: [3.6, 5.4, 5.4], passo: 0.9, cor: ROXO_ESC, cor_topo: VIOLETA,
      mundo: (x, y, z) => { const r = Math.hypot(y - 9.4, z - 1.6); return Math.abs(r - 3.0) < 0.45 && Math.abs(x) > 6.8 ? CINZA : (Math.abs(x) > 8.6 && r < 1.4 ? LAVANDA : null); } });
    A.tubo(m, { nome: 'canela_' + g, grupo: g, esp: 1, cor: ROXO, pts: [[5.8 * s, 5.0, 3.0, 2.6], [5.8 * s, 1.6, 1.6, 2.2]] });
    cubo(m, { nome: 'pe_' + g, grupo: g, de: [5.8 * s - 1.8, 0, -2.4], ate: [5.8 * s + 1.8, 1.8, 2.6], cor: ROXO });
    for (const k of [-1, 0, 1]) A.ponta(m, { nome: `garra_pe_${g}_${k + 1}`, grupo: g, a: [5.8 * s + k * 1.2, 0.8, -2.2], b: [5.8 * s + k * 1.5, 0.5, -4.2], r0: 0.8, r1: 0.25, n: 1, cor: BRANCO });
  }

  // Peito em bojo lavanda com faixa amarela e listras brancas onduladas.
  elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 19.6, -0.6], raios: [6.4, 8.4, 5.6], passo: 0.9, cor: LAVANDA, cor_topo: LAVANDA_CL,
    mundo: (x, y, z) => {
      if (z < -2.6 && Math.abs(x) < 1.7 + (y - 12) * 0.05) return AMARELO;
      if (z > 1.5) return y > 22 ? null : VIOLETA;
      if (Math.abs(Math.sin((y + Math.abs(x) * 0.8) * 0.75)) > 0.9 && Math.abs(x) > 2.2) return BRANCO;
      if (Math.abs(x) > 5.2 && y < 18) return VIOLETA;
      return null;
    } });
  elipsoide(m, { nome: 'ventre', grupo: 'corpo', centro: [0, 12.2, 1.0], raios: [4.6, 3.0, 4.2], camadas: 3, cor: ROXO_ESC });

  // Pescoço longo e fino, curvado para a frente, com garganta amarela.
  A.tubo(m, { nome: 'pescoco', grupo: 'corpo', esp: 1, cor: (i) => (i < 1 ? VIOLETA : ROXO), faces: { north: { cor: AMARELO } },
    pts: [[0, 26.4, -0.6, 2.6], [0, 29.6, -0.4, 2.0], [0, 32.0, -1.6, 1.8], [0, 33.6, -3.0, 1.7]] });

  // Cabeça: cúpula roxa alongada, visor preto, mandíbula lilás; cristas em raio.
  elipsoide(m, { nome: 'cupula', grupo: 'cabeca', centro: [0, 35.2, -4.6], raios: [2.3, 1.9, 4.0], passo: 0.6, cor: ROXO, cor_topo: VIOLETA,
    mundo: (x, y, z) => (z < -3.2 && y < 35.6 && y > 34.0 ? PRETO : (y > 36.2 && Math.abs(x) < 0.4 ? LAVANDA : null)) });
  elipsoide(m, { nome: 'mandibula', grupo: 'cabeca', centro: [0, 33.6, -4.6], raios: [1.7, 0.9, 3.2], camadas: 2, cor: LAVANDA_CL });
  for (const s of [1, -1]) {
    cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', de: [1.95 * s - 0.4, 34.4, -6.4], ate: [1.95 * s + 0.4, 35.2, -5.4], cor: AMARELO, semBorda: true, ruido: 0 });
    A.tubo(m, { nome: 'crista_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', esp: 0.5, escala: 3, cor: (i) => (i % 2 ? BRANCO : GELO),
      faces: { north: { pintar: (p) => p.ret(Math.round(p.w * 0.35), 0, Math.max(1, Math.round(p.w * 0.3)), p.h, AMARELO) } },
      pts: [[1.4 * s, 36.4, -2.2, 2.2], [3.0 * s, 39.2, -1.6, 2.0], [1.8 * s, 40.2, -1.4, 1.8], [4.2 * s, 43.0, -0.8, 1.7], [3.0 * s, 43.8, -0.6, 1.4], [5.8 * s, 47.0, 0, 0.8]] });
  }

  // Cabos roxos enrolados pendendo dos ombros (atrás).
  A.parTubo(m, { nome: 'cabo_dir', grupo: 'corpo', esp: 1, cor: ROXO_ESC, pts: [[3.6, 25.0, 2.4, 1.2], [6.6, 24.0, 4.2, 1.0], [8.4, 21.6, 4.6, 0.9], [8.0, 20.0, 3.4, 0.8], [6.8, 20.6, 3.0, 0.7]] });

  // Braços com garras brancas, abertos para a frente.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    elipsoide(m, { nome: 'ombro_' + g, grupo: g, centro: [5.6 * s, 24, -1.8], raios: [1.9, 1.9, 1.9], camadas: 3, cor: VIOLETA });
    A.tubo(m, { nome: 'braco_' + g, grupo: g, esp: 1, cor: ROXO, pts: [[5.8 * s, 23.6, -2.0, 2.2], [9.4 * s, 21.0, -4.0, 2.0], [11.6 * s, 20.6, -7.4, 1.9]] });
    cubo(m, { nome: 'mao_' + g, grupo: g, de: [11.6 * s - 1.4, 19.6, -9.0], ate: [11.6 * s + 1.4, 21.6, -6.8], cor: ROXO_ESC });
    for (const k of [-1, 0, 1]) A.ponta(m, { nome: `garra_${g}_${k + 1}`, grupo: g, a: [11.6 * s + k * 0.9, 20.6, -8.8], b: [11.8 * s + k * 1.3, 19.2, -11.2], r0: 0.7, r1: 0.2, n: 2, curva: [0, -0.6, 0], cor: BRANCO });
  }

  // Cauda longa: roxa por cima, barriga amarela, segmentos brancos e raio azul-gelo no fim.
  A.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 1, escala: 2, cor: (i) => (i >= 4 ? BRANCO : (i % 2 ? ROXO : VIOLETA)), faces: { down: { cor: AMARELO } },
    pts: [[0, 10.4, 4.4, 3.2], [0, 6.6, 7.6, 2.8], [0, 3.2, 10.6, 2.4], [0, 1.9, 14.0, 2.0], [0.6, 1.4, 17.4, 1.7], [1.6, 1.4, 20.4, 1.4], [2.8, 1.6, 22.8, 1.2]] });
  A.tubo(m, { nome: 'raio_cauda', grupo: 'cauda', esp: 0.5, cor: (i) => (i % 2 ? BRANCO : GELO),
    pts: [[2.8, 1.8, 22.8, 1.0], [5.0, 3.4, 23.4, 0.9], [4.2, 4.0, 24.2, 0.8], [6.8, 6.2, 25.0, 0.5]] });

  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 7.0);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    andar: 'pernas', passo: 20, extras: { faint: desmaio },
  });
  return m;
}
module.exports = { montar };
