'use strict';
// Tico — treinador de mundo (treinador_tico). Paleta do NpcDef: pele #d1996b, cabelo preto,
// camiseta verde, bermuda marrom. Identidade: garoto com boné verde virado para trás, camiseta
// com folha, bermuda cargo, mochila laranja pequena, tênis verde e branco, curativo no joelho.
const { montarMolde } = require('../lib/molde');

const PELE = '#d1996b';
const VERDE = '#4f9e45';
const VERDE_ESCURO = '#2f6a2a';
const BRANCO = '#f2f0ea';
const MARROM = '#73522f';
const LARANJA = '#e8862a';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'animado', olhos: 'abertos', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'sorriso_largo' },
  { nome: 'determinado', olhos: 'bravos', sobrancelhas: 'brava', boca: 'sorriso_dentes' },
];

const folha = (p, cx, cy) => { p.ret(cx - 1, cy - 3, 2, 1, BRANCO); p.ret(cx - 2, cy - 2, 4, 3, BRANCO); p.ret(cx - 1, cy + 1, 2, 1, BRANCO); p.ret(cx, cy - 2, 1, 4, VERDE_ESCURO); };

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'treinador_tico', semente: 61, passo: 36, pele: PELE, iris: '#2a1a10', labio: '#8a4a3a', bochecha: '#e8a080',
    cabelo: { cor: '#1a1a1f', claro: '#3a3a44', estilo: 'curto' },
    camisa: { cor: VERDE, frente: (p) => { folha(p, 8, 10); }, costas: (p) => { p.ret(5, 3, 6, 1, VERDE_ESCURO); } },
    manga: 'curta', listraManga: BRANCO,
    calca: { cor: MARROM, tipo: 'bermuda' },
    cinto: '#3a2a1a', fivela: '#c9ccd2',
    calcado: { tipo: 'tenis', cor: VERDE, detalhe: BRANCO, sola: '#f4f4f4' },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // boné verde virado para trás: copa sobre o cabelo e aba na nuca
      k.cubo({ nome: 'bone_copa', grupo: 'cabeca', de: [-4.7, 31.0, -4.7], ate: [4.7, 33.4, 4.7], cor: VERDE, ocultar: ['down'], escala: 4,
        faces: { north: { pintar: (p) => { p.ret(0, p.h - 2, p.w, 2, VERDE_ESCURO); } }, south: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 3, p.h - 5, 6, 3, BRANCO); } }, up: { pintar: (p) => { p.ret(Math.round(p.w / 2) - 1, Math.round(p.h / 2) - 1, 2, 2, VERDE_ESCURO); } } } });
      k.cubo({ nome: 'bone_aba', grupo: 'cabeca', de: [-4.2, 31.0, 4.6], ate: [4.2, 31.8, 8.8], cor: VERDE_ESCURO, rot: [10, 0, 0], origem: [0, 31.4, 4.6] });
      // mochila laranja pequena com bolso e alças
      k.cubo({ nome: 'mochila', grupo: 'corpo', de: [-3.0, 14.0, 2.0], ate: [3.0, 21.0, 4.6], cor: LARANJA, pintar: (p, f) => { if (f === 'south') { p.ret(1, Math.round(p.h / 2), p.w - 2, Math.round(p.h / 2) - 1, '#c86a1a'); p.ret(Math.round(p.w / 2) - 1, Math.round(p.h / 2) + 1, 2, 1, BRANCO); } } });
      const alca = { nome: 'alca_dir', grupo: 'corpo', de: [1.6, 14.0, -2.4], ate: [2.8, 24.2, -2.0], cor: '#c86a1a' };
      k.par(alca, 'alca_esq');
      // curativo no joelho direito
      k.cubo({ nome: 'curativo', grupo: 'perna_dir', de: [1.0, 5.8, -1.95], ate: [3.0, 6.8, -1.75], cor: '#f0d8b0', ruido: 0 });
    },
  }),
};
