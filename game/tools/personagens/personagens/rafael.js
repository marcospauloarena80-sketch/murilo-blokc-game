'use strict';
// Rafael — treinador do Ginásio Normal (3ª etapa). Prancha: docs/qa/treinadores/referencias/prancha_rafael.webp
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { Pintor, mult } = require('../lib/atlas');
const { cabelo, fivela, costura } = require('../lib/pinturas');

const PELE = '#e8c39e';
const CABELO = '#4a2c1a';
const CABELO_ESCURO = '#2f1a0e';
const CABELO_CLARO = '#6b4228';
const PONTA = '#b5541f';
const VERMELHO = '#b8262a';
const VERMELHO_VIVO = '#c0392b';
const BRANCO = '#f0ebe6';
const BRANCO_SOMBRA = '#d9d4ce';
const PRETO = '#262626';
const CINZA = '#4a4a4a';
const CINZA_MOCHILA = '#33302f';
const CASTANHO = '#6b4a2e';
const CASTANHO_ESCURO = '#4f361f';
const LARANJA = '#d35400';
const AMARELO = '#e8a93a';
const SOLA = '#f4f0ec';
const SOBRANCELHA = '#2b1a10';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso_dentes' },
  { nome: 'confiante', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'sereno', olhos: 'serenos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'focado', olhos: 'bravos', sobrancelhas: 'brava', boca: 'linha' },
  { nome: 'animado', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
];

const pintaCabelo = (o = {}) => (p) => cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o });
// Tufo espetado: só a ponta (face "up" e a primeira linha das laterais) mais clara, laranja ou
// castanho-claro conforme o tufo (a prancha alterna mechas laranja e marrom-claras).
const pintaTufoCor = (ponta) => (p, face) => {
  if (face === 'up') { p.preencher(mult(ponta, 0.9)); return; }
  if (face === 'down') { p.preencher(CABELO_ESCURO); return; }
  cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO });
  p.ret(0, 0, p.w, 1, ponta);
  if (p.h > 4) p.ret(0, 1, p.w, 1, mult(ponta, 0.75));
};
const pintaTufo = pintaTufoCor(PONTA);
const pintaTufoClaro = pintaTufoCor(CABELO_CLARO);

function montar() {
  const m = criar('rafael', { semente: 5 });
  grupos(m);
  animacoes(m, { passo: 34 });

  // ---- cabeça
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north'],
    faces: { up: { cor: CABELO }, south: { cor: CABELO, pintar: pintaCabelo() }, east: { cor: PELE, pintar: (p) => { p.ret(0, 0, p.w, 6, CABELO); p.ret(p.w - 3, 6, 3, 4, CABELO); } }, west: { cor: PELE, pintar: (p) => { p.ret(0, 0, p.w, 6, CABELO); p.ret(0, 6, 3, 4, CABELO); } } } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  // calota volumosa (cobre o topo e as laterais altas)
  cubo(m, { nome: 'cabelo_topo', grupo: 'cabeca', de: [-4.8, 29.6, -4.8], ate: [4.8, 33.9, 4.8], cor: CABELO, pintar: pintaCabelo({ fase: 1 }), faces: { up: { pintar: (p) => { cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: PONTA }); } } } });
  // nuca cheia
  cubo(m, { nome: 'nuca', grupo: 'cabeca', de: [-4.4, 25.2, 4.4], ate: [4.4, 30, 5.9], cor: CABELO, pintar: pintaCabelo({ fase: 2, pontas: PONTA }) });
  // franja: tufos pendurados da faixa, deixando as sobrancelhas aparecerem entre eles
  [[-3.6, 10], [-1.3, -8], [1.1, 9], [3.4, -10]].forEach(([x, rz], i) => {
    cubo(m, { nome: 'franja_' + i, grupo: 'cabeca', de: [x - 0.9, 28.0 + (i % 2) * 0.5, -4.9], ate: [x + 0.9, 29.9, -4.0], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [0, 0, rz], origem: [x, 29.9, -4.4] });
  });
  // tufos espetados: topo
  const tufosTopo = [
    [-3.4, 32.6, -2.6, [-22, 0, 40]], [-1.2, 32.9, -3.2, [-32, 0, 14]], [1.2, 33.0, -2.4, [-30, 0, -12]], [3.4, 32.6, -2.8, [-20, 0, -42]],
    [-3.0, 32.7, 0.6, [6, 0, 36]], [-0.4, 33.0, 0.2, [4, 0, 6]], [2.2, 33.0, 1.0, [8, 0, -22]], [4.0, 32.4, 1.4, [4, 0, -48]],
    [-2.0, 32.4, 3.2, [38, 0, 24]], [0.6, 32.6, 3.4, [34, 0, -6]], [2.8, 32.2, 3.2, [40, 0, -30]],
  ];
  tufosTopo.forEach(([x, y, z, rot], i) => {
    cubo(m, { nome: 'tufo_topo_' + i, grupo: 'cabeca', de: [x - 0.9, y - 0.6, z - 0.9], ate: [x + 0.9, y + 2.5, z + 0.9], cor: CABELO, pintar: i % 2 ? pintaTufoClaro : pintaTufo, rot, origem: [x, y, z] });
  });
  // tufos laterais (saem pros lados) e traseiros (saem pra trás)
  const tufoLado = (nome, y, z, rz) => { const c = { nome, grupo: 'cabeca', de: [3.8, y - 0.9, z - 0.9], ate: [6.6, y + 0.9, z + 0.9], cor: CABELO, pintar: (p, f) => pintaTufo(p, f === 'east' ? 'up' : f === 'west' ? 'down' : f), rot: [0, 0, rz], origem: [4.2, y, z] }; cubo(m, c); cubo(m, espelhar(c, nome + '_esq')); };
  tufoLado('tufo_lado_a', 31.4, -2.4, 22); tufoLado('tufo_lado_b', 30.4, 1.2, -8); tufoLado('tufo_lado_c', 28.2, 3.4, 6); tufoLado('tufo_lado_d', 29.0, -0.8, 30);
  [[-2.8, 30.6, 6, [-22, 0, 10]], [0.4, 31.4, 5.6, [-30, 0, -4]], [3.0, 29.6, 5.8, [-18, 0, -16]], [-0.8, 27.6, 5.8, [-40, 0, 6]]].forEach(([x, y, z, rot], i) => {
    cubo(m, { nome: 'tufo_tras_' + i, grupo: 'cabeca', de: [x - 0.9, y - 0.9, z - 1], ate: [x + 0.9, y + 0.9, z + 2.4], cor: CABELO, pintar: (p, f) => pintaTufo(p, f === 'south' ? 'up' : f === 'north' ? 'down' : f), rot, origem: [x, y, z] });
  });
  // faixa de cabeça vermelha: anel em quatro cubos, Poké Bola na frente, pontas soltas atrás
  const pintaFaixa = (p) => { p.ret(0, Math.round(p.h / 2), p.w, 1, mult(VERMELHO, 0.8)); };
  cubo(m, { nome: 'faixa_frente', grupo: 'cabeca', de: [-5.0, 29.9, -5.2], ate: [5.0, 31.6, -4.3], cor: VERMELHO, faces: { north: { pintar: (p) => { pintaFaixa(p); p.pokebola(Math.round(p.w / 2), Math.round(p.h / 2), 2); } } } });
  const faixaLado = { nome: 'faixa_lado_dir', grupo: 'cabeca', de: [4.3, 29.9, -5.2], ate: [5.1, 31.6, 5.2], cor: VERMELHO, faces: { east: { pintar: pintaFaixa } } };
  cubo(m, faixaLado); cubo(m, espelhar(faixaLado, 'faixa_lado_esq'));
  cubo(m, { nome: 'faixa_tras', grupo: 'cabeca', de: [-5.0, 29.9, 4.3], ate: [5.0, 31.6, 5.2], cor: VERMELHO, faces: { south: { pintar: pintaFaixa } } });
  cubo(m, { nome: 'faixa_no', grupo: 'cabeca', de: [-1.6, 29.2, 5.0], ate: [0.4, 31.4, 6.4], cor: mult(VERMELHO, 0.85) });
  cubo(m, { nome: 'faixa_ponta_a', grupo: 'cabeca', de: [-2.2, 24.6, 5.3], ate: [-1.0, 29.6, 6.3], cor: VERMELHO, rot: [-18, 0, 14], origem: [-1.6, 29.6, 5.8], faces: { south: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, mult(VERMELHO, 0.7)); } } } });
  cubo(m, { nome: 'faixa_ponta_b', grupo: 'cabeca', de: [-0.9, 25.2, 5.3], ate: [0.3, 29.6, 6.3], cor: VERMELHO_VIVO, rot: [-12, 0, -8], origem: [-0.3, 29.6, 5.8], faces: { south: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, mult(VERMELHO, 0.7)); } } } });

  // ---- tronco: jaqueta escura, painéis laranja, Poké Bola no peito, capuz branco atrás
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: PRETO,
    faces: {
      north: { pintar: (p) => { p.pokebola(8, 8, 3); p.ret(7, 14, 2, 4, CINZA); p.ret(0, 0, 16, 1, mult(PRETO, 0.6)); } },
      south: { pintar: (p) => { p.ret(7, 2, 2, p.h - 2, BRANCO_SOMBRA); p.ret(0, 0, p.w, 1, mult(PRETO, 0.7)); } },
      east: { pintar: (p) => { p.ret(0, 2, 1, p.h - 2, LARANJA); } }, west: { pintar: (p) => { p.ret(p.w - 1, 2, 1, p.h - 2, LARANJA); } },
      up: { pintar: (p) => { p.ret(1, 1, 2, p.h - 2, CINZA); p.ret(p.w - 3, 1, 2, p.h - 2, CINZA); } },
    } });
  const painel = { nome: 'jaqueta_dir', grupo: 'corpo', de: [1.7, 12.9, -3.1], ate: [4.4, 24, -2], cor: LARANJA,
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, 1, p.h, BRANCO); p.ret(1, 0, p.w - 1, 2, mult(LARANJA, 0.8)); p.ret(1, p.h - 6, p.w - 1, 6, AMARELO); p.ret(1, p.h - 6, p.w - 1, 1, mult(LARANJA, 0.75)); costura(p, 1, 3, 1, p.h - 7, mult(LARANJA, 0.7)); } },
      west: { pintar: (p) => { p.preencher(BRANCO); } }, east: { pintar: (p) => { p.preencher(mult(LARANJA, 0.85)); } },
    } };
  cubo(m, painel); cubo(m, espelhar(painel, 'jaqueta_esq'));
  cubo(m, { nome: 'gola', grupo: 'corpo', de: [-4.5, 23.3, -2.5], ate: [4.5, 24.9, 1.8], cor: BRANCO, ocultar: ['down'], faces: { north: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); } } } });
  cubo(m, { nome: 'capuz', grupo: 'corpo', de: [-4.7, 21.4, 1.6], ate: [4.7, 25.4, 4.8], cor: BRANCO, pintar: (p, f) => { if (f === 'up') { p.ret(1, 1, p.w - 2, 2, BRANCO_SOMBRA); } else if (f === 'south') { p.ret(0, Math.round(p.h / 2), p.w, 1, BRANCO_SOMBRA); costura(p, 2, 1, p.w - 3, 1, BRANCO_SOMBRA); } } });
  // bermuda cargo castanha com cinto e fivela
  cubo(m, { nome: 'bermuda', grupo: 'corpo', de: [-4.4, 8.8, -2.4], ate: [4.4, 14, 2.4], cor: CASTANHO, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, PRETO); fivela(p, Math.round(p.w / 2), 1, AMARELO); p.ret(Math.round(p.w / 2) - 1, 2, 1, p.h - 2, CASTANHO_ESCURO); p.ret(2, 4, 2, 1, AMARELO); p.ret(p.w - 4, 4, 2, 1, AMARELO); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 2, PRETO); p.ret(Math.round(p.w / 2) - 1, 2, 1, p.h - 2, CASTANHO_ESCURO); p.ret(2, 3, 4, 3, CASTANHO_ESCURO); p.ret(p.w - 6, 3, 4, 3, CASTANHO_ESCURO); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 2, PRETO); } }, west: { pintar: (p) => { p.ret(0, 0, p.w, 2, PRETO); } },
    } });
  // mochila multi-bolsos: corpo cinza-escuro, tampa vermelha com Poké Bola, bolso frontal, bolsos laterais
  cubo(m, { nome: 'mochila', grupo: 'corpo', de: [-3.2, 13, 2], ate: [3.2, 21.6, 5.2], cor: CINZA_MOCHILA, faces: { south: { pintar: (p) => { p.ret(1, 1, p.w - 2, p.h - 2, mult(CINZA_MOCHILA, 1.1)); p.ret(2, 10, 2, 2, VERMELHO); p.ret(p.w - 4, 10, 2, 2, VERMELHO); } } } });
  cubo(m, { nome: 'mochila_tampa', grupo: 'corpo', de: [-3.4, 18.4, 2], ate: [3.4, 21.9, 5.6], cor: VERMELHO, faces: { south: { pintar: (p) => { p.pokebola(Math.round(p.w / 2), Math.round(p.h / 2), 2); } }, up: { pintar: (p) => { p.ret(0, 0, p.w, 1, mult(VERMELHO, 0.75)); } } } });
  cubo(m, { nome: 'mochila_bolso', grupo: 'corpo', de: [-2.2, 13.5, 5.2], ate: [2.2, 17.4, 6.1], cor: CINZA_MOCHILA, faces: { south: { pintar: (p) => { p.ret(0, 0, p.w, 2, VERMELHO); p.ret(Math.round(p.w / 2) - 1, 2, 2, 1, AMARELO); } } } });
  cubo(m, { nome: 'mochila_cilindro', grupo: 'corpo', de: [3.2, 14, 2.3], ate: [5.3, 19.6, 4.7], cor: VERMELHO, pintar: (p, f) => { if (f !== 'up' && f !== 'down') { p.ret(0, 1, p.w, 1, PRETO); p.ret(0, p.h - 2, p.w, 1, PRETO); } } });
  cubo(m, { nome: 'mochila_bolso_esq', grupo: 'corpo', de: [-5.1, 14.4, 2.3], ate: [-3.2, 18.6, 4.7], cor: CINZA_MOCHILA, faces: { west: { pintar: (p) => { p.ret(0, 0, p.w, 2, VERMELHO); p.ret(Math.round(p.w / 2) - 1, 2, 2, 1, AMARELO); } } } });

  // ---- braços: manga escura curta com punho claro, antebraço de pele, luva preta com placa vermelha
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 19.2, 2], cor: PELE,
    pintar: (p, face) => {
      if (face === 'up') return;
      if (face === 'down') { p.preencher(PELE); return; }
      p.ret(0, p.h - 6, p.w, 6, PRETO); p.ret(0, p.h - 6, p.w, 1, CINZA); p.ret(0, p.h - 1, p.w, 1, PELE);
      if (face === 'east' || face === 'north') { p.ret(1, p.h - 5, p.w - 2, 2, VERMELHO); }
    } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.7, 18.6, -2.3], ate: [8.3, 24.2, 2.3], cor: PRETO, ocultar: ['up'],
    pintar: (p, face) => { if (face !== 'down') { p.ret(0, p.h - 2, p.w, 2, BRANCO_SOMBRA); p.ret(0, 0, p.w, 1, CINZA); if (face === 'east') { p.ret(1, 2, p.w - 2, 2, LARANJA); } } } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));

  // ---- pernas: bermuda até o joelho com bolsos cargo salientes, perna de fora curta, botas de treino
  const coxa = { nome: 'coxa_dir', grupo: 'perna_dir', de: [0, 5.2, -2], ate: [4, 12.2, 2], cor: CASTANHO, ocultar: ['up'], faces: { north: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, CASTANHO_ESCURO); } }, south: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, CASTANHO_ESCURO); } } } };
  cubo(m, coxa); cubo(m, espelhar(coxa, 'coxa_esq', 'perna_esq'));
  const bolso = { nome: 'bolso_dir', grupo: 'perna_dir', de: [4, 5.8, -1.7], ate: [5.4, 10.4, 1.9], cor: CASTANHO, faces: { east: { pintar: (p) => { p.ret(0, 0, p.w, 2, CASTANHO_ESCURO); p.ret(Math.round(p.w / 2) - 1, 1, 2, 2, AMARELO); costura(p, 0, p.h - 1, p.w - 1, p.h - 1, CASTANHO_ESCURO); } } } };
  cubo(m, bolso); cubo(m, espelhar(bolso, 'bolso_esq', 'perna_esq'));
  const perna = { nome: 'perna_dir', grupo: 'perna_dir', de: [0.2, 3.4, -1.8], ate: [3.8, 5.4, 1.8], cor: PELE, ocultar: ['up'] };
  cubo(m, perna); cubo(m, espelhar(perna, 'perna_esq', 'perna_esq'));
  const bota = { nome: 'bota_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.8], ate: [4.3, 4.0, 2.3], cor: VERMELHO_VIVO, ocultar: ['down'],
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO); p.ret(1, 1, p.w - 2, 2, PRETO); p.ret(Math.round(p.w / 2) - 1, 3, 2, 1, AMARELO); } },
      up: { pintar: (p) => { p.ret(1, 0, p.w - 2, 3, PRETO); p.ret(2, 1, p.w - 4, 1, BRANCO); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO); p.ret(0, 2, 3, p.h - 3, PRETO); p.ret(p.w - 2, 1, 2, 2, AMARELO); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO); p.ret(p.w - 3, 2, 3, p.h - 3, PRETO); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO); p.ret(1, 1, p.w - 2, 1, PRETO); } },
    } };
  cubo(m, bota); cubo(m, espelhar(bota, 'bota_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.0], ate: [4.4, 1, 2.5], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#3a2416', sobrancelha: SOBRANCELHA, labio: '#7a3030', bochecha: null }, EXPRESSOES);
  // sobrancelhas grossas (3 texels): engrossa pra baixo o que a lib desenhou nas linhas 6–11
  EXPRESSOES.forEach((_, k) => {
    const p = new Pintor(rosto, 0, k * 32, 32, 32);
    const marcados = [];
    for (let y = 6; y < 12; y++) for (let x = 0; x < 32; x++) { const c = p.ler(x, y); if (c[0] === 0x2b && c[1] === 0x1a && c[2] === 0x10) marcados.push([x, y]); }
    for (const [x, y] of marcados) p.px(x, y + 1, SOBRANCELHA);
  });
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
