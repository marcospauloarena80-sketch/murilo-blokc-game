'use strict';
// Textura do rosto: 256 x 256 com uma expressão por linha de 32 px (4 texels por unidade numa
// face de 8 x 8 u). Em jogo, CorpoGltf troca a expressão com uv1_offset.y = índice / 8.
const { Imagem } = require('./png');
const { Pintor, mult, mistura } = require('./atlas');

const OLHO_ESQ_X = 5;   // olho à esquerda do observador (lado +X do personagem)
const OLHO_DIR_X = 19;
const OLHO_Y = 12;
const OLHO_W = 8;
const OLHO_H = 7;

function olho(p, x, y, tipo, iris, branco, escuro) {
  // contorno escuro em volta, branco dentro, íris grande com brilho, como na prancha
  switch (tipo) {
    case 'abertos':
    case 'arregalados': {
      const h = tipo === 'arregalados' ? OLHO_H + 2 : OLHO_H;
      const y0 = tipo === 'arregalados' ? y - 1 : y;
      p.ret(x, y0, OLHO_W, h, escuro);
      p.ret(x + 1, y0 + 1, OLHO_W - 2, h - 2, branco);
      p.ret(x + 2, y0 + 2, OLHO_W - 4, h - 3, iris);
      p.ret(x + 3, y0 + 3, 2, h - 5, mult(iris, 0.55));
      p.ret(x + OLHO_W - 3, y0 + 2, 1, 2, '#ffffff');
      p.px(x + 2, y0 + h - 3, mistura(iris, '#ffffff', 0.5));
      break;
    }
    case 'semicerrados':
      p.ret(x, y + 2, OLHO_W, OLHO_H - 2, escuro);
      p.ret(x + 1, y + 3, OLHO_W - 2, OLHO_H - 4, branco);
      p.ret(x + 2, y + 3, OLHO_W - 4, OLHO_H - 5, iris);
      p.ret(x + 3, y + 4, 2, 1, mult(iris, 0.55));
      p.px(x + OLHO_W - 3, y + 3, '#ffffff');
      p.ret(x, y + 1, OLHO_W, 1, escuro);
      break;
    case 'bravos':
      p.ret(x, y + 1, OLHO_W, OLHO_H - 1, escuro);
      p.ret(x + 1, y + 2, OLHO_W - 2, OLHO_H - 3, branco);
      p.ret(x + 2, y + 3, OLHO_W - 4, OLHO_H - 4, iris);
      p.ret(x + 3, y + 3, 2, 2, mult(iris, 0.55));
      p.px(x + OLHO_W - 3, y + 3, '#ffffff');
      break;
    case 'felizes': // arco pra cima ^ (olhos fechados sorrindo)
      p.ret(x, y + 3, 2, 2, escuro); p.ret(x + 1, y + 2, 2, 2, escuro); p.ret(x + 2, y + 1, 4, 2, escuro);
      p.ret(x + 5, y + 2, 2, 2, escuro); p.ret(x + 6, y + 3, 2, 2, escuro);
      break;
    case 'serenos': // linha fechada levemente curvada pra baixo
      p.ret(x, y + 3, 2, 1, escuro); p.ret(x + 1, y + 4, 6, 2, escuro); p.ret(x + 6, y + 3, 2, 1, escuro);
      break;
  }
}

function sobrancelha(p, x, y, tipo, c, lado) {
  // lado: -1 = olho à esquerda do observador, +1 = à direita; "interno" é o lado do nariz
  const interno = lado < 0 ? x + OLHO_W - 1 : x;
  const externo = lado < 0 ? x : x + OLHO_W - 1;
  const passo = lado < 0 ? 1 : -1;
  const largura = OLHO_W;
  for (let i = 0; i < largura; i++) {
    const xi = externo + i * passo;
    let dy = 0;
    if (tipo === 'brava') dy = Math.round((i / (largura - 1)) * 3);      // desce rumo ao nariz (V)
    else if (tipo === 'erguida') dy = -2 + Math.round(Math.abs(i - 3) / 3); // arqueada e alta
    else if (tipo === 'triste') dy = -Math.round((i / (largura - 1)) * 2); // sobe rumo ao nariz
    else if (tipo === 'neutra') dy = i < 2 || i > largura - 3 ? 1 : 0;
    p.ret(xi, y + dy, 1, 2, c);
  }
  void interno;
}

function boca(p, cx, y, tipo, labio, escuro, dente, lingua) {
  switch (tipo) {
    case 'sorriso':
      p.ret(cx - 3, y, 7, 1, labio); p.px(cx - 4, y - 1, labio); p.px(cx + 4, y - 1, labio);
      break;
    case 'sorriso_largo':
      p.ret(cx - 4, y, 9, 2, labio); p.ret(cx - 5, y - 1, 1, 2, labio); p.ret(cx + 5, y - 1, 1, 2, labio);
      p.ret(cx - 3, y, 7, 1, dente);
      break;
    case 'sorriso_dentes':
      p.ret(cx - 4, y - 1, 9, 3, escuro); p.ret(cx - 3, y, 7, 1, dente); p.ret(cx - 5, y - 2, 1, 2, labio); p.ret(cx + 5, y - 2, 1, 2, labio);
      break;
    case 'sorriso_lado':
      p.ret(cx - 3, y, 6, 1, labio); p.px(cx + 3, y - 1, labio); p.px(cx + 4, y - 2, labio);
      break;
    case 'aberta': // sorriso aberto com dentes e língua
      p.ret(cx - 4, y - 1, 9, 5, escuro); p.ret(cx - 3, y - 1, 7, 1, dente); p.ret(cx - 2, y + 2, 5, 2, lingua);
      p.ret(cx - 5, y - 2, 1, 2, labio); p.ret(cx + 5, y - 2, 1, 2, labio);
      break;
    case 'o':
      p.ret(cx - 2, y - 2, 5, 5, escuro); p.ret(cx - 1, y - 1, 3, 3, mult(escuro, 1.6)); p.ret(cx - 1, y + 1, 3, 1, lingua);
      break;
    case 'linha':
      p.ret(cx - 3, y, 7, 1, labio);
      break;
    case 'firme':
      p.ret(cx - 3, y, 7, 1, labio); p.px(cx - 4, y + 1, labio); p.px(cx + 4, y + 1, labio);
      break;
  }
}

// base: { pele, iris, sobrancelha, labio, bochecha, barba? }
// expressao: { olhos, sobrancelhas, boca, bochechas? }
function pintarRosto(p, base, e) {
  const pele = base.pele;
  p.preencher(pele);
  // sombra do queixo e das têmporas, leve
  p.ret(0, 30, 32, 2, mult(pele, 0.9));
  p.ret(0, 0, 32, 1, mult(pele, 0.94));
  if (e.bochechas !== false && base.bochecha) { p.ret(3, 20, 4, 2, base.bochecha); p.ret(25, 20, 4, 2, base.bochecha); }
  const escuro = base.contorno || '#1e1612';
  olho(p, OLHO_ESQ_X, OLHO_Y, e.olhos, base.iris, '#f6f2ee', escuro);
  olho(p, OLHO_DIR_X, OLHO_Y, e.olhos, base.iris, '#f6f2ee', escuro);
  sobrancelha(p, OLHO_ESQ_X, 8, e.sobrancelhas, base.sobrancelha, -1);
  sobrancelha(p, OLHO_DIR_X, 8, e.sobrancelhas, base.sobrancelha, +1);
  p.ret(15, 20, 2, 2, mult(pele, 0.82)); // nariz
  boca(p, 16, 25, e.boca, base.labio, '#4a1f1f', '#f8f4f0', '#d46a7a');
  if (base.barba) {
    // barba curta: pontilhado no maxilar e queixo (linhas 24–31), poupando a boca
    for (let y = 23; y < 32; y++) for (let x = 0; x < 32; x++) {
      const bordaLateral = x < 4 || x > 27;
      const queixo = y >= 28;
      const perto = Math.abs(x - 16) <= 6 && y >= 23 && y <= 27;
      if ((bordaLateral || queixo) && !perto && ((x * 7 + y * 13) % 5) < 3) p.px(x, y, base.barba);
    }
    p.ret(10, 29, 12, 3, base.barba);
    p.ret(0, 23, 2, 9, base.barba); p.ret(30, 23, 2, 9, base.barba);
  }
}

// Gera a textura 256 x 256 com uma linha por expressão (ordem = índice do uv1_offset).
function gerarRosto(base, expressoes) {
  const img = new Imagem(256, 256);
  for (let y = 0; y < 256; y++) for (let x = 0; x < 256; x++) img.por(x, y, 0, 0, 0, 255);
  expressoes.forEach((e, k) => {
    const p = new Pintor(img, 0, k * 32, 32, 32);
    pintarRosto(p, base, e);
    p.ruido(0.025, 7 + k);
  });
  return img;
}
module.exports = { gerarRosto, pintarRosto };
