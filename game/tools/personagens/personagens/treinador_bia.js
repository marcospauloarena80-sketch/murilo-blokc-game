'use strict';
// Bia — treinadora de mundo (treinador_bia). Paleta do NpcDef: pele #8c6145, cabelo roxo,
// jaqueta amarela, saia azul. Identidade: marias-chiquinhas roxas com presilhas amarelas,
// jaqueta amarela com Poké Bola, saia jeans, meias listradas, bolsa a tiracolo roxa, tênis roxo.
const { montarMolde } = require('../lib/molde');

const PELE = '#8c6145';
const AMARELO = '#d9bf33';
const AMARELO_ESCURO = '#a88f1a';
const ROXO = '#73268c';
const ROXO_CLARO = '#a050c0';
const AZUL = '#334080';
const BRANCO = '#f4f2f0';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'animada', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'determinada', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
];

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'treinador_bia', semente: 67, passo: 34, pele: PELE, iris: '#3a1a40', labio: '#6a2a2a', bochecha: '#b07058',
    cabelo: { cor: ROXO, escuro: '#4e1862', claro: ROXO_CLARO, estilo: 'chiquinhas', presilha: AMARELO },
    camisa: { cor: AMARELO, frente: (p) => { p.ret(7, 2, 2, p.h - 2, AMARELO_ESCURO); p.pokebola(4, 8, 2); }, costas: (p) => { p.pokebola(8, 7, 3); }, gola: BRANCO },
    manga: 'longa', punho: ROXO, listraManga: ROXO,
    calca: { cor: AZUL, tipo: 'saia', meia: BRANCO, detalhe: (p, f) => { if (f === 'north') p.ret(Math.round(p.w / 2) - 1, 1, 1, p.h - 2, '#5566a8'); } },
    cinto: ROXO, fivela: AMARELO,
    calcado: { tipo: 'tenis', cor: ROXO, detalhe: BRANCO, sola: '#f4f4f4' },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // listras roxas nas meias
      const listra = { nome: 'meia_listra_dir', grupo: 'perna_dir', de: [0.1, 5.4, -1.9], ate: [3.9, 6.2, 1.9], cor: ROXO_CLARO, ocultar: ['up', 'down'] };
      k.par(listra, 'meia_listra_esq', 'perna_esq');
      // bolsa a tiracolo roxa: alça diagonal pintada no peito e bolsa no quadril esquerdo
      k.cubo({ nome: 'bolsa_alca', grupo: 'corpo', de: [-0.6, 12.4, -2.35], ate: [0.6, 25.0, -2.05], cor: ROXO, rot: [0, 0, -34], origem: [0, 18.5, -2.2] });
      k.cubo({ nome: 'bolsa', grupo: 'corpo', de: [-5.6, 10.4, -2.6], ate: [-3.4, 14.0, 1.6], cor: ROXO, pintar: (p, f) => { if (f === 'west') { p.ret(0, 0, p.w, 2, ROXO_CLARO); p.pokebola(Math.round(p.w / 2), Math.round(p.h / 2) + 1, 2); } } });
      // estrela amarela presa na franja
      k.cubo({ nome: 'estrela', grupo: 'cabeca', de: [2.0, 30.4, -5.0], ate: [3.6, 32.0, -4.5], cor: AMARELO, escala: 4, pintar: (p, f) => { if (f === 'north') { p.ret(0, 0, 1, 1, ROXO); p.ret(p.w - 1, 0, 1, 1, ROXO); p.ret(0, p.h - 1, 1, 1, ROXO); p.ret(p.w - 1, p.h - 1, 1, 1, ROXO); } } });
    },
  }),
};
