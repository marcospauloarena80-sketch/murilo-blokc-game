'use strict';
// Helena — treinadora do Ginásio Normal (4ª etapa). Prancha: docs/qa/treinadores/referencias/prancha_helena.webp
const { criar, cubo, espelhar } = require('../lib/modelo');
const { grupos, animacoes } = require('../lib/esqueleto');
const { gerarRosto } = require('../lib/rosto');
const { mult } = require('../lib/atlas');
const { cabelo, fivela, trico, costura } = require('../lib/pinturas');

const PELE = '#efc9a0';
const CABELO = '#e9c77a';
const CABELO_CLARO = '#f3dc9c';
const CABELO_ESCURO = '#c9a152';
const ROXO = '#5e2a84';
const ROXO_VIVO = '#7b3fb5';
const ROXO_ESCURO = '#4a1e6b';
const CACHECOL = '#6f35a3';
const BRANCO = '#f1e9e4';
const BRANCO_SOMBRA = '#dcd2cf';
const PRETO = '#2b2328';
const CINZA = '#3a3038';
const OURO = '#e8c24a';
const SOLA = '#f6f2f2';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'seria', olhos: 'bravos', sobrancelhas: 'brava', boca: 'o', bochechas: false },
  { nome: 'determinada', olhos: 'bravos', sobrancelhas: 'brava', boca: 'sorriso_largo' },
];

// ondas: zigue-zague de sombra e brilho por cima dos fios da lib (cabelo ondulado da prancha)
function ondas(p) {
  for (let x = 0; x < p.w; x++) {
    const desloca = (x % 4) * 2;
    for (let y = 0; y < p.h; y++) {
      const f = (y + desloca) % 8;
      if (f === 0 || f === 1) p.px(x, y, CABELO_ESCURO);
      else if (f === 4) p.px(x, y, CABELO_CLARO);
    }
  }
}
const pintaCabelo = (o = {}) => (p) => { cabelo(p, CABELO, { escuro: CABELO_ESCURO, claro: CABELO_CLARO, ...o }); ondas(p); if (o.pontas) p.ret(0, p.h - 2, p.w, 2, o.pontas); };
const pintaTrico = (p) => trico(p, ROXO);
// alça da bolsa: diagonal do ombro direito (+X) ao quadril esquerdo (−X)
const alcaFrente = (p) => { for (let i = 0; i < 2; i++) costuraCheia(p, 2 + i, 0, 13 + i, p.h - 1, ROXO_ESCURO); };
const alcaCostas = (p) => { for (let i = 0; i < 2; i++) costuraCheia(p, 13 - i, 0, 2 - i, p.h - 1, ROXO_ESCURO); };
function costuraCheia(p, x0, y0, x1, y1, c) {
  const dx = x1 - x0, dy = y1 - y0, n = Math.max(Math.abs(dx), Math.abs(dy));
  for (let i = 0; i <= n; i++) p.px(Math.round(x0 + dx * i / n), Math.round(y0 + dy * i / n), c);
}

function montar() {
  const m = criar('helena', { semente: 5 });
  grupos(m);
  animacoes(m, { passo: 30 });

  // ---- cabeça
  cubo(m, { nome: 'cabeca', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, 4], cor: PELE, ocultar: ['north'],
    faces: { up: { cor: CABELO }, south: { cor: CABELO, pintar: pintaCabelo() }, east: { cor: PELE, pintar: (p) => { p.ret(0, 0, p.w, 6, CABELO); } }, west: { cor: PELE, pintar: (p) => { p.ret(0, 0, p.w, 6, CABELO); } } } });
  cubo(m, { nome: 'rosto', grupo: 'cabeca', de: [-4, 24, -4], ate: [4, 32, -3], rosto: true });
  // franja repartida saindo de baixo do gorro
  const franjaDir = { nome: 'franja_dir', grupo: 'cabeca', de: [0.8, 28.0, -4.7], ate: [4.6, 30.6, -3.6], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_CLARO }), rot: [0, 0, -6], origem: [4.6, 30.6, -4] };
  cubo(m, franjaDir); cubo(m, espelhar(franjaDir, 'franja_esq'));
  cubo(m, { nome: 'franja_meio', grupo: 'cabeca', de: [-1.2, 29.6, -4.7], ate: [1.2, 30.6, -3.7], cor: CABELO, pintar: pintaCabelo() });
  // laterais onduladas (cobrem as orelhas), mechas à frente e atrás dos ombros, massa das costas
  const latAlta = { nome: 'lateral_dir_alta', grupo: 'cabeca', de: [4, 21, -3.4], ate: [6.7, 31, 4.8], cor: CABELO, pintar: pintaCabelo() };
  cubo(m, latAlta); cubo(m, espelhar(latAlta, 'lateral_esq_alta'));
  const mechaFrente = { nome: 'mecha_dir_frente', grupo: 'cabeca', de: [3.4, 13, -4.9], ate: [6.4, 21.5, -2.6], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_ESCURO, fase: 1 }), rot: [0, 0, -8], origem: [4.9, 21.5, -3.7] };
  cubo(m, mechaFrente); cubo(m, espelhar(mechaFrente, 'mecha_esq_frente'));
  const ondaFrente = { nome: 'onda_dir_frente', grupo: 'cabeca', de: [5.2, 16, -4.6], ate: [7.2, 20, -2.9], cor: CABELO, pintar: pintaCabelo({ fase: 2 }), rot: [0, 0, -14], origem: [6.2, 20, -3.7] };
  cubo(m, ondaFrente); cubo(m, espelhar(ondaFrente, 'onda_esq_frente'));
  const mechaTras = { nome: 'mecha_dir_tras', grupo: 'cabeca', de: [3.2, 12.5, 2.4], ate: [5.8, 21.5, 4.9], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_ESCURO, fase: 2 }), rot: [0, 0, -9], origem: [4.5, 21.5, 3.6] };
  cubo(m, mechaTras); cubo(m, espelhar(mechaTras, 'mecha_esq_tras'));
  const cacho = { nome: 'cacho_dir', grupo: 'cabeca', de: [2.6, 10.4, -4.5], ate: [4.8, 13.4, -2.7], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_ESCURO }), rot: [0, 0, 14], origem: [3.7, 13.4, -3.6] };
  cubo(m, cacho); cubo(m, espelhar(cacho, 'cacho_esq'));
  cubo(m, { nome: 'costas_topo', grupo: 'cabeca', de: [-5.2, 14, 4], ate: [5.2, 31, 7.8], cor: CABELO, pintar: pintaCabelo({ fase: 2 }) });
  // volumes ondulados nas bordas da massa das costas
  const onda1 = { nome: 'onda_dir_1', grupo: 'cabeca', de: [4.8, 23, 3.8], ate: [6.6, 27.5, 7.4], cor: CABELO, pintar: pintaCabelo({ fase: 1 }), rot: [0, 0, -6], origem: [5.7, 27.5, 5.6] };
  cubo(m, onda1); cubo(m, espelhar(onda1, 'onda_esq_1'));
  const onda2 = { nome: 'onda_dir_2', grupo: 'cabeca', de: [4.6, 17, 4.6], ate: [6.4, 21.5, 8.2], cor: CABELO, pintar: pintaCabelo({ fase: 2 }), rot: [0, 0, 7], origem: [5.5, 21.5, 6.4] };
  cubo(m, onda2); cubo(m, espelhar(onda2, 'onda_esq_2'));
  const costasLado = { nome: 'costas_dir', grupo: 'cabeca', de: [1.8, 10.8, 4.2], ate: [4.6, 14.5, 7.1], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_ESCURO }), rot: [0, 0, -9], origem: [3.2, 14.5, 5.6] };
  cubo(m, costasLado); cubo(m, espelhar(costasLado, 'costas_esq'));
  cubo(m, { nome: 'costas_ponta', grupo: 'cabeca', de: [-2.2, 11.2, 4.6], ate: [2.2, 14.3, 7.5], cor: CABELO, pintar: pintaCabelo({ pontas: CABELO_ESCURO }), rot: [9, 0, 0], origem: [0, 14.3, 6] });
  // gorro de tricô: borda dobrada mais escura, copa alta com Poké Bola na frente
  cubo(m, { nome: 'gorro_borda', grupo: 'cabeca', de: [-5, 30.2, -5], ate: [5, 31.9, 5], cor: ROXO_ESCURO, ocultar: ['down'], pintar: (p, face) => { if (face !== 'up') trico(p, ROXO_ESCURO); } });
  cubo(m, { nome: 'gorro_copa', grupo: 'cabeca', de: [-4.9, 31.8, -4.9], ate: [4.9, 34.7, 4.9], cor: ROXO, ocultar: ['down'],
    pintar: (p, face) => { pintaTrico(p); if (face === 'north') p.pokebola(4, 3, 2); } });
  cubo(m, { nome: 'gorro_topo', grupo: 'cabeca', de: [-3.9, 34.5, -4.4], ate: [3.9, 35, 3.2], cor: ROXO, ocultar: ['down'], pintar: pintaTrico, rot: [5, 0, 0], origem: [0, 34.5, 0] });
  // cachecol: anel no pescoço e duas pontas caindo à esquerda (−X)
  cubo(m, { nome: 'cachecol', grupo: 'corpo', de: [-4.9, 22.2, -3.1], ate: [4.9, 24.7, 3.1], cor: CACHECOL, ocultar: ['up', 'down'], pintar: (p) => { for (let y = 1; y < p.h; y += 2) p.ret(0, y, p.w, 1, mult(CACHECOL, 0.85)); } });
  cubo(m, { nome: 'cachecol_ponta', grupo: 'corpo', de: [-3.7, 13.6, -4.5], ate: [-1.6, 22.6, -3.1], cor: CACHECOL, rot: [0, 0, -3], origem: [-2.6, 22.6, -3.8], pintar: (p, face) => { if (face === 'north' || face === 'south') { for (let y = 2; y < p.h; y += 3) p.ret(0, y, p.w, 1, mult(CACHECOL, 0.85)); p.ret(0, p.h - 2, p.w, 2, ROXO_ESCURO); } } });
  cubo(m, { nome: 'cachecol_ponta2', grupo: 'corpo', de: [-4.9, 16.4, -5.0], ate: [-3.1, 22.6, -4.3], cor: mult(CACHECOL, 0.92), rot: [0, 0, -9], origem: [-4, 22.6, -4.6], pintar: (p, face) => { if (face === 'north') { for (let y = 2; y < p.h; y += 3) p.ret(0, y, p.w, 1, mult(CACHECOL, 0.8)); p.ret(0, p.h - 2, p.w, 2, ROXO_ESCURO); } } });

  // ---- tronco: jaqueta branca aberta com bordas roxas, top escuro com Poké Bola, alça da bolsa
  cubo(m, { nome: 'tronco', grupo: 'corpo', de: [-4, 12, -2], ate: [4, 24, 2], cor: BRANCO,
    faces: {
      north: { cor: PRETO, pintar: (p) => { p.pokebola(8, 7, 3); p.ret(0, 0, 16, 1, mult(PRETO, 0.7)); alcaFrente(p); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 1, BRANCO_SOMBRA); p.ret(0, p.h - 2, p.w, 2, ROXO); alcaCostas(p); } },
      east: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, ROXO); } }, west: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, ROXO); } },
      up: { pintar: (p) => { p.ret(0, 0, 3, p.h, ROXO); p.ret(p.w - 3, 0, 3, p.h, ROXO); } },
    } });
  const painel = { nome: 'jaqueta_dir', grupo: 'corpo', de: [1.5, 13.2, -3.1], ate: [4.4, 24, -2], cor: BRANCO,
    faces: { north: { pintar: (p) => { p.ret(0, 0, 1, p.h, ROXO); p.ret(0, p.h - 3, p.w, 3, ROXO); p.ret(2, 9, 2, 1, BRANCO_SOMBRA); } }, west: { pintar: (p) => { p.preencher(ROXO); } }, east: { pintar: (p) => { p.ret(0, p.h - 3, p.w, 3, ROXO); } } } };
  cubo(m, painel); cubo(m, espelhar(painel, 'jaqueta_esq'));
  // saia plissada preta com pregas roxas e cinto com fivela dourada
  const pregas = (p) => { const meio = Math.round(p.h / 2); for (let x = 1; x < p.w; x += 3) { p.ret(x, meio, 1, p.h - meio, ROXO_VIVO); p.ret(x + 1, 3, 1, p.h - 3, mult(PRETO, 0.7)); } p.ret(0, 0, p.w, 3, CINZA); p.ret(0, p.h - 1, p.w, 1, ROXO); };
  cubo(m, { nome: 'saia', grupo: 'corpo', de: [-4.8, 9.2, -2.8], ate: [4.8, 13.6, 2.8], cor: PRETO, ocultar: ['up'],
    faces: {
      north: { pintar: (p) => { pregas(p); fivela(p, Math.round(p.w / 2), 1, OURO); } },
      south: { pintar: pregas }, east: { pintar: pregas }, west: { pintar: pregas },
      down: { pintar: (p) => { p.preencher(mult(PRETO, 0.8)); } },
    } });
  // bolsa lateral roxa no quadril esquerdo (−X) com Poké Bola e aba
  cubo(m, { nome: 'bolsa', grupo: 'corpo', de: [-6.9, 9.8, -1.8], ate: [-4.6, 13.4, 1.9], cor: ROXO,
    faces: {
      west: { pintar: (p) => { p.ret(0, 0, p.w, 2, ROXO_ESCURO); p.pokebola(Math.round(p.w / 2), Math.round(p.h / 2) + 1, 2); } },
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, ROXO_ESCURO); p.ret(1, 3, 1, 1, OURO); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 2, ROXO_ESCURO); } },
      up: { cor: ROXO_ESCURO },
    } });

  // ---- braços: manga roxa curta com punho claro, antebraço de pele, luva preta com faixa roxa
  const braco = { nome: 'braco_dir', grupo: 'braco_dir', de: [4, 12, -2], ate: [8, 19.2, 2], cor: PELE,
    pintar: (p, face) => {
      if (face === 'up' || face === 'down') { if (face === 'down') p.preencher(PELE); return; }
      p.ret(0, p.h - 6, p.w, 6, PRETO); p.ret(0, p.h - 6, p.w, 1, ROXO_VIVO); p.ret(0, p.h - 1, p.w, 1, PELE);
      if (face === 'north') p.ret(1, p.h - 4, 1, 2, mult(PRETO, 1.5));
    } };
  cubo(m, braco); cubo(m, espelhar(braco, 'braco_esq', 'braco_esq'));
  const manga = { nome: 'manga_dir', grupo: 'braco_dir', de: [3.7, 18.6, -2.3], ate: [8.3, 24.2, 2.3], cor: BRANCO, ocultar: ['up'],
    pintar: (p, face) => { if (face !== 'down') { p.ret(0, 0, p.w, 4, ROXO); p.ret(0, p.h - 2, p.w, 2, ROXO); p.ret(0, 4, p.w, 1, BRANCO_SOMBRA); } else p.preencher(ROXO); } };
  cubo(m, manga); cubo(m, espelhar(manga, 'manga_esq', 'braco_esq'));

  // ---- pernas: coxa de pele sob a saia, meias pretas, botas roxas com faixa branca e detalhe dourado
  const coxa = { nome: 'coxa_dir', grupo: 'perna_dir', de: [0, 7, -2], ate: [4, 12.2, 2], cor: PELE, ocultar: ['up'] };
  cubo(m, coxa); cubo(m, espelhar(coxa, 'coxa_esq', 'perna_esq'));
  const meia = { nome: 'meia_dir', grupo: 'perna_dir', de: [0.1, 3.2, -1.9], ate: [3.9, 7.3, 1.9], cor: PRETO, ocultar: ['up'], pintar: (p, face) => { if (face !== 'down') p.ret(0, 0, p.w, 1, mult(PRETO, 0.7)); } };
  cubo(m, meia); cubo(m, espelhar(meia, 'meia_esq', 'perna_esq'));
  const bota = { nome: 'bota_dir', grupo: 'perna_dir', de: [-0.3, 0.9, -2.9], ate: [4.3, 3.6, 2.3], cor: ROXO, ocultar: ['down'],
    faces: {
      north: { pintar: (p) => { p.ret(0, 0, p.w, 2, BRANCO); p.ret(0, p.h - 2, p.w, 2, BRANCO_SOMBRA); } },
      up: { pintar: (p) => { p.ret(1, 0, p.w - 2, 3, BRANCO); } },
      east: { pintar: (p) => { p.ret(0, 0, p.w, 2, BRANCO); p.ret(p.w - 4, 3, 2, 2, OURO); p.ret(0, p.h - 1, p.w, 1, BRANCO_SOMBRA); } },
      west: { pintar: (p) => { p.ret(0, 0, p.w, 2, BRANCO); p.ret(2, 3, 2, 2, OURO); p.ret(0, p.h - 1, p.w, 1, BRANCO_SOMBRA); } },
      south: { pintar: (p) => { p.ret(0, 0, p.w, 2, BRANCO); } },
    } };
  cubo(m, bota); cubo(m, espelhar(bota, 'bota_esq', 'perna_esq'));
  const sola = { nome: 'sola_dir', grupo: 'perna_dir', de: [-0.4, 0, -3.1], ate: [4.4, 1, 2.5], cor: SOLA, ruido: 0.01 };
  cubo(m, sola); cubo(m, espelhar(sola, 'sola_esq', 'perna_esq'));

  const rosto = gerarRosto({ pele: PELE, iris: '#7a3fb0', sobrancelha: '#a8823c', labio: '#a04a5a', bochecha: '#f2b4bc' }, EXPRESSOES);
  return { modelo: m, rosto, expressoes: EXPRESSOES.map(e => e.nome) };
}
module.exports = { montar, EXPRESSOES };
