'use strict';
// Alpinista — treinadora do alto do paredão do Ginásio Pedra (rock_alpinista). Paleta do JSON:
// pele #c68642, cabelo preto, jaqueta azul, calça grafite. Identidade: capacete de escalada laranja
// com respiros, rabo saindo por baixo, jaqueta corta-vento azul com zíper, rolo de corda a tiracolo,
// arnês com mosquetões dourados, luvas sem dedos e botas de trilha.
const { montarMolde } = require('../lib/molde');

const PELE = '#c68642';
const AZUL = '#4f7fd0';
const AZUL_ESCURO = '#2f5aa0';
const LARANJA = '#e8752a';
const LARANJA_ESCURO = '#b05218';
const CORDA = '#e0c040';
const CORDA_ESCURA = '#a8882a';
const ARNES = '#d23a3a';
const OURO = '#e8b531';

const EXPRESSOES = [
  { nome: 'normal', olhos: 'abertos', sobrancelhas: 'neutra', boca: 'sorriso' },
  { nome: 'confiante', olhos: 'semicerrados', sobrancelhas: 'neutra', boca: 'sorriso_lado' },
  { nome: 'feliz', olhos: 'felizes', sobrancelhas: 'erguida', boca: 'aberta' },
  { nome: 'surpresa', olhos: 'arregalados', sobrancelhas: 'erguida', boca: 'o', bochechas: false },
  { nome: 'determinada', olhos: 'bravos', sobrancelhas: 'brava', boca: 'firme' },
  { nome: 'ofegante', olhos: 'semicerrados', sobrancelhas: 'triste', boca: 'o' },
];

const tranca = (p) => { for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) if ((x + y) % 3 === 0) p.px(x, y, CORDA_ESCURA); };

module.exports = {
  EXPRESSOES,
  montar: () => montarMolde({
    nome: 'rock_alpinista', semente: 73, passo: 32, pele: PELE, iris: '#1c120c', labio: '#7a3a2a',
    cabelo: { cor: '#111111', claro: '#2e2e34', estilo: 'rabo', presilha: LARANJA },
    camisa: { cor: AZUL, frente: (p) => { p.ret(7, 2, 1, p.h - 2, '#c9ccd2'); p.ret(0, 4, p.w, 1, AZUL_ESCURO); p.ret(10, 6, 4, 3, AZUL_ESCURO); }, costas: (p) => { p.ret(0, 4, p.w, 1, AZUL_ESCURO); }, gola: AZUL_ESCURO },
    manga: 'longa', listraManga: AZUL_ESCURO, luva: '#3a3a40', punho: AZUL_ESCURO,
    calca: { cor: '#2c2c35', tipo: 'longa', detalhe: (p, f) => { if (f === 'north') p.ret(0, 6, p.w, 1, '#3e3e4a'); } },
    cinto: ARNES, fivela: OURO,
    calcado: { tipo: 'bota', cor: '#6a6a72', detalhe: LARANJA, sola: '#2a2a2e', altura: 4.8 },
    expressoes: EXPRESSOES,
    extras: (m, k) => {
      // capacete de escalada: casco laranja com respiros e jugular
      k.cubo({ nome: 'capacete', grupo: 'cabeca', de: [-4.7, 30.8, -4.7], ate: [4.7, 33.6, 4.7], cor: LARANJA, ocultar: ['down'], escala: 3,
        pintar: (p, f) => { p.ret(0, p.h - 1, p.w, 1, LARANJA_ESCURO); if (f === 'up') for (let x = 3; x < p.w - 2; x += 5) p.ret(x, 3, 2, p.h - 6, '#2a2a2e'); if (f === 'east' || f === 'west') p.ret(Math.round(p.w / 2) - 1, 3, 3, 2, '#2a2a2e'); } });
      k.cubo({ nome: 'capacete_topo', grupo: 'cabeca', de: [-3.8, 33.4, -3.8], ate: [3.8, 34.2, 3.8], cor: LARANJA, ocultar: ['down'] });
      const jugular = { nome: 'jugular_dir', grupo: 'cabeca', de: [4.0, 24.6, -1.0], ate: [4.4, 30.8, -0.4], cor: '#2a2a2e', ruido: 0 };
      k.par(jugular, 'jugular_esq');
      // rolo de corda a tiracolo: faixa diagonal no peito e rolo nas costas
      k.cubo({ nome: 'corda_diagonal', grupo: 'corpo', de: [-0.8, 12.0, -2.6], ate: [0.8, 25.4, -2.0], cor: CORDA, pintar: tranca, rot: [0, 0, 36], origem: [0, 18.5, -2.3] });
      k.cubo({ nome: 'corda_costas', grupo: 'corpo', de: [-0.8, 12.0, 2.0], ate: [0.8, 25.4, 2.6], cor: CORDA, pintar: tranca, rot: [0, 0, -36], origem: [0, 18.5, 2.3] });
      k.cubo({ nome: 'corda_rolo', grupo: 'corpo', de: [-3.2, 15.0, 2.4], ate: [3.2, 21.4, 4.2], cor: CORDA, pintar: (p, f) => { tranca(p); if (f === 'south') p.ret(2, 2, p.w - 4, p.h - 4, CORDA_ESCURA); } });
      // arnês: alças de perna e mosquetões
      const perneira = { nome: 'arnes_perna_dir', grupo: 'perna_dir', de: [-0.2, 9.6, -2.2], ate: [4.2, 10.6, 2.2], cor: ARNES, ocultar: ['up', 'down'] };
      k.par(perneira, 'arnes_perna_esq', 'perna_esq');
      for (const [i, x] of [-3.2, -1.8, 2.4].entries()) k.cubo({ nome: 'mosquetao_' + i, grupo: 'corpo', de: [x, 10.0, -2.9], ate: [x + 0.9, 11.8, -2.4], cor: OURO, ruido: 0 });
    },
  }),
};
