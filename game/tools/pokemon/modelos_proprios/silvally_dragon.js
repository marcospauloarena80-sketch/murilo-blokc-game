'use strict';
// Silvally (#773) com a Memória de tipo dragon (lote A6): geometria de silvally.js via lib/silvally_base.js;
// muda só a cor da crista (capuz + penas), da barbatana da cauda e dos olhos: azul-celeste, conferido no
// sprite da forma (refs/silvally_dragon.png, só olhado).
const B = require('./lib/silvally_base');

const PALETA = { crista: '#24b2da', crista_esc: '#105a88', cauda: '#22aad4', cauda_esc: '#0d5580', olho: '#44caf2' };

module.exports = { montar: () => B.montar('silvally_dragon', PALETA) };
