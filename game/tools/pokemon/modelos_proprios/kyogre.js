'use strict';
// Kyogre (#382) — orca lendária azul, flutuando: corpo fusiforme azul-marinho com queixo/ventre brancos e
// mancha branca oval acima do olho; olho amarelo com íris vermelha; linhas vermelhas (circuitos) ao
// longo dos flancos; duas nadadeiras peitorais enormes, achatadas, com padrão de anéis vermelhos e cinco
// garras brancas na borda; barbatana dorsal; cauda que se abre em leque de quatro fitas-barbatanas longas. Pairando
// (não toca o chão). Referência: arte oficial #382 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
const A = require('./lib/a4_formas');
// F.tubo gira para o lado errado os segmentos que DESCEM (dy < 0) com deslocamento em x (o giro X de 180°
// inverte o sinal do giro Z). Um segmento invertido (b→a) é a mesma peça, então cada segmento é montado
// sempre de baixo para cima.
const tubo = (m, o) => o.pts.slice(1).flatMap((b, i) => {
  const a = o.pts[i];
  const cor = typeof o.cor === 'function' ? o.cor(i, o.pts.length - 1) : (Array.isArray(o.cor) ? o.cor[Math.min(i, o.cor.length - 1)] : o.cor);
  return F.tubo(m, { ...o, nome: `${o.nome}_${i}`, pts: b[1] < a[1] ? [b, a] : [a, b], cor });
});
const ponta = (m, o) => {
  const n = o.n || 3, cv = o.curva || [0, 0, 0], pts = [];
  for (let i = 0; i <= n; i++) { const t = i / n; pts.push([0, 1, 2].map(e => o.a[e] + (o.b[e] - o.a[e]) * t + cv[e] * t * t).concat([o.r0 + (o.r1 - o.r0) * t])); }
  return tubo(m, { ...o, pts, esp: o.esp != null ? o.esp : 1 });
};
const { cubo, grupo, elipsoide } = P;

const AZUL = '#2a5cc4';
const AZUL_ESC = '#1d3f94';
const AZUL_CLARO = '#4a7ee0';
const BRANCO = '#eef2f8';
const VERMELHO = '#e03838';
const AMARELO = '#f4d040';

const Y = 14; // altura do eixo do corpo (paira)

function linhasCorpo(x, y, z) {
  // ventre/queixo branco na frente e embaixo
  if (y < Y - 3.2 + Math.max(0, z + 4) * 0.12 && z < 8) return BRANCO;
  // mancha branca oval acima/atrás do olho
  if (Math.abs(x) > 2.6 && Math.pow((z + 7.4) / 4.0, 2) + Math.pow((y - (Y + 1.9)) / 2.0, 2) <= 1) return BRANCO;
  // linha vermelha nos flancos: do olho para trás, com dente em degrau
  if (Math.abs(x) > 3.5) {
    const yl = Y - 0.2 + (z > 0 ? 1.6 : 0) + (z > 6 ? -1.2 : 0);
    if (Math.abs(y - yl) < 0.6 && z > -6 && z < 12) return VERMELHO;
    if (Math.abs(z - 0) < 0.6 && y > Y - 0.2 && y < Y + 1.6) return VERMELHO;
    if (Math.abs(z - 6) < 0.6 && y > Y + 0.4 && y < Y + 1.6) return VERMELHO;
  }
  // brânquias brancas (três faixas) atrás da mancha
  if (Math.abs(x) > 3 && z > 2 && z < 5.5 && y > Y + 2.6 && y < Y + 3.2 && Math.floor(z * 1.2) % 2 === 0) return BRANCO;
  return null;
}

// Padrão de anéis vermelhos na face de cima da nadadeira.
function aneis(p) {
  const cx = p.w * 0.45, cy = p.h * 0.5;
  for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) {
    const d = Math.hypot((x - cx) / (p.w * 0.36), (y - cy) / (p.h * 0.36));
    if (Math.abs(d - 1) < 0.12 || Math.abs(d - 0.5) < 0.14) p.px(x, y, VERMELHO);
    if (d < 1 && Math.abs(y - cy) < 1.1 && x > cx) p.px(x, y, VERMELHO);
    if (d < 1 && d > 0.5 && Math.abs(x - cx) < 1.1) p.px(x, y, VERMELHO);
  }
}

function montar() {
  const m = P.criar('kyogre', { semente: 382 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, Y, 0], 'raiz');
  grupo(m, 'nad_dir', [6, Y - 1, -1], 'corpo');
  grupo(m, 'nad_esq', [-6, Y - 1, -1], 'corpo');
  grupo(m, 'cauda', [0, Y, 12], 'corpo');

  // Corpo: elipsoide longo, cabeça arredondada à frente.
  elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, Y, 0], raios: [7.2, 7.0, 13.0], passo: 0.8, cor: AZUL, cor_topo: AZUL_CLARO, escala: 2, mundo: linhasCorpo });
  // Olhos: vermelhos com contorno amarelo-claro e pupila escura, logo acima do canto da boca; pintados na
  // lateral e na frente (legíveis de frente).
  const pintaOlho = (p) => { p.preencher(AZUL); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.48, p.h * 0.46, '#ffffff'); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.36, p.h * 0.34, VERMELHO); P.elipse(p, p.w / 2, p.h / 2, p.w * 0.14, p.h * 0.16, AMARELO); };
  for (const s of [1, -1]) cubo(m, { nome: 'olho_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', de: [s * 4.6 - 1.4, Y - 0.6, -11.6], ate: [s * 4.6 + 1.4, Y + 2.0, -8.4], cor: AZUL, rot: [0, s * 35, 0], origem: [s * 4.6, Y + 0.7, -10.0], escala: 8, semBorda: true, ruido: 0,
    faces: { [s > 0 ? 'east' : 'west']: { pintar: pintaOlho }, north: { pintar: pintaOlho } } });
  // Mandíbula branca: maxilar inferior branco saliente sob a cabeça, do focinho até abaixo do olho, com a
  // linha vermelha da boca correndo por cima dele.
  elipsoide(m, { nome: 'mandibula', grupo: 'corpo', centro: [0, Y - 3.4, -7.6], raios: [6.7, 2.6, 5.8], passo: 0.55, cor: BRANCO, escala: 3, ruido: 0,
    mundo: (x, y, z) => (y > Y - 1.55 ? VERMELHO : null) });
  // Manchas ovais brancas grandes no alto da cabeça (uma de cada lado), atrás e acima do olho.
  for (const s of [1, -1]) elipsoide(m, { nome: 'mancha_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', centro: [s * 5.3, Y + 2.8, -7.2], raios: [1.7, 1.9, 3.8], passo: 0.6, cor: BRANCO, escala: 3, ruido: 0 });

  // Barbatana dorsal (triângulo inclinado para trás) com borda vermelha.
  ponta(m, { nome: 'dorsal', grupo: 'corpo', a: [0, Y + 6.2, 0.0], b: [0, Y + 10.8, 4.6], r0: 4.0, r1: 0.4, cor: AZUL, n: 3, esp: 0.3 });
  ponta(m, { nome: 'dorsal_borda', grupo: 'corpo', a: [0, Y + 6.2, -1.4], b: [0, Y + 10.2, 3.6], r0: 0.5, r1: 0.3, cor: VERMELHO, n: 2 });

  // Nadadeiras peitorais: placa larga quase horizontal, abrindo para fora e um pouco para trás, anéis vermelhos em cima, unhas brancas na borda.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'nad_dir' : 'nad_esq', l = s > 0 ? 'dir' : 'esq';
    const inc = { rot: [0, s * -16, s * 7], origem: [s * 6, Y - 1, -1] };
    cubo(m, { nome: 'nad_braco_' + l, grupo: g, de: [s > 0 ? 5 : -10, Y - 2.4, -4.6], ate: [s > 0 ? 10 : -5, Y + 0.2, 3.2], cor: AZUL, ...inc });
    cubo(m, { nome: 'nad_placa_' + l, grupo: g, de: [s > 0 ? 9 : -23, Y - 2.8, -7.6], ate: [s > 0 ? 23 : -9, Y + 0.4, 6.4], cor: AZUL, escala: 3, ...inc,
      faces: { up: { pintar: aneis }, down: { cor: AZUL_CLARO, pintar: aneis } } });
    // garras brancas (4) na borda externa
    for (let k = 0; k < 4; k++) cubo(m, { nome: `nad_unha_${l}${k}`, grupo: g, de: [s > 0 ? 22.6 : -26.0, Y - 2.2, -6.8 + k * 3.4], ate: [s > 0 ? 26.0 : -22.6, Y - 0.2, -4.6 + k * 3.4], cor: BRANCO, ruido: 0, ...inc });
  }

  // Cauda: pedúnculo e quatro fitas-barbatanas abertas em leque para trás.
  tubo(m, { nome: 'pedunculo', grupo: 'cauda', pts: [[0, Y, 10.5, 6.0], [0, Y + 0.6, 15.0, 4.0], [0, Y + 1.0, 18.0, 2.6]], cor: AZUL, esp: 1 });
  // Fitas: quatro barbatanas longas, finas e onduladas, abertas em leque (para os lados e em altura).
  [[-46, 3.6], [-16, 6.0], [16, 0.0], [46, -2.8]].forEach(([ang, dy], i) => {
    const sx = Math.sin(ang * Math.PI / 180), w = (k) => (i % 2 ? 0.6 : -0.6) * k;
    const pts = [[sx * 1.0, Y + 1.0, 17.4, 3.6], [sx * 4.5, Y + 1.6 + dy * 0.3 + w(1.2), 21.5, 4.4], [sx * 8.5, Y + 1.8 + dy * 0.6 - w(1.0), 26.0, 4.0], [sx * 12, Y + 2.4 + dy * 0.85 + w(1.2), 30.5, 3.2], [sx * 14.5, Y + 2.8 + dy - w(0.6), 34.5, 2.0], [sx * 16, Y + 3.6 + dy, 37.5, 0.8]];
    A.tubo(m, { nome: 'fita_' + i, grupo: 'cauda', pts, cor: (k) => (k % 2 ? AZUL_CLARO : AZUL), esp: 0.2, escala: 2 });
  });
  // aletas traseiras pequenas sob a cauda
  for (const s of [1, -1]) ponta(m, { nome: 'aleta_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', a: [s * 5.0, Y - 2.0, 7.0], b: [s * 8.0, Y - 4.6, 10.4], r0: 2.4, r1: 0.4, cor: AZUL, n: 2, esp: 0.3 });

  P.animacoes(m, {
    corpo: 'corpo', cauda: 'cauda', asas: [['nad_dir', 1], ['nad_esq', -1]], andar: 'flutuar',
  });
  // Desmaio próprio: em vez de tombar de lado, afunda até a barriga encostar no chão, inclina o focinho um
  // pouco para baixo, as nadadeiras caem abertas até repousar no chão e a cauda baixa.
  const lin = (g, canal, chaves) => ({ grupo: g, canal, chaves, interpolacao: 'linear' });
  const i = m.animacoes.findIndex(a => a.nome === 'faint');
  m.animacoes[i] = { nome: 'faint', duracao: 1.2, loop: false, canais: [
    lin('raiz', 'position', [[0, 0, 0, 0], [0.25, 0, 0.6, 0], [0.8, 0, -5.6, 0], [1.2, 0, -5.6, 0]]),
    lin('raiz', 'rotation', [[0, 0, 0, 0], [0.25, 3, 0, 0], [0.8, -3, 0, 0], [1.2, -3, 0, 0]]),
    lin('nad_dir', 'rotation', [[0, 0, 0, 0], [0.8, 0, 0, -13], [1.2, 0, 0, -12]]),
    lin('nad_esq', 'rotation', [[0, 0, 0, 0], [0.8, 0, 0, 13], [1.2, 0, 0, 12]]),
    lin('cauda', 'rotation', [[0, 0, 0, 0], [0.8, -6, 0, 0], [1.2, -6, 0, 0]]),
  ] };
  return m;
}
module.exports = { montar };
