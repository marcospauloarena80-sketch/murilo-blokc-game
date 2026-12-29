'use strict';
// Stakataka (#805) — Ultra Beast muralha: uma torre de blocos de pedra cinza empilhados (planta quadrada,
// mais larga embaixo e afinando para cima, fiadas levemente desalinhadas), com frestas de luz azul-
// ciano entre os blocos nas quinas; aqui e ali um bloco é uma "janela" preta com um olho ciano redondo
// (um em cada face); por baixo, uma laje escura com uma fileira de olhos ciano; quatro "pernas" de
// blocos soltos empilhados nas quinas, abertas para fora, alternando pedra cinza e blocos pretos com olho.
// Referência: arte oficial #805 (só olhada).
const P = require('./lib/proprio');
const { cubo, grupo } = P;

const PEDRA = '#7a7a78';
const PEDRA_CL = '#8e8e8a';
const PEDRA_ESC = '#5e5e5c';
const JUNTA = '#4a4a4a';
const PRETO = '#26282c';
const CIANO = '#6ad8f4';
const CIANO_CL = '#c8f4ff';

// Olho: aro ciano com miolo escuro sobre fundo preto.
function olho(p, fx = 0.5, fy = 0.5, r = 0.32) {
  P.elipse(p, p.w * fx, p.h * fy, p.w * r, p.h * r, CIANO);
  P.elipse(p, p.w * fx, p.h * fy, p.w * r * 0.4, p.h * r * 0.4, '#123040');
  p.px(Math.round(p.w * (fx - r * 0.5)), Math.round(p.h * (fy - r * 0.5)), CIANO_CL);
}

// Tijolos: junta embaixo e juntas verticais desencontradas; frestas ciano junto às quinas.
function tijolos(k, ciano) {
  return (p) => {
    p.ret(0, p.h - 1, p.w, 1, JUNTA);
    const n = 3, off = k % 2 ? 0.5 : 0;
    for (let i = 0; i < n; i++) p.ret(Math.round(p.w * ((i + off) / n)), 0, 1, p.h, JUNTA);
    for (let i = 0; i < n; i++) if ((i + k) % 3 === 0) p.ret(Math.round(p.w * ((i + off + 0.15) / n)), Math.round(p.h * 0.2), Math.max(1, Math.round(p.w * 0.12)), Math.round(p.h * 0.5), (i + k) % 2 ? PEDRA_CL : PEDRA_ESC);
    if (ciano) { p.ret(p.w - 2, 0, 1, p.h, CIANO); p.ret(1, 0, 1, p.h, CIANO); }
  };
}

function montar() {
  const m = P.criar('stakataka', { semente: 805 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 13, 0], 'raiz');

  // Torre: 7 fiadas que ALARGAM para cima (meia-largura 8,2 → 9,7) e se inclinam um pouco para a direita,
  // levemente desalinhadas.
  const fiadas = 7, y0 = 13.0, h = 3.3;
  const desv = [[0, 0], [0.4, -0.3], [-0.3, 0.2], [0.2, 0.4], [-0.4, -0.2], [0.3, 0.1], [-0.2, 0.3], [0, -0.2]];
  const fiada = [];
  for (let k = 0; k < fiadas; k++) {
    const r = 8.2 + k * 0.25, dx = desv[k][0] + k * 0.35, dz = desv[k][1];
    fiada.push({ r, dx, dz, y: y0 + k * h });
    const ciano = k % 3 !== 2;
    const t = tijolos(k, ciano);
    cubo(m, { nome: 'fiada_' + k, grupo: 'corpo', de: [dx - r, y0 + k * h, dz - r], ate: [dx + r, y0 + (k + 1) * h, dz + r], cor: PEDRA, escala: 2, ruido: 0.04,
      faces: { north: { pintar: t }, south: { pintar: t }, east: { pintar: t }, west: { pintar: t },
        up: { pintar: (p) => { if (k === fiadas - 1) { for (let i = 1; i < 4; i++) { p.ret(Math.round(p.w * i / 4), 0, 1, p.h, JUNTA); p.ret(0, Math.round(p.h * i / 4), p.w, 1, JUNTA); } } } } } });
  }
  // Janelas pretas com olho, encostadas na face da fiada (k), deslocadas u ao longo da face.
  const janela = (nome, k, face, u) => {
    const { r, dx, dz, y } = fiada[k], t = 3.0, e = 0.5;
    let de, ate;
    if (face === 'north') { de = [dx + u - t / 2, y + 0.15, dz - r - e]; ate = [dx + u + t / 2, y + h - 0.15, dz - r + 0.5]; }
    else if (face === 'south') { de = [dx + u - t / 2, y + 0.15, dz + r - 0.5]; ate = [dx + u + t / 2, y + h - 0.15, dz + r + e]; }
    else if (face === 'east') { de = [dx + r - 0.5, y + 0.15, dz + u - t / 2]; ate = [dx + r + e, y + h - 0.15, dz + u + t / 2]; }
    else { de = [dx - r - e, y + 0.15, dz + u - t / 2]; ate = [dx - r + 0.5, y + h - 0.15, dz + u + t / 2]; }
    cubo(m, { nome, grupo: 'corpo', de, ate, cor: PRETO, escala: 5, semBorda: true, ruido: 0, faces: { [face]: { pintar: (p) => olho(p) } } });
  };
  janela('janela_frente', 1, 'north', -2.0);
  janela('janela_frente2', 4, 'north', 3.6);
  janela('janela_frente3', 6, 'north', -4.4);
  janela('janela_dir', 5, 'east', -1.4);
  janela('janela_dir2', 2, 'east', 3.8);
  janela('janela_esq', 3, 'west', 2.6);
  janela('janela_esq2', 6, 'west', -3.4);
  janela('janela_tras', 5, 'south', 2.6);
  janela('janela_tras2', 1, 'south', -3.2);
  // Laje de baixo, escura, com fileira de olhos.
  const fileira = (p) => { for (let i = 0; i < 5; i++) olho(p, (i + 0.5) / 5, 0.5, 0.07); };
  cubo(m, { nome: 'laje', grupo: 'corpo', de: [-8.0, 11.6, -8.0], ate: [8.0, 13.2, 8.0], cor: PRETO, escala: 4, semBorda: true, ruido: 0,
    faces: { north: { pintar: fileira }, south: { pintar: fileira }, east: { pintar: fileira }, west: { pintar: fileira } } });

  // Pernas: blocos soltos empilhados nas quinas, abrindo para fora.
  const pernas = [['perna_fd', 1, -1, 1], ['perna_fe', -1, -1, -1], ['perna_td', 1, 1, -1], ['perna_te', -1, 1, 1]];
  for (const [g, sx, sz] of pernas) {
    grupo(m, g, [sx * 7.0, 12.4, sz * 7.0], 'corpo');
    const blocos = [[7.6, 10.0, 3.2, 1], [9.8, 8.0, 3.0, 0], [11.6, 5.6, 3.0, 1], [12.4, 2.9, 2.8, 0], [12.2, 0.0, 3.0, 1]];
    blocos.forEach(([d, y, t, preto], i) => {
      const cx = sx * (d + (i % 2 ? 0.4 : 0)), cz = sz * d, giro = (i * 17 + (sx > 0 ? 9 : 0)) % 30 - 15;
      const faceOlho = sz < 0 ? 'north' : 'south', faceLado = sx > 0 ? 'east' : 'west';
      cubo(m, { nome: `${g}_bloco_${i}`, grupo: g, de: [cx - t / 2, y, cz - t / 2], ate: [cx + t / 2, y + t, cz + t / 2], cor: preto ? PRETO : (i % 2 ? PEDRA : PEDRA_ESC),
        rot: [0, giro, 0], origem: [cx, y + t / 2, cz], escala: 4, semBorda: !!preto, ruido: preto ? 0 : 0.04,
        faces: preto ? { [faceOlho]: { pintar: (p) => olho(p) }, [faceLado]: { pintar: (p) => olho(p) } } : undefined });
    });
  }

  P.animacoes(m, { corpo: 'corpo', andar: 'pernas', passo: 12,
    pernas: [['perna_fd', 1], ['perna_fe', -1], ['perna_td', -1], ['perna_te', 1]] });
  return m;
}
module.exports = { montar };
