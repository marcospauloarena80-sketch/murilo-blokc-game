'use strict';
// Flávia — Guardiã da Arena de Brasa (guardiao_brasa). Paleta do NpcDef: pele clara, cabelo ruivo,
// camisa laranja-brasa, calça preta. Identidade: rabo alto ruivo, faixa vermelha com chama na
// testa, jaqueta laranja aberta com barra em chamas sobre top preto, luvas sem dedos, botas pretas.
const { montarMolde } = require('../lib/molde');

const PELE = '#f1c27d';
const LARANJA = '#c4561f';
const LARANJA_ESCURA = '#8e3a14';
const AMARELO = '#f5c242';
const VERMELHO = '#c0282a';
const PRETO = '#1c1c1e';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'brava', boca: 'sorriso_lado' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'determinada', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
  { nome: 'animada', olhos: 'abertos', sobrancelhas: 'erguida', boca: 'sorriso_dentes' },
];

// chamas na barra: dentes alternados amarelo e vermelho subindo da borda de baixo
const chamas = (p) => { for (let x = 0; x < p.w; x++) { const h = 2 + ((x * 5) % 4); p.ret(x, p.h - h, 1, h, x % 2 ? VERMELHO : AMARELO); } };

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'guardiao_brasa', semente: 43, passo: 32, pele: PELE, iris: '#5a2a10', labio: '#a8423a', bochecha: '#eaa07a',
    cabelo: { cor: '#a0522d', escuro: '#7a3a1e', claro: '#c8703e', estilo: 'rabo', presilha: VERMELHO },
    camisa: { cor: LARANJA, frente: (p) => { p.ret(4, 2, 8, p.h - 2, PRETO); p.ret(7, 0, 2, 3, PELE); chamas(p); }, costas: (p) => { chamas(p); p.disco(8, 8, 2, AMARELO); p.disco(8, 9, 1, VERMELHO); }, lado: chamas, gola: LARANJA_ESCURA },
    manga: 'longa', listraManga: AMARELO, luva: PRETO, punho: VERMELHO,
    calca: { cor: PRETO, tipo: 'longa', detalhe: (p, f) => { if (f === 'east' || f === 'west') p.ret(Math.round(p.w / 2), 0, 1, p.h, VERMELHO); } },
    cinto: '#3a2a20', fivela: AMARELO,
    calcado: { tipo: 'bota', cor: PRETO, detalhe: VERMELHO, sola: '#3a1a14', altura: 5.0 },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // faixa vermelha na testa com chama dourada na frente e pontas soltas atrás
      k.cubo({ nome: 'faixa', grupo: 'cabeca', de: [-4.6, 30.0, -4.6], ate: [4.6, 31.2, 4.6], cor: VERMELHO, ocultar: ['up', 'down'], escala: 4,
        faces: { north: { pintar: (p) => { const c = Math.round(p.w / 2); p.ret(c - 2, 1, 4, p.h - 1, AMARELO); p.ret(c - 1, 0, 2, 2, '#ffe39a'); } } } });
      const ponta = { nome: 'faixa_ponta_dir', grupo: 'cabeca', de: [0.2, 26.8, 4.5], ate: [1.6, 30.4, 5.2], cor: VERMELHO, rot: [16, 0, -12], origem: [0.8, 30.4, 4.8] };
      k.par(ponta, 'faixa_ponta_esq');
      // lapelas da jaqueta aberta
      const lapela = { nome: 'lapela_dir', grupo: 'corpo', de: [2.0, 13.0, -2.9], ate: [4.4, 24.0, -2.0], cor: LARANJA, pintar: (p, f) => { if (f === 'north') { p.ret(0, 0, 1, p.h, LARANJA_ESCURA); chamas(p); } } };
      k.par(lapela, 'lapela_esq');
    },
  }),
};
