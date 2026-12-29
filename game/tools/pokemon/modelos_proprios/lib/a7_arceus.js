'use strict';
// Formas de Placa de Arceus do lote A7 (frente MODELOS-A): dark, electric, fighting, flying, grass, ice,
// psychic, steel. A geometria é a do arceus.js (outra frente; NÃO é editado aqui): ele já exporta
// montar({ tipo, nome }) e o mapa PALETAS. As paletas de lá foram calibradas a olho; aqui registramos
// paletas próprias, conferidas com os sprites de cada forma (roda/cruz, cascos, faixa do rosto, olhos,
// gemas e listras/ventre), sob chaves novas '_a7_<tipo>' (sem alterar as existentes) e chamamos montar.
// Qualquer frente pode usar: require('./lib/a7_arceus').montarTipo('arceus_ice').
const arceus = require('../arceus');

// anel = roda/cruz/cascos/faixa do rosto; anel_esc = sombra; joia = gemas da cruz; olho = íris;
// listra = ventre/crina/listras do corpo.
const PALETAS_A7 = {
  // roda cinza-ardósia escura, gemas laranja, olhos vermelho-alaranjados, ventre malva escuro
  dark: { anel: '#4a4c5c', anel_esc: '#2a2c36', joia: '#f2782a', olho: '#e8482a', listra: '#6a4a60' },
  // roda amarelo-limão (distinta do dourado do normal), gemas laranja, ventre cáqui
  electric: { anel: '#fde83a', anel_esc: '#cdb214', joia: '#f2842a', olho: '#f4d42c', listra: '#a0906a', faixa: '#8a7a2a' },
  // roda ferrugem, gemas amarelo-laranja, olhos laranja, ventre marrom-rosado
  fighting: { anel: '#a83e1c', anel_esc: '#6e2410', joia: '#f4b030', olho: '#ec6a26', listra: '#9a5a48' },
  // roda azul-celeste claro/lavanda, gemas amarelas, olhos azul-claro
  flying: { anel: '#a8c6f6', anel_esc: '#7c9ad6', joia: '#f2d03c', olho: '#86c4f2', listra: '#98aed6', faixa: '#7088c0' },
  // roda verde vivo, gemas amarelas, ventre verde-escuro
  grass: { anel: '#46c03c', anel_esc: '#2a8626', joia: '#f2d03c', olho: '#52d040', listra: '#3c8a58' },
  // roda ciano-gelo, gemas amarelas, ventre azul-acinzentado
  ice: { anel: '#7ee0ea', anel_esc: '#46aabc', joia: '#f2d03c', olho: '#6ccaf2', listra: '#70b4c8', faixa: '#3e8aa6' },
  // roda carmim-rosa, gemas verdes, olhos rosa com pupila padrão
  psychic: { anel: '#e02a60', anel_esc: '#9c1a40', joia: '#44c454', olho: '#ec3a7c', listra: '#c05878' },
  // roda prata clara (Placa de Aço), gemas amarelas, olhos amarelos
  steel: { anel: '#c8ccd8', anel_esc: '#9498aa', joia: '#f2d03c', olho: '#e8cc3a', listra: '#9a9eac', faixa: '#6e7282' },
};

function montarTipo(slug) {
  const tipo = slug.replace(/^arceus_/, '');
  const pal = PALETAS_A7[tipo];
  if (!pal) throw new Error('forma de Arceus fora do lote A7: ' + slug);
  const chave = '_a7_' + tipo;
  if (!arceus.PALETAS[chave]) arceus.PALETAS[chave] = pal;
  return arceus.montar({ tipo: chave, nome: slug });
}

module.exports = { montarTipo, PALETAS_A7 };
