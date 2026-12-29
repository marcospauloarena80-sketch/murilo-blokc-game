'use strict';
// Passimian (#766) — macaco-lêmure inclinado para a frente: tronco cinza-carvão com folhinhas verdes no
// peito, ancas brancas, braços com "mangas" brancas e antebraços/mãos escuros (o direito apoiado numa
// fruta-bola verde-clara), coxas brancas e canelas/pés escuros; cabeça escura com capacete de cabelo
// verde-limão, marca laranja em M na testa, olhos amarelos, focinho preto, gola de pelo branco espetado
// e dois brotos de folha verde no alto; cauda longa escura erguida em arco com faixa branca recortada e
// ponta escura. Referências: arte oficial #766 e render HOME (só olhadas).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente } = P;

const CARVAO = '#3c3f3a';
const CARVAO_ESC = '#2b2d2a';
const CARVAO_CLARO = '#4e524b';
const BRANCO = '#fafafa';
const BRANCO_SOMBRA = '#ececea';
const LIMA = '#e2ecaa';
const LIMA_ESC = '#d8e59a';
const VERDE = '#2e9a52';
const VERDE_CLARO = '#5cc070';
const LARANJA = '#ee6a28';
const AMARELO = '#f4c42c';
const PRETO = '#1c1d1b';
const FRUTA = '#c8d87c';
const FRUTA_ESC = '#9fb456';

function decal(m, e, o) {
  const [x0, x1] = o.x, [y0, y1] = o.y;
  const z = o.z != null ? o.z : Math.min(frente(e, x0, (y0 + y1) / 2), frente(e, x1, (y0 + y1) / 2), frente(e, (x0 + x1) / 2, y0), frente(e, (x0 + x1) / 2, y1), frente(e, (x0 + x1) / 2, (y0 + y1) / 2));
  return cubo(m, { nome: o.nome, grupo: o.grupo, de: [x0, y0, z - (o.saliencia || 0.35)], ate: [x1, y1, z + (o.fundo || 1.2)], cor: o.cor, semBorda: true, ruido: 0, escala: o.escala || 4,
    faces: { north: { pintar: o.pintar } } });
}
// Folha pequena (marca do peito) pintada como losango alongado inclinado.
function folhaP(p, cx, cy, comp, larg, ang, c) {
  const ca = Math.cos(ang), sa = Math.sin(ang);
  for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) {
    const dx = x + 0.5 - cx, dy = y + 0.5 - cy, u = dx * ca + dy * sa, v = -dx * sa + dy * ca;
    if (Math.abs(u) / comp + Math.abs(v) / larg <= 1) p.px(x, y, c);
  }
}
// Membro reto pendurado do pivô (local vertical, para baixo) e girado em X: segmentos [comprimento, meia-largura, cor, faces].
function membro(m, nome, g, piv, rx, segs) {
  let y = piv[1];
  segs.forEach(([comp, w, cor, faces, nm], i) => {
    cubo(m, { nome: `${nome}_${nm || i}`, grupo: g, de: [piv[0] - w, y - comp, piv[2] - w], ate: [piv[0] + w, y + (i ? 0.3 : w * 0.6), piv[2] + w], cor, faces, rot: [rx, 0, 0], origem: piv });
    y -= comp;
  });
  return y;
}

function montar() {
  const m = P.criar('passimian', { semente: 766 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 2], 'raiz');
  grupo(m, 'cabeca', [0, 19, -6], 'corpo');
  grupo(m, 'folhas', [0, 25.4, -7.6], 'cabeca');
  grupo(m, 'braco_dir', [5.0, 16.4, -4.6], 'corpo');
  grupo(m, 'braco_esq', [-5.0, 16.4, -4.6], 'corpo');
  grupo(m, 'perna_dir', [3.6, 12.4, 6.0], 'corpo');
  grupo(m, 'perna_esq', [-3.6, 12.4, 6.0], 'corpo');
  grupo(m, 'cauda', [0, 15, 9.4], 'corpo');

  // Tronco inclinado: peito carvão à frente, ancas brancas atrás.
  const peito = elipsoide(m, { nome: 'peito', grupo: 'corpo', centro: [0, 15.0, -2.2], raios: [5.6, 5.2, 6.4], passo: 0.9, cor: CARVAO_ESC, cor_topo: CARVAO_CLARO });
  elipsoide(m, { nome: 'anca', grupo: 'corpo', centro: [0, 14.4, 5.6], raios: [5.2, 4.8, 5.2], passo: 0.9, cor: BRANCO_SOMBRA, cor_topo: BRANCO });
  for (const s of [1, -1]) elipsoide(m, { nome: s > 0 ? 'ombro_dir' : 'ombro_esq', grupo: 'corpo', centro: [s * 4.4, 16.6, -4.2], raios: [2.6, 3.0, 3.0], passo: 0.9, cor: BRANCO });
  // Folhinhas verdes no peito.
  decal(m, peito, { nome: 'marca_peito', grupo: 'corpo', x: [-3.6, 3.6], y: [11.8, 16.4], cor: CARVAO, saliencia: 0.2, pintar: (p) => {
    folhaP(p, p.w * 0.25, p.h * 0.35, p.w * 0.17, p.h * 0.1, -0.5, VERDE); folhaP(p, p.w * 0.66, p.h * 0.62, p.w * 0.2, p.h * 0.1, 0.4, VERDE);
    folhaP(p, p.w * 0.4, p.h * 0.8, p.w * 0.14, p.h * 0.08, -0.2, VERDE_CLARO);
  } });
  // Franja branca da anca (pelo recortado sobre o carvão).
  for (let k = 0; k < 5; k++) { const x = -3.6 + k * 1.8; cubo(m, { nome: 'franja_anca_' + k, grupo: 'corpo', de: [x - 0.9, 16.4, 0.2], ate: [x + 0.9, 18.0, 1.8], cor: BRANCO, rot: [0, 0, 45], origem: [x, 17.2, 1.0] }); }

  // Cabeça escura, capacete de cabelo verde-limão, gola branca espetada, brotos.
  const cab = elipsoide(m, { nome: 'cab', grupo: 'cabeca', centro: [0, 21.4, -8.2], raios: [3.9, 3.7, 3.7], passo: 0.8, cor: CARVAO });
  const elmo = elipsoide(m, { nome: 'elmo', grupo: 'cabeca', centro: [0, 22.4, -7.9], raios: [4.25, 3.4, 4.1], chao: 21.4, passo: 0.7, ruido: 0, cor: LIMA_ESC, cor_topo: LIMA });
  decal(m, elmo, { nome: 'marca_testa', grupo: 'cabeca', x: [-0.4, 3.4], y: [21.4, 24.6], cor: LIMA_ESC, saliencia: 0.25, pintar: (p) => {
    // faixa laranja única, do alto da testa (centro) descendo na diagonal até o olho direito
    for (let y = 0; y < p.h; y++) { const t = y / (p.h - 1), xc = p.w * (0.82 - 0.55 * t), w = p.w * 0.17; p.ret(Math.round(xc - w), y, Math.round(2 * w), 1, t > 0.7 ? '#e0521e' : LARANJA); }
  } });
  cubo(m, { nome: 'marca_olho', grupo: 'cabeca', de: [1.6, 20.9, frente(cab, 2.4, 21.2) - 0.45], ate: [3.0, 21.6, frente(cab, 2.4, 21.2) + 0.6], cor: '#e0521e', ruido: 0, semBorda: true });
  decal(m, cab, { nome: 'rosto', grupo: 'cabeca', x: [-3.4, 3.4], y: [19.2, 21.8], cor: CARVAO, saliencia: 0.25, pintar: (p) => {
    for (const fx of [0.22, 0.78]) {
      const cx = p.w * fx, cy = p.h * 0.5;
      P.elipse(p, cx, cy + 0.5, p.w * 0.14, p.h * 0.3, AMARELO);
      P.elipse(p, cx + (fx < 0.5 ? 1.2 : -1.2), cy + 1, p.w * 0.05, p.h * 0.2, PRETO);
      // sobrancelha franzida: corta o alto do olho em diagonal (mais baixo no lado de dentro)
      for (let i = 0; i < Math.round(p.w * 0.3); i++) { const x = Math.round(cx - p.w * 0.15) + i, t = fx < 0.5 ? i / (p.w * 0.3) : 1 - i / (p.w * 0.3); p.ret(x, 0, 1, Math.round(p.h * (0.2 + 0.25 * t)), CARVAO_ESC); }
    }
  } });
  const fz = frente(cab, 0, 19.6);
  cubo(m, { nome: 'focinho', grupo: 'cabeca', de: [-1.7, 17.6, fz - 1.8], ate: [1.7, 20.0, fz + 0.6], cor: PRETO, escala: 4, faces: { north: { pintar: (p) => { p.ret(1, 1, 2, 1, '#555555'); p.ret(p.w - 3, 1, 2, 1, '#555555'); p.ret(1, p.h - 3, p.w - 2, 1, CARVAO_CLARO); } } } });
  // Gola de pelo branco espetado em volta do rosto e da nuca.
  // juba branca em pontas ao redor do rosto: anel de losangos na borda do capacete e nas bochechas
  for (let k = 0; k < 7; k++) {
    const a = (-80 + k * 26.7) * Math.PI / 180, x = Math.sin(a) * 4.3, y = 21.0 - Math.cos(a) * 2.8 + 1.2, z = -9.6 + Math.abs(Math.sin(a)) * 1.6;
    if (Math.abs(x) < 2.0) continue; // não cobre o focinho
    cubo(m, { nome: 'juba_' + k, grupo: 'cabeca', de: [x - 1.3, y - 1.3, z - 1.0], ate: [x + 1.3, y + 1.3, z + 1.0], cor: BRANCO, rot: [0, 0, 45], origem: [x, y, z] });
  }
  [[4.6, 22.6, -7.6], [4.8, 20.4, -6.6], [4.2, 18.6, -7.4], [4.6, 23.6, -5.4]].forEach(([x, y, z], i) => {
    for (const s of [1, -1]) cubo(m, { nome: `gola_${s > 0 ? 'dir' : 'esq'}_${i}`, grupo: 'cabeca', de: [s * x - 1.4, y - 1.4, z - 1.1], ate: [s * x + 1.4, y + 1.4, z + 1.1], cor: i % 2 ? BRANCO_SOMBRA : BRANCO,
      rot: [0, s * 20, 45], origem: [s * x, y, z] });
  });
  for (let k = 0; k < 3; k++) cubo(m, { nome: 'gola_nuca_' + k, grupo: 'cabeca', de: [-2.6 + k * 2.6 - 1.1, 19.0, -4.6], ate: [-2.6 + k * 2.6 + 1.1, 21.2, -2.6], cor: BRANCO, rot: [45, 0, 0], origem: [-2.6 + k * 2.6, 20.1, -3.6] });
  // Brotos: duas folhas compridas verdes em V no alto.
  const broto = (p) => { p.ret(Math.floor(p.w / 2), 0, 1, p.h, VERDE_CLARO); };
  for (const [s, a, h] of [[1, -16, 6.2], [-1, 20, 5.4]]) {
    [[0, 0.55, 0.75], [0.55, 0.85, 0.55], [0.85, 1, 0.3]].forEach(([u, v, w], k) => cubo(m, { nome: `broto_${s > 0 ? 'dir' : 'esq'}_${k}`, grupo: 'folhas', de: [s * 0.3 - w, 25.4 + h * u, -7.9], ate: [s * 0.3 + w, 25.4 + h * v, -7.3],
      cor: VERDE, escala: 4, rot: [-12, 0, a], origem: [s * 0.3, 25.4, -7.6], faces: { north: { pintar: broto }, south: { pintar: broto } } }));
  }
  cubo(m, { nome: 'broto_base', grupo: 'folhas', de: [-0.8, 24.8, -8.4], ate: [0.8, 26.2, -6.8], cor: VERDE });

  // Braços: manga branca, antebraço e mão escuros. O direito alcança a fruta à frente; o esquerdo vai ao chão.
  const dedos = (p) => { for (let k = 1; k < 4; k++) p.ret(Math.round(p.w * k / 4), Math.round(p.h * 0.4), 1, p.h, PRETO); };
  const bracoSegs = [[6.6, 2.3, BRANCO, null, 'manga'], [6.8, 1.75, CARVAO, null, 'antebraco'], [2.4, 2.0, CARVAO_ESC, { north: { pintar: dedos } }, 'mao']];
  membro(m, 'braco_dir', 'braco_dir', [5.0, 16.4, -4.6], 52, bracoSegs);
  membro(m, 'braco_esq', 'braco_esq', [-5.0, 16.4, -4.6], 16, bracoSegs);
  // Punho com pelo branco recortado (fim da manga).
  for (const [s, rx, g] of [[1, 52, 'braco_dir'], [-1, 16, 'braco_esq']]) for (let k = 0; k < 4; k++) {
    const a = k * Math.PI / 2 + Math.PI / 4, x = s * 5.0 + Math.cos(a) * 2.0, z = -4.6 + Math.sin(a) * 2.0;
    cubo(m, { nome: `punho_${g}_${k}`, grupo: g, de: [x - 0.7, 16.4 - 7.6, z - 0.7], ate: [x + 0.7, 16.4 - 6.0, z + 0.7], cor: BRANCO, rot: [rx, 0, 0], origem: [s * 5.0, 16.4, -4.6] });
  }
  // Fruta-bola verde-clara sob a mão direita.
  const ang = 52 * Math.PI / 180, alc = 15.0;
  const hx = 5.0, hy = 16.4 - Math.cos(ang) * alc, hz = -4.6 - Math.sin(ang) * alc;
  elipsoide(m, { nome: 'fruta', grupo: 'braco_dir', centro: [hx, 3.4, hz - 0.6], raios: [3.4, 3.4, 3.4], passo: 0.8, cor: FRUTA_ESC, cor_topo: FRUTA,
    pintar: (p) => { for (let x = 0; x < p.w; x += 5) p.ret(x, 0, 1, p.h, FRUTA_ESC); } });

  // Pernas: coxa branca, canela e pé escuros com dedos.
  const perna = [
    { nome: 'coxa_dir', grupo: 'perna_dir', de: [1.6, 6.4, 3.4], ate: [5.6, 13.2, 9.0], cor: BRANCO, rot: [-12, 0, 0], origem: [3.6, 12.4, 6.0] },
    { nome: 'canela_dir', grupo: 'perna_dir', de: [2.2, 1.2, 3.0], ate: [5.2, 7.4, 6.2], cor: CARVAO, rot: [10, 0, 0], origem: [3.6, 7.0, 4.6] },
    { nome: 'pe_dir', grupo: 'perna_dir', de: [1.8, 0, 0.4], ate: [5.6, 1.6, 6.4], cor: CARVAO_ESC, escala: 4, faces: { north: { pintar: dedos }, up: { pintar: (p) => { for (let k = 1; k < 4; k++) p.ret(Math.round(p.w * k / 4), 0, 1, Math.round(p.h * 0.35), PRETO); } } } },
  ];
  for (const c of perna) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'perna_esq')); }

  // Cauda: segmentos em arco para cima e para trás, faixa branca recortada e ponta escura.
  let pt = [0, 15, 9.4];
  [[34, 5.6, 1.7, CARVAO], [22, 5.0, 1.9, CARVAO], [52, 4.0, 2.1, CARVAO], [80, 3.6, 2.4, CARVAO], [96, 6.0, 3.7, BRANCO], [112, 3.6, 3.3, CARVAO_ESC], [128, 1.8, 2.5, CARVAO_ESC]].forEach(([a, comp, w, cor], i) => {
    const r = a * Math.PI / 180;
    const pint = cor === BRANCO ? (p) => { for (let x = 0; x < p.w; x++) if (x % 4 < 2) p.ret(x, p.h - 1, 1, 1, CARVAO_ESC); } : null;
    cubo(m, { nome: 'cauda_' + i, grupo: 'cauda', de: [-w, pt[1] - (i ? 0.4 : 0), pt[2] - w], ate: [w, pt[1] + comp, pt[2] + w], cor, rot: [a, 0, 0], origem: [...pt],
      faces: pint ? { north: { pintar: pint }, south: { pintar: pint }, east: { pintar: pint }, west: { pintar: pint } } : undefined });
    pt = [0, pt[1] + Math.cos(r) * comp, pt[2] + Math.sin(r) * comp];
  });

  P.animacoes(m, {
    corpo: 'corpo', cabeca: 'cabeca', cauda: 'cauda', antenas: ['folhas'],
    pernas: [['perna_dir', 1], ['perna_esq', -1]], bracos: [['braco_dir', -1], ['braco_esq', 1]], andar: 'pernas', passo: 22,
  });
  return m;
}
module.exports = { montar };
