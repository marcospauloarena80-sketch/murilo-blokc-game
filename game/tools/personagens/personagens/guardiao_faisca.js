'use strict';
// Diego — Guardião da Arena de Faísca (guardiao_faisca). Paleta do NpcDef: pele #c6862f, cabelo
// loiro, camisa amarela, calça azul-escura. Identidade: cabelo loiro espetado, óculos de proteção
// na testa, jaqueta amarela com raio preto, luvas pretas sem dedos, tênis preto e amarelo.
const { montarMolde } = require('../lib/molde');

const PELE = '#c6862f';
const AMARELO = '#d8b81f';
const AMARELO_CLARO = '#f4dc5a';
const PRETO = '#1d1d22';
const LENTE = '#5fd3e8';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'brava', boca: 'sorriso_lado' },
  { nome: 'animado', olhos: 'abertos', sobrancelhas: 'erguida', boca: 'sorriso_dentes' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'focado', olhos: 'bravos', sobrancelhas: 'brava', boca: 'linha' },
];

const raio = (p, x0) => { const pts = [[3, 0], [2, 1], [1, 2], [0, 3], [1, 3], [2, 3], [3, 3], [2, 4], [1, 5], [0, 6]]; for (const [x, y] of pts) p.ret(x0 + x * 2, 2 + y * 2, 2, 2, PRETO); };

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'guardiao_faisca', semente: 53, passo: 34, pele: PELE, iris: '#3a2a10', labio: '#7a3a20',
    cabelo: { cor: '#e8d44d', escuro: '#b8a030', claro: '#fff28a', estilo: 'espetado' },
    camisa: { cor: AMARELO, frente: (p) => { raio(p, 5); p.ret(0, p.h - 2, p.w, 2, PRETO); }, costas: (p) => { raio(p, 5); p.ret(0, p.h - 2, p.w, 2, PRETO); }, gola: PRETO },
    manga: 'longa', listraManga: PRETO, luva: PRETO, punho: AMARELO_CLARO,
    calca: { cor: '#34495e', tipo: 'longa' },
    cinto: PRETO, fivela: AMARELO_CLARO,
    calcado: { tipo: 'tenis', cor: PRETO, detalhe: AMARELO, sola: '#f2f2f2' },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // óculos de proteção erguidos na testa: tira preta em volta e duas lentes ciano saltadas
      k.cubo({ nome: 'oculos_tira', grupo: 'cabeca', de: [-4.6, 30.4, -4.6], ate: [4.6, 31.4, 4.6], cor: PRETO, ocultar: ['up', 'down'] });
      const lente = { nome: 'oculos_lente_dir', grupo: 'cabeca', de: [0.5, 30.1, -5.4], ate: [3.5, 32.1, -4.5], cor: LENTE, escala: 4, pintar: (p, f) => { if (f === 'north') { p.moldura(PRETO); p.ret(p.w - 4, 1, 2, 2, '#e8ffff'); } else p.preencher(PRETO); } };
      k.par(lente, 'oculos_lente_esq');
      k.cubo({ nome: 'oculos_ponte', grupo: 'cabeca', de: [-0.6, 30.7, -5.1], ate: [0.6, 31.4, -4.5], cor: PRETO });
    },
  }),
};
