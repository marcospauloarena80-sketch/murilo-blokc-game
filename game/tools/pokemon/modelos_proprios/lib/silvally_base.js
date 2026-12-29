'use strict';
// Base comum das formas de Silvally (#773) por Memória. A geometria e a pintura são as de silvally.js
// (capuz branco, máscara vermelha e faixa azul-marinho da cauda iguais em todas as formas); este módulo só
// registra a paleta da forma sob uma chave própria e chama a mesma montar().
//
// paleta = { crista, crista_esc, olho, disco? }
//   crista/crista_esc → três penas da crista e membrana da barbatana da cauda (claro / sombra e lóbulos)
//   olho              → íris na máscara
//   disco (opcional)  → disco da Memória dos lados da cabeça (padrão: crista)
// Campos antigos cauda/cauda_esc são ignorados (a faixa da cauda é sempre azul-marinho).
const S = require('../silvally');

function montar(slug, paleta) {
  for (const k of ['crista', 'crista_esc', 'olho']) if (!paleta[k]) throw new Error(`silvally_base: paleta de ${slug} sem "${k}"`);
  const chave = '__' + slug; // chave própria: não sobrescreve nenhuma paleta de silvally.js
  S.PALETAS[chave] = { crista: paleta.crista, crista_esc: paleta.crista_esc, olho: paleta.olho, disco: paleta.disco };
  return S.montar({ tipo: chave, nome: slug });
}

module.exports = { montar };
