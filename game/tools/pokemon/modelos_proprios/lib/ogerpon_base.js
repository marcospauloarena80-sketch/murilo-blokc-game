'use strict';
// Corpo comum do Ogerpon (#1017) e das três máscaras (lote A2, frente MODELOS-A). Cada <slug>.js chama
// montar(slug, cfg) com a cor das mangas e a função que monta a sua máscara (formato próprio).
//   cfg = { semente, manga: { cor, faixa, faixa_de, faixa_ate, borda? }, mascara(m, grupo, MC) }
//   (faixa_de/ate = distância, a partir do ombro, da faixa de outra cor na manga)
// Corpo (igual nas quatro formas, como na arte): perninhas pretas compridas (a direita esticada para a
// frente e para o lado, como no chute da arte) com brotos de folha nos pés; vestidinho verde de barra
// recortada com o botão amarelo no peito, as manchas verde-escuras e a florzinha branca; capuz preto com
// dois chifres e um broto verde no alto; rosto laranja com olhos de estrela, presinhas e pintinhas;
// duas mangas enormes em pétala nos lados (a cor muda com a máscara); a mão direita segura a máscara
// erguida ao lado da cabeça (MC = centro da máscara).
const P = require('./proprio');
const A = require('./a2_comum');
const { cubo, grupo, elipsoide } = P;

const PRETO = '#25252b';
const PRETO_CL = '#3b3b44';
const VERDE = '#4c9a34';
const VERDE_CL = '#79c04e';
const VERDE_ESC = '#2f6a24';
const LARANJA = '#f29a26';
const AMARELO = '#f4d63a';
const BRANCO = '#f6f6f2';
const FOLHA = '#7cc443';

const MC = [9.6, 25.4, -2.8];

function olhoEstrela(p, cx, cy, r) {
  P.elipse(p, cx, cy, r, r, '#3a2410');
  P.elipse(p, cx, cy, r * 0.82, r * 0.82, AMARELO);
  P.losango(p, cx, cy, r * 0.75, r * 0.32, BRANCO); P.losango(p, cx, cy, r * 0.32, r * 0.75, BRANCO);
}

function montar(slug, cfg) {
  const m = P.criar(slug, { semente: cfg.semente || 1017 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 12, 0], 'raiz');
  grupo(m, 'cabeca', [0, 21, 0.4], 'corpo');
  grupo(m, 'braco_dir', [4.2, 19.4, -0.6], 'corpo');
  grupo(m, 'braco_esq', [-4.2, 19.4, -0.6], 'corpo');
  grupo(m, 'manga_dir', [4.4, 21, 1.6], 'corpo');
  grupo(m, 'manga_esq', [-4.4, 21, 1.6], 'corpo');
  grupo(m, 'perna_dir', [1.6, 12, 0], 'corpo');
  grupo(m, 'perna_esq', [-1.6, 12, 0], 'corpo');

  // Pernas pretas compridas; broto de folha em cada pé.
  const folhas = (g, x, y, z) => {
    A.ponta(m, { nome: 'folha_a_' + g, grupo: g, a: [x - 0.3, y, z], b: [x - 1.4, y + 1.6, z - 0.4], r0: 0.7, r1: 0.2, n: 1, esp: 0.5, cor: FOLHA });
    A.ponta(m, { nome: 'folha_b_' + g, grupo: g, a: [x + 0.3, y, z], b: [x + 1.3, y + 1.4, z + 0.2], r0: 0.7, r1: 0.2, n: 1, esp: 0.5, cor: VERDE_CL });
  };
  A.tubo(m, { nome: 'perna_e', grupo: 'perna_esq', esp: 1, cor: PRETO, pts: [[-1.6, 12.4, 0, 2.0], [-1.8, 6.0, 0.2, 1.6], [-1.8, 1.6, 0, 1.5]] });
  elipsoide(m, { nome: 'pe_e', grupo: 'perna_esq', centro: [-1.8, 1.0, -0.6], raios: [1.5, 1.0, 2.0], camadas: 2, cor: PRETO_CL });
  folhas('perna_esq', -1.8, 2.0, 0.4);
  A.tubo(m, { nome: 'perna_d', grupo: 'perna_dir', esp: 1, cor: PRETO, pts: [[1.6, 12.4, 0, 2.0], [4.6, 8.6, -2.2, 1.6], [7.8, 5.4, -3.8, 1.5]] });
  elipsoide(m, { nome: 'pe_d', grupo: 'perna_dir', centro: [8.4, 4.8, -4.2], raios: [1.5, 1.2, 1.6], camadas: 2, cor: PRETO_CL });
  folhas('perna_dir', 8.6, 5.8, -3.6);

  // Vestidinho verde com barra recortada, botão amarelo, manchas e flor branca.
  elipsoide(m, { nome: 'vestido', grupo: 'corpo', centro: [0, 15.6, 0.4], raios: [4.0, 4.6, 3.4], chao: 11.6, passo: 0.8, cor: VERDE, cor_topo: VERDE_CL,
    mundo: (x, y, z) => {
      if (z < -1.5 && Math.hypot(x - 1.6, y - 17.4) < 0.9) return AMARELO;
      if (Math.hypot(x + 1.2, y - 13.6, z + 2.6) < 0.7 || Math.hypot(x - 3.4, y - 14.0, z - 0.5) < 0.9) return VERDE_ESC;
      return null;
    } });
  for (let i = 0; i < 10; i++) {
    const a = i * 36 * Math.PI / 180;
    A.ponta(m, { nome: 'barra_' + i, grupo: 'corpo', a: [Math.sin(a) * 3.6, 12.6, -Math.cos(a) * 3.0 + 0.4], b: [Math.sin(a) * 4.6, 10.8, -Math.cos(a) * 3.8 + 0.4], r0: 1.8, r1: 0.4, n: 1, cor: i % 2 ? VERDE : VERDE_CL });
  }
  // flor branca no quadril esquerdo
  for (let k = 0; k < 5; k++) {
    const a = k * 72 * Math.PI / 180;
    cubo(m, { nome: 'flor_' + k, grupo: 'corpo', de: [-2.4 + Math.sin(a) * 0.6 - 0.35, 13.6 + Math.cos(a) * 0.6 - 0.35, -3.6], ate: [-2.4 + Math.sin(a) * 0.6 + 0.35, 13.6 + Math.cos(a) * 0.6 + 0.35, -3.0], cor: BRANCO, semBorda: true, ruido: 0 });
  }

  // Capuz preto, rosto laranja, chifres e broto.
  const cap = elipsoide(m, { nome: 'capuz', grupo: 'cabeca', centro: [0, 24.0, 0.8], raios: [4.6, 4.4, 4.2], passo: 0.8, cor: PRETO, cor_topo: PRETO_CL });
  // rosto: oval laranja saindo da abertura do capuz, com olhos de estrela, presinhas e pintinhas.
  const ros = elipsoide(m, { nome: 'rosto', grupo: 'cabeca', centro: [0, 23.0, -1.6], raios: [3.1, 2.9, 2.6], passo: 0.6, cor: LARANJA });
  A.decal(m, ros, { nome: 'rosto_tracos', grupo: 'cabeca', x: [-2.5, 2.5], y: [21.0, 25.0], cor: LARANJA, saliencia: 0.15, fundo: 0.6, escala: 6, pintar: (p) => {
    p.ret(0, 0, p.w, p.h, LARANJA);
    olhoEstrela(p, p.w * 0.28, p.h * 0.45, p.w * 0.18); olhoEstrela(p, p.w * 0.72, p.h * 0.45, p.w * 0.18);
    p.ret(Math.round(p.w * 0.36), Math.round(p.h * 0.84), Math.round(p.w * 0.28), 1, '#5a2a10');
    p.ret(Math.round(p.w * 0.38), Math.round(p.h * 0.84) + 1, 1, 2, BRANCO); p.ret(Math.round(p.w * 0.6), Math.round(p.h * 0.84) + 1, 1, 2, BRANCO);
    for (const [u, v] of [[0.4, 0.08], [0.5, 0.04], [0.6, 0.08], [0.06, 0.72], [0.9, 0.72]]) p.ret(Math.round(p.w * u), Math.round(p.h * v), 2, 2, PRETO);
  } });
  for (const s of [1, -1]) A.ponta(m, { nome: 'chifre_' + (s > 0 ? 'dir' : 'esq'), grupo: 'cabeca', a: [2.6 * s, 27.0, 1.0], b: [4.4 * s, 31.6, 1.6], r0: 2.0, r1: 0.3, n: 3, curva: [0.4 * s, 0, 0], cor: PRETO });
  A.tubo(m, { nome: 'broto', grupo: 'cabeca', esp: 1, cor: VERDE_CL, pts: [[0, 28.0, 1.0, 0.8], [0.3, 29.8, 0.8, 0.7], [0.9, 30.8, 0.6, 0.6]] });
  elipsoide(m, { nome: 'broto_folha', grupo: 'cabeca', centro: [1.0, 31.6, 0.6], raios: [0.9, 1.3, 0.8], camadas: 3, cor: VERDE_CL });
  // abas do capuz caindo nos ombros
  A.par(m, { nome: 'aba_dir', grupo: 'cabeca', grupoEsq: 'cabeca', de: [3.0, 19.4, -2.2], ate: [5.0, 23.4, 2.8], cor: PRETO, rot: [0, 0, 12], origem: [4, 23, 0] });

  // Mangas em pétala (cor da forma) com a faixa clara.
  const mg = cfg.manga;
  for (const s of [1, -1]) {
    const g = s > 0 ? 'manga_dir' : 'manga_esq';
    elipsoide(m, { nome: 'manga_' + g, grupo: g, centro: [9.6 * s, 21.8, 2.8], raios: [5.6, 4.4, 1.7], passo: 0.8, cor: mg.cor,
      mundo: (x, y, z) => { const d = Math.abs(x) - 4.0; return (d > mg.faixa_de && d < mg.faixa_ate) ? mg.faixa : (mg.borda && d > 9.2 ? mg.borda : null); } });
    elipsoide(m, { nome: 'ombro_' + g, grupo: g, centro: [4.6 * s, 21.0, 1.6], raios: [1.8, 2.0, 1.8], camadas: 3, cor: mg.cor });
  }

  // Braço direito (preto, curto) segurando a máscara; esquerdo encolhido junto ao capuz.
  A.tubo(m, { nome: 'braco_d', grupo: 'braco_dir', esp: 1, cor: PRETO, pts: [[4.2, 19.6, -0.6, 1.4], [6.4, 22.0, -1.8, 1.2], [7.4, 23.6, -2.4, 1.2]] });
  A.tubo(m, { nome: 'braco_e', grupo: 'braco_esq', esp: 1, cor: PRETO, pts: [[-4.2, 19.6, -0.6, 1.4], [-4.0, 21.6, -2.6, 1.2], [-3.2, 22.6, -3.4, 1.1]] });
  cfg.mascara(m, 'braco_dir', MC);

  // Desmaio: a manga esquerda ergueria demais a raiz; baixa o corpo até o flanco encostar no chão.
  const desce = Math.max(0, -P.caixa(m).min[0] * 0.9 - 6.5);
  const desmaio = [P.pos('corpo', [[0, 0, 0, 0], [0.8, -desce, 0, 0], [1.2, -desce, 0, 0]])];
  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', pernas: [['perna_dir', 0.5], ['perna_esq', -1]], bracos: [['braco_dir', 1], ['braco_esq', -1]],
    asas: [['manga_dir', 1], ['manga_esq', -1]], andar: 'pernas', passo: 18, extras: { faint: desmaio },
  });
  return m;
}

module.exports = { montar, MC, PRETO, BRANCO, AMARELO, VERDE, VERDE_CL, VERDE_ESC, FOLHA, olhoEstrela };
