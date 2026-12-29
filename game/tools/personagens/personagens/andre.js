'use strict';
// André — líder do Ginásio Normal. Prancha: docs/qa/treinadores/referencias/prancha_andre.webp
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult, mistura, cor } = require('../lib/atlas');
const { cabelo, fivela, costura } = require('../lib/pinturas');

const PELE = '#e3b58b';
const CABELO = '#4a3526';
const CABELO_ESCURO = '#2f2118';
const GRISALHO = '#7a6a5a';
const BARBA = '#3b2a1e';
const BRANCO = '#ece8e4';
const BRANCO_SOMBRA = '#d4cfca';
const VERMELHO = '#c0202a';
const VERMELHO_VIVO = '#d02c2c';
const PRETO = '#1f1f1f';
const CINZA = '#777777';
const OURO = '#f0c030';
const SOLA = '#f4f1ee';
const SOBRANCELHA = '#2b1a10';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'confiante', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'sorriso', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'serio', olhos: 'bravos', sobrancelhas: 'brava', boca: 'linha' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o' },
  { nome: 'motivador', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: GRISALHO, ...o });
// barba nas linhas de baixo das faces laterais e traseira da cabeça (y 24–27 ≈ 6 texels)
const pintaLadoCabeca = (p) => {
  p.ret(0, 0, p.w, 4, CABELO);
  for (let y = p.h - 6; y < p.h; y++) for (let x = 0; x < p.w; x++) if (((x * 7 + y * 13) % 5) < 3 || y >= p.h - 3) p.px(x, y, BARBA);
};

// Sobrancelhas grossas: engrossa uma linha pra cima a partir das pintadas pela lib.
function engrossarSobrancelhas(img) {
  const alvo = cor(SOBRANCELHA);
  const ehSobrancelha = (x, y) => { const c = img.ler(x, y); return c[0] === alvo[0] && c[1] === alvo[1] && c[2] === alvo[2]; };
  for (let k = 0; k < EXPRESSOES.length; k++) {
    const y0 = k * 32;
    for (let y = y0 + 12; y >= y0 + 5; y--) for (let x = 0; x < 32; x++) {
      if (ehSobrancelha(x, y) && !ehSobrancelha(x, y - 1)) img.por(x, y - 1, alvo[0], alvo[1], alvo[2], 255);
    }
  }
}

function montar() {
  const m = criar('andre', { semente: 11 });
  grupos(m);
  animacoes(m, { passo: 30, balanco: 0.3 });

  // ---- cabeça: pele com barba nas laterais; rosto; cabelo espetado pra trás e pros lados
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north', 'up'],
    faces: { south: { cor: CABELO, pintar: (p) => { pintaCabelo()(p); p.ret(0, p.h - 3, p.w, 3, BARBA); } }, east: { pintar: pintaLadoCabeca }, west: { pintar: pintaLadoCabeca }, down: { pintar: (p) => { p.ret(0, 0, p.w, p.h, BARBA); p.ret(2, 0, p.w - 4, p.h - 3, PELE); } } } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  cubo(m, { nome: 'cabelo_topo', grupo: 'cabeca', de: [-4.7, 30, -4.7], ate: [4.7, 33.2, 4.7], cor: CABELO, pintar: pintaCabelo() });
  cubo(m, { nome: 'cabelo_costas', grupo: 'cabeca', de: [-4.8, 25.4, 4], ate: [4.8, 31.6, 6.8], cor: CABELO, pintar: pintaCabelo({ fase: 1 }) });
  // massas laterais sobre as têmporas e orelhas, com a testa de fora (cabelo penteado pra trás)
  const lado = { nome: 'cabelo_lado_d', grupo: 'cabeca', de: [4, 27.2, -2.6], ate: [5.6, 31.2, 4.6], cor: CABELO, pintar: pintaCabelo({ fase: 2 }) };
  cubo(m, lado); cubo(m, espelhar(lado, 'cabelo_lado_e'));
  // tufos do topo inclinados pra trás (rot x positiva = topo pra trás)
  const tufos = [
    { nome: 'tufo_t1', de: [-4.6, 32.4, -3.6], ate: [-1.4, 35, -0.4], rot: [24, 0, 12], origem: [-3, 32.6, -2], fase: 0 },
    { nome: 'tufo_t2', de: [-1.6, 32.6, -4.2], ate: [1.6, 35, -1], rot: [28, 0, 0], origem: [0, 32.8, -2.6], fase: 2 },
    { nome: 'tufo_t3', de: [1.4, 32.4, -3.6], ate: [4.6, 35, -0.4], rot: [24, 0, -12], origem: [3, 32.6, -2], fase: 1 },
    { nome: 'tufo_t4', de: [-4.8, 32, 0], ate: [-1.6, 34.8, 3], rot: [36, 0, 16], origem: [-3.2, 32.2, 1.5], fase: 1 },
    { nome: 'tufo_t5', de: [-1.5, 32.2, 0.2], ate: [1.5, 35, 3.2], rot: [38, 0, 0], origem: [0, 32.4, 1.7], fase: 0 },
    { nome: 'tufo_t6', de: [1.6, 32, 0], ate: [4.8, 34.8, 3], rot: [36, 0, -16], origem: [3.2, 32.2, 1.5], fase: 2 },
    { nome: 'tufo_lado_d', de: [5, 28.4, -2], ate: [7.6, 31.6, 1.6], rot: [0, 0, -30], origem: [5.2, 30, 0], fase: 1 },
    { nome: 'tufo_lado_e', de: [-7.6, 28.4, -2], ate: [-5, 31.6, 1.6], rot: [0, 0, 30], origem: [-5.2, 30, 0], fase: 1 },
    { nome: 'tufo_lado_d2', de: [4.8, 30, 1.2], ate: [7.4, 32.8, 4.4], rot: [20, 0, -34], origem: [5, 31.4, 2.8], fase: 0 },
    { nome: 'tufo_lado_e2', de: [-7.4, 30, 1.2], ate: [-4.8, 32.8, 4.4], rot: [20, 0, 34], origem: [-5, 31.4, 2.8], fase: 0 },
    { nome: 'tufo_c1', de: [-4, 27.8, 6.2], ate: [-1, 30.6, 9.2], rot: [-40, 0, 0], origem: [-2.5, 29.2, 6.4], fase: 2 },
    { nome: 'tufo_c2', de: [1, 27.8, 6.2], ate: [4, 30.6, 9.2], rot: [-40, 0, 0], origem: [2.5, 29.2, 6.4], fase: 0 },
    { nome: 'tufo_c3', de: [-1.5, 30.2, 6], ate: [1.5, 33.2, 9], rot: [-32, 0, 0], origem: [0, 31.7, 6.2], fase: 1 },
  ];
  for (const t of tufos) cubo(m, { nome: t.nome, grupo: 'cabeca', de: t.de, ate: t.ate, rot: t.rot, origem: t.origem, cor: CABELO, pintar: pintaCabelo({ fase: t.fase }) });
  // gola alta erguida: atrás e nas laterais do pescoço, branca por fora, forro vermelho por dentro
  cubo(m, { nome: 'gola_tras', grupo: 'corpo', de: [-5.2, 22.6, 1.6], ate: [5.2, 27.2, 3.6], cor: BRANCO, ocultar: ['down'],
    faces: { north: { cor: VERMELHO }, up: { pintar: (p) => { p.ret(0, 0, p.w, Math.max(1, Math.round(p.h / 2)), VERMELHO); } }, south: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, BRANCO_SOMBRA); p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); } } } });
  const golaLado = { nome: 'gola_dir', grupo: 'corpo', de: [4.4, 22.6, -2.4], ate: [6, 27.2, 1.6], cor: BRANCO, ocultar: ['down'],
    faces: { west: { cor: VERMELHO }, up: { pintar: (p) => { p.ret(0, 0, Math.max(1, Math.round(p.w / 2)), p.h, VERMELHO); } }, north: { pintar: (p) => { p.ret(0, 0, 1, p.h, VERMELHO); } } } };
  cubo(m, golaLado); cubo(m, espelhar(golaLado, 'gola_esq'));

  // ---- tronco: camisa preta com Poké Bola e cinto vermelho na frente; costas do jaleco com Poké Bola grande
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: BRANCO, ocultar: ['up'],
    faces: {
      north: { cor: PRETO, pintar: (p) => { p.pokebola(8, 7, 3); p.ret(0, 19, 16, 4, VERMELHO); p.ret(0, 19, 16, 1, mult(VERMELHO, 0.8)); fivela(p, 8, 21, OURO); } },
      south: { pintar: (p) => { p.pokebola(8, 10, 5); p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); p.ret(0, 19, p.w, 4, VERMELHO); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); p.ret(0, 19, p.w, 4, VERMELHO); } },
    } });
  // painéis frontais abertos do jaleco: borda vermelha na abertura, insígnia dourada no peito
  const painel = { nome: 'jaleco_dir', grupo: 'corpo', de: [1.5, 12, -3.3], ate: [4.6, 24, -2], cor: BRANCO,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, 1, p.h, VERMELHO); p.ret(0, 0, p.w, 1, VERMELHO); p.ret(3, 4, 2, 2, OURO); p.ret(2, 14, 3, 1, BRANCO_SOMBRA); } },
      west: { cor: VERMELHO }, east: { pintar: (p) => { p.ret(0, 0, p.w, 1, VERMELHO); } }, up: { cor: VERMELHO },
    } };
  cubo(m, painel); cubo(m, espelhar(painel, 'jaleco_esq'));
  // abas do jaleco até o joelho (presas ao corpo): frente de cada perna, laterais e costas
  const abaFrente = { nome: 'aba_dir', grupo: 'corpo', de: [1.7, 5, -3.6], ate: [5.1, 12.2, -2.4], cor: BRANCO,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, 1, p.h, VERMELHO); p.ret(0, p.h - 2, p.w, 2, VERMELHO); p.ret(p.w - 3, p.h - 5, 2, 2, OURO); } },
      west: { cor: VERMELHO }, down: { cor: VERMELHO }, east: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, VERMELHO); } },
    } };
  cubo(m, abaFrente); cubo(m, espelhar(abaFrente, 'aba_esq'));
  const abaLado = { nome: 'aba_lado_dir', grupo: 'corpo', de: [3.9, 5, -2.4], ate: [5.5, 12.2, 2.6], cor: BRANCO, ocultar: ['up'],
    faces: { east: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, VERMELHO); p.ret(1, 2, 1, p.h - 5, BRANCO_SOMBRA); } }, down: { cor: VERMELHO } } };
  cubo(m, abaLado); cubo(m, espelhar(abaLado, 'aba_lado_esq'));
  cubo(m, { nome: 'aba_tras', grupo: 'corpo', de: [-5.5, 5, 2], ate: [5.5, 12.2, 3.4], cor: BRANCO, ocultar: ['up'],
    faces: { south: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, VERMELHO); p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h - 2, BRANCO_SOMBRA); p.ret(2, p.h - 5, 2, 2, OURO); p.ret(p.w - 4, p.h - 5, 2, 2, OURO); } }, down: { cor: VERMELHO } } });

  // ---- braços: manga do jaleco até o cotovelo com punho vermelho e remendo com Poké Bola no ombro direito;
  //      antebraço de pele; luva preta sem dedos com detalhe vermelho
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 17.8, 2], cor: PELE, ocultar: ['up'],
    pintar: (p, face) => {
      if (face === 'down') { p.preencher(PRETO); p.ret(1, 1, p.w - 2, p.h - 2, PELE); return; }
      p.ret(0, p.h - 6, p.w, 6, PRETO); p.ret(0, p.h - 6, p.w, 1, VERMELHO_VIVO); p.ret(0, p.h - 1, p.w, 1, PELE);
      if (face === 'east' || face === 'west') p.ret(2, p.h - 4, p.w - 4, 1, VERMELHO_VIVO);
    } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.4, 17.4, -2.7], ate: [8.7, 24.4, 2.7], cor: BRANCO, ocultar: ['up'],
    pintar: (p, face) => {
      if (face === 'down') return;
      p.ret(0, p.h - 3, p.w, 3, VERMELHO); p.ret(0, 0, p.w, 1, BRANCO_SOMBRA);
      if (face === 'east') { p.ret(1, 1, p.w - 2, 5, VERMELHO); p.pokebola(Math.round(p.w / 2), 3, 2, '#f2f2f2', '#ffffff', PRETO); }
    } };
  cubo(m, manga);
  const mangaEsq = espelhar(manga, 'manga_esq', 'braco_esq');
  mangaEsq.pintar = (p, face) => { if (face === 'down') return; p.ret(0, p.h - 3, p.w, 3, VERMELHO); p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); };
  cubo(m, mangaEsq);

  // ---- pernas: calça preta; botas reforçadas brancas com painéis pretos e listras vermelhas
  const calca = { nome: 'calca_dir', grupo: 'perna_dir', de: [0, 3.6, -2], ate: [4, 12.2, 2], cor: PRETO, ocultar: ['up'], pintar: (p, face) => { if (face === 'north' || face === 'south') p.ret(Math.round(p.w / 2) - 1, 0, 1, p.h, mult(PRETO, 1.6)); } };
  cubo(m, calca); cubo(m, espelhar(calca, 'calca_esq', 'perna_esq'));
  const bota = { nome: 'bota_dir', grupo: 'perna_dir', de: [-0.4, 0.9, -2.8], ate: [4.4, 4.4, 2.4], cor: BRANCO, ocultar: ['down'],
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 1, VERMELHO); p.ret(0, p.h - 3, p.w, 2, PRETO); p.ret(0, p.h - 1, p.w, 1, VERMELHO); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, VERMELHO); p.ret(0, p.h - 3, p.w, 3, PRETO); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, VERMELHO); p.ret(0, p.h - 3, p.w, 3, PRETO); p.ret(1, 2, 3, 3, PRETO); p.ret(5, 3, p.w - 6, 1, VERMELHO); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 1, VERMELHO); p.ret(0, p.h - 3, p.w, 3, PRETO); p.ret(p.w - 4, 2, 3, 3, PRETO); p.ret(1, 3, p.w - 6, 1, VERMELHO); } },
      up: { pintar: (p) => { p.ret(1, 1, p.w - 2, p.h - 2, PRETO); } },
    } };
  cubo(m, bota); cubo(m, espelhar(bota, 'bota_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.5, 0, -3.1], ate: [4.5, 1, 2.6], cor: SOLA, ruido: 0.01, faces: { east: { pintar: (p) => { p.ret(0, 0, p.w, 1, CINZA); } }, west: { pintar: (p) => { p.ret(0, 0, p.w, 1, CINZA); } } } };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#3a2416', sobrancelha: SOBRANCELHA, labio: '#7a3030', bochecha: null, barba: BARBA }, EXPRESSOES);
  engrossarSobrancelhas(rosto);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
