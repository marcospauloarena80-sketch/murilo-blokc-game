'use strict';
// Mariana — Guardiã da Arena de Gota (guardiao_gota). Paleta do NpcDef: pele #e0ac69, cabelo
// castanho-escuro, camisa azul, calça cinza-azulada. Identidade: cabelo longo, tiara com gota,
// blusa de marinheira com gola branca e laço, saia cinza-azulada, galochas azuis.
const { montarMolde } = require('../lib/molde');

const PELE = '#e0ac69';
const AZUL = '#3366a6';
const AZUL_CLARO = '#7fc3e8';
const BRANCO = '#f2f2f0';
const SAIA = '#455a64';
const LACO = '#d9434f';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'serena', olhos: 'serenos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'sorriso_largo' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'determinada', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
];

const gota = (p, cx, cy) => { p.ret(cx, cy - 2, 1, 1, AZUL_CLARO); p.ret(cx - 1, cy - 1, 3, 1, AZUL_CLARO); p.ret(cx - 1, cy, 3, 2, AZUL_CLARO); p.ret(cx, cy, 1, 1, BRANCO); };

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'guardiao_gota', semente: 47, passo: 28, pele: PELE, iris: '#1f4a7a', labio: '#9a4a44', bochecha: '#e89c80',
    cabelo: { cor: '#2c1b10', escuro: '#1c1008', claro: '#4a3020', estilo: 'longo' },
    camisa: { cor: AZUL, frente: (p) => { for (let i = 0; i < 6; i++) p.ret(4 + i, i, 1, 1, BRANCO), p.ret(11 - i, i, 1, 1, BRANCO); p.ret(6, 6, 4, 2, LACO); p.ret(7, 8, 2, 3, LACO); gota(p, 8, 16); }, costas: (p) => { p.ret(0, 6, p.w, 1, BRANCO); } },
    manga: 'curta', corManga: AZUL, listraManga: BRANCO,
    calca: { cor: SAIA, tipo: 'saia', detalhe: (p, f) => { if (f !== 'up' && f !== 'down') for (let x = 2; x < p.w; x += 4) p.ret(x, 1, 1, p.h - 2, '#37474f'); } },
    cinto: '#2b3a44', fivela: AZUL_CLARO,
    calcado: { tipo: 'bota', cor: '#2b6cb0', detalhe: AZUL_CLARO, sola: '#1d3f6e', altura: 5.4 },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // tiara azul com gota de água saltada na frente
      k.cubo({ nome: 'tiara', grupo: 'cabeca', de: [-4.7, 31.0, -4.7], ate: [4.7, 31.9, 1.2], cor: AZUL, ocultar: ['down'] });
      k.cubo({ nome: 'tiara_gota', grupo: 'cabeca', de: [-1.0, 31.2, -5.3], ate: [1.0, 33.6, -4.5], cor: AZUL_CLARO, escala: 4, pintar: (p, f) => { if (f === 'north') { p.ret(Math.round(p.w / 2) - 1, 0, 2, 2, BRANCO); p.ret(0, 0, 1, 3, AZUL); p.ret(p.w - 1, 0, 1, 3, AZUL); } } });
      // gola de marinheira: aba branca sobre as costas, com duas listras azuis
      k.cubo({ nome: 'gola_marinheira', grupo: 'corpo', de: [-4.2, 19.0, 2.0], ate: [4.2, 24.6, 2.7], cor: BRANCO, pintar: (p, f) => { if (f === 'south') { p.ret(1, 1, p.w - 2, 1, AZUL); p.ret(1, 3, p.w - 2, 1, AZUL); } } });
    },
  }),
};
