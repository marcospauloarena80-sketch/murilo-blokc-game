'use strict';
// Mineira — treinadora da gruta do Ginásio Pedra (rock_mineira). Paleta do JSON: pele #f1c27d,
// cabelo #3b2a1a, macacão ocre, calça marrom. Identidade: trança longa, lenço vermelho na cabeça,
// óculos de proteção âmbar na testa, macacão ocre com peitilho e alças sobre camisa xadrez,
// luvas de couro, picareta pequena no cinto e botas de mineira.
const { montarMolde } = require('../lib/molde');

const PELE = '#f1c27d';
const OCRE = '#d9a441';
const OCRE_ESCURO = '#a97a24';
const XADREZ = '#a33a2a';
const XADREZ_ESCURO = '#6e2218';
const LENCO = '#c0392b';
const COURO = '#7a5532';
const METAL = '#9aa0a8';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'brava', boca: 'sorriso_lado' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'sorriso_largo' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'determinada', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
  { nome: 'cansada', olhos: 'semicerrados', sobrancelhas: 'triste', boca: 'linha' },
];

const xadrez = (p) => { for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) if (x % 4 === 0 || y % 4 === 0) p.px(x, y, XADREZ_ESCURO); };

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'rock_mineira', semente: 71, passo: 28, pele: PELE, iris: '#3a2410', labio: '#a04a3a', bochecha: '#eaa080',
    cabelo: { cor: '#3b2a1a', escuro: '#26190e', claro: '#5a4430', estilo: 'tranca', presilha: LENCO },
    camisa: { cor: XADREZ, frente: (p) => { xadrez(p); p.ret(3, 5, 10, p.h - 5, OCRE); p.ret(3, 5, 10, 1, OCRE_ESCURO); p.ret(6, 8, 4, 3, OCRE_ESCURO); p.ret(3, 0, 2, 5, OCRE_ESCURO); p.ret(11, 0, 2, 5, OCRE_ESCURO); }, costas: (p) => { xadrez(p); p.ret(3, 0, 2, p.h, OCRE_ESCURO); p.ret(11, 0, 2, p.h, OCRE_ESCURO); p.ret(0, p.h - 4, p.w, 4, OCRE); }, lado: (p) => { xadrez(p); p.ret(0, p.h - 4, p.w, 4, OCRE); }, gola: XADREZ },
    manga: 'curta', corManga: XADREZ, luva: COURO, punho: OCRE_ESCURO,
    calca: { cor: OCRE, escura: OCRE_ESCURO, tipo: 'longa', detalhe: (p, f) => { if (f === 'north') { p.ret(1, 4, 3, 3, OCRE_ESCURO); p.ret(0, p.h - 3, p.w, 3, '#8a6a3a'); } } },
    cinto: '#4a3b2a', fivela: METAL,
    calcado: { tipo: 'bota', cor: '#5a4632', detalhe: '#3e3022', altura: 5.8 },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // lenço vermelho amarrado sobre o cabelo, nó atrás
      k.cubo({ nome: 'lenco', grupo: 'cabeca', de: [-4.7, 30.2, -4.7], ate: [4.7, 33.4, 4.7], cor: LENCO, ocultar: ['down'], escala: 3, pintar: (p, f) => { for (let x = 1; x < p.w; x += 4) for (let y = 1; y < p.h; y += 4) p.px(x, y, '#f2e0d0'); } });
      k.cubo({ nome: 'lenco_no', grupo: 'cabeca', de: [-1.2, 29.0, 4.6], ate: [1.2, 31.0, 5.8], cor: LENCO });
      // óculos de proteção âmbar sobre o lenço
      k.cubo({ nome: 'oculos_tira', grupo: 'cabeca', de: [-4.85, 31.0, -4.85], ate: [4.85, 31.8, 4.85], cor: '#2b2b2b', ocultar: ['up', 'down'] });
      const lente = { nome: 'oculos_lente_dir', grupo: 'cabeca', de: [0.6, 30.7, -5.6], ate: [3.4, 32.5, -4.8], cor: '#e8a43a', escala: 4, pintar: (p, f) => { if (f === 'north') { p.moldura(COURO); p.ret(p.w - 3, 1, 1, 2, '#fff0c0'); } else p.preencher(COURO); } };
      k.par(lente, 'oculos_lente_esq');
      // picareta pequena presa no cinto, do lado direito
      k.cubo({ nome: 'picareta_cabo', grupo: 'corpo', de: [4.3, 6.0, -0.5], ate: [5.1, 13.4, 0.5], cor: '#8a5a32' });
      k.cubo({ nome: 'picareta_ponta', grupo: 'corpo', de: [4.1, 12.6, -3.4], ate: [5.3, 13.6, 3.4], cor: METAL, rot: [0, 0, 0], pintar: (p, f) => { if (f === 'east' || f === 'west') { p.ret(0, 0, 2, p.h, '#6a7078'); p.ret(p.w - 2, 0, 2, p.h, '#6a7078'); } } });
    },
  }),
};
