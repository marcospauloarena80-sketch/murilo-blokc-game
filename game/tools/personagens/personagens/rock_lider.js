'use strict';
// Líder Romeu — Ginásio Pedra (rock_lider). Paleta do JSON: pele #e0ac69, cabelo preto, jaqueta
// marrom, calça #3a3026. Identidade: cabelo preto espetado, barba curta, colete marrom de líder sem
// mangas (braços fortes) sobre camiseta grafite com a Insígnia Pedra, ombreira de pedra no ombro
// esquerdo, munhequeiras com rebites, cinto largo com fivela de pedra, calça cargo e botas pesadas.
const { montarMolde } = require('../lib/molde');

const PELE = '#e0ac69';
const MARROM = '#8a6a4a';
const MARROM_ESCURO = '#5e462e';
const GRAFITE = '#3a3a40';
const PEDRA = '#8f8a80';
const PEDRA_CLARA = '#b8b2a6';
const PEDRA_ESCURA = '#5e5a54';
const OURO = '#d9a63a';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'linha' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'brava', boca: 'sorriso_lado' },
  { nome: 'sorriso', olhos: 'felizes', sobrancelhas: 'neutra', boca: 'sorriso_largo' },
  { nome: 'serio', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
  { nome: 'surpreso', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o' },
  { nome: 'orgulhoso', olhos: 'serenos', sobrancelhas: 'neutra', boca: 'sorriso' },
];

// Insígnia Pedra: octógono cinza com borda dourada
const insignia = (p, cx, cy) => { p.ret(cx - 2, cy - 3, 4, 7, OURO); p.ret(cx - 3, cy - 2, 6, 5, OURO); p.ret(cx - 1, cy - 2, 2, 5, PEDRA_CLARA); p.ret(cx - 2, cy - 1, 4, 3, PEDRA_CLARA); p.ret(cx - 1, cy, 1, 1, PEDRA_ESCURA); };

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'rock_lider', semente: 79, passo: 26, pele: PELE, iris: '#1c120c', labio: '#7a4030', barba: '#1b1b1b',
    cabelo: { cor: '#1b1b1b', claro: '#3a3a40', estilo: 'espetado' },
    camisa: { cor: MARROM, frente: (p) => { p.ret(4, 0, 8, p.h, GRAFITE); p.ret(7, 0, 2, 2, PELE); insignia(p, 8, 8); p.ret(3, 0, 1, p.h, MARROM_ESCURO); p.ret(12, 0, 1, p.h, MARROM_ESCURO); }, costas: (p) => { insignia(p, 8, 7); p.ret(0, p.h - 2, p.w, 2, MARROM_ESCURO); }, gola: MARROM_ESCURO },
    manga: 'sem',
    calca: { cor: '#3a3026', tipo: 'longa', detalhe: (p, f) => { if (f === 'east' || f === 'west') { p.ret(1, 6, p.w - 2, 4, '#4a3e32'); p.ret(1, 6, p.w - 2, 1, '#2a221a'); } } },
    cinto: '#2a1e14', fivela: PEDRA_CLARA,
    calcado: { tipo: 'bota', cor: '#4a3626', detalhe: '#2a1e14', altura: 5.8 },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // colete: abas laterais saltadas na frente, gola alta
      const aba = { nome: 'colete_dir', grupo: 'corpo', de: [1.8, 12.6, -2.9], ate: [4.4, 24.2, -2.0], cor: MARROM, pintar: (p, f) => { if (f === 'north') { p.ret(0, 0, 1, p.h, MARROM_ESCURO); p.ret(1, 13, p.w - 2, 3, MARROM_ESCURO); } } };
      k.par(aba, 'colete_esq');
      k.cubo({ nome: 'colete_gola', grupo: 'corpo', de: [-4.6, 23.6, -1.0], ate: [4.6, 26.0, 2.8], cor: MARROM_ESCURO, ocultar: ['down'] });
      // ombreira de pedra só no ombro esquerdo
      k.cubo({ nome: 'ombreira', grupo: 'braco_esq', de: [-8.9, 22.0, -2.9], ate: [-3.5, 25.0, 2.9], cor: PEDRA, escala: 3, rot: [0, 0, 10], origem: [-6, 23, 0],
        pintar: (p, f) => { if (f === 'down') return; p.ret(1, 1, 1, Math.max(1, p.h - 3), PEDRA_ESCURA); p.ret(2, Math.round(p.h / 2), Math.max(1, p.w - 4), 1, PEDRA_ESCURA); p.ret(p.w - 2, 1, 1, 2, PEDRA_CLARA); } });
      k.cubo({ nome: 'ombreira_alca', grupo: 'corpo', de: [-0.6, 12.4, -2.35], ate: [0.6, 24.8, -2.05], cor: '#2a1e14', rot: [0, 0, 32], origem: [0, 18.5, -2.2] });
      // munhequeiras com rebites
      const munhequeira = { nome: 'munhequeira_dir', grupo: 'braco_dir', de: [3.8, 12.6, -2.2], ate: [8.2, 15.4, 2.2], cor: '#2a1e14', pintar: (p, f) => { if (f === 'up' || f === 'down') return; for (let x = 1; x < p.w - 1; x += 3) p.ret(x, 2, 1, 1, PEDRA_CLARA); } };
      k.par(munhequeira, 'munhequeira_esq', 'braco_esq');
      k.cubo({ nome: 'fivela_pedra', grupo: 'corpo', de: [-1.8, 10.8, -3.0], ate: [1.8, 13.4, -2.2], cor: PEDRA, pintar: (p, f) => { if (f === 'north') { p.moldura(OURO); p.ret(2, 2, p.w - 4, p.h - 4, PEDRA_CLARA); } } });
    },
  }),
};
