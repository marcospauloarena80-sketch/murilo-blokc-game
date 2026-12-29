'use strict';
// Formas de Placa de Arceus (#493) da frente MODELOS-D (dark, fighting, grass, psychic). Geometria de arceus.js
// (outra frente; NÃO é editado): registra paletas próprias sob chaves '_d_<tipo>' e chama arceus.montar.
// Cores conferidas no render HOME de cada forma (só olhado): a roda/cruz, os cascos e a faixa do rosto ficam
// vivos na cor do tipo; ventre, focinho e listras continuam cinza (só Grass e Dark mudam a listra da crista:
// verde-escuro / marrom-avermelhado).
// anel = roda/cruz/cascos/faixa do rosto; anel_esc = sombra; joia = gemas da cruz; olho = íris; listra = ventre/crina/listras;
// faixa = faixa sob a crista e a cauda (tom escuro do tipo; padrão = listra).
const arceus = require('../arceus');

const CINZA = '#8d8e98';
const PALETAS_D = {
  dark: { anel: '#3c4448', anel_esc: '#22282c', joia: '#f2782a', olho: '#e8482a', listra: '#6e4a4a', faixa: '#7a3446' },
  fighting: { anel: '#b4421c', anel_esc: '#7a2a10', joia: '#f6c440', olho: '#f07a2a', listra: CINZA, faixa: '#6e2a18' },
  grass: { anel: '#72dc3c', anel_esc: '#44a824', joia: '#f2d03c', olho: '#5ccc3c', listra: '#3c8a34' },
  psychic: { anel: '#f4507e', anel_esc: '#c02c58', joia: '#52cc5a', olho: '#3cb04c', listra: CINZA, faixa: '#b23c6c' },
};

function montarTipo(slug) {
  const tipo = slug.replace(/^arceus_/, '');
  const pal = PALETAS_D[tipo];
  if (!pal) throw new Error('forma de Arceus fora da frente D: ' + slug);
  const chave = '_d_' + tipo;
  if (!arceus.PALETAS[chave]) arceus.PALETAS[chave] = pal;
  return arceus.montar({ tipo: chave, nome: slug });
}

module.exports = { montarTipo, PALETAS_D };
