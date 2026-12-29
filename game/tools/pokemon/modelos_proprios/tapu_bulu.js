'use strict';
// Tapu Bulu (#787) — guardião-touro de Ula'ula, com a carapaça fechada sobre a cabeça como um telhado:
// bloco central vermelho com vincos, dois chifres pretos grossos de ponta amarela saindo de cima, e duas
// abas vermelhas largas para os lados, levemente caídas, com a borda de baixo escura e uma fileira de dentes
// brancos em zigue-zague. Debaixo dela, o corpo preto em gota: rosto com olhos turquesa pequenos, argola
// branca no focinho e máscara branca anguloso (faixa com dois "dentes" brancos) no peito; ombreiras
// vermelhas; braços pretos grossos caídos com punhos-sino amarelos; a cauda preta desce até um grande sino
// amarelo com zigue-zague preto e ponta preta. Sem pernas: flutua.
// Reconstruído no estilo da família (tapu_koko.js / tapu_fini.js: corpo preto pequeno, carapaça grande,
// cores fortes). Referência: arte oficial #787 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/a4_formas');
const { cubo, grupo, elipsoide } = P;

const PRETO = '#2a2a2e';
const PRETO_ESC = '#18181b';
const VERMELHO = '#d8423c';
const VERMELHO_ESC = '#a02c2c';
const VERMELHO_CL = '#ec6a58';
const AMARELO = '#d8c032';
const AMARELO_ESC = '#9e8a1c';
const BRANCO = '#f2f0ea';
const TURQUESA = '#3cc6c0';
const DENTRO = '#4a2a2c';

function montar() {
  const m = P.criar('tapu_bulu', { semente: 787 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 14, 0], 'raiz');
  grupo(m, 'cabeca', [0, 20, -0.4], 'corpo');
  grupo(m, 'concha', [0, 24, 0], 'cabeca');
  grupo(m, 'braco_dir', [4.4, 18.4, 0], 'corpo');
  grupo(m, 'braco_esq', [-4.4, 18.4, 0], 'corpo');
  grupo(m, 'cauda', [0, 11, 1.4], 'corpo');

  // Corpo preto em gota com a máscara branca angulosa no peito.
  const tronco = elipsoide(m, { nome: 'tronco', grupo: 'corpo', centro: [0, 15.2, 0], raios: [4.4, 5.2, 3.8], passo: 0.8, cor: PRETO, escala: 2 });
  const zf = P.frente(tronco, 0, 15);
  cubo(m, { nome: 'mascara', grupo: 'corpo', de: [-3.4, 12.6, zf - 0.25], ate: [3.4, 17.2, zf + 1.4], cor: PRETO, escala: 6, semBorda: true, ruido: 0,
    faces: { north: { pintar: (p) => {
      // faixa branca de cima em V aberto, dois blocos brancos embaixo (os "dentes"), contorno anguloso
      for (let x = 0; x < p.w; x++) { const y = Math.round(p.h * 0.12 + Math.abs(x - p.w / 2) * 0.18); p.ret(x, y, 1, 3, BRANCO); }
      p.ret(Math.round(p.w * 0.12), Math.round(p.h * 0.55), Math.round(p.w * 0.3), Math.round(p.h * 0.22), BRANCO);
      p.ret(Math.round(p.w * 0.58), Math.round(p.h * 0.55), Math.round(p.w * 0.3), Math.round(p.h * 0.22), BRANCO);
    } } } });
  // Ombreiras vermelhas.
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', centro: [3.9 * s, 18.6, 0], raios: [1.8, 1.4, 2.4], camadas: 3, cor: VERMELHO_ESC, cor_topo: VERMELHO });

  // Cabeça preta (meio escondida debaixo da carapaça), olhos turquesa, argola branca no focinho.
  const cab = elipsoide(m, { nome: 'cabeca', grupo: 'cabeca', centro: [0, 21.4, -0.6], raios: [3.2, 2.6, 3.0], passo: 0.7, cor: PRETO });
  const zc = P.frente(cab, 0, 21.2);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.6, 19.4, zc - 0.25], ate: [2.6, 23.2, zc + 1.0], cor: PRETO, escala: 7, semBorda: true, ruido: 0,
    faces: { north: { pintar: (p) => {
      for (const fx of [0.26, 0.74]) { P.elipse(p, p.w * fx, p.h * 0.32, p.w * 0.12, p.h * 0.12, TURQUESA); P.elipse(p, p.w * fx, p.h * 0.34, p.w * 0.05, p.h * 0.06, PRETO_ESC); }
      // marcas brancas em degrau sob os olhos
      p.ret(Math.round(p.w * 0.12), Math.round(p.h * 0.5), Math.round(p.w * 0.22), 2, BRANCO);
      p.ret(Math.round(p.w * 0.66), Math.round(p.h * 0.5), Math.round(p.w * 0.22), 2, BRANCO);
    } } } });
  // argola: anel pequeno pendurado no focinho (quatro cubinhos)
  const az = zc - 0.6;
  [[0, 19.6, 1.6, 0.5], [0, 17.6, 1.6, 0.5], [-1.0, 18.6, 0.5, 1.6], [1.0, 18.6, 0.5, 1.6]].forEach(([x, y, w, h], i) =>
    cubo(m, { nome: 'argola_' + i, grupo: 'cabeca', de: [x - w / 2, y - h / 2, az - 0.25], ate: [x + w / 2, y + h / 2, az + 0.25], cor: i % 2 ? '#c8c6c0' : BRANCO }));

  // Carapaça fechada: bloco central vermelho (vincos), chifres, abas laterais com dentes brancos.
  const vincos = (p) => { for (let x = 2; x < p.w; x += 5) p.ret(x, 0, 1, p.h, VERMELHO_ESC); };
  cubo(m, { nome: 'telhado', grupo: 'concha', de: [-4.8, 23.0, -4.6], ate: [4.8, 28.4, 4.2], cor: VERMELHO, escala: 2,
    faces: { north: { pintar: vincos }, south: { pintar: vincos }, up: { cor: VERMELHO_CL }, down: { cor: DENTRO } } });
  // testa da carapaça: aba que desce na frente cobrindo o alto da cabeça
  cubo(m, { nome: 'telhado_frente', grupo: 'concha', de: [-4.4, 22.0, -5.2], ate: [4.4, 26.0, -4.4], cor: VERMELHO_ESC, rot: [-14, 0, 0], origem: [0, 26, -4.6],
    faces: { north: { cor: VERMELHO, pintar: vincos } } });
  for (const s of [1, -1]) {
    const n = s > 0 ? 'dir' : 'esq';
    // chifres pretos grossos, levemente abertos, com ponta amarela
    F.ponta(m, { nome: 'chifre_' + n, grupo: 'concha', a: [2.4 * s, 28.0, 0], b: [3.4 * s, 36.4, -1.0], r0: 2.6, r1: 0.4, n: 4, esp: 1, curva: [0.6 * s, 0, 0],
      cor: (i) => (i >= 2 ? AMARELO : PRETO) });
    // aba lateral larga, caindo um pouco para fora
    const O = [4.6 * s, 26.6, 0], rot = [0, 0, -22 * s];
    cubo(m, { nome: 'aba_' + n, grupo: 'concha', de: [s > 0 ? 4.4 : -17.0, 24.8, -4.2], ate: [s > 0 ? 17.0 : -4.4, 27.0, 3.8], cor: VERMELHO, rot, origem: O, escala: 2,
      faces: { north: { pintar: vincos }, south: { pintar: vincos }, up: { cor: VERMELHO_CL }, down: { cor: DENTRO } } });
    // borda de baixo escura com dentes brancos em zigue-zague (frente, trás e ponta)
    const dentes = (p) => { p.preencher(DENTRO); for (let x = 0; x < p.w; x++) { const t = (x % 6) / 6, h = Math.round((1 - Math.abs(t - 0.5) * 2) * p.h * 0.9); p.ret(x, 0, 1, h, BRANCO); } };
    cubo(m, { nome: 'dentes_' + n, grupo: 'concha', de: [s > 0 ? 5.0 : -16.6, 22.8, -3.9], ate: [s > 0 ? 16.6 : -5.0, 24.8, 3.5], cor: DENTRO, rot, origem: O, escala: 3, semBorda: true,
      faces: { north: { pintar: dentes }, south: { pintar: dentes } } });
    // ponta da aba enrolando para baixo
    cubo(m, { nome: 'aba_ponta_' + n, grupo: 'concha', de: [s > 0 ? 15.6 : -17.4, 22.0, -4.0], ate: [s > 0 ? 17.4 : -15.6, 26.0, 3.6], cor: VERMELHO_ESC, rot, origem: O });
  }

  // Braços pretos grossos caídos, punho-sino amarelo e mão preta.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq';
    F.tubo(m, { nome: g, grupo: g, esp: 1, cor: PRETO_ESC, pts: [[4.4 * s, 18.4, 0, 3.0], [6.8 * s, 14.4, -0.6, 2.8], [6.4 * s, 9.8, -1.6, 2.4]] });
    elipsoide(m, { nome: g + '_sino', grupo: g, centro: [6.4 * s, 9.2, -1.6], raios: [1.9, 1.3, 1.9], camadas: 3, cor: AMARELO_ESC, cor_topo: AMARELO });
    elipsoide(m, { nome: g + '_mao', grupo: g, centro: [6.2 * s, 7.4, -1.8], raios: [1.5, 1.3, 1.5], camadas: 3, cor: PRETO });
  }

  // Cauda preta descendo até o sino amarelo com zigue-zague preto e ponta preta.
  F.tubo(m, { nome: 'cauda', grupo: 'cauda', esp: 1, cor: PRETO, pts: [[0, 11.0, 1.4, 1.8], [-0.6, 9.4, 2.2, 1.4], [-1.0, 8.0, 1.6, 1.2]] });
  cubo(m, { nome: 'sino_gola', grupo: 'cauda', de: [-2.2, 7.2, 0.2], ate: [0.2, 8.2, 2.6], cor: AMARELO });
  const sino = elipsoide(m, { nome: 'sino', grupo: 'cauda', centro: [-1.0, 4.6, 1.4], raios: [3.4, 3.0, 3.4], passo: 0.35, cor: AMARELO_ESC, cor_topo: AMARELO,
    mundo: (x, y, z) => { const a = Math.atan2(x + 1.0, -(z - 1.4)); const zig = 4.4 + Math.abs(((a / Math.PI * 3) % 1 + 1) % 1 - 0.5) * 2.4; return Math.abs(y - zig) < 0.5 ? PRETO : null; } });
  void sino;
  F.ponta(m, { nome: 'sino_ponta', grupo: 'cauda', a: [-1.0, 1.8, 1.4], b: [-1.0, 0.3, 1.4], r0: 2.0, r1: 0.3, n: 2, esp: 1, cor: PRETO });

  P.animacoes(m, { corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', bracos: [['braco_dir', 1], ['braco_esq', -1]], andar: 'flutuar' });
  return m;
}
module.exports = { montar };
