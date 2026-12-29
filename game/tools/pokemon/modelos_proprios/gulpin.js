'use strict';
// Gulpin (#316) — corpo-estômago verde, baixo e largo; olhos fechados (dois traços com a ponta de fora
// mais baixa) a meia altura na frente, uma mãozinha de três dedos sob cada olho, boca grande e escura
// numa fenda vertical na lateral esquerda (como na arte oficial e no modelo HOME), broto amarelo em
// forma de folha no alto, inclinado para o lado da boca, e uma pontinha do corpo escorrendo no chão sob
// a boca. Referências: arte oficial #316 e render HOME (só olhadas, nada copiado).
const P = require('./lib/proprio');
const { cubo, grupo, espelhar, elipsoide, frente, lado } = P;

const VERDE = '#a2c87c';
const VERDE_ESCURO = '#86b468';
const VERDE_CLARO = '#bad99a';
const AMARELO = '#f6dc4e';
const AMARELO_ESCURO = '#e2c03c';
const TRACO = '#2c3d2a';
const BOCA = '#141414';
const TRACO_CLARO = '#5e8a4e';

function montar() {
  const m = P.criar('gulpin', { semente: 316 });
  grupo(m, 'raiz', [0, 0, 0]);
  grupo(m, 'corpo', [0, 0, 0], 'raiz');
  grupo(m, 'broto', [-0.5, 10.8, 0.5], 'corpo');
  grupo(m, 'cauda', [-8, 0.5, 1], 'corpo');
  grupo(m, 'braco_dir', [3.8, 3.4, -6], 'corpo');
  grupo(m, 'braco_esq', [-3.8, 3.4, -6], 'corpo');

  // Corpo: elipsoide largo e baixo, cortado no chão (assenta como gota); topo mais claro.
  const corpo = elipsoide(m, { nome: 'corpo', grupo: 'corpo', centro: [0, 4.4, 0], raios: [10.6, 7.0, 8.6], chao: 0, passo: 1.0, cor: VERDE_ESCURO, cor_topo: VERDE_CLARO });
  // Base que "escorre" no chão, um pouco mais larga.
  elipsoide(m, { nome: 'base', grupo: 'corpo', centro: [0, 0.9, 0], raios: [10.4, 1.6, 8.8], chao: 0, camadas: 2, cor: VERDE_ESCURO });
  // Pontinha do corpo escorrendo para fora, rente ao chão, sob a boca (lado −X), e o calombo do outro lado.
  cubo(m, { nome: 'ponta_1', grupo: 'cauda', de: [-12.4, 0, -1.2], ate: [-9, 1.6, 3.6], cor: VERDE_ESCURO });
  cubo(m, { nome: 'ponta_2', grupo: 'cauda', de: [-14.4, 0, -0.2], ate: [-12, 0.9, 2.6], cor: VERDE });
  cubo(m, { nome: 'calombo', grupo: 'corpo', de: [9.4, 0.2, -3.8], ate: [11.6, 2.4, -1.4], cor: VERDE, faces: { north: { pintar: (p) => p.moldura(TRACO_CLARO) } } });

  // Olhos fechados: traços a meia altura, a ponta de fora mais baixa.
  const yOlho = 7.4;
  const zO = frente(corpo, 3.8, yOlho + 0.4);
  const olho = { nome: 'olho_dir', grupo: 'corpo', de: [2.2, yOlho, zO - 0.3], ate: [5.4, yOlho + 0.45, zO + 0.6], cor: TRACO, semBorda: true, ruido: 0, rot: [0, 0, -7], origem: [3.8, yOlho, zO] };
  cubo(m, olho); cubo(m, espelhar(olho, 'olho_esq'));

  // Mãos de três dedos (um "3" deitado): três bolotas com contorno, sob cada olho, saltadas da frente.
  // sombra embaixo de cada bolota (a arte marca o volume com o traço de baixo)
  const sombra = (p, face) => { if (face === 'north' || face === 'east' || face === 'west') p.ret(0, p.h - 1, p.w, 1, TRACO_CLARO); };
  const bolota = (n, x, y, w, z) => ({ nome: n, grupo: 'braco_dir', de: [x - w, y - w, z - 1.9], ate: [x + w, y + w, z + 0.8], cor: VERDE_CLARO, pintar: sombra, escala: 3 });
  const zm = frente(corpo, 4, 3.0);
  const pecas = [bolota('dedo_dir_1', 3.2, 4.4, 1.25, zm), bolota('dedo_dir_2', 3.2, 2.2, 1.2, zm), bolota('dedo_dir_3', 5.1, 3.2, 1.3, zm + 0.2)];
  for (const c of pecas) { cubo(m, c); cubo(m, espelhar(c, c.nome.replace('_dir', '_esq'), 'braco_esq')); }

  // Boca: fenda escura oval, vertical, na lateral −X (três peças para arredondar) com lábio escuro.
  const xb = -lado(corpo, 4.4, 1.2);
  const bocaP = (n, y0, y1, z0, z1) => cubo(m, { nome: n, grupo: 'corpo', de: [xb - 0.6, y0, z0], ate: [xb + 0.4, y1, z1], cor: BOCA, semBorda: true, ruido: 0 });
  bocaP('boca', 2.2, 7.0, -0.4, 2.8); bocaP('boca_cima', 7.0, 8.0, 0.2, 2.2); bocaP('boca_baixo', 1.4, 2.2, 0.2, 2.2);
  cubo(m, { nome: 'boca_labio', grupo: 'corpo', de: [xb - 0.45, 1.0, -0.9], ate: [xb + 0.3, 8.5, 3.3], cor: VERDE_ESCURO, semBorda: true });

  // Broto amarelo: folha larga no meio e pontuda, que sai do alto e pende para o lado da boca (−X).
  const inclina = { rot: [22, 0, 46], origem: [-0.5, 10.8, 0.5] };
  cubo(m, { nome: 'broto_base', grupo: 'broto', de: [-1.1, 10.4, -0.2], ate: [0.3, 12.0, 1.2], cor: AMARELO_ESCURO });
  const folha = [[11.4, 13.0, 1.0], [13.0, 14.6, 1.7], [14.6, 16.4, 2.2], [16.4, 20.6, 2.6], [20.6, 22.6, 2.2], [22.6, 24.2, 1.6], [24.2, 25.6, 1.0], [25.6, 26.6, 0.45]];
  folha.forEach(([y0, y1, w], i) => cubo(m, { nome: 'broto_' + (i + 1), grupo: 'broto', de: [-0.4 - w, y0, 0.15], ate: [-0.4 + w, y1, 0.85], cor: AMARELO, semBorda: true, ruido: 0.01, ...inclina,
    faces: { up: { cor: AMARELO_ESCURO }, down: { cor: AMARELO_ESCURO } } }));

  P.animacoes(m, { corpo: 'corpo', bracos: [['braco_dir', 1], ['braco_esq', -1]], cauda: 'cauda', antenas: ['broto'], andar: 'pulo', passo: 20 });
  return m;
}
module.exports = { montar };
