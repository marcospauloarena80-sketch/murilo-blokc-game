'use strict';
// Guardião do Coração Dourado (guardiao_final). Paleta do NpcDef: pele #4a2c14, cabelo bege,
// túnica dourada, calça quase preta. Identidade: veterano de cabelo ralo e barba bege, túnica
// dourada de manga longa com coração no peito, manto vinho com barra dourada e cajado com coração.
const { montarMolde } = require('../lib/molde');

const PELE = '#4a2c14';
const OURO = '#c9a227';
const OURO_CLARO = '#f0d36a';
const OURO_ESCURO = '#8e7016';
const VINHO = '#7a1f2b';
const MADEIRA = '#6b4423';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'linha' },
  { nome: 'sereno', olhos: 'serenos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'brava', boca: 'sorriso_lado' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'serio', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
];

const coracao = (p, cx, cy, c) => { p.ret(cx - 3, cy, 2, 2, c); p.ret(cx + 1, cy, 2, 2, c); p.ret(cx - 3, cy + 1, 6, 2, c); p.ret(cx - 2, cy + 3, 4, 1, c); p.ret(cx - 1, cy + 4, 2, 1, c); };

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'guardiao_final', semente: 59, passo: 24, pele: PELE, iris: '#2a1a0c', labio: '#3a1e10', sobrancelha: '#e0cfa8', barba: '#d2b48c', contorno: '#120a06',
    cabelo: { cor: '#d2b48c', escuro: '#a88e6a', claro: '#efe0c0', estilo: 'ralo' },
    camisa: { cor: OURO, frente: (p) => { p.ret(7, 3, 2, p.h - 3, OURO_ESCURO); coracao(p, 8, 8, VINHO); p.ret(0, p.h - 3, p.w, 1, OURO_ESCURO); }, costas: (p) => { p.ret(0, p.h - 3, p.w, 1, OURO_ESCURO); }, gola: VINHO },
    manga: 'longa', punho: OURO_CLARO, listraManga: OURO_ESCURO,
    calca: { cor: '#1a1a1f', tipo: 'longa' },
    cinto: VINHO, fivela: OURO_CLARO,
    calcado: { tipo: 'bota', cor: '#4a3020', altura: 4.6 },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // ponta da barba bege sob o queixo (o resto da barba é pintado no rosto)
      k.cubo({ nome: 'barba', grupo: 'cabeca', de: [-2.8, 22.8, -4.4], ate: [2.8, 24.4, -3.0], cor: '#d2b48c', pintar: k.pintaCabelo({ fase: 1 }) });
      // manto vinho com barra dourada caindo dos ombros
      k.cubo({ nome: 'manto', grupo: 'corpo', de: [-4.8, 4.2, 2.1], ate: [4.8, 24.4, 3.0], cor: VINHO, escala: 2,
        pintar: (p, f) => { if (f === 'south') { p.ret(0, p.h - 2, p.w, 2, OURO); p.ret(0, 0, p.w, 1, OURO); coracao(p, Math.round(p.w / 2), 8, OURO); } } });
      const presilha = { nome: 'manto_presilha_dir', grupo: 'corpo', de: [3.0, 22.4, -2.7], ate: [4.6, 24.0, -2.0], cor: OURO_CLARO };
      k.par(presilha, 'manto_presilha_esq');
      // cajado na mão esquerda (a direita fica livre para o aceno), topo com coração dourado
      k.cubo({ nome: 'cajado', grupo: 'braco_esq', de: [-6.6, 1.0, -3.4], ate: [-5.4, 23.0, -2.2], cor: MADEIRA, pintar: (p, f) => { if (f !== 'up' && f !== 'down') for (let y = 4; y < p.h; y += 9) p.ret(0, y, p.w, 1, '#4a2e16'); } });
      k.cubo({ nome: 'cajado_topo', grupo: 'braco_esq', de: [-7.4, 23.0, -4.2], ate: [-4.6, 25.8, -1.4], cor: OURO, pintar: (p, f) => { if (f === 'north' || f === 'south') coracao(p, Math.round(p.w / 2), 1, VINHO); } });
    },
  }),
};
