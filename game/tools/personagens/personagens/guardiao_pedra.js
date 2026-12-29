'use strict';
// Renato — Guardião da Arena de Pedra (guardiao_pedra, vilarejo). Paleta do NpcDef: pele #8d5524,
// cabelo preto, camisa cinza-pedra, calça azul-escura. Identidade: barba curta, ombreiras de pedra
// rachada, braçadeiras de couro com rebites, cinto largo com fivela de pedra e emblema no peito.
const { montarMolde } = require('../lib/molde');

const PELE = '#8d5524';
const PEDRA = '#8a857c';
const PEDRA_ESCURA = '#5e5a54';
const PEDRA_CLARA = '#b0aba2';
const CAMISA = '#54504a';
const COURO = '#6b4a2e';
const RAIO = '#3a3632';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'linha' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o' },
  { nome: 'determinado', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
  { nome: 'sereno', olhos: 'serenos', sobrancelhas: 'neutra', boca: 'sorriso' },
];

const rachar = (p) => { p.ret(1, 1, 1, Math.max(1, p.h - 3), PEDRA_ESCURA); p.ret(2, Math.round(p.h / 2), Math.max(1, p.w - 4), 1, PEDRA_ESCURA); p.ret(p.w - 2, 1, 1, 2, PEDRA_CLARA); };
const emblemaPedra = (p, cx, cy) => { p.ret(cx - 2, cy - 1, 4, 3, PEDRA_CLARA); p.ret(cx - 1, cy - 2, 2, 5, PEDRA_CLARA); p.ret(cx - 1, cy, 2, 1, PEDRA_ESCURA); };

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'guardiao_pedra', semente: 41, passo: 28, pele: PELE, iris: '#1c120c', labio: '#5a2e1c', barba: '#1a1612',
    cabelo: { cor: '#1c1c1c', claro: '#3a3a3a', estilo: 'curto' },
    camisa: { cor: CAMISA, frente: (p) => { emblemaPedra(p, 8, 9); p.ret(0, p.h - 3, p.w, 1, RAIO); }, costas: (p) => { emblemaPedra(p, 8, 7); } },
    manga: 'curta', luva: COURO, punho: PEDRA,
    calca: { cor: '#2c3e50', tipo: 'longa' },
    cinto: COURO, fivela: PEDRA_CLARA,
    calcado: { tipo: 'bota', cor: '#5a4632', altura: 5.2 },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // ombreiras de pedra rachada (presas ao braço, acompanham o movimento)
      const ombreira = { nome: 'ombreira_dir', grupo: 'braco_dir', de: [3.4, 22.2, -2.8], ate: [8.8, 25.0, 2.8], cor: PEDRA, escala: 3, rot: [0, 0, -10], origem: [6, 23, 0], pintar: (p, f) => { if (f !== 'down') rachar(p); } };
      k.par(ombreira, 'ombreira_esq', 'braco_esq');
      const lasca = { nome: 'lasca_dir', grupo: 'braco_dir', de: [5.2, 24.6, -1.6], ate: [7.6, 25.8, 1.4], cor: PEDRA_CLARA, rot: [0, 0, -10], origem: [6, 23, 0] };
      k.par(lasca, 'lasca_esq', 'braco_esq');
      // braçadeiras de couro com rebites
      const bracadeira = { nome: 'bracadeira_dir', grupo: 'braco_dir', de: [3.8, 14.6, -2.2], ate: [8.2, 17.4, 2.2], cor: COURO, pintar: (p, f) => { if (f === 'up' || f === 'down') return; for (let x = 1; x < p.w - 1; x += 3) p.ret(x, 2, 1, 1, PEDRA_CLARA); } };
      k.par(bracadeira, 'bracadeira_esq', 'braco_esq');
      // pedra do cinto (fivela saltada)
      k.cubo({ nome: 'fivela_pedra', grupo: 'corpo', de: [-1.6, 11.0, -3.0], ate: [1.6, 13.2, -2.2], cor: PEDRA, pintar: (p, f) => { if (f === 'north') rachar(p); } });
    },
  }),
};
