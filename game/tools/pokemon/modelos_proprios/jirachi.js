'use strict';
// Jirachi (#385) — pequeno mítico dos desejos, flutuando: corpo branco pequeno e arredondado (barriga com
// a linha curva do "olho" fechado), bracinhos curtos com dedinhos; cabeça redonda branca sob um chapéu
// amarelo-claro em estrela de três pontas (uma para cima, duas para os lados, caídas), com etiquetas
// (tags) azul-turquesa (pontas com volume, não placas): uma na ponta de cima e uma pendendo de cada ponta lateral; olhos pretos grandes
// com brilho e marcas turquesa embaixo; sorriso; mangas/véu amarelo-claro (asas) caindo dos ombros e
// abrindo em ondas para os lados. Referência: arte oficial #385 (só olhada).
const P = require('./lib/proprio');
const F = require('./lib/formas');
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

const BRANCO = '#ffffff';
const BRANCO_SOMBRA = '#eef0f8';
const AMARELO = '#ffe170';
const AMARELO_ESC = '#f6d24a';
const AMARELO_CLARO = '#fff4b4';
const TURQUESA = '#3ab8b4';
const TURQUESA_ESC = '#2a8e8c';
const PRETO = '#1c1c24';

// Laje afinada vista de frente: n fatias verticais ao longo de x (x0→x1), cada uma do fundo ao topo
// interpolados (yb0→yb1, yt0→yt1, com curva opcional), espessura z0..z1. Silhueta cheia, sem rotação.
function laje(m, o) {
  const n = o.n || 8, out = [];
  for (let i = 0; i < n; i++) {
    const t0 = i / n, t1 = (i + 1) / n, tm = (t0 + t1) / 2;
    const yt = o.yt(tm), yb = o.yb(tm);
    if (yt - yb < 0.05) continue;
    const xa = o.x0 + (o.x1 - o.x0) * t0, xb = o.x0 + (o.x1 - o.x0) * t1;
    out.push(cubo(m, { nome: `${o.nome}_${i}`, grupo: o.grupo, de: [Math.min(xa, xb), yb, o.z0], ate: [Math.max(xa, xb), yt, o.z1], cor: typeof o.cor === 'function' ? o.cor(tm) : o.cor, escala: o.escala || 3, ruido: 0.015 }));
  }
  return out;
}

function montar() {
  const m = P.criar('jirachi', { semente: 385 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 6, 0], 'raiz');
  grupo(m, 'cabeca', [0, 11, 0], 'corpo');
  grupo(m, 'braco_dir', [2.8, 9.2, 0], 'corpo');
  grupo(m, 'braco_esq', [-2.8, 9.2, 0], 'corpo');
  grupo(m, 'veu_dir', [2.6, 10, 0.6], 'corpo');
  grupo(m, 'veu_esq', [-2.6, 10, 0.6], 'corpo');

  // Corpo pequeno (paira 3 un acima do chão), com a linha curva na barriga e pezinhos.
  const corpo = elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 7.6, 0], raios: [3.0, 3.6, 2.6], passo: 0.6, cor: BRANCO, escala: 3 });
  const zf = P.frente(corpo, 0, 6.6);
  cubo(m, { nome: 'barriga_linha', grupo: 'corpo', de: [-1.8, 5.2, zf - 0.15], ate: [1.8, 7.0, zf + 0.6], cor: BRANCO, escala: 6, semBorda: true, ruido: 0,
    faces: { north: { pintar: (p) => { for (let x = 0; x < p.w; x++) { const t = (x / (p.w - 1)) * 2 - 1; p.ret(x, Math.round(p.h * (0.25 + 0.5 * (1 - t * t))), 1, 1, '#8a8aa0'); } } } } });
  for (const s of [1, -1]) cubo(m, { nome: 'pe_' + (s > 0 ? 'dir' : 'esq'), grupo: 'corpo', de: [s * 1.3 - 0.9, 3.4, -1.0], ate: [s * 1.3 + 0.9, 4.8, 1.0], cor: BRANCO_SOMBRA });

  // Bracinhos curtos com três dedinhos.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'braco_dir' : 'braco_esq', l = s > 0 ? 'dir' : 'esq';
    cubo(m, { nome: 'braco_' + l, grupo: g, de: [s * 2.6 - 0.6, 7.4, -0.6], ate: [s * 2.6 + 0.6, 9.6, 0.6], cor: BRANCO, rot: [0, 0, s * 40], origem: [s * 2.8, 9.2, 0] });
    for (let k = 0; k < 3; k++) cubo(m, { nome: `dedo_${l}${k}`, grupo: g, de: [s * 4.0 - 0.25, 6.6 + k * 0.4, -0.5 + k * 0.4], ate: [s * 4.0 + 0.25, 7.6 + k * 0.4, -0.1 + k * 0.4], cor: BRANCO, rot: [0, 0, s * (30 + k * 15)], origem: [s * 3.6, 7.8, 0] });
  }

  // Cabeça redonda branca; olhos e sorriso num decalque.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 13.6, 0], raios: [3.4, 3.0, 3.0], passo: 0.6, cor: BRANCO, escala: 3 });
  const zc = P.frente(cab, 0, 13.4);
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-2.8, 11.2, zc - 0.25], ate: [2.8, 15.4, zc + 1.0], cor: BRANCO, escala: 8, semBorda: true, ruido: 0, faces: { north: { pintar: (p) => {
    for (const fx of [0.28, 0.72]) {
      P.olho(p, p.w * fx, p.h * 0.42, p.w * 0.13, p.h * 0.2, { contorno: PRETO });
      // marca turquesa em gota sob o olho
      P.losango(p, p.w * fx + (fx < 0.5 ? -p.w * 0.06 : p.w * 0.06), p.h * 0.74, p.w * 0.03, p.h * 0.08, TURQUESA);
    }
    for (let x = Math.round(p.w * 0.42); x <= Math.round(p.w * 0.58); x++) { const t = (x - p.w / 2) / (p.w * 0.08); p.px(x, Math.round(p.h * 0.66 + (1 - t * t) * 1.5), '#6a6a80'); }
  } } } });

  // Chapéu-estrela amarelo: aba que cobre a cabeça, três pontas (cima, e dois lados caídos).
  elipsoide(m, { nome: 'chapeu', grupo: 'cabeca', centro: [0, 15.4, 0.3], raios: [4.0, 2.4, 3.4], passo: 0.6, cor: AMARELO, cor_topo: AMARELO_CLARO, chao: 14.2 });
  const tagFace = (p) => { p.preencher(TURQUESA); p.moldura(TURQUESA_ESC); };
  // ponta de cima: cunha com VOLUME (larga em x, ~3 un de espessura na base), afinando até a ponta
  F.pontaC(m, { nome: 'ponta_cima', grupo: 'cabeca', a: [0, 15.0, 0.4], b: [0, 22.4, 0.7], r0: 5.4, r1: 0.5, n: 7, esp: 0.6, cor: (i) => (i < 3 ? AMARELO : AMARELO_CLARO) });
  cubo(m, { nome: 'tag_cima', grupo: 'cabeca', de: [-0.85, 17.0, -1.25], ate: [0.85, 20.6, -0.55], cor: TURQUESA, faces: { north: { pintar: tagFace }, south: { pintar: tagFace } } });
  // pontas laterais: cunhas grossas que saem para os lados caindo um pouco, com tags penduradas
  for (const s of [1, -1]) {
    const l = s > 0 ? 'dir' : 'esq';
    F.pontaC(m, { nome: 'ponta_' + l, grupo: 'cabeca', a: [s * 2.2, 15.6, 0.4], b: [s * 9.4, 13.2, 0.5], r0: 5.0, r1: 0.7, n: 7, esp: 0.62, curva: [0, -0.6, 0], cor: AMARELO });
    // aba que cai sob o chapéu ao lado do rosto (como "orelha")
    laje(m, { nome: 'aba_' + l, grupo: 'cabeca', x0: s * 2.8, x1: s * 4.4, n: 3, z0: -1.0, z1: 1.6, cor: AMARELO_ESC,
      yt: () => 14.4, yb: (t) => 10.8 + Math.abs(t - 0.5) * 2 });
    // fita e tag turquesa pendendo da ponta lateral
    cubo(m, { nome: 'fio_' + l, grupo: 'cabeca', de: [s * 8.9 - 0.12, 11.0, 0.3], ate: [s * 8.9 + 0.12, 12.8, 0.5], cor: TURQUESA_ESC, ruido: 0 });
    cubo(m, { nome: 'tag_' + l, grupo: 'cabeca', de: [s * 8.9 - 1.1, 6.4, 0.05], ate: [s * 8.9 + 1.1, 11.2, 0.85], cor: TURQUESA, escala: 3,
      faces: { north: { pintar: tagFace }, south: { pintar: tagFace } } });
  }

  // Véu/mangas: duas lâminas amarelo-claras que caem dos ombros e se abrem para os lados em ondas.
  for (const s of [1, -1]) {
    const g = s > 0 ? 'veu_dir' : 'veu_esq', l = s > 0 ? 'dir' : 'esq';
    laje(m, { nome: 'veu_' + l, grupo: g, x0: s * 2.4, x1: s * 12.8, n: 12, z0: 0.8, z1: 1.3, cor: (t) => P.mistura(AMARELO, AMARELO_CLARO, t),
      yt: (t) => 9.8 - t * 5.4, yb: (t) => 7.4 - t * 6.4 + Math.sin(t * Math.PI * 3) * 0.6 + (t > 0.85 ? (t - 0.85) * 16 : 0) });
  }

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', bracos: [['braco_dir', 1], ['braco_esq', -1]], asas: [['veu_dir', 1], ['veu_esq', -1]], andar: 'flutuar',
  });
  return m;
}
module.exports = { montar };
